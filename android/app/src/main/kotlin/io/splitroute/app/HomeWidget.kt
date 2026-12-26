package io.splitroute.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.VpnService
import android.os.Build
import android.os.Bundle
import android.os.SystemClock
import android.util.SizeF
import android.view.View
import android.widget.RemoteViews
import io.flutter.plugin.common.MethodCall

/**
 * The home screen widgets: the server, the state, the time connected and a power button, which works like the Quick Settings tile (no
 * screen; disconnecting asks first). Drawn when what they show changes; the clock is the system's own.
 */
abstract class WidgetProvider : AppWidgetProvider() {
    override fun onUpdate(ctx: Context, manager: AppWidgetManager, ids: IntArray) = HomeWidget.refresh(ctx)

    override fun onAppWidgetOptionsChanged(ctx: Context, manager: AppWidgetManager, id: Int, options: Bundle) {
        // From Android 12 the launcher picks the design for the size itself.
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.S) HomeWidget.draw(ctx, manager, intArrayOf(id))
    }

    override fun onReceive(ctx: Context, intent: Intent) {
        if (intent.action == HomeWidget.ACTION_CHECK) return HomeWidget.refresh(ctx)
        if (intent.action != HomeWidget.ACTION_CONNECT) return super.onReceive(ctx, intent)
        if (CoreService.instance?.isForeground != true && !ConnectTile.connect(ctx)) {
            // The permission went since the widget was drawn. The tap lets most launchers open the app from here; else the next one does,
            // since the widget is drawn again.
            try {
                ctx.startActivity(HomeWidget.app(ctx).putExtra(ConnectTile.EXTRA_CONNECT, true))
            } catch (_: Exception) {
            }
        }
        HomeWidget.refresh(ctx)
    }
}

class WidgetBar : WidgetProvider()
class WidgetSquare : WidgetProvider()
class WidgetCard : WidgetProvider()

object HomeWidget {
    const val ACTION_CONNECT = "io.splitroute.app.widget.CONNECT"
    const val ACTION_CHECK = "io.splitroute.app.widget.CHECK"
    private const val PREFS = "home_widget"
    private const val CHECK_MS = 60_000L
    private val providers = listOf(WidgetBar::class.java, WidgetSquare::class.java, WidgetCard::class.java)

    // Only in memory: a new process has no connection yet, whatever the last one showed.
    private var phase = "off"
    private var since = 0L

    /** What Dart has to show, in the app's language. The names and texts are kept for when it isn't running. */
    fun save(ctx: Context, call: MethodCall) {
        phase = call.argument<String>("phase") ?: "off"
        since = (call.argument<Number>("since") ?: 0).toLong()
        ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().apply {
            for (k in listOf("server", "flag", "profile", "off", "connecting", "on", "failed", "empty", "paused", "pausedFor")) putString(k, call.argument<String>(k) ?: "")
            putBoolean("rtl", call.argument<Boolean>("rtl") ?: false)
            putLong("until", (call.argument<Number>("until") ?: 0).toLong())
        }.apply()
        refresh(ctx)
    }

    fun refresh(ctx: Context) {
        val manager = AppWidgetManager.getInstance(ctx) ?: return
        var any = false
        for (p in providers) {
            val ids = manager.getAppWidgetIds(ComponentName(ctx, p))
            if (ids.isNotEmpty()) draw(ctx, manager, ids)
            any = any || ids.isNotEmpty()
        }
        check(ctx, any && CoreService.instance?.isForeground == true)
    }

    /**
     * Android can end the app while it is connected, and then nobody is left to say that it isn't any more: while one is up, the widgets
     * are drawn again now and then. The alarm wakes no sleeping phone; it comes when the phone is next awake.
     */
    private fun check(ctx: Context, on: Boolean) {
        val alarms = ctx.getSystemService(AlarmManager::class.java)
        val again = broadcast(ctx, 14, ACTION_CHECK)
        if (on) alarms.set(AlarmManager.ELAPSED_REALTIME, SystemClock.elapsedRealtime() + CHECK_MS, again) else alarms.cancel(again)
    }

    fun draw(ctx: Context, manager: AppWidgetManager, ids: IntArray) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            // The launcher takes the largest that fits.
            val all = RemoteViews(
                mapOf(
                    SizeF(110f, 40f) to views(ctx, R.layout.widget_bar, flag = false),
                    SizeF(200f, 40f) to views(ctx, R.layout.widget_bar),
                    SizeF(110f, 130f) to views(ctx, R.layout.widget_square),
                    SizeF(240f, 110f) to views(ctx, R.layout.widget_card),
                ),
            )
            return manager.updateAppWidget(ids, all)
        }
        for (id in ids) {
            val o = manager.getAppWidgetOptions(id)
            val width = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH)
            val height = o.getInt(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT)
            manager.updateAppWidget(
                id,
                when {
                    width >= 240 && height >= 110 -> views(ctx, R.layout.widget_card)
                    height >= 130 -> views(ctx, R.layout.widget_square)
                    else -> views(ctx, R.layout.widget_bar, flag = width >= 200)
                },
            )
        }
    }

    private fun views(ctx: Context, layout: Int, flag: Boolean = true): RemoteViews {
        val p = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        fun text(key: String) = p.getString(key, "").orEmpty()
        val up = CoreService.instance?.isForeground == true
        val left = p.getLong("until", 0) - System.currentTimeMillis()
        // The service is up from the tap, before Dart has said anything.
        val state = when {
            !up && left > 0 -> "paused"
            !up -> if (phase == "failed") "failed" else "off"
            phase == "on" -> "on"
            else -> "connecting"
        }
        val server = text("server")
        val (background, button, color) = when (state) {
            "on" -> Triple(R.drawable.widget_bg_on, R.drawable.widget_btn_on, R.color.widget_on)
            "connecting" -> Triple(R.drawable.widget_bg_busy, R.drawable.widget_btn_busy, R.color.widget_busy)
            "failed" -> Triple(R.drawable.widget_bg_bad, R.drawable.widget_btn_off, R.color.widget_bad)
            else -> Triple(R.drawable.widget_bg_off, R.drawable.widget_btn_off, R.color.widget_ink2)
        }
        val status = text(state).ifEmpty { if (state == "off") ctx.getString(R.string.widget_status_off) else "" }
        return RemoteViews(ctx.packageName, layout).apply {
            // Set both ways on every drawing: the launcher puts the new content on the old views.
            setInt(android.R.id.background, "setLayoutDirection", if (p.getBoolean("rtl", false)) View.LAYOUT_DIRECTION_RTL else View.LAYOUT_DIRECTION_LTR)
            setInt(android.R.id.background, "setBackgroundResource", background)
            setInt(R.id.widget_button, "setBackgroundResource", button)
            setContentDescription(R.id.widget_button, "${ctx.getString(R.string.widget_label)}, $status")
            setViewVisibility(R.id.widget_ring, if (state == "connecting") View.VISIBLE else View.GONE)
            setTextViewText(R.id.widget_status, status)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                setColor(R.id.widget_status, "setTextColor", color) // follows the dark theme by itself
            } else {
                setTextColor(R.id.widget_status, ctx.getColor(color))
            }
            // A pause counts down in the status' place.
            val pause = state == "paused"
            setViewVisibility(R.id.widget_status, if (pause) View.GONE else View.VISIBLE)
            setViewVisibility(R.id.widget_left, if (pause) View.VISIBLE else View.GONE)
            setChronometerCountDown(R.id.widget_left, true)
            setChronometer(R.id.widget_left, SystemClock.elapsedRealtime() + left, text("pausedFor").ifEmpty { "%s" }, pause)
            // On the quiet disc of a connection coming up the white mark would not show on a light card.
            setInt(R.id.widget_button, "setColorFilter", if (state == "connecting") ctx.getColor(R.color.widget_busy) else 0xFFFFFFFF.toInt())
            setTextViewText(R.id.widget_server, server.ifEmpty { text("empty").ifEmpty { ctx.getString(R.string.widget_no_server) } })
            setTextViewText(R.id.widget_flag, text("flag"))
            setViewVisibility(R.id.widget_flag, if (flag && server.isNotEmpty() && text("flag").isNotEmpty()) View.VISIBLE else View.GONE)
            if (layout == R.layout.widget_card) {
                setTextViewText(R.id.widget_profile, text("profile"))
                setViewVisibility(R.id.widget_profile_chip, if (text("profile").isEmpty()) View.GONE else View.VISIBLE)
            }
            val counting = state == "on" && since > 0
            setViewVisibility(R.id.widget_time, if (counting) View.VISIBLE else View.GONE)
            setChronometer(R.id.widget_time, SystemClock.elapsedRealtime() - (System.currentTimeMillis() - since), null, counting)
            setOnClickPendingIntent(android.R.id.background, activity(ctx, 10, app(ctx)))
            setOnClickPendingIntent(R.id.widget_button, tap(ctx, up, server.isEmpty()))
        }
    }

    /** The button's: a question before the end, the app where only it can go on (no server, no VPN permission), else a quiet connect. */
    private fun tap(ctx: Context, up: Boolean, empty: Boolean): PendingIntent = when {
        up -> activity(ctx, 11, Intent(ctx, StopConfirmActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
        empty -> activity(ctx, 10, app(ctx))
        VpnService.prepare(ctx) != null -> activity(ctx, 12, app(ctx).putExtra(ConnectTile.EXTRA_CONNECT, true))
        else -> broadcast(ctx, 13, ACTION_CONNECT)
    }

    private fun broadcast(ctx: Context, code: Int, action: String): PendingIntent = PendingIntent.getBroadcast(
        ctx, code, Intent(ctx, WidgetBar::class.java).setAction(action), PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT,
    )

    fun app(ctx: Context): Intent = Intent(ctx, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)

    private fun activity(ctx: Context, code: Int, i: Intent): PendingIntent =
        PendingIntent.getActivity(ctx, code, i, PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT)
}
