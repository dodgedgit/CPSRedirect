package com.creativeps.redirect

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.IpPrefix
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import android.system.OsConstants
import androidx.core.app.NotificationCompat
import io.nekohasekai.libbox.BoxService
import io.nekohasekai.libbox.InterfaceUpdateListener
import io.nekohasekai.libbox.Libbox
import io.nekohasekai.libbox.LocalDNSTransport
import io.nekohasekai.libbox.NetworkInterface as BoxNetworkInterface
import io.nekohasekai.libbox.NetworkInterfaceIterator
import io.nekohasekai.libbox.Notification as BoxNotification
import io.nekohasekai.libbox.PlatformInterface
import io.nekohasekai.libbox.RoutePrefixIterator
import io.nekohasekai.libbox.SetupOptions
import io.nekohasekai.libbox.StringIterator
import io.nekohasekai.libbox.TunOptions
import io.nekohasekai.libbox.WIFIState
import kotlinx.coroutines.CancellationException
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.Job
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.cancel
import kotlinx.coroutines.delay
import kotlinx.coroutines.isActive
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import java.io.File
import java.net.InetAddress
import java.net.InetSocketAddress
import java.net.NetworkInterface
import java.net.Socket
import java.util.Collections
import java.util.concurrent.atomic.AtomicLong

class CPSVpnService : VpnService(), PlatformInterface {

    companion object {
        const val ACTION_CONNECT = "com.creativeps.redirect.CONNECT"
        const val ACTION_DISCONNECT = "com.creativeps.redirect.DISCONNECT"
        private const val CHANNEL_ID = "cps_vpn_channel"
        private const val NOTIFICATION_ID = 101
    }

    private val serviceScope = CoroutineScope(SupervisorJob() + Dispatchers.IO)
    private val lifecycleMutex = Mutex()
    private val activeSessionId = AtomicLong(0L)

    @Volatile
    private var boxService: BoxService? = null

    @Volatile
    private var tunPfd: ParcelFileDescriptor? = null

    @Volatile
    private var activeConfig: ValidatedCpsConfig? = null

    private var startupJob: Job? = null
    private var healthMonitorJob: Job? = null
    private var defaultNetworkCallback: ConnectivityManager.NetworkCallback? = null

    @Volatile
    private var interfaceUpdateListener: InterfaceUpdateListener? = null

    override fun onCreate() {
        super.onCreate()
        val baseDir = File(filesDir, "sing-box").apply { mkdirs() }
        val workDir = File(filesDir, "sing-box-work").apply { mkdirs() }
        val tempDir = File(cacheDir, "sing-box-temp").apply { mkdirs() }

        val setupOptions = SetupOptions().apply {
            basePath = baseDir.absolutePath
            workingPath = workDir.absolutePath
            tempPath = tempDir.absolutePath
            fixAndroidStack = true
        }
        Libbox.setup(setupOptions)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        startForeground(NOTIFICATION_ID, createNotification("Initializing CPS Redirect..."))

        when (intent?.action) {
            ACTION_DISCONNECT -> {
                activeSessionId.incrementAndGet()
                startupJob?.cancel()
                serviceScope.launch {
                    stopEngine("Disconnected by user", isError = false)
                }
                return START_NOT_STICKY
            }
            ACTION_CONNECT, null -> {
                serviceScope.launch {
                    lifecycleMutex.withLock {
                        if (boxService != null || startupJob?.isActive == true) {
                            ConnectionMonitor.log("Connect ignored: engine already starting or running")
                            return@withLock
                        }
                        val sessionId = activeSessionId.incrementAndGet()
                        startupJob = serviceScope.launch {
                            startEngine(sessionId)
                        }
                    }
                }
            }
        }
        return START_NOT_STICKY
    }

    private fun isSessionCancelled(sessionId: Long): Boolean {
        return activeSessionId.get() != sessionId
    }

    private suspend fun startEngine(sessionId: Long) {
        var candidateService: BoxService? = null
        try {
            if (isSessionCancelled(sessionId)) return

            ConnectionMonitor.setState(VpnState.Connecting("Checking Growtopia installation"))
            if (!isGrowtopiaInstalled()) {
                throw IllegalStateException(
                    "Growtopia (${ConfigManager.GROWTOPIA_PACKAGE}) is not installed. " +
                    "Aborting startup to prevent global device routing."
                )
            }

            if (isSessionCancelled(sessionId)) return

            ConnectionMonitor.setState(VpnState.Connecting("Validating sing-box JSON configuration"))
            val configText = assets.open("cps-config.json").bufferedReader().use { it.readText() }
            val config = ConfigManager.parseAndValidateJson(configText)
            activeConfig = config

            Libbox.checkConfig(config.rawJson)
            ConnectionMonitor.log("Libbox.checkConfig passed (${config.hostMappings.size} host mappings)")

            if (isSessionCancelled(sessionId)) return

            ConnectionMonitor.setState(VpnState.Connecting("Creating sing-box service"))
            val createdService = Libbox.newService(config.rawJson, this@CPSVpnService)
            candidateService = createdService

            val attached = lifecycleMutex.withLock {
                if (isSessionCancelled(sessionId)) {
                    false
                } else {
                    boxService = createdService
                    true
                }
            }
            if (!attached) {
                runCatching { createdService.close() }
                return
            }

            createdService.start()

            if (isSessionCancelled(sessionId)) {
                cleanupResources()
                return
            }

            ConnectionMonitor.setState(
                VpnState.VerifyingReachability("Probing protected TCP 443 reachability to CreativePS endpoints")
            )
            val reachableCount = verifyEndpointReachability(config)

            if (isSessionCancelled(sessionId)) {
                cleanupResources()
                return
            }

            val totalEndpoints = config.hostMappings.values.distinct().size
            ConnectionMonitor.setState(
                VpnState.EngineActive(
                    reachableEndpoints = reachableCount,
                    totalEndpoints = totalEndpoints
                )
            )
            updateNotification("Engine Active — Open Growtopia to connect")

            startPeriodicHealthMonitor(sessionId, config)
        } catch (ce: CancellationException) {
            runCatching { candidateService?.close() }
            cleanupResources()
            throw ce
        } catch (e: Exception) {
            val reason = e.message ?: "Unknown sing-box startup error"
            ConnectionMonitor.log("Startup failed: $reason")
            runCatching { candidateService?.close() }
            stopEngine("Startup failed: $reason", isError = true)
        }
    }

    override fun openTun(options: TunOptions): Int {
        if (!isGrowtopiaInstalled()) {
            throw IllegalStateException("Growtopia is not installed; refusing to open TUN")
        }

        val planned = TunRoutePlanner.plan(
            mtu = options.mtu,
            autoRoute = options.autoRoute,
            ipv4Addresses = collectPrefixes(options.inet4Address),
            ipv6Addresses = collectPrefixes(options.inet6Address),
            ipv4RouteRanges = collectPrefixes(options.inet4RouteRange),
            ipv6RouteRanges = collectPrefixes(options.inet6RouteRange),
            ipv4RouteAddresses = collectPrefixes(options.inet4RouteAddress),
            ipv6RouteAddresses = collectPrefixes(options.inet6RouteAddress),
            ipv4ExcludeAddresses = collectPrefixes(options.inet4RouteExcludeAddress),
            ipv6ExcludeAddresses = collectPrefixes(options.inet6RouteExcludeAddress),
            dnsServers = extractDnsServers(options),
            includePackages = collectStrings(options.includePackage),
            excludePackages = collectStrings(options.excludePackage)
        )

        val builder = Builder()
            .setSession("CPS Redirect (sing-box)")
            .setMtu(planned.mtu)
            .allowFamily(OsConstants.AF_INET)
            .allowFamily(OsConstants.AF_INET6)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            builder.setMetered(false)
        }

        for (addr in planned.ipv4Addresses) {
            builder.addAddress(addr.address, addr.prefixLength)
        }
        for (addr in planned.ipv6Addresses) {
            builder.addAddress(addr.address, addr.prefixLength)
        }

        for (route in planned.ipv4Routes) {
            builder.addRoute(route.address, route.prefixLength)
        }
        for (route in planned.ipv6Routes) {
            builder.addRoute(route.address, route.prefixLength)
        }

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            for (exclude in planned.ipv4ExcludedRoutes + planned.ipv6ExcludedRoutes) {
                val inetAddr = InetAddress.getByName(exclude.address)
                builder.excludeRoute(IpPrefix(inetAddr, exclude.prefixLength))
            }
        }

        for (dns in planned.dnsServers) {
            builder.addDnsServer(dns)
        }

        for (pkg in planned.allowedPackages) {
            try {
                builder.addAllowedApplication(pkg)
                ConnectionMonitor.log("TUN restricted exclusively to package: $pkg")
            } catch (e: PackageManager.NameNotFoundException) {
                throw IllegalStateException("Required package $pkg not found during TUN setup", e)
            }
        }

        val pfd = builder.establish()
            ?: throw IllegalStateException("VpnService.Builder.establish() returned null")

        tunPfd = pfd
        val dup = ParcelFileDescriptor.dup(pfd.fileDescriptor)
        val detachedFd = dup.detachFd()
        ConnectionMonitor.log(
            "TUN established (fd=$detachedFd, mtu=${planned.mtu}, " +
            "v4Routes=${planned.ipv4Routes.size}, v6Routes=${planned.ipv6Routes.size}, " +
            "dns=${planned.dnsServers.joinToString()})"
        )
        return detachedFd
    }

    private suspend fun verifyEndpointReachability(config: ValidatedCpsConfig): Int = withContext(Dispatchers.IO) {
        val pfd = tunPfd
        if (pfd == null || !pfd.fileDescriptor.valid()) {
            throw IllegalStateException("TUN file descriptor is invalid or closed")
        }
        if (boxService == null) {
            throw IllegalStateException("sing-box BoxService is null")
        }

        val targets = config.hostMappings.values.distinct()
        var reachableCount = 0

        for (ip in targets) {
            val socket = Socket()
            try {
                if (!protect(socket)) {
                    throw IllegalStateException("VpnService.protect(socket) returned false for $ip:443")
                }
                socket.connect(InetSocketAddress(ip, 443), 3500)
                reachableCount++
                ConnectionMonitor.log("Protected endpoint probe OK: $ip:443 reachable")
            } catch (e: IllegalStateException) {
                throw e
            } catch (e: Exception) {
                ConnectionMonitor.log("Protected endpoint probe warning for $ip:443: ${e.message}")
            } finally {
                runCatching { socket.close() }
            }
        }

        if (reachableCount == 0) {
            throw IllegalStateException(
                "All CreativePS endpoints (${targets.joinToString()}) failed TCP 443 reachability"
            )
        }
        reachableCount
    }

    private fun startPeriodicHealthMonitor(sessionId: Long, config: ValidatedCpsConfig) {
        healthMonitorJob?.cancel()
        healthMonitorJob = serviceScope.launch {
            while (isActive && !isSessionCancelled(sessionId)) {
                delay(25_000)
                if (isSessionCancelled(sessionId)) break
                try {
                    val reachable = verifyEndpointReachability(config)
                    val total = config.hostMappings.values.distinct().size
                    ConnectionMonitor.setState(VpnState.EngineActive(reachable, total))
                } catch (e: Exception) {
                    ConnectionMonitor.log("Periodic health check failed: ${e.message}")
                    stopEngine("Health check failed: ${e.message}", isError = true)
                    break
                }
            }
        }
    }

    override fun startDefaultInterfaceMonitor(listener: InterfaceUpdateListener?) {
        interfaceUpdateListener = listener
        val cm = getSystemService(ConnectivityManager::class.java) ?: return

        cm.activeNetwork?.let { activeNet ->
            notifyDefaultInterfaceChanged(cm, activeNet, listener)
        }

        val callback = object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(network: Network) {
                notifyDefaultInterfaceChanged(cm, network, interfaceUpdateListener)
            }

            override fun onCapabilitiesChanged(network: Network, networkCapabilities: NetworkCapabilities) {
                notifyDefaultInterfaceChanged(cm, network, interfaceUpdateListener)
            }

            override fun onLinkPropertiesChanged(network: Network, linkProperties: LinkProperties) {
                notifyDefaultInterfaceChanged(cm, network, interfaceUpdateListener)
            }

            override fun onLost(network: Network) {
                ConnectionMonitor.log("System default network lost")
                interfaceUpdateListener?.updateDefaultInterface("", -1, false, false)
            }
        }

        unregisterDefaultNetworkCallbackInternal()
        cm.registerDefaultNetworkCallback(callback)
        defaultNetworkCallback = callback
    }

    override fun closeDefaultInterfaceMonitor(listener: InterfaceUpdateListener?) {
        unregisterDefaultNetworkCallbackInternal()
        if (interfaceUpdateListener == listener) {
            interfaceUpdateListener = null
        }
    }

    private fun notifyDefaultInterfaceChanged(
        cm: ConnectivityManager,
        network: Network,
        listener: InterfaceUpdateListener?
    ) {
        if (listener == null) return
        val linkProps = cm.getLinkProperties(network) ?: return
        val ifaceName = linkProps.interfaceName ?: return
        if (ifaceName.isBlank()) return

        val ifaceIndex = runCatching {
            NetworkInterface.getByName(ifaceName)?.index ?: -1
        }.getOrDefault(-1)

        if (ifaceIndex <= 0) {
            ConnectionMonitor.log("Skipping interface update for $ifaceName: invalid OS index ($ifaceIndex)")
            return
        }

        val caps = cm.getNetworkCapabilities(network)
        val isExpensive = caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED) == false
        val isConstrained = caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_RESTRICTED) == false

        listener.updateDefaultInterface(ifaceName, ifaceIndex, isExpensive, isConstrained)
        ConnectionMonitor.log(
            "Default interface updated: $ifaceName (index=$ifaceIndex, expensive=$isExpensive)"
        )
    }

    private fun unregisterDefaultNetworkCallbackInternal() {
        val cb = defaultNetworkCallback ?: return
        defaultNetworkCallback = null
        runCatching {
            getSystemService(ConnectivityManager::class.java)?.unregisterNetworkCallback(cb)
        }
    }

    private suspend fun stopEngine(reason: String, isError: Boolean) {
        lifecycleMutex.withLock {
            activeSessionId.incrementAndGet()
            startupJob?.cancel()
            startupJob = null
            cleanupResources()
            if (isError) {
                ConnectionMonitor.setState(VpnState.Error(reason))
            } else {
                ConnectionMonitor.setState(VpnState.Disconnected)
            }
            stopForeground(STOP_FOREGROUND_REMOVE)
            stopSelf()
        }
    }

    @Synchronized
    private fun cleanupResources() {
        healthMonitorJob?.cancel()
        healthMonitorJob = null

        unregisterDefaultNetworkCallbackInternal()
        interfaceUpdateListener = null

        val serviceToClose = boxService
        boxService = null
        runCatching { serviceToClose?.close() }

        val pfdToClose = tunPfd
        tunPfd = null
        runCatching { pfdToClose?.close() }
    }

    override fun onRevoke() {
        ConnectionMonitor.log("VPN permission revoked by Android OS")
        activeSessionId.incrementAndGet()
        cleanupResources()
        ConnectionMonitor.setState(VpnState.Disconnected)
        stopForeground(STOP_FOREGROUND_REMOVE)
        stopSelf()
        super.onRevoke()
    }

    override fun onDestroy() {
        activeSessionId.incrementAndGet()
        startupJob?.cancel()
        cleanupResources()
        serviceScope.cancel()
        super.onDestroy()
    }

    override fun usePlatformAutoDetectInterfaceControl(): Boolean = true

    override fun autoDetectInterfaceControl(fd: Int) {
        if (!protect(fd)) {
            throw IllegalStateException("VpnService.protect(fd=$fd) failed")
        }
    }

    override fun writeLog(message: String?) {
        if (!message.isNullOrBlank()) {
            val trimmed = message.trim()
            ConnectionMonitor.log("[sing-box] $trimmed")
            activeConfig?.let { cfg ->
                ConnectionMonitor.inspectEngineLogForDns(trimmed, cfg.hostMappings)
            }
        }
    }

    override fun uidByPackageName(packageName: String?): Int {
        if (packageName.isNullOrBlank()) return -1
        return try {
            packageManager.getApplicationInfo(packageName, 0).uid
        } catch (_: PackageManager.NameNotFoundException) {
            -1
        }
    }

    override fun packageNameByUid(uid: Int): String {
        return packageManager.getPackagesForUid(uid)?.firstOrNull() ?: ""
    }

    override fun getInterfaces(): NetworkInterfaceIterator {
        val interfaces = runCatching {
            Collections.list(NetworkInterface.getNetworkInterfaces())
        }.getOrDefault(emptyList())

        val boxInterfaces = interfaces.mapNotNull { ni ->
            runCatching {
                if (!ni.isUp) return@mapNotNull null
                val cidrs = ni.interfaceAddresses.mapNotNull { ia ->
                    val hostAddr = ia.address?.hostAddress?.substringBefore('%') ?: return@mapNotNull null
                    "$hostAddr/${ia.networkPrefixLength}"
                }
                BoxNetworkInterface().apply {
                    index = ni.index
                    mtu = ni.mtu
                    name = ni.name
                    addresses = ListStringIterator(cidrs)
                }
            }.getOrNull()
        }
        return ListNetworkInterfaceIterator(boxInterfaces)
    }

    override fun useProcFS(): Boolean = Build.VERSION.SDK_INT < Build.VERSION_CODES.Q
    override fun findConnectionOwner(p1: Int, p2: String?, p3: Int, p4: String?, p5: Int): Int = -1
    override fun underNetworkExtension(): Boolean = false
    override fun includeAllNetworks(): Boolean = false
    override fun clearDNSCache() {}
    override fun readWIFIState(): WIFIState? = null
    override fun localDNSTransport(): LocalDNSTransport? = null
    override fun systemCertificates(): StringIterator? = null
    override fun sendNotification(notification: BoxNotification?) {}

    private fun isGrowtopiaInstalled(): Boolean {
        return try {
            packageManager.getPackageInfo(ConfigManager.GROWTOPIA_PACKAGE, 0)
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    private fun collectPrefixes(iterator: RoutePrefixIterator?): List<CidrPrefix> {
        if (iterator == null) return emptyList()
        val list = mutableListOf<CidrPrefix>()
        while (iterator.hasNext()) {
            val p = iterator.next()
            list.add(CidrPrefix(p.address(), p.prefix()))
        }
        return list
    }

    private fun collectStrings(iterator: StringIterator?): List<String> {
        if (iterator == null) return emptyList()
        val list = mutableListOf<String>()
        while (iterator.hasNext()) {
            val s = iterator.next()
            if (!s.isNullOrBlank()) list.add(s)
        }
        return list
    }

    private fun extractDnsServers(options: TunOptions): List<String> {
        val raw = runCatching { options.dnsServerAddress }.getOrNull() ?: return emptyList()
        return when (raw) {
            is String -> listOf(raw).filter { it.isNotBlank() }
            is StringIterator -> collectStrings(raw)
            else -> {
                val valueFieldOrMethod = runCatching {
                    raw.javaClass.getMethod("getValue").invoke(raw) as? String
                }.getOrNull() ?: runCatching {
                    raw.javaClass.getField("value").get(raw) as? String
                }.getOrNull()
                listOfNotNull(valueFieldOrMethod).filter { it.isNotBlank() }
            }
        }
    }

    private class ListStringIterator(private val items: List<String>) : StringIterator {
        private var index = 0
        override fun hasNext(): Boolean = index < items.size
        override fun next(): String = items[index++]
        override fun len(): Int = items.size
    }

    private class ListNetworkInterfaceIterator(
        private val items: List<BoxNetworkInterface>
    ) : NetworkInterfaceIterator {
        private var index = 0
        override fun hasNext(): Boolean = index < items.size
        override fun next(): BoxNetworkInterface = items[index++]
    }

    private fun createNotification(text: String): Notification {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "CPS Redirect VPN Status",
                NotificationManager.IMPORTANCE_LOW
            )
            getSystemService(NotificationManager::class.java).createNotificationChannel(channel)
        }
        val pendingIntent = PendingIntent.getActivity(
            this, 0, Intent(this, MainActivity::class.java),
            PendingIntent.FLAG_IMMUTABLE
        )
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setContentTitle("CPS Redirect")
            .setContentText(text)
            .setSmallIcon(android.R.drawable.ic_lock_lock)
            .setContentIntent(pendingIntent)
            .setOngoing(true)
            .build()
    }

    private fun updateNotification(text: String) {
        val nm = getSystemService(NotificationManager::class.java)
        nm.notify(NOTIFICATION_ID, createNotification(text))
    }
}
