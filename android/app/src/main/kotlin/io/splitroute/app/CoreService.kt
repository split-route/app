package io.splitroute.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Intent
import android.content.pm.ServiceInfo
import android.graphics.drawable.Icon
import android.net.ConnectivityManager
import android.net.LinkProperties
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.net.VpnService
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.ParcelFileDescriptor
import android.util.Log
import app.splitroute.mobile.Mobile
import app.splitroute.mobile.NetworkListener
import app.splitroute.mobile.Platform
import app.splitroute.mobile.TunConfig
import org.json.JSONArray
import org.json.JSONObject
import java.net.Inet6Address
import java.net.InetAddress import java.net.InetSocketAddress
import java.net.NetworkInterface

/**
 * Runs the Go core inside the app and owns the VPN. The core serves the control API on a socket in the app's private
 * directory; this class only gives it what Android keeps for itself: the tunnel device, socket protection and the network.
 */
class CoreService : VpnService() {
    private var tun: ParcelFileDescriptor? = null

    // The kill switch's hole (see core's platform/mobile/killswitch.go): a tunnel that takes every packet and reads none. It is held
    // from the moment the switch is armed until the real tunnel replaces it. A VpnService replaces its own tunnel atomically, so
    // nothing goes out between the two.
    private var hole: ParcelFileDescriptor? = null
    // Go calls openTun and setKillSwitch from its own threads, and onDestroy runs on the main thread: one lock for tun and hole, so a
    // hole can never be established after the real tunnel and replace it.
    private val tunLock = Any()
    private var callback: ConnectivityManager.NetworkCallback? = null
    private val platform = object : Platform {
        override fun openTun(options: TunConfig): Int = this@CoreService.openTun(options)
        override fun protect(fd: Int) {
            if (!this@CoreService.protect(fd)) throw IllegalStateException("protect($fd) was refused")
        }
        override fun startNetworkMonitor(l: NetworkListener) = this@CoreService.startMonitor(l)
        override fun stopNetworkMonitor() = this@CoreService.stopMonitor()
        override fun interfaces(): String = this@CoreService.interfaces()
        override fun connectionOwner(protocol: Int, source: String, sourcePort: Int, destination: String, destinationPort: Int): String =
            this@CoreService.connectionOwner(protocol, InetSocketAddress(InetAddress.getByName(source), sourcePort), InetSocketAddress(InetAddress.getByName(destination), destinationPort))
        override fun wifiState(): String {
            val (bssid, ssid) = Wifi.current(this@CoreService)
            return if (ssid.isEmpty()) "" else "$bssid\n$ssid"
        }
        override fun sdkVersion(): Int = Build.VERSION.SDK_INT
        override fun setKillSwitch(on: Boolean, inet4Routes: String, inet6Routes: String) =
            this@CoreService.setKillSwitch(on, inet4Routes, inet6Routes)
    }

    private val nm by lazy { getSystemService(NotificationManager::class.java) }
    // Every change shows on the tile; the end of a connection may also end the engine (see Engine).
    private var foreground = false
        set(v) {
            if (field == v) return
            field = v
            ConnectTile.refresh(this)
            HomeWidget.refresh(this)
            if (!v) Engine.scheduleRelease()
        }

    // The tile raised the notification before the app's Dart side was running: if no word comes from Dart in time, it goes again.
    private val main = Handler(Looper.getMainLooper())
    private val holdTimeout = Runnable {
        if (foreground) {
            stopForeground(STOP_FOREGROUND_REMOVE)
            foreground = false
        }
    }

    /** Whether the VPN (or proxy) is up or coming up: the foreground notification is shown from a real start until it ends. */
    val isForeground: Boolean get() = foreground

    /**
     * The notification's Disconnect and what it and the tile ask first, in the app's words and language (from Dart, with each update).
     * Each of [labels] is a choice, and does the one of [actions] at its place (see [Engine.tile]).
     */
    data class StopQuestion(val button: String, val title: String, val cancel: String, val actions: List<String>, val labels: List<String>)

    @Volatile var stopQuestion: StopQuestion? = null
        private set

    override fun onCreate() {
        super.onCreate()
        instance = this
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        // First, whatever follows: a service started with startForegroundService has five seconds to become a foreground one. The
        // API-only start (no VPN permission yet: the app only needs the control API to add and test servers) is a plain service with
        // no notification; the first real start after the permission turns it into the foreground one.
        if (intent?.getBooleanExtra(EXTRA_API_ONLY, false) != true) showForeground()
        if (intent?.getBooleanExtra(EXTRA_HOLD, false) == true) {
            // The tile: the core is started by Dart, which the tile has just asked to connect.
            main.removeCallbacks(holdTimeout)
            main.postDelayed(holdTimeout, HOLD_MS)
            return START_NOT_STICKY
        }
        // Null: restarted by the system with no request, so nothing asked for the core.
        if (intent == null || !startCore(intent)) stopSelf()
        return START_NOT_STICKY
    }

    /** Runs the core as [intent] asks. False when it did not start. */
    fun startCore(intent: Intent): Boolean {
        val socket = intent.getStringExtra(EXTRA_SOCKET) ?: return false
        try {
            if (!Mobile.running()) {
                Mobile.start(filesDir.resolve("state").path, socket, intent.getStringExtra(EXTRA_VERSION) ?: "", platform)
            }
        } catch (t: Throwable) {
            // A failed start (or a phone the core's library was not built for) must not take the app down: the app sees the
            // service as down and says so.
            Log.e(TAG, "the core did not start", t)
            return false
        }
        return true
    }

    override fun onDestroy() {
        if (instance === this) instance = null
        main.removeCallbacks(holdTimeout)
        foreground = false
        try {
            Mobile.stop()
        } catch (t: Throwable) {
            Log.e(TAG, "the core did not stop cleanly", t)
        }
        closeTun()
        // The service is going away on purpose (the person stopped it): the kill switch goes with it.
        closeHole()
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
            // The system refused (a policy, a missing permission): the core still runs as a plain service, and the app must not die of it.
            Log.e(TAG, "the foreground notification was refused", t)
        }
    }

    /** Connected: the title, the speeds and the system's clock counting from [since]. Ended: the notification goes (the service stays, as a plain one). */
    fun update(phase: String, title: String, text: String, since: Long, stop: StopQuestion?) {
        main.removeCallbacks(holdTimeout)
        stopQuestion = stop
        if (phase == "off") {
            // Disconnected: the engine closed its copy of the tunnel, and ours would stay up with every route and nobody reading it,
            // blackholing the phone. Kept only while the kill switch holds the block on purpose.
            if (!killOn) closeTun()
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
        // Disconnect goes through StopConfirmActivity, which asks first (over whatever is on screen), as the app does.
        val stop = stopQuestion?.let { q ->
            val ask = PendingIntent.getActivity(
                this,
                1,
                Intent(this, StopConfirmActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            Notification.Action.Builder(Icon.createWithResource(this, R.drawable.ic_stat_vpn), q.button, ask).build()
        }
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
        if (stop != null) builder.addAction(stop)
        if (since > 0) builder.setShowWhen(true).setWhen(since).setUsesChronometer(true) else builder.setShowWhen(false)
        return builder.build()
    }

    /** The user revoked the VPN (or another VPN took over): bring the core down with it. */
    override fun onRevoke() {
        Vpn.lost()
        Engine.revoked()
        stopSelf()
    }

    private fun closeTun() = synchronized(tunLock) {
        tun?.close()
        tun = null
    }

    private fun closeHole() = synchronized(tunLock) {
        hole?.close()
        hole = null
    }

    /**
     * Arms or releases the kill switch. Armed with no real tunnel up, the hole goes up at once, so nothing leaves between now and the
     * moment the real tunnel replaces it. Armed with a real tunnel up, that tunnel already takes everything: it is left alone (a hole
     * would cut the connection), and [openTun] makes the next one replace it in one step. Released, the hole goes; a real tunnel stays.
     */
    private fun setKillSwitch(on: Boolean, inet4Routes: String, inet6Routes: String) = synchronized(tunLock) {
        killOn = on
        if (!on) {
            closeHole()
            return@synchronized
        }
        holeRoutes = split(inet4Routes) to split(inet6Routes)
        // A tunnel that takes everything is the barrier already; one limited to some apps (or with no routes) is not.
        if (tun != null && tunCoversAll) return@synchronized
        val b = Builder()
            .setSession("Split Route kill switch")
            .setMtu(1500)
            .addAddress("172.19.0.1", 30)
            .addAddress("fdfe:dcba:9876::1", 126)
            // Inside the hole, so a name lookup is dropped too instead of going to the network.
            .addDnsServer("172.19.0.2")
        for (r in holeRoutes.first + holeRoutes.second) {
            val (addr, prefix) = cidr(r)
            b.addRoute(addr, prefix)
        }
        // The app itself is not excluded: its own traffic (a subscription fetch, an update check) is held back as everything else is.
        // The core's own sockets are protected, so they bypass the hole and the core can come back up while it holds.
        val fd = b.establish() ?: throw IllegalStateException("the VPN permission was revoked")
        closeHole()
        hole = fd
    }

    @Volatile private var killOn = false
    val killSwitchOn: Boolean get() = killOn

    /** Whether the phone's VPN is this app's: its tunnel, or the kill switch's hole. */
    val holdsTunnel: Boolean get() = synchronized(tunLock) { tun != null || hole != null }
    private var tunCoversAll = false
    private var holeRoutes: Pair<List<String>, List<String>> = emptyList<String>() to emptyList()

    private fun openTun(o: TunConfig): Int = synchronized(tunLock) {
        // No closeTun() first: establish() replaces the tunnel in one step, and closing the old one before it would leave a moment
        // with no VPN at all, which is the gap a kill switch exists to close.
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
        val old = tun
        tun = fd
        tunCoversAll = o.autoRoute && split(o.includePackage).isEmpty() && split(o.excludePackage).isEmpty()
        old?.close()
        closeHole()
        return@synchronized fd.fd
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

    /**
     * The package behind a connection in the tunnel, empty when unknown. Android says it from version 10 on, and only to the app whose
     * VPN is up (it throws for any other, the local proxy's case, which the core takes as unknown).
     */
    private fun connectionOwner(protocol: Int, source: InetSocketAddress, destination: InetSocketAddress): String {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return ""
        val uid = getSystemService(ConnectivityManager::class.java).getConnectionOwnerUid(protocol, source, destination)
        if (uid == android.os.Process.INVALID_UID) return ""
        return packageManager.getPackagesForUid(uid)?.firstOrNull() ?: ""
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
        var instance: CoreService? = null

        private const val TAG = "SplitRoute"
        const val CHANNEL = "vpn"
        private const val NOTIFICATION_ID = 1
        const val EXTRA_SOCKET = "socket"
        const val EXTRA_API_ONLY = "api_only"
        const val EXTRA_VERSION = "version"
        const val EXTRA_HOLD = "hold"
        private const val HOLD_MS = 30_000L
        private const val IFF_UP = 0x1
        private const val IFF_BROADCAST = 0x2
        private const val IFF_LOOPBACK = 0x8
        private const val IFF_POINTOPOINT = 0x10
        private const val IFF_RUNNING = 0x40
        private const val IFF_MULTICAST = 0x1000
    }
}
