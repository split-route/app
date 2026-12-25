package io.github.aliraghebi.splitroute

import android.Manifest
import android.content.Context
import android.content.pm.PackageManager
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.wifi.WifiManager
import android.os.Build

/** The Wi-Fi the phone is on, for rules by its name. */
object Wifi {
    /** The next permission to ask for, or null when the name can be read also while the app is closed. The two are asked one after the other: Android 11 refuses them together. */
    fun missing(ctx: Context): Array<String>? = when {
        !granted(ctx, Manifest.permission.ACCESS_FINE_LOCATION) -> arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && !granted(ctx, Manifest.permission.ACCESS_BACKGROUND_LOCATION) ->
            arrayOf(Manifest.permission.ACCESS_BACKGROUND_LOCATION)
        else -> null
    }

    private fun granted(ctx: Context, p: String) = ctx.checkSelfPermission(p) == PackageManager.PERMISSION_GRANTED

    /**
     * The network the phone prefers, of those that aren't a VPN: its kind, the access point and name of a Wi-Fi (empty as in [current]),
     * and an id that is this connection's own.
     */
    fun now(ctx: Context): Map<String, String> {
        val cm = ctx.getSystemService(ConnectivityManager::class.java)
        // Asked, not followed: this is called when something changed.
        @Suppress("DEPRECATION")
        val all = cm.allNetworks.mapNotNull { n -> cm.getNetworkCapabilities(n)?.let { n to it } }
            .filter { (_, c) -> c.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) && c.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN) }
        for ((transport, kind) in KINDS) {
            val (n, _) = all.firstOrNull { it.second.hasTransport(transport) } ?: continue
            val (bssid, ssid) = if (kind == "wifi") current(ctx) else "" to ""
            return mapOf("kind" to kind, "key" to bssid, "name" to ssid, "id" to n.toString())
        }
        return mapOf("kind" to "")
    }

    private val KINDS = listOf(
        NetworkCapabilities.TRANSPORT_WIFI to "wifi",
        NetworkCapabilities.TRANSPORT_ETHERNET to "ethernet",
        NetworkCapabilities.TRANSPORT_CELLULAR to "cellular",
    )

    /** BSSID and name; both empty on no Wi-Fi, without the permission, and while the phone's location is off. */
    fun current(ctx: Context): Pair<String, String> {
        // The newer way (a network callback's capabilities) gives the same answer under the same permission, only later.
        @Suppress("DEPRECATION")
        val info = ctx.applicationContext.getSystemService(WifiManager::class.java)?.connectionInfo
        val raw = info?.ssid ?: ""
        // A name is quoted; one that is not text comes as bare hex digits, and an unknown one as <unknown ssid>.
        if (raw.length < 2 || !raw.startsWith('"') || !raw.endsWith('"')) return "" to ""
        return (info?.bssid ?: "") to raw.substring(1, raw.length - 1)
    }
}
