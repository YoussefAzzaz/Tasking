package com.axis.axis

import android.app.Activity
import android.app.AlarmManager
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.app.NotificationManagerCompat
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Handles `com.axis.axis/settings` MethodChannel calls for Adhan permissions,
 * native AlarmClock scheduling, lock-screen wake flags, and full-volume native audio.
 */
internal class AdhanMethodChannelHandler(
    private val activity: Activity,
    private val onClearWakeFlags: () -> Unit,
    private val onAudioCompleted: () -> Unit,
    private val onConsumePendingLaunch: () -> Map<String, String>?,
) : MethodChannel.MethodCallHandler {

    private val appContext: Context
        get() = activity.applicationContext

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "openDndSettings" -> openDndSettings(result)
            "openExactAlarmSettings" -> openExactAlarmSettings(result)
            "openAppNotificationSettings" -> openAppNotificationSettings(result)
            "isDndOverrideGranted" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    val nm = activity.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
                    result.success(nm?.isNotificationPolicyAccessGranted == true)
                } else {
                    result.success(true)
                }
            }
            "isExactAlarmGranted" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                    val alarmManager = activity.getSystemService(Context.ALARM_SERVICE) as? AlarmManager
                    result.success(alarmManager?.canScheduleExactAlarms() == true)
                } else {
                    result.success(true)
                }
            }
            "isNotificationGranted" -> {
                result.success(NotificationManagerCompat.from(activity).areNotificationsEnabled())
            }
            "startKeepAliveService" -> {
                try {
                    AdhanKeepAliveService.startService(appContext)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("SERVICE_ERROR", e.localizedMessage, null)
                }
            }
            "stopKeepAliveService" -> {
                try {
                    AdhanKeepAliveService.stopService(appContext)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("SERVICE_ERROR", e.localizedMessage, null)
                }
            }
            "isKeepAliveRunning" -> {
                result.success(
                    AdhanKeepAliveService.isRunning ||
                        AdhanKeepAliveService.isKeepAliveEnabled(appContext),
                )
            }
            "cancelNativeWakeupNotification" -> {
                AdhanKeepAliveService.cancelWakeupNotification(appContext)
                result.success(true)
            }
            "clearAdhanWakeFlags" -> {
                activity.runOnUiThread { onClearWakeFlags() }
                result.success(true)
            }
            "startNativeAdhanAudio" -> {
                val soundId = call.argument<String>("soundId")
                val localFilePath = call.argument<String>("localFilePath")
                val loop = call.argument<Boolean>("loop") ?: false
                val started = AdhanAudioController.start(
                    context = appContext,
                    soundId = soundId,
                    localFilePath = localFilePath,
                    loop = loop,
                    onCompleted = onAudioCompleted,
                )
                result.success(started)
            }
            "stopNativeAdhanAudio" -> {
                AdhanAudioController.stop(appContext)
                result.success(true)
            }
            "markNativeAdhanDismissed" -> {
                val prayerCode = call.argument<String>("prayerCode")
                AdhanAlarmStore.markPrayerDismissedToday(appContext, prayerCode)
                result.success(true)
            }
            "clearNativeAdhanDismissed" -> {
                val prayerCode = call.argument<String>("prayerCode")
                AdhanAlarmStore.clearPrayerDismissedToday(appContext, prayerCode)
                result.success(true)
            }
            "enforceMaxAdhanVolume" -> {
                AdhanAudioController.enforceMaxAlarmVolume(appContext)
                result.success(true)
            }
            "bringToForegroundForAdhan" -> {
                AdhanKeepAliveService.bringAppToForegroundForAdhan(
                    context = appContext,
                    prayerId = call.argument<String>("prayerId"),
                    prayerName = call.argument<String>("prayerName"),
                    prayerNameAr = call.argument<String>("prayerNameAr"),
                    prayerTime = call.argument<String>("prayerTime"),
                )
                result.success(true)
            }
            "consumePendingAdhanLaunch" -> {
                result.success(onConsumePendingLaunch())
            }
            "scheduleNativeAdhanAlarm" -> scheduleNativeAdhanAlarm(call, result)
            "cancelNativeAdhanAlarm" -> {
                val requestCode = call.argument<Int>("requestCode") ?: 0
                result.success(AdhanAlarmStore.cancelAndRemove(appContext, requestCode))
            }
            "isBatteryOptimizationIgnored" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    val pm = activity.getSystemService(Context.POWER_SERVICE) as? PowerManager
                    result.success(pm?.isIgnoringBatteryOptimizations(activity.packageName) == true)
                } else {
                    result.success(true)
                }
            }
            "requestIgnoreBatteryOptimizations" -> requestIgnoreBatteryOptimizations(result)
            "isOverlayPermissionGranted" -> {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                    result.success(Settings.canDrawOverlays(activity))
                } else {
                    result.success(true)
                }
            }
            "openOverlaySettings" -> openOverlaySettings(result)
            else -> result.notImplemented()
        }
    }

    private fun scheduleNativeAdhanAlarm(call: MethodCall, result: MethodChannel.Result) {
        try {
            val requestCode = call.argument<Int>("requestCode") ?: 0
            val triggerAtMillis = (call.argument<Number>("triggerAtMillis"))?.toLong()
            if (triggerAtMillis == null || triggerAtMillis <= System.currentTimeMillis()) {
                result.success(false)
                return
            }
            val ok = AdhanAlarmStore.scheduleAndPersist(
                context = appContext,
                requestCode = requestCode,
                triggerAtMillis = triggerAtMillis,
                prayerId = call.argument<String>("prayerId") ?: "",
                prayerName = call.argument<String>("prayerName") ?: "Prayer",
                prayerNameAr = call.argument<String>("prayerNameAr") ?: "الصلاة",
                prayerTime = call.argument<String>("prayerTime") ?: "",
            )
            result.success(ok)
        } catch (e: Exception) {
            result.error("ALARM_ERROR", e.localizedMessage, null)
        }
    }

    private fun openDndSettings(result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                launchWithFallback(
                    Intent(Settings.ACTION_NOTIFICATION_POLICY_ACCESS_SETTINGS),
                    appDetailsIntent(),
                )
            }
            result.success(true)
        } catch (e: Exception) {
            result.error("INTENT_ERROR", e.localizedMessage, null)
        }
    }

    private fun openExactAlarmSettings(result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                launchWithFallback(
                    Intent(Settings.ACTION_REQUEST_SCHEDULE_EXACT_ALARM).apply {
                        data = Uri.parse("package:${activity.packageName}")
                    },
                    appDetailsIntent(),
                )
            }
            result.success(true)
        } catch (e: Exception) {
            result.error("INTENT_ERROR", e.localizedMessage, null)
        }
    }

    private fun openAppNotificationSettings(result: MethodChannel.Result) {
        try {
            val primary = Intent().apply {
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                    action = Settings.ACTION_APP_NOTIFICATION_SETTINGS
                    putExtra(Settings.EXTRA_APP_PACKAGE, activity.packageName)
                } else {
                    action = Settings.ACTION_APPLICATION_DETAILS_SETTINGS
                    data = Uri.parse("package:${activity.packageName}")
                }
            }
            launchWithFallback(primary, appDetailsIntent())
            result.success(true)
        } catch (e: Exception) {
            result.error("INTENT_ERROR", e.localizedMessage, null)
        }
    }

    private fun requestIgnoreBatteryOptimizations(result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                launchWithFallback(
                    Intent(Settings.ACTION_REQUEST_IGNORE_BATTERY_OPTIMIZATIONS).apply {
                        data = Uri.parse("package:${activity.packageName}")
                    },
                    Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
                )
            }
            result.success(true)
        } catch (e: Exception) {
            result.error("INTENT_ERROR", e.localizedMessage, null)
        }
    }

    private fun openOverlaySettings(result: MethodChannel.Result) {
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                launchWithFallback(
                    Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION).apply {
                        data = Uri.parse("package:${activity.packageName}")
                    },
                    appDetailsIntent(),
                )
            }
            result.success(true)
        } catch (e: Exception) {
            result.error("INTENT_ERROR", e.localizedMessage, null)
        }
    }

    private fun appDetailsIntent(): Intent =
        Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS).apply {
            data = Uri.parse("package:${activity.packageName}")
        }

    private fun launchWithFallback(primary: Intent, fallback: Intent) {
        primary.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        fallback.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
        try {
            activity.startActivity(primary)
        } catch (_: Exception) {
            activity.startActivity(fallback)
        }
    }
}
