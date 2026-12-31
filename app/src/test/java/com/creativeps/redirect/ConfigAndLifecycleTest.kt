package com.creativeps.redirect

import org.junit.Assert.assertEquals
import org.junit.Assert.assertTrue
import org.junit.Before
import org.junit.Test
import java.io.File

class ConfigAndLifecycleTest {

    @Before
    fun resetMonitor() {
        ConnectionMonitor.clearLogs()
        ConnectionMonitor.setState(VpnState.Disconnected)
    }

    @Test
    fun `actual runtime asset cps-config json is valid and matches schema`() {
        val assetFile = sequenceOf(
            File("src/main/assets/cps-config.json"),
            File("app/src/main/assets/cps-config.json")
        ).firstOrNull { it.exists() }
            ?: throw AssertionError("cps-config.json asset file not found on disk")

        val rawJson = assetFile.readText()
        val config = ConfigManager.parseAndValidateJson(rawJson)

        assertEquals("51.75.87.53", config.hostMappings["www.growtopia1.com"])
        assertEquals("51.75.87.53", config.hostMappings["growtopia1.com"])
        assertEquals("15.235.28.24", config.hostMappings["www.growtopia2.com"])
        assertEquals("15.235.28.24", config.hostMappings["growtopia2.com"])
        assertEquals("1.1.1.1", config.defaultDns)
        assertEquals("172.19.0.1/30", config.tunIpv4Cidr)
        assertEquals("fdfe:dcba:9876::1/126", config.tunIpv6Cidr)
        assertEquals(listOf("com.iprogramincpp.gtrecomp"), config.allowedPackages)
    }

    @Test
    fun `parseAndValidateJson handles mixed-case host keys without JSONException`() {
        val mixedCaseJson = """
            {
              "dns": {
                "servers": [
                  {
                    "type": "hosts",
                    "tag": "cps-hosts",
                    "predefined": {
                      "WWW.Growtopia1.COM": "51.75.87.53",
                      "Growtopia1.com": "51.75.87.53",
                      "WWW.GROWTOPIA2.COM": "15.235.28.24",
                      "growtopia2.com": "15.235.28.24"
                    }
                  },
                  { "type": "udp", "tag": "default-dns", "server": "1.1.1.1" }
                ],
                "rules": [
                  {
                    "domain": [
                      "www.growtopia1.com",
                      "growtopia1.com",
                      "www.growtopia2.com",
                      "growtopia2.com"
                    ],
                    "server": "cps-hosts"
                  }
                ]
              },
              "inbounds": [
                {
                  "type": "tun",
                  "tag": "tun-in",
                  "address": ["172.19.0.1/30"],
                  "include_package": ["com.iprogramincpp.gtrecomp"]
                }
              ]
            }
        """.trimIndent()

        val config = ConfigManager.parseAndValidateJson(mixedCaseJson)
        assertEquals("51.75.87.53", config.hostMappings["www.growtopia1.com"])
        assertEquals("15.235.28.24", config.hostMappings["www.growtopia2.com"])
    }

    @Test
    fun `TunRoutePlanner uses precomputed sing-box route ranges and rejects missing routes when autoRoute is true`() {
        val planned = TunRoutePlanner.plan(
            mtu = 1500,
            autoRoute = true,
            ipv4Addresses = listOf(CidrPrefix("172.19.0.1", 30)),
            ipv6Addresses = listOf(CidrPrefix("fdfe:dcba:9876::1", 126)),
            ipv4RouteRanges = listOf(CidrPrefix("1.0.0.0", 8), CidrPrefix("2.0.0.0", 7)),
            ipv6RouteRanges = listOf(CidrPrefix("2000::", 3)),
            ipv4RouteAddresses = emptyList(),
            ipv6RouteAddresses = emptyList(),
            ipv4ExcludeAddresses = listOf(CidrPrefix("192.168.0.0", 16)),
            ipv6ExcludeAddresses = emptyList(),
            dnsServers = listOf("172.19.0.2"),
            includePackages = listOf("com.iprogramincpp.gtrecomp"),
            excludePackages = emptyList()
        )

        assertEquals(2, planned.ipv4Routes.size)
        assertEquals(CidrPrefix("1.0.0.0", 8), planned.ipv4Routes.first())
        assertEquals(listOf("172.19.0.2"), planned.dnsServers)
        assertEquals(listOf("com.iprogramincpp.gtrecomp"), planned.allowedPackages)
    }

    @Test(expected = IllegalArgumentException::class)
    fun `TunRoutePlanner fails closed when autoRoute is true but no routes are supplied`() {
        TunRoutePlanner.plan(
            mtu = 1500,
            autoRoute = true,
            ipv4Addresses = listOf(CidrPrefix("172.19.0.1", 30)),
            ipv6Addresses = emptyList(),
            ipv4RouteRanges = emptyList(),
            ipv6RouteRanges = emptyList(),
            ipv4RouteAddresses = emptyList(),
            ipv6RouteAddresses = emptyList(),
            ipv4ExcludeAddresses = emptyList(),
            ipv6ExcludeAddresses = emptyList(),
            dnsServers = listOf("172.19.0.2"),
            includePackages = listOf("com.iprogramincpp.gtrecomp"),
            excludePackages = emptyList()
        )
    }

    @Test
    fun `DNS verification remains Unverified on EngineActive and transitions only on matching sing-box DNS log`() {
        val expected = mapOf(
            "www.growtopia1.com" to "51.75.87.53",
            "www.growtopia2.com" to "15.235.28.24"
        )

        ConnectionMonitor.setState(VpnState.EngineActive(reachableEndpoints = 2, totalEndpoints = 2))
        assertTrue(ConnectionMonitor.dnsState.value is DnsVerificationState.Unverified)

        ConnectionMonitor.inspectEngineLogForDns("inbound/tun[tun-in]: started", expected)
        assertTrue(ConnectionMonitor.dnsState.value is DnsVerificationState.Unverified)

        ConnectionMonitor.inspectEngineLogForDns(
            "dns: exchanged www.growtopia1.com A -> 51.75.87.53 via cps-hosts",
            expected
        )
        val dnsState = ConnectionMonitor.dnsState.value
        assertTrue(dnsState is DnsVerificationState.VerifiedViaEngineLog)
        assertEquals(
            "51.75.87.53",
            (dnsState as DnsVerificationState.VerifiedViaEngineLog).observedRedirects["www.growtopia1.com"]
        )
    }
}
