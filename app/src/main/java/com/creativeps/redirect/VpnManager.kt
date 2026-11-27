package com.creativeps.redirect

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.VpnService
import androidx.core.content.ContextCompat

class VpnManager(private val context: Context) {

    fun isGrowtopiaInstalled(): Boolean {
        return try {
            context.packageManager.getPackageInfo(ConfigManager.GROWTOPIA_PACKAGE, 0)
            true
        } catch (_: PackageManager.NameNotFoundException) {
            false
        }
    }

    fun prepareVpn(): Intent? = VpnService.prepare(context)

    fun connect(): Result<Unit> {
        if (!isGrowtopiaInstalled()) {
            val msg = "Growtopia (${ConfigManager.GROWTOPIA_PACKAGE}) is not installed on this device."
            ConnectionMonitor.setState(VpnState.Error(msg))
            return Result.failure(IllegalStateException(msg))
        }
        val intent = Intent(context, CPSVpnService::class.java).apply {
            action = CPSVpnService.ACTION_CONNECT
        }
        ContextCompat.startForegroundService(context, intent)
        return Result.success(Unit)
    }

    fun disconnect() {
        val intent = Intent(context, CPSVpnService::class.java).apply {
            action = CPSVpnService.ACTION_DISCONNECT
        }
        context.startService(intent)
    }
}
