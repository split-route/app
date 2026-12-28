package io.splitroute.app

import android.app.Activity
import android.content.ClipData
import android.content.ClipboardManager
import android.content.Context
import android.hardware.biometrics.BiometricManager
import android.hardware.biometrics.BiometricManager.Authenticators.BIOMETRIC_WEAK
import android.hardware.biometrics.BiometricManager.Authenticators.DEVICE_CREDENTIAL
import android.hardware.biometrics.BiometricPrompt
import android.os.Build
import android.os.CancellationSignal
import android.os.PersistableBundle

/** What guards the servers' links and files as they leave the app: who is there, and what the clipboard shows of them. */
object Owner {
    /**
     * Has the system ask for the fingerprint or face, or the screen lock in its place; [answer] gets whether it was given. A device with
     * none set up asks nothing, nor does one from before Android 10, whose system can't say whether it has any.
     */
    fun confirm(activity: Activity, title: String, detail: String, answer: (Boolean) -> Unit) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q || !hasBiometrics(activity)) return answer(true)
        val prompt = BiometricPrompt.Builder(activity).setTitle(title).setDescription(detail)
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            prompt.setAllowedAuthenticators(BIOMETRIC_WEAK or DEVICE_CREDENTIAL)
        } else {
            @Suppress("DEPRECATION")
            prompt.setDeviceCredentialAllowed(true)
        }
        prompt.build().authenticate(
            CancellationSignal(),
            activity.mainExecutor,
            object : BiometricPrompt.AuthenticationCallback() {
                override fun onAuthenticationSucceeded(result: BiometricPrompt.AuthenticationResult) = answer(true)

                // Canceled, or too many wrong tries. A finger that was only not recognized is asked for again by the system.
                override fun onAuthenticationError(code: Int, message: CharSequence) = answer(false)
            },
        )
    }

    /** Whether any is set up, also when its sensor can't be used just now. */
    private fun hasBiometrics(ctx: Context): Boolean {
        val manager = ctx.getSystemService(BiometricManager::class.java) ?: return false
        val state = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            manager.canAuthenticate(BIOMETRIC_WEAK)
        } else {
            @Suppress("DEPRECATION")
            manager.canAuthenticate()
        }
        return state == BiometricManager.BIOMETRIC_SUCCESS || state == BiometricManager.BIOMETRIC_ERROR_HW_UNAVAILABLE
    }

    /** The system then shows dots in place of the text in its preview, and keyboards leave it out of their history. */
    fun copySecret(ctx: Context, text: String) {
        val clip = ClipData.newPlainText("", text)
        // The name of ClipDescription.EXTRA_IS_SENSITIVE, which Android 13 has a constant for.
        clip.description.extras = PersistableBundle().apply { putBoolean("android.content.extra.IS_SENSITIVE", true) }
        ctx.getSystemService(ClipboardManager::class.java).setPrimaryClip(clip)
    }
}
