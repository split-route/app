package io.github.aliraghebi.splitroute

import android.app.Activity
import android.Manifest
import android.content.Intent
import android.content.pm.PackageManager
import android.os.Build
import android.net.VpnService
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var pending: MethodChannel.Result? = null
    private var pendingCall: MethodCall? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "splitroute/engine").setMethodCallHandler { call, result ->
            when (call.method) {
                // Asks for the VPN permission when it isn't granted yet, then starts the engine. Replies whether it started.
                "start" -> {
                    if (pending != null) {
                        result.error("busy", "a start is already waiting for the VPN permission", null)
                        return@setMethodCallHandler
                    }
                    val ask = call.argument<Boolean>("ask") ?: true
                    val consent = VpnService.prepare(this)
                    when {
                        consent == null -> result.success(launch(call, apiOnly = call.argument<Boolean>("api_only") ?: false))
                        // No permission yet and none to ask for: the engine still runs its control API (no tunnel), so servers can be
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
                    EngineService.instance?.update(
                        call.argument<String>("phase") ?: "off",
                        call.argument<String>("title") ?: "",
                        call.argument<String>("text") ?: "",
                        (call.argument<Number>("since") ?: 0).toLong(),
                    )
                    result.success(null)
                }
                "stop" -> {
                    stopService(Intent(this, EngineService::class.java))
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
        val intent = Intent(this, EngineService::class.java)
            .putExtra(EngineService.EXTRA_SOCKET, call.argument<String>("socket"))
            .putExtra(EngineService.EXTRA_VERSION, call.argument<String>("version"))
            .putExtra(EngineService.EXTRA_API_ONLY, apiOnly)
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
    }
}
