package io.github.aliraghebi.splitroute

import android.app.Activity
import android.app.AlertDialog
import android.os.Bundle

/**
 * Disconnect from the notification or the tile: a native question over whatever is on screen, without opening the app, with the choices
 * of the app's own button ([CoreService.StopQuestion], in the app's words and language): a pause of some length, or the end.
 */
class StopConfirmActivity : Activity() {
    private var dialog: AlertDialog? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val s = CoreService.instance
        // The connection ended meanwhile: nothing to stop.
        if (s?.isForeground != true) return finish()
        val q = s.stopQuestion
        if (q == null) {
            Engine.tile(this, "disconnect")
            return finish()
        }
        dialog = AlertDialog.Builder(this)
            .setTitle(q.title)
            .setItems(q.labels.toTypedArray()) { _, i -> q.actions.getOrNull(i)?.let { Engine.tile(this, it) } }
            .setNegativeButton(q.cancel, null)
            .setOnDismissListener { finish() }
            .show()
    }

    override fun onDestroy() {
        dialog?.setOnDismissListener(null)
        dialog?.dismiss()
        super.onDestroy()
    }
}
