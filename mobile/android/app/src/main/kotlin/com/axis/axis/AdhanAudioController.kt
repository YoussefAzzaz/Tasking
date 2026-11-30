package com.axis.axis

import android.app.NotificationManager
import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.audiofx.LoudnessEnhancer
import android.os.Build
import android.os.Handler
import android.os.Looper
import android.os.PowerManager
import java.io.File

/**
 * Native Android Adhan audio controller that plays directly on USAGE_ALARM,
 * locks STREAM_ALARM at maximum volume throughout playback via a watchdog,
 * ignores audio-focus ducking, and applies a clean LoudnessEnhancer boost.
 */
internal object AdhanAudioController {
    private const val WATCHDOG_INTERVAL_MS = 500L
    private const val MAX_LOOP_DURATION_MS = 120_000L // 2-minute safety cap for looping Fajr alarm
    private const val LOUDNESS_GAIN_MB = 300 // +3.0 dB clean headroom boost
    private val ACTIVE_ADHAN_NOTIFICATION_IDS = intArrayOf(
        1001, 1002, 1003, 1004, 1005, 1006, 8888, 9002, 9991,
    )

    @Volatile
    var isRinging: Boolean = false
        private set

    private val lock = Any()
    private val mainHandler = Handler(Looper.getMainLooper())
    private var mediaPlayer: MediaPlayer? = null
    private var loudnessEnhancer: LoudnessEnhancer? = null
    private var audioManager: AudioManager? = null
    private var previousAlarmVolume: Int? = null
    private var audioFocusRequest: AudioFocusRequest? = null
    private var legacyFocusListener: AudioManager.OnAudioFocusChangeListener? = null
    private var watchdogRunnable: Runnable? = null
    private var autoStopRunnable: Runnable? = null
    private var loopingPlayback: Boolean = false
    private var onCompletionCallback: (() -> Unit)? = null

    /**
     * Immediately raises Android's STREAM_ALARM to maximum volume, remembering
     * the previous level so it can be restored cleanly once the Adhan stops.
     */
    fun enforceMaxAlarmVolume(context: Context) {
        synchronized(lock) {
            val am = audioManager
                ?: (context.applicationContext.getSystemService(Context.AUDIO_SERVICE) as? AudioManager)
                    ?.also { audioManager = it }
                ?: return
            try {
                val maxVol = am.getStreamMaxVolume(AudioManager.STREAM_ALARM)
                val currentVol = am.getStreamVolume(AudioManager.STREAM_ALARM)
                if (previousAlarmVolume == null) {
                    previousAlarmVolume = currentVol
                }
                if (currentVol < maxVol) {
                    am.setStreamVolume(AudioManager.STREAM_ALARM, maxVol, 0)
                }
            } catch (_: SecurityException) {
                // Device DND policy may block programmatic volume changes without access
            } catch (_: Exception) {
            }
        }
    }

    /**
     * Starts native Adhan playback on USAGE_ALARM at maximum volume.
     * Root cause: previously set `mp.isLooping = true` unconditionally and had
     * the 500ms watchdog restart stopped players, causing daytime Adhans to repeat
     * indefinitely and resist stopping. Only loop when explicitly requested (Fajr),
     * enforce a 2-minute safety cap on looping alarms, and notify Dart on completion.
     */
    fun start(
        context: Context,
        soundId: String?,
        localFilePath: String?,
        loop: Boolean = false,
        onCompleted: (() -> Unit)? = null,
    ): Boolean {
        val appContext = context.applicationContext
        synchronized(lock) {
            cancelActiveAdhanNotifications(appContext)
            enforceMaxAlarmVolume(appContext)

            if (isRinging && mediaPlayer?.isPlaying == true) {
                loopingPlayback = loop
                onCompletionCallback = onCompleted
                try {
                    mediaPlayer?.isLooping = loop
                    mediaPlayer?.setVolume(1.0f, 1.0f)
                } catch (_: Exception) {
                }
                startWatchdog(appContext)
                if (loop) {
                    scheduleAutoStop(appContext)
                } else {
                    cancelAutoStop()
                }
                return true
            }

            releasePlayerOnly()
            cancelAutoStop()
            isRinging = true
            loopingPlayback = loop
            onCompletionCallback = onCompleted
            requestExclusiveAlarmFocus(appContext)

            return try {
                val mp = MediaPlayer()
                val attrs = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
                mp.setAudioAttributes(attrs)
                mp.setWakeMode(appContext, PowerManager.PARTIAL_WAKE_LOCK)
                mp.isLooping = loop

                val customFile = localFilePath?.takeIf { it.isNotBlank() }?.let { File(it) }
                if (customFile != null && customFile.exists() && customFile.canRead()) {
                    mp.setDataSource(customFile.absolutePath)
                } else {
                    val resId = resolveRawResource(soundId)
                    val afd = appContext.resources.openRawResourceFd(resId)
                    afd.use {
                        mp.setDataSource(it.fileDescriptor, it.startOffset, it.length)
                    }
                }

                mp.setOnCompletionListener {
                    handlePlaybackFinished(appContext)
                }

                mp.prepare()
                mp.setVolume(1.0f, 1.0f)
                attachLoudnessEnhancer(mp)
                mp.start()
                mediaPlayer = mp
                startWatchdog(appContext)
                if (loop) {
                    scheduleAutoStop(appContext)
                }
                true
            } catch (_: Exception) {
                isRinging = false
                loopingPlayback = false
                onCompletionCallback = null
                cancelAutoStop()
                releasePlayerOnly()
                abandonAudioFocus()
                false
            }
        }
    }

    /**
     * Stops native Adhan playback, cancels the volume watchdog, releases audio
     * focus, clears displayed Adhan notifications so OS ringtones stop immediately,
     * and restores the user's prior STREAM_ALARM volume.
     */
    fun stop(context: Context) {
        val appContext = context.applicationContext
        synchronized(lock) {
            isRinging = false
            loopingPlayback = false
            onCompletionCallback = null
            cancelAutoStop()
            stopWatchdog()
            releasePlayerOnly()
            abandonAudioFocus()
            restorePreviousAlarmVolume(appContext)
            cancelActiveAdhanNotifications(appContext)
        }
    }

    private fun handlePlaybackFinished(appContext: Context) {
        val callback: (() -> Unit)?
        synchronized(lock) {
            if (!isRinging) return
            isRinging = false
            loopingPlayback = false
            callback = onCompletionCallback
            onCompletionCallback = null
            cancelAutoStop()
            stopWatchdog()
            releasePlayerOnly()
            abandonAudioFocus()
            restorePreviousAlarmVolume(appContext)
            cancelActiveAdhanNotifications(appContext)
        }
        if (callback != null) {
            mainHandler.post { callback.invoke() }
        }
    }

    private fun cancelActiveAdhanNotifications(context: Context) {
        val nm = context.getSystemService(Context.NOTIFICATION_SERVICE) as? NotificationManager
            ?: return
        for (id in ACTIVE_ADHAN_NOTIFICATION_IDS) {
            try {
                nm.cancel(id)
            } catch (_: Exception) {
            }
        }
    }

    private fun scheduleAutoStop(appContext: Context) {
        cancelAutoStop()
        val runnable = Runnable {
            handlePlaybackFinished(appContext)
        }
        autoStopRunnable = runnable
        mainHandler.postDelayed(runnable, MAX_LOOP_DURATION_MS)
    }

    private fun cancelAutoStop() {
        autoStopRunnable?.let { mainHandler.removeCallbacks(it) }
        autoStopRunnable = null
    }

    private fun resolveRawResource(soundId: String?): Int {
        return when (soundId?.trim()?.lowercase()) {
            "alafasy" -> R.raw.res_adhan_alafasy
            "madinah" -> R.raw.res_adhan_madinah
            else -> R.raw.res_adhan
        }
    }

    private fun attachLoudnessEnhancer(mp: MediaPlayer) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.KITKAT) return
        try {
            loudnessEnhancer?.release()
            loudnessEnhancer = LoudnessEnhancer(mp.audioSessionId).apply {
                setTargetGain(LOUDNESS_GAIN_MB)
                enabled = true
            }
        } catch (_: Exception) {
            loudnessEnhancer = null
        }
    }

    private fun requestExclusiveAlarmFocus(context: Context) {
        val am = audioManager
            ?: (context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager)
                ?.also { audioManager = it }
            ?: return

        // Root cause: Android AudioService ducks players on transient focus loss
        // (e.g., incoming notifications during daytime prayers). Re-assert full
        // alarm volume immediately instead of allowing ducking while Adhan rings.
        val listener = AudioManager.OnAudioFocusChangeListener { focusChange ->
            if (!isRinging) return@OnAudioFocusChangeListener
            if (focusChange == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK ||
                focusChange == AudioManager.AUDIOFOCUS_LOSS_TRANSIENT ||
                focusChange == AudioManager.AUDIOFOCUS_LOSS
            ) {
                mainHandler.post {
                    synchronized(lock) {
                        if (!isRinging) return@synchronized
                        enforceMaxAlarmVolume(context)
                        try {
                            mediaPlayer?.setVolume(1.0f, 1.0f)
                            if (loopingPlayback && mediaPlayer != null && mediaPlayer?.isPlaying == false) {
                                mediaPlayer?.start()
                            }
                        } catch (_: Exception) {
                        }
                    }
                }
            }
        }
        legacyFocusListener = listener

        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val attrs = AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_ALARM)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
                val req = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_EXCLUSIVE)
                    .setAudioAttributes(attrs)
                    .setAcceptsDelayedFocusGain(false)
                    .setWillPauseWhenDucked(false)
                    .setOnAudioFocusChangeListener(listener, mainHandler)
                    .build()
                audioFocusRequest = req
                am.requestAudioFocus(req)
            } else {
                @Suppress("DEPRECATION")
                am.requestAudioFocus(
                    listener,
                    AudioManager.STREAM_ALARM,
                    AudioManager.AUDIOFOCUS_GAIN_TRANSIENT_EXCLUSIVE,
                )
            }
        } catch (_: Exception) {
        }
    }

    private fun abandonAudioFocus() {
        val am = audioManager ?: return
        try {
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                audioFocusRequest?.let { am.abandonAudioFocusRequest(it) }
                audioFocusRequest = null
            } else {
                @Suppress("DEPRECATION")
                legacyFocusListener?.let { am.abandonAudioFocus(it) }
            }
        } catch (_: Exception) {
        }
        legacyFocusListener = null
    }

    private fun startWatchdog(context: Context) {
        stopWatchdog()
        val runnable = object : Runnable {
            override fun run() {
                synchronized(lock) {
                    if (!isRinging) return
                    enforceMaxAlarmVolume(context)
                    try {
                        mediaPlayer?.setVolume(1.0f, 1.0f)
                        if (loopingPlayback && mediaPlayer != null && mediaPlayer?.isPlaying == false) {
                            mediaPlayer?.start()
                        }
                    } catch (_: Exception) {
                    }
                }
                mainHandler.postDelayed(this, WATCHDOG_INTERVAL_MS)
            }
        }
        watchdogRunnable = runnable
        mainHandler.postDelayed(runnable, WATCHDOG_INTERVAL_MS)
    }

    private fun stopWatchdog() {
        watchdogRunnable?.let { mainHandler.removeCallbacks(it) }
        watchdogRunnable = null
    }

    private fun releasePlayerOnly() {
        try {
            loudnessEnhancer?.release()
        } catch (_: Exception) {
        }
        loudnessEnhancer = null

        val mp = mediaPlayer
        mediaPlayer = null
        if (mp != null) {
            try {
                if (mp.isPlaying) mp.stop()
            } catch (_: Exception) {
            }
            try {
                mp.reset()
                mp.release()
            } catch (_: Exception) {
            }
        }
    }

    private fun restorePreviousAlarmVolume(context: Context) {
        val prev = previousAlarmVolume ?: return
        previousAlarmVolume = null
        val am = audioManager
            ?: (context.getSystemService(Context.AUDIO_SERVICE) as? AudioManager)
            ?: return
        try {
            val maxVol = am.getStreamMaxVolume(AudioManager.STREAM_ALARM)
            am.setStreamVolume(AudioManager.STREAM_ALARM, prev.coerceIn(0, maxVol), 0)
        } catch (_: Exception) {
        }
    }
}
