package io.splitroute.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.net.VpnService
import android.os.Build
import android.service.quicksettings.Tile
import android.service.quicksettings.TileService
import android.util.Log

/**
 * The Quick Settings tile: on while the VPN is up or coming up. A tap is carried out by the app's Dart side, in the shared [Engine],
 * started with no screen when the app is closed. Active mode: the service asks for a refresh when the VPN goes up or down.
 */
class ConnectTile : TileService() {
    override fun onStartListening() {
        listening = this
        show()
    }

    override fun onStopListening() {
        if (listening === this) listening = null
    }

    private fun show() {
        val t = qsTile ?: return
        t.state = if (CoreService.instance?.isForeground == true) Tile.STATE_ACTIVE else Tile.STATE_INACTIVE
        t.updateTile()
    }

    override fun onClick() {
        // Turning the VPN (and its kill switch) off from a locked phone would let anyone holding it do so: unlock first, either way.
        if (isLocked) unlockAndRun { toggle() } else toggle()
    }

    private fun toggle() {
        val s = CoreService.instance
        if (s?.isForeground == true) {
            // Asked first (StopConfirmActivity), over whatever is on screen; at once while the app has not said how to ask.
            if (s.stopQuestion == null) return Engine.tile(this, "disconnect")
            return launch(Intent(this, StopConfirmActivity::class.java), 1)
        }
        if (!connect(this)) openApp(EXTRA_CONNECT)
    }

    /** Opens the app, which connects ([EXTRA_CONNECT]). */
    private fun openApp(extra: String) = launch(Intent(this, MainActivity::class.java).putExtra(extra, true), 0)

    /** Starts [i] and closes the panel: from a tile, an activity can only be started this way. */
    private fun launch(i: Intent, requestCode: Int) {
        i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(PendingIntent.getActivity(this, requestCode, i, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT))
        } else {
            @Suppress("DEPRECATION", "StartActivityAndCollapseDeprecated")
            startActivityAndCollapse(i)
        }
    }

    companion object {
        private const val TAG = "SplitRoute"
        const val EXTRA_CONNECT = "connect"

        /** Connects with no screen, from a tap on the tile or a widget. False when only the app can: it has to open and connect. */
        fun connect(ctx: Context): Boolean {
            // No VPN permission (never given, or taken back): only the app can ask.
            if (VpnService.prepare(ctx) != null) return false
            val hold = Intent(ctx, CoreService::class.java).putExtra(CoreService.EXTRA_HOLD, true)
            try {
                // In the foreground now, while the tap lets the app start a foreground service; the core comes up under it.
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) ctx.startForegroundService(hold) else ctx.startService(hold)
            } catch (e: Exception) {
                // The system refused a start from the background.
                Log.w(TAG, "the service could not start from the background", e)
                return false
            }
            Engine.tile(ctx, "connect")
            return true
        }

        // The tile while the panel shows it. Main thread only.
        private var listening: ConnectTile? = null

        /** The notification [openApp] falls back on, and [alert]'s; the app removes it when it comes to the front. */
        const val SIGN_IN_NOTIFICATION = 2

        /** The [alert] id of a server that stopped answering (lib/state/server_down.dart); removed when the app comes to the front too. */
        const val SERVER_DOWN = "server_down"

        /**
         * Opens the app from the background (a sign-in the tile's connect needs). Android lets only a tile the panel still shows start an
         * activity from there; otherwise a notification does it when tapped. Without the notification permission there is only the app's
         * own screen, which asks when it next opens.
         */
        fun openApp(ctx: Context, title: String, text: String) {
            val i = Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
            listening?.let { return it.launch(i, 2) }
            post(ctx, title, text, CoreService.CHANNEL, R.string.notif_channel, NotificationManager.IMPORTANCE_LOW)
        }

        /** A notification that opens the app, with a sound: the person is not looking at it. One with an [id] stands beside the others; a [link] opens its page. */
        fun alert(ctx: Context, title: String, text: String, id: String?, link: String?) =
            post(ctx, title, text, "alerts", R.string.alert_channel, NotificationManager.IMPORTANCE_DEFAULT, id, link)

        fun cancelAlert(ctx: Context, id: String) = ctx.getSystemService(NotificationManager::class.java).cancel(id, SIGN_IN_NOTIFICATION)

        private fun post(ctx: Context, title: String, text: String, channel: String, channelName: Int, importance: Int, tag: String? = null, link: String? = null) {
            val i = Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP)
            if (link != null) i.setAction(Intent.ACTION_VIEW).setData(Uri.parse(link)) // MainActivity.take reads it, and it keeps the intents apart
            val nm = ctx.getSystemService(NotificationManager::class.java)
            val open = PendingIntent.getActivity(
                ctx, 3, i.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
            )
            val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                nm.createNotificationChannel(NotificationChannel(channel, ctx.getString(channelName), importance))
                Notification.Builder(ctx, channel)
            } else {
                @Suppress("DEPRECATION")
                Notification.Builder(ctx)
            }
            nm.notify(
                tag,
                SIGN_IN_NOTIFICATION,
                builder.setSmallIcon(R.drawable.ic_stat_vpn).setContentTitle(title).setContentText(text).setStyle(Notification.BigTextStyle().bigText(text))
                    .setContentIntent(open).setAutoCancel(true).build(),
            )
        }

        /**
         * Shows the tile's state again (the VPN went up or down). A tile that is listening is updated in place: the system does not call
         * onStartListening again for one that already listens (the panel is open, as it is right after a tap on the tile).
         */
        fun refresh(ctx: Context) {
            listening?.show() ?: requestListeningState(ctx, ComponentName(ctx, ConnectTile::class.java))
        }
    }
}
