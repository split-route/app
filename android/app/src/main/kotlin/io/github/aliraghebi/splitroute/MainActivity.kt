package io.github.aliraghebi.splitroute

import android.app.Activity
import android.content.BroadcastReceiver
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.os.Build
import android.os.Bundle
import android.view.WindowInsets
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/** The screen. It shows the process's one engine ([Engine]) and leaves it running when it closes, so a connection keeps its Dart side. */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var pendingCall: MethodCall? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        Engine.activity = this
        super.onCreate(savedInstanceState)
        // A screen recreated by the system carries its first intent again: its link and its connect were handled then.
        if (savedInstanceState == null) take(intent)
        // Whether the navigation bar has buttons (the app draws a background behind them), from the window's insets as they change.
        window.decorView.setOnApplyWindowInsetsListener { v, insets ->
            Engine.navButtons(hasNavButtons(insets))
            v.onApplyWindowInsets(insets)
        }
    }

    override fun onResume() {
        super.onResume()
        // On screen, the app asks for the refused sign-in itself: the notification that would have opened it is done.
        getSystemService(NotificationManager::class.java).cancel(ConnectTile.SIGN_IN_NOTIFICATION)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        take(intent)
    }

    override fun provideFlutterEngine(context: Context): FlutterEngine = Engine.get(context)

    override fun shouldDestroyEngineWithHost(): Boolean = false

    override fun onDestroy() {
        super.onDestroy()
        if (Engine.activity === this) Engine.activity = null
        pending?.success(false)
        pending = null
        pendingCall = null
        if (!isChangingConfigurations) Engine.scheduleRelease()
    }

    /**
     * Three-button navigation at the bottom: the bar is tappable (its buttons). Gesture navigation's handle is only swiped, so its tappable
     * inset is zero. Before Android 10 there was no gesture navigation.
     */
    private fun hasNavButtons(insets: WindowInsets): Boolean = when {
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.R -> insets.getInsets(WindowInsets.Type.tappableElement()).bottom > 0
        Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q -> @Suppress("DEPRECATION") insets.tappableElementInsets.bottom > 0
        else -> true
    }

    /** A link the app was opened with (the manifest's filters), and the tile's connect when the VPN permission had to be asked. */
    private fun take(i: Intent?) {
        if (i == null) return
        if (i.getBooleanExtra(ConnectTile.EXTRA_CONNECT, false)) {
            i.removeExtra(ConnectTile.EXTRA_CONNECT)
            Engine.tile(this, "connect")
        }
        val data = i.data ?: return
        if (i.action != Intent.ACTION_VIEW) return
        i.data = null
        val s = data.toString()
        // The manifest lists the schemes; a link too big to be a share link or a subscription address is not one.
        if (s.length <= MAX_LINK) Engine.link(s)
    }

    /** Asks for the VPN permission, then starts the core. [result] gets whether it started. */
    fun askVpn(consent: Intent, call: MethodCall, result: MethodChannel.Result) {
        if (pending != null) {
            result.error("busy", "a start is already waiting for the VPN permission", null)
            return
        }
        pending = result
        pendingCall = call
        @Suppress("DEPRECATION")
        startActivityForResult(consent, REQUEST_VPN)
    }

    @Deprecated("Deprecated in Java")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != REQUEST_VPN) {
            @Suppress("DEPRECATION")
            super.onActivityResult(requestCode, resultCode, data)
            return
        }
        val result = pending
        val call = pendingCall
        pending = null
        pendingCall = null
        result?.success(resultCode == Activity.RESULT_OK && call != null && Engine.launch(this, call))
    }

    companion object {
        private const val REQUEST_VPN = 1
        private const val MAX_LINK = 256 * 1024
    }
}

/** The system installer's answer to [Engine]'s installApk: it asks the person to confirm by an intent this app must start. */
class InstallResult : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent) {
        if (intent.getIntExtra(PackageInstaller.EXTRA_STATUS, PackageInstaller.STATUS_FAILURE) != PackageInstaller.STATUS_PENDING_USER_ACTION) return
        @Suppress("DEPRECATION")
        val confirm = intent.getParcelableExtra<Intent>(Intent.EXTRA_INTENT) ?: return
        context.startActivity(confirm.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
    }
}
