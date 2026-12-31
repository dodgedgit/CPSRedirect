package com.creativeps.redirect

import org.json.JSONObject

data class ValidatedCpsConfig(
    val rawJson: String,
    val hostMappings: Map<String, String>,
    val defaultDns: String,
    val tunIpv4Cidr: String,
    val tunIpv6Cidr: String?,
    val allowedPackages: List<String>
)

object ConfigManager {
    const val GROWTOPIA_PACKAGE = "com.iprogramincpp.gtrecomp"
    val REQUIRED_HOSTS = setOf(
        "www.growtopia1.com",
        "growtopia1.com",
        "www.growtopia2.com",
        "growtopia2.com"
    )

    fun parseAndValidateJson(raw: String): ValidatedCpsConfig {
        val root = JSONObject(raw)

        val dnsObj = root.optJSONObject("dns")
            ?: throw IllegalArgumentException("Missing 'dns' object in configuration")

        val servers = dnsObj.optJSONArray("servers")
            ?: throw IllegalArgumentException("Missing 'dns.servers' array in configuration")

        val hostMap = mutableMapOf<String, String>()
        var defaultDns = ""

        for (i in 0 until servers.length()) {
            val srv = servers.getJSONObject(i)
            when (srv.optString("type")) {
                "hosts" -> {
                    val predefined = srv.optJSONObject("predefined")
                        ?: throw IllegalArgumentException("'hosts' DNS server missing 'predefined' map")
                    val keys = predefined.keys()
                    while (keys.hasNext()) {
                        val originalKey = keys.next()
                        val ip = predefined.getString(originalKey).trim()
                        val normalizedHost = originalKey.lowercase().trim()
                        require(isValidIpv4(ip)) { "Invalid IPv4 address '$ip' for host '$originalKey'" }
                        hostMap[normalizedHost] = ip
                    }
                }
                "udp" -> {
                    defaultDns = srv.optString("server").trim()
                }
            }
        }

        for (reqHost in REQUIRED_HOSTS) {
            require(hostMap.containsKey(reqHost)) {
                "Configuration is missing required CreativePS mapping for $reqHost"
            }
        }
        require(defaultDns.isNotEmpty()) { "Configuration is missing fallback UDP DNS server" }

        val dnsRules = dnsObj.optJSONArray("rules")
            ?: throw IllegalArgumentException("Missing 'dns.rules' array in configuration")
        require(dnsRules.length() > 0) { "'dns.rules' must not be empty" }

        var rulesCoverRequiredHosts = false
        for (i in 0 until dnsRules.length()) {
            val rule = dnsRules.getJSONObject(i)
            val targetServer = rule.optString("server")
            if (targetServer == "cps-hosts") {
                val domainsArray = rule.optJSONArray("domain")
                val preferredBy = rule.optString("preferred_by")
                if (preferredBy == "cps-hosts") {
                    rulesCoverRequiredHosts = true
                } else if (domainsArray != null) {
                    val configuredDomains = mutableSetOf<String>()
                    for (j in 0 until domainsArray.length()) {
                        configuredDomains.add(domainsArray.getString(j).lowercase().trim())
                    }
                    if (configuredDomains.containsAll(REQUIRED_HOSTS)) {
                        rulesCoverRequiredHosts = true
                    }
                }
            }
        }
        require(rulesCoverRequiredHosts) {
            "dns.rules must route all 4 required Growtopia domains to 'cps-hosts'"
        }

        val inbounds = root.optJSONArray("inbounds")
            ?: throw IllegalArgumentException("Missing 'inbounds' array")

        var ipv4Cidr = ""
        var ipv6Cidr: String? = null
        val allowedPackages = mutableListOf<String>()

        for (i in 0 until inbounds.length()) {
            val inbound = inbounds.getJSONObject(i)
            if (inbound.optString("type") == "tun") {
                val addresses = inbound.getJSONArray("address")
                for (j in 0 until addresses.length()) {
                    val cidr = addresses.getString(j)
                    if (cidr.contains(":")) {
                        ipv6Cidr = cidr
                    } else {
                        ipv4Cidr = cidr
                    }
                }
                val pkgArray = inbound.optJSONArray("include_package")
                    ?: throw IllegalArgumentException("TUN inbound missing mandatory 'include_package' restrictions")
                for (j in 0 until pkgArray.length()) {
                    allowedPackages.add(pkgArray.getString(j))
                }
            }
        }

        require(ipv4Cidr.isNotEmpty()) { "TUN inbound is missing an IPv4 CIDR address" }
        require(allowedPackages.size == 1 && allowedPackages.contains(GROWTOPIA_PACKAGE)) {
            "TUN inbound 'include_package' must strictly contain only $GROWTOPIA_PACKAGE"
        }

        return ValidatedCpsConfig(
            rawJson = raw,
            hostMappings = hostMap,
            defaultDns = defaultDns,
            tunIpv4Cidr = ipv4Cidr,
            tunIpv6Cidr = ipv6Cidr,
            allowedPackages = allowedPackages
        )
    }

    private fun isValidIpv4(ip: String): Boolean {
        val parts = ip.split(".")
        if (parts.size != 4) return false
        return parts.all { part ->
            val num = part.toIntOrNull()
            num != null && num in 0..255
        }
    }
}
