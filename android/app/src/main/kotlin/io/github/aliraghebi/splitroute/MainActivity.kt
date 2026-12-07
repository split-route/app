package io.github.aliraghebi.splitroute

import android.app.Activity
import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.os.Bundle
import android.net.VpnService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var pendingCall: MethodCall? = null

    // A link the app was opened with (the manifest's filters), kept until Dart takes it. Dart is told by a "ping" when one arrives
    // while it runs; at start it asks once.
    private var links: MethodChannel? = null
    private var pendingLink: String? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        pendingLink = linkOf(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        val link = linkOf(intent) ?: return
        pendingLink = link
        links?.invokeMethod("ping", null)
    }

    /** The link in [i], once: it is removed from the intent, so a recreated activity does not import it again. */
    private fun linkOf(i: Intent?): String? {
        val data = i?.data ?: return null
        if (i.action != Intent.ACTION_VIEW) return null
        i.data = null
        val s = data.toString()
        // The manifest lists the schemes; a link too big to be a share link or a subscription address is not one.
        return if (s.length <= MAX_LINK) s else null
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        links = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "splitroute/links").also { ch ->
            ch.setMethodCallHandler { call, result ->
                when (call.method) {
                    "take" -> {
                        result.success(pendingLink)
                        pendingLink = null
                    }
                    else -> result.notImplemented()
                }
            }
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "splitroute/core").setMethodCallHandler { call, result ->
            when (call.method) {
                // Asks for the VPN permission when it isn't granted yet, then starts the core. Replies whether it started.
                "start" -> {
                    if (pending != null) {
                        result.error("busy", "a start is already waiting for the VPN permission", null)
                        return@setMethodCallHandler
                    }
                    val ask = call.argument<Boolean>("ask") ?: true
                    // Proxy mode has no tunnel: nothing to ask the system for.
                    val consent = if (call.argument<Boolean>("vpn") ?: true) VpnService.prepare(this) else null
                    when {
                        consent == null -> result.success(launch(call, apiOnly = call.argument<Boolean>("api_only") ?: false))
                        // No permission yet and none to ask for: the core still runs its control API (no tunnel), so servers can be
                        // added and tested before the first connection.
                        !ask -> result.success(launch(call, apiOnly = call.argument<Boolean>("api_only") ?: true))
                        else -> {
                            pending = result
                            pendingCall = call
                            startActivityForResult(consent, REQUEST_VPN)
                        }
                    }
                }
                // The VPN notification follows the connection: its title, the speeds, the time connected, or gone when it ends.
                "notify" -> {
                    CoreService.instance?.update(
                        call.argument<String>("phase") ?: "off",
                        call.argument<String>("title") ?: "",
                        call.argument<String>("text") ?: "",
                        (call.argument<Number>("since") ?: 0).toLong(),
                    )
                    result.success(null)
                }
<<<<<<< HEAD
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
                "openVpnSettings" -> {
                    startActivity(Intent(android.provider.Settings.ACTION_VPN_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(null)
                }
                // Whether Android leaves this app out of battery optimization (so it does not end the VPN in the background).
                "batteryUnrestricted" -> {
                    val pm = getSystemService(android.os.PowerManager::class.java)
                    result.success(pm.isIgnoringBatteryOptimizations(packageName))
                }
                // The system's list of apps: the per-app prompt needs a permission Google Play restricts.
                "openBatterySettings" -> {
                    startActivity(Intent(android.provider.Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
||||||| parent of ec8bdd8 (ui changes)
=======
                // The system's VPN settings: Always-on VPN and "Block connections without VPN" live there.
                "vpnSettings" -> {
                    startActivity(Intent(android.provider.Settings.ACTION_VPN_SETTINGS))
>>>>>>> ec8bdd8 (ui changes)
                    result.success(null)
                }
                "stop" -> {
                    stopService(Intent(this, CoreService::class.java))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun launch(call: MethodCall, apiOnly: Boolean = false): Boolean {
        // Android 13 asks before it shows the foreground notification; the VPN runs either way, so the answer is not waited for.
        if (!apiOnly && Build.VERSION.SDK_INT >= Build.VERSION_CODES.TIRAMISU &&
            checkSelfPermission(Manifest.permission.POST_NOTIFICATIONS) != PackageManager.PERMISSION_GRANTED
        ) {
            requestPermissions(arrayOf(Manifest.permission.POST_NOTIFICATIONS), REQUEST_NOTIFICATIONS)
        }
        val intent = Intent(this, CoreService::class.java)
            .putExtra(CoreService.EXTRA_SOCKET, call.argument<String>("socket"))
            .putExtra(CoreService.EXTRA_VERSION, call.argument<String>("version"))
            .putExtra(CoreService.EXTRA_API_ONLY, apiOnly)
        if (!apiOnly && Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) startForegroundService(intent) else startService(intent)
        return true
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
        result?.success(resultCode == Activity.RESULT_OK && call != null && launch(call))
    }

    companion object {
        private const val REQUEST_VPN = 1
        private const val REQUEST_NOTIFICATIONS = 2
        private const val MAX_LINK = 256 * 1024
    }
}
