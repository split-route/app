package io.splitroute.app

import android.Manifest
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.content.pm.PackageInstaller
import android.content.pm.PackageManager
import android.net.Uri
import android.net.VpnService
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import android.view.WindowManager
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.File

/**
 * The app's one Flutter engine. It belongs to the process, not to the screen: the Quick Settings tile starts it with no screen, so the
 * app's Dart side can connect (the core keeps no state, and only Dart builds what the core runs), and the screen attaches to it when
 * the app is opened. So there is only ever one Dart isolate and one user of the database. It ends once nothing needs it: the VPN is off
 * and no screen is attached. Main thread only.
 */
object Engine {
    private var engine: FlutterEngine? = null
    private var core: MethodChannel? = null
    private var links: MethodChannel? = null
    private var files: MethodChannel? = null
    private var screen: BroadcastReceiver? = null
    private var app: Context? = null
    private val main = Handler(Looper.getMainLooper())

    // Dart has set its handler for calls from here ("ready"); until then a tile's request waits.
    private var ready = false
    private var pendingAction: String? = null

    // A link the app was opened with (the manifest's filters), kept until Dart takes it.
    private var pendingLink: String? = null

    // Copies of the files the app was asked to open, kept until Dart takes them.
    private var pendingFiles = listOf<String>()

    // The job that keeps the process up for an update with the app closed (UpdateJob), until Dart says it is done.
    private var job: (() -> Unit)? = null

    /** An update with the app closed: Dart is started for it when it isn't running. [done] is called when it is over. */
    fun update(ctx: Context, done: () -> Unit) {
        job = done
        // A connect that waits for Dart comes first: the app then updates by itself.
        if (pendingAction == null) tile(ctx, "update")
    }

    /** The system ended the job: Dart may still be busy, but nothing waits for it any more. */
    fun dropUpdate() {
        job = null
        if (pendingAction == "update") pendingAction = null
        scheduleRelease()
    }

    private fun endUpdate() {
        val done = job ?: return
        job = null
        done()
        scheduleRelease()
    }

    /** The screen attached to the engine: the VPN permission and the notification permission are asked through it. */
    var activity: MainActivity? = null

    fun get(ctx: Context): FlutterEngine {
        engine?.let { return it }
        main.removeCallbacks(releaseIfIdle)
        val app = ctx.applicationContext
        this.app = app
        // Registers the plugins itself; MainActivity's configureFlutterEngine does not for an engine it is given.
        val e = FlutterEngine(app)
        // Copies of opened files that an earlier run never got to import: they may hold keys.
        File(app.cacheDir, "opened").deleteRecursively()
        core = MethodChannel(e.dartExecutor.binaryMessenger, "splitroute/core").also { ch ->
            ch.setMethodCallHandler { call, result -> onCore(app, call, result) }
        }
        links = MethodChannel(e.dartExecutor.binaryMessenger, "splitroute/links").also { ch ->
            ch.setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    result.success(pendingLink)
                    pendingLink = null
                } else {
                    result.notImplemented()
                }
            }
        }
        files = MethodChannel(e.dartExecutor.binaryMessenger, "splitroute/files").also { ch ->
            ch.setMethodCallHandler { call, result ->
                if (call.method == "take") {
                    result.success(pendingFiles)
                    pendingFiles = listOf()
                } else {
                    result.notImplemented()
                }
            }
        }
        // The notification's speeds are not refreshed while nobody can see them.
        val r = object : BroadcastReceiver() {
            override fun onReceive(c: Context, i: Intent) {
                if (ready) core?.invokeMethod("screen", i.action == Intent.ACTION_SCREEN_ON)
            }
        }
        val f = IntentFilter().apply {
            addAction(Intent.ACTION_SCREEN_ON)
            addAction(Intent.ACTION_SCREEN_OFF)
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) app.registerReceiver(r, f, Context.RECEIVER_NOT_EXPORTED) else app.registerReceiver(r, f)
        screen = r
        e.dartExecutor.executeDartEntrypoint(DartExecutor.DartEntrypoint.createDefault())
        engine = e
        return e
    }

    /** The tile's "connect" or "disconnect", carried out by Dart; the engine is started for it if it isn't running. */
    fun tile(ctx: Context, action: String) {
        if (ready) {
            core?.invokeMethod("tile", action)
            return
        }
        if (action == "disconnect") {
            // No Dart to ask (it is still starting): the service is stopped here. Dart's start then finds the VPN off.
            pendingAction = null
            ctx.stopService(Intent(ctx, CoreService::class.java))
            return
        }
        pendingAction = action
        get(ctx)
    }

    /** [what] is "network" (another one) or "resume" (a pause has ended), from WatchService: Dart decides whether to connect; started for it when it isn't running. */
    fun wake(ctx: Context, what: String) {
        if (ready) return tell(what)
        // Something else waits for Dart to start: this comes after it.
        if (pendingAction != null) {
            main.postDelayed({ if (WatchService.running) wake(ctx, what) }, 5_000L)
            return
        }
        pendingAction = what
        get(ctx)
    }

    /** The system ended the VPN (another app's took over): Dart turns the connection off, so that nothing takes it back. Any thread. */
    fun revoked() {
        main.post { if (ready) core?.invokeMethod("tile", "revoked") }
    }

    /** The engine is let go again once Dart has decided (it stays when that was to connect). */
    private fun tell(what: String) {
        core?.invokeMethod("tile", what, object : MethodChannel.Result {
            override fun success(result: Any?) = scheduleRelease()
            override fun error(code: String, message: String?, details: Any?) = scheduleRelease()
            override fun notImplemented() = scheduleRelease()
        })
    }

    // Whether the navigation bar has buttons (MainActivity reads it from the window's insets); Dart asks at its start and is told changes.
    private var navButtons = false

    fun navButtons(v: Boolean) {
        if (v == navButtons) return
        navButtons = v
        if (ready) core?.invokeMethod("navButtons", v)
    }

    /** A link the app was opened with: Dart is told when it runs, and takes it at its start otherwise. */
    fun link(s: String) {
        pendingLink = s
        if (ready) links?.invokeMethod("ping", null)
    }

    /** Files the app was asked to open, as copies of its own: handed to Dart like a link. */
    fun files(paths: List<String>) {
        pendingFiles = pendingFiles + paths
        if (ready) files?.invokeMethod("ping", null)
    }

    /** Checks a little later whether the engine is still needed, so a quick off and on doesn't restart it. */
    fun scheduleRelease() {
        main.removeCallbacks(releaseIfIdle)
        main.postDelayed(releaseIfIdle, RELEASE_DELAY_MS)
    }

    private val releaseIfIdle = Runnable {
        val e = engine ?: return@Runnable
        if (activity != null || pendingAction != null || job != null || CoreService.instance?.isForeground == true) return@Runnable
        screen?.let { r -> app?.unregisterReceiver(r) }
        screen = null
        core?.setMethodCallHandler(null)
        links?.setMethodCallHandler(null)
        files?.setMethodCallHandler(null)
        core = null
        links = null
        files = null
        ready = false
        engine = null
        e.destroy()
        // The watch keeps the process alive, so the core Dart left would never end by itself. Not while it holds the kill switch's block.
        if (WatchService.running && CoreService.instance?.killSwitchOn == false) app?.let { it.stopService(Intent(it, CoreService::class.java)) }
    }

    /** Whether the window is kept out of screenshots, recordings and the recent apps; a screen made meanwhile starts so. */
    var secure = false
        private set

    private fun secure(on: Boolean) {
        secure = on
        activity?.window?.run { if (on) addFlags(WindowManager.LayoutParams.FLAG_SECURE) else clearFlags(WindowManager.LayoutParams.FLAG_SECURE) }
    }

    private fun onCore(ctx: Context, call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            // Dart has set its handler: what waited for it is sent now. Replies whether the screen is on.
            "ready" -> {
                ready = true
                secure(false) // a Dart that has just started has nothing to hide yet
                result.success(ctx.getSystemService(PowerManager::class.java).isInteractive)
                pendingAction?.let { if (it == "network" || it == "resume") tell(it) else core?.invokeMethod("tile", it) }
                pendingAction = null
            }
            // Asks for the VPN permission when it isn't granted yet, then starts the core. Replies whether it started.
            "start" -> {
                val ask = call.argument<Boolean>("ask") ?: true
                // Proxy mode has no tunnel: nothing to ask the system for.
                val vpn = call.argument<Boolean>("vpn") ?: true
                val apiOnly = call.argument<Boolean>("api_only") ?: false
                // Not asked for by the person: another app's VPN is left alone, and without the right to be the VPN the core still runs
                // its control API (no tunnel), so servers can be added and tested.
                if (!ask) return result.success(launch(ctx, call, apiOnly = (vpn && !Vpn.takeIfFree(ctx)) || apiOnly))
                val consent = if (vpn) VpnService.prepare(ctx) else null
                val a = activity
                when {
                    consent == null -> result.success(launch(ctx, call, apiOnly = apiOnly))
                    // No screen to ask through (the tile opens the app when the permission is missing, so this is a rare race).
                    a == null -> result.success(false)
                    else -> a.askVpn(consent, call, result)
                }
            }
            // Whether Dart was started only for an update, another network or the end of a pause, with the app closed.
            "background" -> result.success(activity == null && (pendingAction == "update" || pendingAction == "network" || pendingAction == "resume"))
            "network.now" -> result.success(Wifi.now(ctx))
            "network.watch" -> {
                WatchService.refresh(ctx)
                result.success(null)
            }
            // Whether the VPN can start with no question: the permission is there, and no other app's VPN is up.
            "vpnAllowed" -> result.success(Vpn.allowed(ctx) && !Vpn.other(ctx))
            "vpnOther" -> result.success(Vpn.other(ctx))
            "background.set" -> {
                UpdateJob.schedule(ctx, call.arguments as? Boolean ?: false)
                result.success(null)
            }
            "background.end" -> {
                endUpdate()
                result.success(null)
            }
            // Whether a connection is up or coming up (the service stays alive when the app is closed). An API-only service is not.
            "vpnActive" -> result.success(CoreService.instance?.isForeground == true)
            "navButtons" -> result.success(navButtons)
            // The VPN notification follows the connection: its title, the speeds, the time connected, or gone when it ends.
            "notify" -> {
                CoreService.instance?.update(
                    call.argument<String>("phase") ?: "off",
                    call.argument<String>("title") ?: "",
                    call.argument<String>("text") ?: "",
                    (call.argument<Number>("since") ?: 0).toLong(),
                    call.argument<String>("stopButton")?.takeIf { it.isNotEmpty() }?.let {
                        CoreService.StopQuestion(
                            it,
                            call.argument<String>("stopTitle") ?: "",
                            call.argument<String>("stopCancel") ?: "",
                            call.argument<List<String>>("stopActions") ?: emptyList(),
                            call.argument<List<String>>("stopLabels") ?: emptyList(),
                        )
                    },
                )
                result.success(null)
            }
            // What the home screen widgets show (lib/state/home_widget.dart).
            "widget" -> {
                HomeWidget.save(ctx, call)
                result.success(null)
            }
            // The system's own switches for this VPN: Always-on, and "Block connections without VPN" (the only block that
            // survives Android ending the app). Null when the service isn't running to ask.
            "vpnState" -> {
                val s = CoreService.instance
                result.success(
                    if (s == null) null else mapOf(
                        "alwaysOn" to s.isAlwaysOn,
                        "lockdown" to (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q && s.isLockdownEnabled),
                    ),
                )
            }
            // A sign-in the server refused while the app was not on screen (the tile's attempt): open the app, which asks again.
            "openSignIn" -> {
                ConnectTile.openApp(ctx, call.argument<String>("title") ?: "", call.argument<String>("text") ?: "")
                result.success(null)
            }
            // Something the person should know while the app is not on screen (the server stopped answering).
            "alert" -> {
                ConnectTile.alert(ctx, call.argument<String>("title") ?: "", call.argument<String>("text") ?: "", call.argument<String>("id"), call.argument<String>("link"))
                result.success(null)
            }
            // It is over (the server answers again).
            "alert.cancel" -> {
                (call.arguments as? String)?.let { ConnectTile.cancelAlert(ctx, it) }
                result.success(null)
            }
            // The Wi-Fi's name and access point, after asking for the permission it takes; null when that was refused.
            "wifi.current" -> {
                val a = activity
                if (a == null) result.success(null) else a.askWifi(result)
            }
            // Whether the device's owner is there, by fingerprint or face.
            "owner.confirm" -> {
                val a = activity
                if (a == null) result.success(false) else Owner.confirm(a, call.argument<String>("title") ?: "", call.argument<String>("detail") ?: "") { result.success(it) }
            }
            "clipboard.secret" -> {
                Owner.copySecret(ctx, call.arguments as? String ?: "")
                result.success(null)
            }
            "screen.secure" -> {
                secure(call.arguments as? Boolean ?: false)
                result.success(null)
            }
            "openVpnSettings" -> {
                ctx.startActivity(Intent(android.provider.Settings.ACTION_VPN_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                result.success(null)
            }
            // Whether Android leaves this app out of battery optimization (so it does not end the VPN in the background).
            "batteryUnrestricted" -> {
                val pm = ctx.getSystemService(PowerManager::class.java)
                result.success(pm.isIgnoringBatteryOptimizations(ctx.packageName))
            }
            // The system's list of apps: the per-app prompt needs a permission Google Play restricts.
            "openBatterySettings" -> {
                ctx.startActivity(Intent(android.provider.Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                result.success(null)
            }
            "stop" -> {
                ctx.stopService(Intent(ctx, CoreService::class.java))
                result.success(null)
            }
            // A downloaded update (the app checked its checksum): "started" when the system shows its confirmation, "permission" when
            // the person must first allow this app to install apps, "mismatch" when the file is not this app at that version.
            "installApk" -> result.success(
                try {
                    installApk(ctx, File(call.argument<String>("path") ?: ""), call.argument<String>("version") ?: "")
                } catch (e: Exception) {
                    "failed"
                },
            )
            "apps.list" -> Thread {
                val apps = try {
                    installedApps(ctx)
                } catch (e: Exception) {
                    null
                }
                main.post { result.success(apps) }
            }.start()
            else -> result.notImplemented()
        }
    }

    /**
     * The apps a person can open (those with a launcher entry, the manifest's <queries> makes them visible), but this one: each with
     * its label, package name and a 96-pixel icon as PNG, sorted by label.
     */
    private fun installedApps(ctx: Context): List<Map<String, Any>> {
        val pm = ctx.packageManager
        val launcher = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        val found = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU) {
            pm.queryIntentActivities(launcher, PackageManager.ResolveInfoFlags.of(0))
        } else {
            @Suppress("DEPRECATION")
            pm.queryIntentActivities(launcher, 0)
        }
        return found.map { it.activityInfo.applicationInfo }
            .distinctBy { it.packageName }
            .filter { it.packageName != ctx.packageName }
            .map { info ->
                val icon = pm.getApplicationIcon(info)
                val side = 96
                val bmp = android.graphics.Bitmap.createBitmap(side, side, android.graphics.Bitmap.Config.ARGB_8888)
                icon.setBounds(0, 0, side, side)
                icon.draw(android.graphics.Canvas(bmp))
                val png = java.io.ByteArrayOutputStream().also { bmp.compress(android.graphics.Bitmap.CompressFormat.PNG, 100, it) }.toByteArray()
                bmp.recycle()
                mapOf("id" to info.packageName, "name" to pm.getApplicationLabel(info).toString(), "icon" to png)
            }
            .sortedBy { (it["name"] as String).lowercase() }
    }

    fun launch(ctx: Context, call: MethodCall, apiOnly: Boolean = false): Boolean {
        // Android 13 asks before it shows the foreground notification; the VPN runs either way, so the answer is not waited for. With
        // no screen (the tile) it is asked the next time the app connects.
        val a = activity
        if (!apiOnly && a != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            a.checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            a.requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST_NOTIFICATIONS)
        }
        val intent = Intent(ctx, CoreService::class.java)
            .putExtra(CoreService.EXTRA_SOCKET, call.argument<String>("socket"))
            .putExtra(CoreService.EXTRA_VERSION, call.argument<String>("version"))
            .putExtra(CoreService.EXTRA_API_ONLY, apiOnly)
        // A service already in the foreground (the tile put it there) counts as the app being in the foreground, so a plain start
        // reaches it from the background too; a foreground start from the background may be refused.
        val fg = !apiOnly && CoreService.instance?.isForeground != true
        if (fg && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            ctx.startForegroundService(intent)
            return true
        }
        try {
            ctx.startService(intent)
        } catch (e: IllegalStateException) {
            // The app is in the background, where a service can't be started: the one UpdateJob holds is used as it is.
            val s = CoreService.instance ?: return false
            s.startCore(intent)
        }
        return true
    }

    private fun installApk(ctx: Context, apk: File, version: String): String {
        val pm = ctx.packageManager
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O && !pm.canRequestPackageInstalls()) {
            ctx.startActivity(
                Intent(android.provider.Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:${ctx.packageName}"))
                    .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
            )
            return "permission"
        }
        // The system refuses an APK signed with another key; this only stops a wrong file before the person is asked.
        @Suppress("DEPRECATION")
        val info = pm.getPackageArchiveInfo(apk.path, 0)
        if (info?.packageName != ctx.packageName || info.versionName != version) return "mismatch"
        val installer = pm.packageInstaller
        val params = PackageInstaller.SessionParams(PackageInstaller.SessionParams.MODE_FULL_INSTALL).apply { setAppPackageName(ctx.packageName) }
        val id = installer.createSession(params)
        installer.openSession(id).use { session ->
            session.openWrite("update.apk", 0, apk.length()).use { out ->
                apk.inputStream().use { it.copyTo(out) }
                session.fsync(out)
            }
            // Mutable: the system adds the status and the confirmation intent to it.
            val flags = PendingIntent.FLAG_UPDATE_CURRENT or (if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) PendingIntent.FLAG_MUTABLE else 0)
            val done = PendingIntent.getBroadcast(ctx, id, Intent(ctx, InstallResult::class.java), flags)
            session.commit(done.intentSender)
        }
        return "started"
    }

    private const val RELEASE_DELAY_MS = 10_000L
    private const val REQUEST_NOTIFICATIONS = 2
}
