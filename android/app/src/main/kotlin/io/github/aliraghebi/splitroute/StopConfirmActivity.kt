package io.github.aliraghebi.splitroute

import android.app.Activity
import android.app.AlertDialog
import android.os.Bundle
import android.widget.CheckBox
import android.widget.FrameLayout

/**
 * Disconnect from the notification or the tile: a native question over whatever is on screen, without opening the app, asked when the
 * app's own button would ask ([CoreService.StopQuestion], in the app's words and language): the kill switch question every time while it
 * is on, else the usual one with "Don't ask again" while that setting is on. With no question it disconnects at once.
 */
class StopConfirmActivity : Activity() {
    private var dialog: AlertDialog? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        val s = CoreService.instance
        // The connection ended meanwhile: nothing to stop.
        if (s?.isForeground != true) return finish()
        val q = s.stopQuestion
        if (q == null || q.title.isEmpty()) {
            Engine.tile(this, "disconnect")
            return finish()
        }
        val dontAsk = q.dontAsk.takeIf { it.isNotEmpty() }?.let { CheckBox(this).apply { text = it } }
        val b = AlertDialog.Builder(this)
            .setTitle(q.title)
            .setMessage(q.message)
            .setPositiveButton(q.confirm) { _, _ ->
                Engine.tile(this, if (dontAsk?.isChecked == true) "disconnectDontAsk" else "disconnect")
            }
            .setNegativeButton(q.cancel, null)
            .setOnDismissListener { finish() }
        if (dontAsk != null) {
            val pad = (20 * resources.displayMetrics.density).toInt() // the dialog's own content inset, near enough
            b.setView(FrameLayout(this).apply { setPadding(pad, 0, pad, 0); addView(dontAsk) })
        }
        dialog = b.show()
    }

    override fun onDestroy() {
        dialog?.setOnDismissListener(null)
        dialog?.dismiss()
        super.onDestroy()
    }
}
