package com.creativeps.redirect

import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale

sealed class VpnState {
    data object Disconnected : VpnState()
    data class Connecting(val step: String) : VpnState()
    data class VerifyingReachability(val detail: String) : VpnState()
    data class EngineActive(val reachableEndpoints: Int, val totalEndpoints: Int) : VpnState()
    data class Error(val reason: String) : VpnState()
}

sealed class DnsVerificationState {
    data object Idle : DnsVerificationState()
    data class Unverified(val reason: String) : DnsVerificationState()
    data class VerifiedViaEngineLog(val observedRedirects: Map<String, String>) : DnsVerificationState()
}

object ConnectionMonitor {
    private val _state = MutableStateFlow<VpnState>(VpnState.Disconnected)
    val state: StateFlow<VpnState> = _state

    private val _dnsState = MutableStateFlow<DnsVerificationState>(DnsVerificationState.Idle)
    val dnsState: StateFlow<DnsVerificationState> = _dnsState

    private val _logs = MutableStateFlow<List<String>>(emptyList())
    val logs: StateFlow<List<String>> = _logs

    private val observedDnsRedirects = mutableMapOf<String, String>()
    private val timeFormat = SimpleDateFormat("HH:mm:ss.SSS", Locale.US)

    fun setState(newState: VpnState) {
        _state.value = newState
        when (newState) {
            is VpnState.Disconnected -> {
                resetDnsVerification()
                log("State -> DISCONNECTED")
            }
            is VpnState.Connecting -> {
                resetDnsVerification()
                log("State -> CONNECTING (${newState.step})")
            }
            is VpnState.VerifyingReachability -> {
                log("State -> VERIFYING REACHABILITY (${newState.detail})")
            }
            is VpnState.EngineActive -> {
                if (_dnsState.value is DnsVerificationState.Idle) {
                    _dnsState.value = DnsVerificationState.Unverified(
                        "Engine running; awaiting Growtopia DNS query through TUN"
                    )
                }
                log("State -> ENGINE ACTIVE (${newState.reachableEndpoints}/${newState.totalEndpoints} CPS endpoints reachable)")
            }
            is VpnState.Error -> {
                resetDnsVerification()
                log("State -> ERROR: ${newState.reason}")
            }
        }
    }

    @Synchronized
    fun resetDnsVerification() {
        observedDnsRedirects.clear()
        _dnsState.value = DnsVerificationState.Idle
    }

    /**
     * Inspects real-time sing-box log lines for actual DNS resolution of the 4 Growtopia hostnames.
     * Only marks DNS redirection as VerifiedViaEngineLog when sing-box logs a match for a configured host.
     */
    @Synchronized
    fun inspectEngineLogForDns(logLine: String, expectedMappings: Map<String, String>) {
        val lower = logLine.lowercase(Locale.ROOT)
        for ((host, expectedIp) in expectedMappings) {
            if (lower.contains(host) && lower.contains(expectedIp)) {
                observedDnsRedirects[host] = expectedIp
                _dnsState.value = DnsVerificationState.VerifiedViaEngineLog(
                    observedDnsRedirects.toMap()
                )
            }
        }
    }

    @Synchronized
    fun log(message: String) {
        val timestamp = timeFormat.format(Date())
        val entry = "[$timestamp] $message"
        _logs.value = (_logs.value + entry).takeLast(300)
    }

    @Synchronized
    fun clearLogs() {
        _logs.value = emptyList()
    }
}
