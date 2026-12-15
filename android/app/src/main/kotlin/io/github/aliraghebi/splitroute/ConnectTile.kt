package io.github.aliraghebi.splitroute

import android.app.PendingIntent
import android.content.ComponentName
import android.content.Context
import android.content.Intent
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
        val t = qsTile ?: return
        t.state = if (CoreService.instance?.isForeground == true) Tile.STATE_ACTIVE else Tile.STATE_INACTIVE
        t.updateTile()
    }

    override fun onClick() {
        // Turning the VPN (and its kill switch) off from a locked phone would let anyone holding it do so: unlock first, either way.
        if (isLocked) unlockAndRun { toggle() } else toggle()
    }

    private fun toggle() {
        if (CoreService.instance?.isForeground == true) return Engine.tile(this, "disconnect")
        // No VPN permission (never given, or taken back): only the app can ask, so the app opens and connects.
        if (VpnService.prepare(this) != null) return openApp()
        try {
            // In the foreground now, while the tap lets the app start a foreground service; the core comes up under it.
            startForegroundService(Intent(this, CoreService::class.java).putExtra(CoreService.EXTRA_HOLD, true))
        } catch (e: Exception) {
            // The system refused a start from the background: the app opens and connects from the screen.
            Log.w(TAG, "the tile could not start the service", e)
            return openApp()
        }
        Engine.tile(this, "connect")
    }

    private fun openApp() {
        val i = Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK).putExtra(EXTRA_CONNECT, true)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            startActivityAndCollapse(PendingIntent.getActivity(this, 0, i, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT))
        } else {
            @Suppress("DEPRECATION", "StartActivityAndCollapseDeprecated")
            startActivityAndCollapse(i)
        }
    }

    companion object {
        private const val TAG = "SplitRoute"
        const val EXTRA_CONNECT = "connect"

        /** Asks the system to show the tile's state again (the VPN went up or down). */
        fun refresh(ctx: Context) = requestListeningState(ctx, ComponentName(ctx, ConnectTile::class.java))
    }
}
