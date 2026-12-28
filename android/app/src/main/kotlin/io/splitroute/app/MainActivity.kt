package io.splitroute.app

import android.app.Activity
import android.content.BroadcastReceiver
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.OpenableColumns
import android.util.Log
import android.view.WindowInsets
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.IOException
import java.util.UUID
import kotlin.concurrent.thread

/** The screen. It shows the process's one engine ([Engine]) and leaves it running when it closes, so a connection keeps its Dart side. */
class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var pendingCall: MethodCall? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        Engine.activity = this
        super.onCreate(savedInstanceState)
        if (Engine.secure) window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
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
        ConnectTile.cancelAlert(this, ConnectTile.SERVER_DOWN)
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
        pendingWifi?.success(null)
        pendingWifi = null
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
        @Suppress("DEPRECATION")
        val shared = when (i.action) {
            Intent.ACTION_SEND -> listOfNotNull(i.getParcelableExtra<Uri>(Intent.EXTRA_STREAM))
            Intent.ACTION_SEND_MULTIPLE -> i.getParcelableArrayListExtra<Uri>(Intent.EXTRA_STREAM).orEmpty().filterNotNull()
            else -> emptyList()
        }
        if (shared.isNotEmpty()) {
            i.removeExtra(Intent.EXTRA_STREAM)
            return openFiles(shared)
        }
        val data = i.data ?: return
        if (i.action != Intent.ACTION_VIEW) return
        i.data = null
        if (data.scheme == "content") return openFiles(listOf(data))
        val s = data.toString()
        // The manifest lists the schemes; a link too big to be a share link or a subscription address is not one.
        if (s.length <= MAX_LINK) Engine.link(s)
    }

    /**
     * Copies files another app handed over into the cache, now, while this screen may read them, and passes the copies on (Dart deletes
     * them). Only another app's content: a file:// path or our own provider would have the app read its own private files.
     */
    private fun openFiles(uris: List<Uri>) {
        val allowed = uris.filter { it.scheme == "content" && it.authority?.startsWith(packageName) != true }.take(MAX_FILES)
        val app = applicationContext
        thread {
            val paths = allowed.mapNotNull { copy(app, it) }
            runOnUiThread { if (paths.isNotEmpty()) Engine.files(paths) }
        }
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

    private var pendingWifi: MethodChannel.Result? = null

    /** The Wi-Fi the phone is on, asking for what is missing to read it one permission at a time; null when one was refused. */
    fun askWifi(result: MethodChannel.Result) {
        val missing = Wifi.missing(this)
        when {
            missing == null -> {
                val (bssid, ssid) = Wifi.current(this)
                result.success(mapOf("ssid" to ssid, "bssid" to bssid))
            }
            pendingWifi != null -> result.success(null)
            else -> {
                pendingWifi = result
                requestPermissions(missing, REQUEST_WIFI)
            }
        }
    }

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode != REQUEST_WIFI) return
        val result = pendingWifi ?: return
        pendingWifi = null
        // The first is the one asked for: with only the approximate location the name stays hidden.
        if (grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED) askWifi(result) else result.success(null)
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
        private const val REQUEST_WIFI = 3
        private const val MAX_LINK = 256 * 1024
        private const val MAX_FILES = 200
        private const val MAX_FILE = 8L shl 20

        /** The copy's path, or null when the file can not be read or is too big to be a profile. */
        private fun copy(ctx: Context, uri: Uri): String? {
            val dir = File(ctx.cacheDir, "opened/${UUID.randomUUID()}")
            try {
                val shown = ctx.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)?.use {
                    if (it.moveToFirst()) it.getString(0) else null
                } ?: uri.lastPathSegment
                // The name is the other app's word: only its last part, never a path.
                val name = File(shown.orEmpty()).name.takeUnless { it.isBlank() || it == "." || it == ".." } ?: "file"
                dir.mkdirs()
                val out = File(dir, name)
                val copied = ctx.contentResolver.openInputStream(uri)?.use { from ->
                    out.outputStream().use { to ->
                        val buf = ByteArray(64 * 1024)
                        var total = 0L
                        while (true) {
                            val n = from.read(buf)
                            if (n < 0) break
                            total += n
                            if (total > MAX_FILE) throw IOException("larger than $MAX_FILE bytes")
                            to.write(buf, 0, n)
                        }
                        true
                    }
                } ?: false
                if (copied) return out.path
            } catch (e: Exception) { // another app's provider can throw anything
                Log.w("splitroute", "opening a file: $e")
            }
            dir.deleteRecursively()
            return null
        }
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
