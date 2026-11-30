package com.axis.axis

import android.app.KeyguardManager
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        @Volatile
        var isInForeground: Boolean = false
            private set
    }

    private val SETTINGS_CHANNEL = "com.axis.axis/settings"
    private val UPDATER_CHANNEL = "com.axis.axis/updater"
    private var settingsChannel: MethodChannel? = null
    private var updaterChannel: MethodChannel? = null
    private var pendingAdhanPayload: Map<String, String>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        AxisVaultKeystore.register(flutterEngine, applicationContext)

        val updater = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, UPDATER_CHANNEL)
        updaterChannel = updater
        updater.setMethodCallHandler { call, result ->
            when (call.method) {
                "fetchJson" -> {
                    val url = call.argument<String>("url")
                    val headers = call.argument<Map<String, String>>("headers")
                    if (url.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "Missing url", null)
                    } else {
                        NativeUpdateDownloader.fetchJson(applicationContext, url, headers, result)
                    }
                }
                "downloadFile" -> {
                    val url = call.argument<String>("url")
                    val destPath = call.argument<String>("destinationPath")
                    val expectedSize = (call.argument<Number>("expectedSize"))?.toLong() ?: 0L
                    if (url.isNullOrBlank() || destPath.isNullOrBlank()) {
                        result.error("INVALID_ARGS", "Missing url or destinationPath", null)
                    } else {
                        NativeUpdateDownloader.downloadFile(
                            context = applicationContext,
                            urlStr = url,
                            destinationPath = destPath,
                            expectedSize = expectedSize,
                            onProgress = { receivedBytes, totalBytes ->
                                updaterChannel?.invokeMethod(
                                    "onDownloadProgress",
                                    mapOf(
                                        "receivedBytes" to receivedBytes,
                                        "totalBytes" to totalBytes,
                                    ),
                                )
                            },
                            result = result,
                        )
                    }
                }
                else -> result.notImplemented()
            }
        }

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SETTINGS_CHANNEL)
        settingsChannel = channel
        channel.setMethodCallHandler(
            AdhanMethodChannelHandler(
                activity = this,
                onClearWakeFlags = { clearLockScreenWakeFlags() },
                onAudioCompleted = {
                    runOnUiThread {
                        clearLockScreenWakeFlags()
                        settingsChannel?.invokeMethod("onAdhanAudioCompleted", null)
                    }
                },
                onConsumePendingLaunch = {
                    val payload = pendingAdhanPayload
                    pendingAdhanPayload = null
                    payload
                },
            ),
        )
    }

    override fun onResume() {
        super.onResume()
        isInForeground = true
    }

    override fun onPause() {
        isInForeground = false
        super.onPause()
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        // Root-cause fix: only keep the screen awake and bypass keyguard when
        // launched specifically for an active Adhan alarm, not normal launches.
        val adhanPayload = extractAdhanPayload(intent)
        if (adhanPayload != null) {
            enableLockScreenWakeFlags()
            pendingAdhanPayload = adhanPayload
        } else {
            clearLockScreenWakeFlags()
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val adhanPayload = extractAdhanPayload(intent)
        if (adhanPayload != null) {
            if (AdhanAlarmStore.isPrayerDismissedToday(
                    applicationContext,
                    adhanPayload["prayerId"],
                    adhanPayload["prayerName"],
                )
            ) {
                AdhanKeepAliveService.cancelWakeupNotification(applicationContext)
                clearLockScreenWakeFlags()
                return
            }
            enableLockScreenWakeFlags()
            val channel = settingsChannel
            if (channel != null) {
                runOnUiThread {
                    channel.invokeMethod("onAdhanTrigger", adhanPayload)
                }
            } else {
                pendingAdhanPayload = adhanPayload
            }
        }
    }

    private fun enableLockScreenWakeFlags() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(true)
            setTurnScreenOn(true)
            val km = getSystemService(Context.KEYGUARD_SERVICE) as? KeyguardManager
            km?.requestDismissKeyguard(this, null)
        } else {
            @Suppress("DEPRECATION")
            window.addFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                    WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD,
            )
        }
        window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }

    private fun clearLockScreenWakeFlags() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O_MR1) {
            setShowWhenLocked(false)
            setTurnScreenOn(false)
        } else {
            @Suppress("DEPRECATION")
            window.clearFlags(
                WindowManager.LayoutParams.FLAG_SHOW_WHEN_LOCKED or
                    WindowManager.LayoutParams.FLAG_TURN_SCREEN_ON or
                    WindowManager.LayoutParams.FLAG_DISMISS_KEYGUARD,
            )
        }
        window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
    }

    private fun extractAdhanPayload(intent: Intent?): Map<String, String>? {
        if (intent == null || !intent.getBooleanExtra("launch_adhan_screen", false)) {
            return null
        }
        val payload = mapOf(
            "prayerId" to (intent.getStringExtra(AdhanKeepAliveService.EXTRA_PRAYER_ID) ?: ""),
            "prayerName" to (intent.getStringExtra(AdhanKeepAliveService.EXTRA_PRAYER_NAME) ?: "Prayer"),
            "prayerNameAr" to (intent.getStringExtra(AdhanKeepAliveService.EXTRA_PRAYER_NAME_AR) ?: "الصلاة"),
            "prayerTime" to (intent.getStringExtra(AdhanKeepAliveService.EXTRA_PRAYER_TIME) ?: ""),
        )
        intent.removeExtra("launch_adhan_screen")
        return payload
    }
}
