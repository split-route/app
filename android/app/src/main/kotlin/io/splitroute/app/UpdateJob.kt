package io.splitroute.app

import android.app.job.JobInfo
import android.app.job.JobParameters
import android.app.job.JobScheduler
import android.app.job.JobService
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.content.ServiceConnection
import android.os.IBinder

/**
 * Updates the subscriptions with the app closed. The system runs it about every hour while there is a network; it starts the app's Dart
 * side (with no screen) only when a subscription is due, at the time Dart left in the preferences.
 */
class UpdateJob : JobService() {
    // Holds the service the core runs in: an app in the background may bind to its service, not start it.
    private val core = object : ServiceConnection {
        override fun onServiceConnected(name: ComponentName, binder: IBinder) {}
        override fun onServiceDisconnected(name: ComponentName) {}
    }
    private var bound = false

    override fun onStartJob(params: JobParameters): Boolean {
        val due = getSharedPreferences("FlutterSharedPreferences", MODE_PRIVATE).getLong("flutter.subDue", 0)
        // With the app on screen it updates by itself.
        if (System.currentTimeMillis() < due || Engine.activity != null) return false
        bound = true
        bindService(Intent(this, CoreService::class.java), core, BIND_AUTO_CREATE)
        Engine.update(this) {
            release()
            jobFinished(params, false)
        }
        return true
    }

    /** The system ends the job early (the network went, or it took too long): the next one tries again. */
    override fun onStopJob(params: JobParameters): Boolean {
        Engine.dropUpdate()
        release()
        return false
    }

    private fun release() {
        if (bound) unbindService(core)
        bound = false
    }

    companion object {
        private const val ID = 1

        fun schedule(ctx: Context, on: Boolean) {
            val s = ctx.getSystemService(JobScheduler::class.java)
            if (!on) return s.cancel(ID)
            // One left by a version whose class had another name would never run: it is replaced.
            if (s.getPendingJob(ID)?.service == ComponentName(ctx, UpdateJob::class.java)) return
            s.schedule(
                JobInfo.Builder(ID, ComponentName(ctx, UpdateJob::class.java))
                    .setPeriodic(60 * 60 * 1000L)
                    .setRequiredNetworkType(JobInfo.NETWORK_TYPE_ANY)
                    .setPersisted(true)
                    .build(),
            )
        }
    }
}
