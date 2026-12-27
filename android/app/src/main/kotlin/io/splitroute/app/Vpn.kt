package io.splitroute.app

import android.app.AppOpsManager
import android.content.Context
import android.net.ConnectivityManager
import android.net.NetworkCapabilities
import android.net.VpnService
import android.os.Process
import android.os.SystemClock

/**
 * The right to be the phone's VPN, which one app has at a time. VpnService.prepare() is no question: for an app the person has allowed
 * once it takes that right at once and ends the VPN of another app. Only what the person does (Connect, the tile, the widget) may call
 * it freely; everything that runs by itself goes through here.
 */
object Vpn {
    private const val LOST_MS = 120_000L
    @Volatile private var lostAt = 0L

    /** Another app took the right, or the person ended the VPN in the system's settings. */
    fun lost() {
        lostAt = SystemClock.elapsedRealtime()
    }

    /** Whether the person has allowed this app to be a VPN: the permission's own record, read without taking anything. */
    fun allowed(ctx: Context): Boolean = try {
        @Suppress("DEPRECATION")
        ctx.getSystemService(AppOpsManager::class.java).checkOpNoThrow("android:activate_vpn", Process.myUid(), ctx.packageName) == AppOpsManager.MODE_ALLOWED
    } catch (_: IllegalArgumentException) {
        false // no such record on this phone
    }

    /** Whether another app's VPN is up, or was given the right a moment ago and is still connecting. */
    fun other(ctx: Context): Boolean {
        if (CoreService.instance?.holdsTunnel == true) return false
        if (lostAt > 0 && SystemClock.elapsedRealtime() - lostAt < LOST_MS) return true
        val cm = ctx.getSystemService(ConnectivityManager::class.java)
        @Suppress("DEPRECATION")
        return cm.allNetworks.any { cm.getNetworkCapabilities(it)?.hasTransport(NetworkCapabilities.TRANSPORT_VPN) == true }
    }

    /** Takes the right when that needs no question and ends nobody's VPN. */
    fun takeIfFree(ctx: Context): Boolean = allowed(ctx) && !other(ctx) && VpnService.prepare(ctx) == null
}
