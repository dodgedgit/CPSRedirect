package com.creativeps.redirect

data class CidrPrefix(val address: String, val prefixLength: Int)

data class PlannedTunConfig(
    val mtu: Int,
    val ipv4Addresses: List<CidrPrefix>,
    val ipv6Addresses: List<CidrPrefix>,
    val ipv4Routes: List<CidrPrefix>,
    val ipv6Routes: List<CidrPrefix>,
    val ipv4ExcludedRoutes: List<CidrPrefix>,
    val ipv6ExcludedRoutes: List<CidrPrefix>,
    val dnsServers: List<String>,
    val allowedPackages: List<String>
)

object TunRoutePlanner {

    fun plan(
        mtu: Int,
        autoRoute: Boolean,
        ipv4Addresses: List<CidrPrefix>,
        ipv6Addresses: List<CidrPrefix>,
        ipv4RouteRanges: List<CidrPrefix>,
        ipv6RouteRanges: List<CidrPrefix>,
        ipv4RouteAddresses: List<CidrPrefix>,
        ipv6RouteAddresses: List<CidrPrefix>,
        ipv4ExcludeAddresses: List<CidrPrefix>,
        ipv6ExcludeAddresses: List<CidrPrefix>,
        dnsServers: List<String>,
        includePackages: List<String>,
        excludePackages: List<String>
    ): PlannedTunConfig {
        require(ipv4Addresses.isNotEmpty()) {
            "TunOptions must provide at least one IPv4 TUN address"
        }
        require(excludePackages.isEmpty()) {
            "exclude_package is not permitted; VPN must use strict include_package isolation"
        }

        val effectivePackages = if (includePackages.isNotEmpty()) {
            includePackages
        } else {
            listOf(ConfigManager.GROWTOPIA_PACKAGE)
        }
        require(
            effectivePackages.size == 1 &&
            effectivePackages.first() == ConfigManager.GROWTOPIA_PACKAGE
        ) {
            "TUN must be restricted exclusively to ${ConfigManager.GROWTOPIA_PACKAGE}, got $effectivePackages"
        }

        val effectiveIpv4Routes = when {
            ipv4RouteRanges.isNotEmpty() -> ipv4RouteRanges
            ipv4RouteAddresses.isNotEmpty() -> ipv4RouteAddresses
            else -> emptyList()
        }

        val effectiveIpv6Routes = when {
            ipv6RouteRanges.isNotEmpty() -> ipv6RouteRanges
            ipv6RouteAddresses.isNotEmpty() -> ipv6RouteAddresses
            else -> emptyList()
        }

        if (autoRoute) {
            require(effectiveIpv4Routes.isNotEmpty()) {
                "TunOptions autoRoute is true but sing-box supplied no IPv4 route ranges"
            }
            require(dnsServers.isNotEmpty()) {
                "TunOptions autoRoute is true but sing-box supplied no TUN DNS server address"
            }
        }

        return PlannedTunConfig(
            mtu = if (mtu > 0) mtu else 1500,
            ipv4Addresses = ipv4Addresses,
            ipv6Addresses = ipv6Addresses,
            ipv4Routes = effectiveIpv4Routes,
            ipv6Routes = effectiveIpv6Routes,
            ipv4ExcludedRoutes = ipv4ExcludeAddresses,
            ipv6ExcludedRoutes = ipv6ExcludeAddresses,
            dnsServers = dnsServers.filter { it.isNotBlank() }.distinct(),
            allowedPackages = effectivePackages
        )
    }
}
