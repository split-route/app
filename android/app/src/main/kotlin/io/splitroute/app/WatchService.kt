package io.splitroute.app

import android.app.AlarmManager
import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.NetworkRequest
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import android.util.Log

/**
 * Auto-connect's eye: tells the app's Dart side when the phone moves to another network, with the app closed too. Android wakes no
 * closed app for that, and lets one start the VPN from the background only while it has a foreground service: this one, with a quiet
 * notification, for as long as the setting is on. What to do on a network is decided in Dart (AutoConnectNotifier).
 *
 * It also runs while the connection is paused, for the same reason: its alarm wakes the app when the pause ends (PauseNotifier).
 */
class WatchService : Service() {
    private val main = Handler(Looper.getMainLooper())
    private var last: String? = null
    private var waiting = false

    // Signal strength changes come here too: at most one look every [LOOK_MS], and Dart is told only of another network.
    private val look = Runnable {
        waiting = false
        val n = Wifi.now(this)
        val id = n.toString()
        if (n["kind"].isNullOrEmpty() || id == last) return@Runnable
        last = id
        if (watching(this)) Engine.wake(this, "network")
    }
    private val callback = object : ConnectivityManager.NetworkCallback() {
        override fun onAvailable(n: Network) = changed()
        override fun onLost(n: Network) = changed()
        override fun onCapabilitiesChanged(n: Network, c: NetworkCapabilities) = changed()
    }

    private fun changed() {
        main.post {
            if (!waiting) main.postDelayed(look, LOOK_MS)
            waiting = true
        }
    }

    override fun onCreate() {
        super.onCreate()
        running = true
        val req = NetworkRequest.Builder()
            .addCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET)
            .addCapability(NetworkCapabilities.NET_CAPABILITY_NOT_VPN)
            .build()
        getSystemService(ConnectivityManager::class.java).registerNetworkCallback(req, callback)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val paused = pausedUntil(this)
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
                startForeground(NOTIFICATION_ID, notification(paused), ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
            } else {
                startForeground(NOTIFICATION_ID, notification(paused))
            }
        } catch (t: Throwable) {
            Log.e(TAG, "the network watch was refused", t)
            stopSelf()
            return START_NOT_STICKY
        }
        // The alarm rings through Doze; it may come some minutes late there.
        val alarms = getSystemService(AlarmManager::class.java)
        if (paused > 0) alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, paused, action(ACTION_DUE)) else alarms.cancel(action(ACTION_DUE))
        when (intent?.action) {
            ACTION_DUE -> Engine.wake(this, "resume")
            ACTION_RESUME -> Engine.tile(this, "connect")
        }
        if (paused == 0L && !watching(this)) stopSelf()
        return START_STICKY
    }

    override fun onDestroy() {
        running = false
        getSystemService(ConnectivityManager::class.java).unregisterNetworkCallback(callback)
        main.removeCallbacksAndMessages(null)
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    private fun action(name: String): PendingIntent {
        val i = Intent(this, WatchService::class.java).setAction(name)
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) PendingIntent.getForegroundService(this, 5, i, PendingIntent.FLAG_IMMUTABLE)
        else PendingIntent.getService(this, 5, i, PendingIntent.FLAG_IMMUTABLE)
    }

    /** What is left of the pause, with a button to go on; else the quiet one of the network watch. */
    private fun notification(paused: Long): Notification {
        val open = PendingIntent.getActivity(this, 4, Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP), PendingIntent.FLAG_IMMUTABLE)
        val b = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val nm = getSystemService(NotificationManager::class.java)
            if (paused > 0) {
                nm.createNotificationChannel(NotificationChannel(CoreService.CHANNEL, getString(R.string.notif_channel), NotificationManager.IMPORTANCE_LOW))
                Notification.Builder(this, CoreService.CHANNEL)
            } else {
                // The lowest importance: no icon in the status bar, folded at the end of the list.
                nm.createNotificationChannel(NotificationChannel(CHANNEL, getString(R.string.watch_channel), NotificationManager.IMPORTANCE_MIN))
                Notification.Builder(this, CHANNEL)
            }
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this).setPriority(Notification.PRIORITY_MIN)
        }
        if (paused > 0) b.addAction(Notification.Action.Builder(null, getString(R.string.pause_resume), action(ACTION_RESUME)).build())
        val title = getString(if (paused > 0) R.string.pause_title else R.string.watch_title)
        if (paused == 0L) b.setContentText(getString(R.string.watch_text))
        // The system counts down to its end, beside the app's name.
        if (paused > 0) b.setWhen(paused).setUsesChronometer(true).setChronometerCountDown(true)
        return b.setSmallIcon(R.drawable.ic_stat_vpn).setContentTitle(title).setContentIntent(open).setOngoing(true).setShowWhen(paused > 0).build()
    }

    /** After a restart of the phone or an update of the app. */
    class Boot : BroadcastReceiver() {
        override fun onReceive(ctx: Context, i: Intent) {
            if (i.action != Intent.ACTION_BOOT_COMPLETED && i.action != Intent.ACTION_MY_PACKAGE_REPLACED) return
            refresh(ctx)
        }
    }

    companion object {
        private const val TAG = "SplitRoute"
        private const val CHANNEL = "watch"
        private const val NOTIFICATION_ID = 3
        private const val LOOK_MS = 1500L
        private const val ACTION_DUE = "due"
        private const val ACTION_RESUME = "resume"

        private fun prefs(ctx: Context) = ctx.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)

        /** Dart's K.autoConnect and D.pausedUntil. */
        private fun watching(ctx: Context) = prefs(ctx).getBoolean("flutter.autoConnect", false)
        private fun pausedUntil(ctx: Context) = prefs(ctx).getLong("flutter.pausedUntil", 0L)

        /** Main thread only. */
        var running = false
            private set

        /** Runs or stops it by what Dart has saved; one that runs is told, for its notification and its alarm. */
        fun refresh(ctx: Context) {
            val i = Intent(ctx, WatchService::class.java)
            if (!running && !watching(ctx) && pausedUntil(ctx) == 0L) return
            try {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) ctx.startForegroundService(i) else ctx.startService(i)
            } catch (e: IllegalStateException) {
                // Not from the background: the app starts it when it is next opened.
                Log.w(TAG, "the network watch could not start", e)
            }
        }
    }
}
