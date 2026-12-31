package com.creativeps.redirect

import android.app.Activity
import android.graphics.Color
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Bundle
import android.view.Gravity
import android.view.View
import android.widget.Button
import android.widget.LinearLayout
import android.widget.ScrollView
import android.widget.TextView
import android.widget.Toast
import androidx.activity.result.contract.ActivityResultContracts
import androidx.appcompat.app.AppCompatActivity
import androidx.lifecycle.lifecycleScope
import kotlinx.coroutines.launch

class MainActivity : AppCompatActivity() {

    private lateinit var vpnManager: VpnManager
    private lateinit var statusBadge: TextView
    private lateinit var subStatusText: TextView
    private lateinit var engineValueText: TextView
    private lateinit var dnsStatusValueText: TextView
    private lateinit var routingValueText: TextView
    private lateinit var connectButton: Button
    private lateinit var logTextView: TextView

    private val vpnPermissionLauncher = registerForActivityResult(
        ActivityResultContracts.StartActivityForResult()
    ) { result ->
        if (result.resultCode == Activity.RESULT_OK) {
            vpnManager.connect()
        } else {
            ConnectionMonitor.setState(VpnState.Error("VPN permission denied by user"))
        }
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        showLogs()
        vpnManager = VpnManager(this)

        setContentView(buildInterface())
        refreshIsolationStatus()
        observeVpnState()
    }

    override fun onResume() {
        super.onResume()
        refreshIsolationStatus()
    }

    private fun refreshIsolationStatus() {
        if (vpnManager.isGrowtopiaInstalled()) {
            routingValueText.text = "Isolated (com.iprogramincpp.gtrecomp)"
            routingValueText.setTextColor(Color.parseColor("#3FB950"))
        } else {
            routingValueText.text = "Blocked (Growtopia absent)"
            routingValueText.setTextColor(Color.parseColor("#F85149"))
        }
    }

    private fun buildInterface(): View {
        val root = LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setBackgroundColor(Color.parseColor("#0D1117"))
            setPadding(48, 64, 48, 48)
        }

        val title = TextView(this).apply {
            text = "CPS REDIRECT"
            textSize = 24f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
        }
        val subtitle = TextView(this).apply {
            text = "CREATIVEPS SING-BOX ENGINE (ARM64)"
            textSize = 12f
            setTextColor(Color.parseColor("#8B949E"))
            setPadding(0, 4, 0, 36)
        }

        val statusCard = createCardLayout().apply {
            statusBadge = TextView(context).apply {
                text = "DISCONNECTED"
                textSize = 18f
                typeface = Typeface.DEFAULT_BOLD
                setTextColor(Color.parseColor("#F85149"))
            }

            subStatusText = TextView(context).apply {
                text = "Ready to connect"
                textSize = 14f
                setTextColor(Color.parseColor("#8B949E"))
                setPadding(0, 8, 0, 24)
            }

            addView(statusBadge)
            addView(subStatusText)
            addView(createRow("VPN engine", "Stopped").also { engineValueText = it.second }.first)
            addView(createRow("DNS redirection", "Idle").also { dnsStatusValueText = it.second }.first)
            addView(createRow("App routing", "Checking...").also { routingValueText = it.second }.first)
            addView(createRow("CPS endpoints", "51.75.87.53 / 15.235.28.24").first)
        }

        connectButton = Button(this).apply {
            text = "CONNECT"
            textSize = 16f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
            background = GradientDrawable().apply {
                cornerRadius = 24f
                setColor(Color.parseColor("#238636"))
            }
            setOnClickListener { toggleConnection() }
        }

        val btnParams = LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT,
            140
        ).apply { topMargin = 32 }

        val logLabel = TextView(this).apply {
            text = "ENGINE & DNS LOGS"
            textSize = 12f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.parseColor("#8B949E"))
            setPadding(0, 28, 0, 12)
        }

        val logCard = createCardLayout().apply {
            layoutParams = LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                0,
                1f
            )
            val scroll = ScrollView(context)
            logTextView = TextView(context).apply {
                text = "No logs yet. Press Connect to start sing-box."
                textSize = 11f
                typeface = Typeface.MONOSPACE
                setTextColor(Color.parseColor("#C9D1D9"))
            }
            scroll.addView(logTextView)
            addView(scroll)
        }

        root.addView(title)
        root.addView(subtitle)
        root.addView(statusCard)
        root.addView(connectButton, btnParams)
        root.addView(logLabel)
        root.addView(logCard)
        return root
    }

    private fun createCardLayout(): LinearLayout {
        return LinearLayout(this).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(40, 40, 40, 40)
            background = GradientDrawable().apply {
                cornerRadius = 28f
                setColor(Color.parseColor("#161B22"))
                setStroke(2, Color.parseColor("#30363D"))
            }
        }
    }

    private fun createRow(label: String, initialValue: String): Pair<LinearLayout, TextView> {
        val row = LinearLayout(this).apply {
            orientation = LinearLayout.HORIZONTAL
            setPadding(0, 10, 0, 10)
        }
        val lbl = TextView(this).apply {
            text = label
            textSize = 13f
            setTextColor(Color.parseColor("#8B949E"))
            layoutParams = LinearLayout.LayoutParams(0, LinearLayout.LayoutParams.WRAP_CONTENT, 1f)
        }
        val valueView = TextView(this).apply {
            text = initialValue
            textSize = 13f
            typeface = Typeface.DEFAULT_BOLD
            setTextColor(Color.WHITE)
            gravity = Gravity.END
        }
        row.addView(lbl)
        row.addView(valueView)
        return Pair(row, valueView)
    }

    private fun toggleConnection() {
        when (ConnectionMonitor.state.value) {
            is VpnState.EngineActive, is VpnState.Connecting, is VpnState.VerifyingReachability -> {
                vpnManager.disconnect()
            }
            is VpnState.Disconnected, is VpnState.Error -> {
                if (!vpnManager.isGrowtopiaInstalled()) {
                    ConnectionMonitor.setState(
                        VpnState.Error("Growtopia (com.iprogramincpp.gtrecomp) is missing")
                    )
                    Toast.makeText(
                        this,
                        "Growtopia must be installed. Global routing is disabled.",
                        Toast.LENGTH_LONG
                    ).show()
                    return
                }
                val prepareIntent = vpnManager.prepareVpn()
                if (prepareIntent != null) {
                    vpnPermissionLauncher.launch(prepareIntent)
                } else {
                    vpnManager.connect()
                }
            }
        }
    }

    private fun observeVpnState() {
        lifecycleScope.launch {
            ConnectionMonitor.state.collect { state ->
                when (state) {
                    is VpnState.EngineActive -> {
                        statusBadge.text = "ENGINE ACTIVE"
                        statusBadge.setTextColor(Color.parseColor("#3FB950"))
                        subStatusText.text =
                            "TUN active • ${state.reachableEndpoints}/${state.totalEndpoints} CPS endpoints reachable"
                        engineValueText.text = "Running (sing-box v1.14.1)"
                        connectButton.text = "DISCONNECT"
                        (connectButton.background as GradientDrawable).setColor(Color.parseColor("#DA3633"))
                    }
                    is VpnState.Connecting -> {
                        statusBadge.text = "CONNECTING"
                        statusBadge.setTextColor(Color.parseColor("#D29922"))
                        subStatusText.text = state.step
                        engineValueText.text = "Starting..."
                        connectButton.text = "CANCEL"
                        (connectButton.background as GradientDrawable).setColor(Color.parseColor("#6E7681"))
                    }
                    is VpnState.VerifyingReachability -> {
                        statusBadge.text = "CHECKING ENDPOINTS"
                        statusBadge.setTextColor(Color.parseColor("#58A6FF"))
                        subStatusText.text = state.detail
                        engineValueText.text = "Probing TCP 443"
                        connectButton.text = "CANCEL"
                        (connectButton.background as GradientDrawable).setColor(Color.parseColor("#6E7681"))
                    }
                    is VpnState.Disconnected -> {
                        statusBadge.text = "DISCONNECTED"
                        statusBadge.setTextColor(Color.parseColor("#F85149"))
                        subStatusText.text = "Ready to connect"
                        engineValueText.text = "Stopped"
                        connectButton.text = "CONNECT"
                        (connectButton.background as GradientDrawable).setColor(Color.parseColor("#238636"))
                    }
                    is VpnState.Error -> {
                        statusBadge.text = "ERROR"
                        statusBadge.setTextColor(Color.parseColor("#F85149"))
                        subStatusText.text = state.reason
                        engineValueText.text = "Halted"
                        connectButton.text = "RETRY CONNECT"
                        (connectButton.background as GradientDrawable).setColor(Color.parseColor("#238636"))
                    }
                }
            }
        }

        lifecycleScope.launch {
            ConnectionMonitor.dnsState.collect { dnsState ->
                when (dnsState) {
                    is DnsVerificationState.Idle -> {
                        dnsStatusValueText.text = "Idle"
                        dnsStatusValueText.setTextColor(Color.parseColor("#8B949E"))
                    }
                    is DnsVerificationState.Unverified -> {
                        dnsStatusValueText.text = "Unverified (Open Growtopia)"
                        dnsStatusValueText.setTextColor(Color.parseColor("#D29922"))
                    }
                    is DnsVerificationState.VerifiedViaEngineLog -> {
                        dnsStatusValueText.text = "Verified (${dnsState.observedRedirects.size} hosts redirected)"
                        dnsStatusValueText.setTextColor(Color.parseColor("#3FB950"))
                    }
                }
            }
        }

        lifecycleScope.launch {
            ConnectionMonitor.logs.collect { entries ->
                if (entries.isNotEmpty()) {
                    logTextView.text = entries.joinToString("\n")
                }
            }
        }
    }
}
