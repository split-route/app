package io.github.aliraghebi.splitroute

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.VpnService
import android.os.Build
import android.os.ParcelFileDescriptor
import android.util.Log
import app.splitroute.mobile.Mobile
import app.splitroute.mobile.NetworkListener
import app.splitroute.mobile.Platform
import app.splitroute.mobile.TunConfig
import org.json.JSONArray
import org.json.JSONObject
import java.net.Inet6Address
import java.net.InetAddress
import java.net.NetworkInterface

/**
 * Runs the Go engine inside the app and owns the VPN. The engine serves the control API on a socket in the app's private
 * directory; this class only gives it what Android keeps for itself: the tunnel device, socket protection and the network.
 */
class EngineService : VpnService() {
    private var tun: ParcelFileDescriptor? = null
    private var callback: ConnectivityManager.NetworkCallback? = null
    private val platform = object : Platform {
        override fun openTun(options: TunConfig): Int = this@EngineService.openTun(options)
        override fun protect(fd: Int) {
            if (!this@EngineService.protect(fd)) throw IllegalStateException("protect($fd) was refused")
        }
        override fun startNetworkMonitor(l: NetworkListener) = this@EngineService.startMonitor(l)
        override fun stopNetworkMonitor() = this@EngineService.stopMonitor()
        override fun interfaces(): String = this@EngineService.interfaces()
    }

    private val nm by lazy { getSystemService(NotificationManager::class.java) }
    private var foreground = false

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // First, whatever follows: a service started with startForegroundService has five seconds to become a foreground one. The
        // API-only start (no VPN permission yet: the app only needs the control API to add and test servers) is a plain service with
        // no notification; the first real start after the permission turns it into the foreground one.
        if (intent?.getBooleanExtra(EXTRA_API_ONLY, false) != true) showForeground()
        val socket = intent?.getStringExtra(EXTRA_SOCKET)
        if (socket == null) {
            // Restarted by the system with no request: nothing asked for the engine.
            stopSelf()
            return START_NOT_STICKY
        }
        try {
            if (!Mobile.running()) {
                Mobile.start(filesDir.resolve("state").path, socket, intent.getStringExtra(EXTRA_VERSION) ?: "", platform)
            }
        } catch (t: Throwable) {
            // A failed start (or a phone the engine's library was not built for) must not take the app down: the app sees the
            // service as down and says so.
            Log.e(TAG, "the engine did not start", t)
            stopSelf()
        }
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        if (instance === this) instance = null
        try {
            Mobile.stop()
        } catch (t: Throwable) {
            Log.e(TAG, "the engine did not stop cleanly", t)
        }
        closeTun()
        super.onDestroy()
    }

    /** The ongoing notification that keeps the VPN's process alive in the background. */
    private fun showForeground() {
        val n = notification(getString(R.string.notif_text), "", 0)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(NOTIFICATION_ID, n, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
            } else {
                startForeground(NOTIFICATION_ID, n)
            }
            foreground = true
        } catch (t: Throwable) {
            // The system refused (a policy, a missing permission): the engine still runs as a plain service, and the app must not die of it.
            Log.e(TAG, "the foreground notification was refused", t)
        }
    }

    /** Connected: the title, the speeds and the system's clock counting from [since]. Ended: the notification goes (the service stays, as a plain one). */
    fun update(phase: String, title: String, text: String, since: Long) {
        if (phase == "off") {
            if (foreground) {
                stopForeground(STOP_FOREGROUND_REMOVE)
                foreground = false
            }
            return
        }
        if (!foreground) return
        nm.notify(NOTIFICATION_ID, notification(title, text, if (phase == "on") since else 0))
    }

    private fun notification(title: String, text: String, since: Long): Notification {
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
        )
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            nm.createNotificationChannel(NotificationChannel(CHANNEL, getString(R.string.notif_channel), NotificationManager.IMPORTANCE_LOW))
            Notification.Builder(this, CHANNEL)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        builder
            .setSmallIcon(R.drawable.ic_stat_vpn)
            .setContentTitle(title)
            .setContentIntent(open)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
        if (text.isNotEmpty()) builder.setContentText(text)
        if (since > 0) builder.setShowWhen(true).setWhen(since).setUsesChronometer(true) else builder.setShowWhen(false)
        return builder.build()
    }

    /** The user revoked the VPN (or another VPN took over): bring the engine down with it. */
    override fun onRevoke() {
        stopSelf()
    }

    private fun closeTun() {
        tun?.close()
        tun = null
    }

    private fun openTun(o: TunConfig): Int {
        closeTun()
        val b = Builder().setSession("Split Route").setMtu(o.mtu)
        for (a in split(o.inet4Address) + split(o.inet6Address)) {
            val (addr, prefix) = cidr(a)
            b.addAddress(addr, prefix)
        }
        if (o.autoRoute) {
            for (r in split(o.inet4Route) + split(o.inet6Route)) {
                val (addr, prefix) = cidr(r)
                b.addRoute(addr, prefix)
            }
        }
        for (d in split(o.dns)) b.addDnsServer(d)
        for (p in split(o.includePackage)) b.addAllowedApplication(p)
        for (p in split(o.excludePackage)) b.addDisallowedApplication(p)
        val fd = b.establish() ?: throw IllegalStateException("the VPN permission was revoked")
        tun = fd
        return fd.fd
    }

    // The default network: of the networks that aren't a VPN, the one the phone prefers (wifi, then wired, then cellular).
    private val networks = LinkedHashMap<Network, Pair<LinkProperties?, NetworkCapabilities?>>()

    private fun startMonitor(l: NetworkListener) {
        val cm = getSystemService(ConnectivityManager::class.java)
        val cb = object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(n: Network) = update(n, l)
            override fun onLinkPropertiesChanged(n: Network, lp: LinkProperties) = update(n, l)
            override fun onCapabilitiesChanged(n: Network, c: NetworkCapabilities) = update(n, l)
            override fun onLost(n: Network) {
                synchronized(networks) { networks.remove(n) }
                report(l)
            }
        }
        callback = cb
        val req = NetworkRequest.Builder()
            .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            .addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
            .build()
        cm.registerNetworkCallback(req, cb)
    }

    private fun stopMonitor() {
        callback?.let { getSystemService(ConnectivityManager::class.java).unregisterNetworkCallback(it) }
        callback = null
        synchronized(networks) { networks.clear() }
    }

    private fun update(n: Network, l: NetworkListener) {
        val cm = getSystemService(ConnectivityManager::class.java)
        synchronized(networks) { networks[n] = cm.getLinkProperties(n) to cm.getNetworkCapabilities(n) }
        report(l)
    }

    private fun report(l: NetworkListener) {
        val best = synchronized(networks) {
            networks.entries.filter { it.value.first?.interfaceName != null }
                .minByOrNull { rank(it.value.second) }
        }
        val name = best?.value?.first?.interfaceName
        val index = name?.let { NetworkInterface.getByName(it)?.index }
        if (best == null || name == null || index == null) {
            l.updateDefaultInterface("", -1, false, false)
            return
        }
        val caps = best.value.second
        val metered = caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED) == false
        l.updateDefaultInterface(name, index, metered, false)
    }

    private fun rank(c: NetworkCapabilities?): Int = when {
        c == null -> 3
        c.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> 0
        c.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> 1
        c.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> 2
        else -> 3
    }

    private fun interfaces(): String {
        val cm = getSystemService(ConnectivityManager::class.java)
        val byName = synchronized(networks) { networks.values.mapNotNull { (lp, caps) -> lp?.interfaceName?.let { it to (lp to caps) } }.toMap() }
        val out = JSONArray()
        for (i in NetworkInterface.getNetworkInterfaces()?.toList().orEmpty()) {
            val (lp, caps) = byName[i.name] ?: (null to null)
            val flags = (if (i.isUp) IFF_UP or IFF_RUNNING else 0) or
                (if (i.isLoopback) IFF_LOOPBACK else 0) or
                (if (i.isPointToPoint) IFF_POINTOPOINT else 0) or
                (if (i.supportsMulticast()) IFF_MULTICAST else 0) or
                (if (!i.isLoopback && !i.isPointToPoint) IFF_BROADCAST else 0)
            out.put(JSONObject().apply {
                put("index", i.index)
                put("mtu", i.mtu)
                put("name", i.name)
                put("addresses", JSONArray(i.interfaceAddresses.map { "${hostOf(it.address)}/${it.networkPrefixLength}" }))
                put("flags", flags)
                put("type", when {
                    caps == null -> 3
                    caps.hasTransport(NetworkCapabilities.TRANSPORT_WIFI) -> 0
                    caps.hasTransport(NetworkCapabilities.TRANSPORT_CELLULAR) -> 1
                    caps.hasTransport(NetworkCapabilities.TRANSPORT_ETHERNET) -> 2
                    else -> 3
                })
                put("dns", JSONArray(lp?.dnsServers?.map { it.hostAddress } ?: emptyList<String>()))
                put("gateway", JSONArray(lp?.routes?.mapNotNull { r -> r.gateway?.takeIf { !it.isAnyLocalAddress }?.hostAddress }?.distinct() ?: emptyList<String>()))
                put("metered", caps?.hasCapability(NetworkCapabilities.NET_CAPABILITY_NOT_METERED) == false)
            })
        }
        cm.hashCode() // keeps the manager referenced for the callbacks' lifetime on old releases
        return out.toString()
    }

    private fun hostOf(a: InetAddress): String = (a.hostAddress ?: "").substringBefore('%')

    private fun split(s: String) = if (s.isEmpty()) emptyList() else s.split(',')

    private fun cidr(s: String): Pair<InetAddress, Int> {
        val (a, p) = s.split('/')
        return InetAddress.getByName(a) to p.toInt()
    }

    companion object {
        /** The running service, for the app to update its notification. */
        @Volatile
        var instance: EngineService? = null

        private const val TAG = "SplitRoute"
        private const val CHANNEL = "vpn"
        private const val NOTIFICATION_ID = 1
        const val EXTRA_SOCKET = "socket"
        const val EXTRA_API_ONLY = "api_only"
        const val EXTRA_VERSION = "version"
        private const val IFF_UP = 0x1
        private const val IFF_BROADCAST = 0x2
        private const val IFF_LOOPBACK = 0x8
        private const val IFF_POINTOPOINT = 0x10
        private const val IFF_RUNNING = 0x40
        private const val IFF_MULTICAST = 0x1000
    }
}
