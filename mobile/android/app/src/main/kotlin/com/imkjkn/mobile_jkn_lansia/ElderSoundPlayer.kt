package com.imkjkn.mobile_jkn_lansia

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.os.Build
import android.os.VibrationEffect
import android.os.Vibrator
import android.os.VibratorManager
import java.util.concurrent.ConcurrentHashMap
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicInteger
import kotlin.math.PI
import kotlin.math.exp
import kotlin.math.sin

/**
 * Generates warm, presbycusis-friendly chimes (330-880 Hz) via AudioTrack and
 * calibrated Vibrator waveforms so elderly users feel clear Lembut/Kuat feedback.
 */
object ElderSoundPlayer {
    private const val SAMPLE_RATE = 24000

    @Volatile
    private var cachedVibrator: Vibrator? = null

    @Volatile
    private var vibratorResolved = false

    private val pcmCache = ConcurrentHashMap<String, Pair<ShortArray, Long>>()
    private val playGeneration = AtomicInteger(0)
    private val executor = Executors.newSingleThreadExecutor { runnable ->
        Thread(runnable, "ElderSoundWorker").apply { isDaemon = true }
    }

    private data class ToneNote(
        val freqHz: Double,
        val startSec: Double,
        val durationSec: Double,
        val peakGain: Double,
        val decayRate: Double,
    )

    private fun resolveVibrator(context: Context): Vibrator? {
        if (vibratorResolved) return cachedVibrator
        val appContext = context.applicationContext
        val vibrator: Vibrator? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            val manager = appContext.getSystemService(Context.VIBRATOR_MANAGER_SERVICE) as? VibratorManager
            manager?.defaultVibrator
        } else {
            @Suppress("DEPRECATION")
            appContext.getSystemService(Context.VIBRATOR_SERVICE) as? Vibrator
        }
        cachedVibrator = vibrator
        vibratorResolved = true
        return vibrator
    }

    fun vibrate(context: Context, kind: String, strength: String) {
        if (strength == "mati") return
        try {
            val vibrator = resolveVibrator(context)
            if (vibrator == null || !vibrator.hasVibrator()) return

            val isStrong = strength == "kuat"
            val timings: LongArray
            val amplitudes: IntArray
            val singleMs: Long
            val singleAmp: Int

            when (kind) {
                "confirm" -> {
                    timings = if (isStrong) longArrayOf(0, 55, 65, 65) else longArrayOf(0, 22, 45, 28)
                    amplitudes = if (isStrong) intArrayOf(0, 220, 0, 255) else intArrayOf(0, 110, 0, 130)
                    singleMs = if (isStrong) 55L else 22L
                    singleAmp = if (isStrong) 220 else 110
                }
                "warning" -> {
                    timings = if (isStrong) longArrayOf(0, 75, 70, 75) else longArrayOf(0, 35, 55, 35)
                    amplitudes = if (isStrong) intArrayOf(0, 235, 0, 235) else intArrayOf(0, 140, 0, 140)
                    singleMs = if (isStrong) 75L else 35L
                    singleAmp = if (isStrong) 235 else 140
                }
                "queueCall" -> {
                    timings = if (isStrong) longArrayOf(0, 110, 95, 110, 95, 180) else longArrayOf(0, 65, 85, 65, 85, 110)
                    amplitudes = if (isStrong) intArrayOf(0, 255, 0, 255, 0, 255) else intArrayOf(0, 180, 0, 180, 0, 210)
                    singleMs = if (isStrong) 180L else 110L
                    singleAmp = if (isStrong) 255 else 180
                }
                "referralReady" -> {
                    timings = if (isStrong) longArrayOf(0, 60, 70, 85) else longArrayOf(0, 28, 55, 40)
                    amplitudes = if (isStrong) intArrayOf(0, 220, 0, 255) else intArrayOf(0, 130, 0, 160)
                    singleMs = if (isStrong) 70L else 30L
                    singleAmp = if (isStrong) 220 else 130
                }
                else -> {
                    timings = longArrayOf()
                    amplitudes = intArrayOf()
                    singleMs = if (isStrong) 42L else 16L
                    singleAmp = if (isStrong) 200 else 80
                }
            }

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val effect = if (timings.isNotEmpty()) {
                    if (vibrator.hasAmplitudeControl()) {
                        VibrationEffect.createWaveform(timings, amplitudes, -1)
                    } else {
                        VibrationEffect.createWaveform(timings, -1)
                    }
                } else {
                    val amp = if (vibrator.hasAmplitudeControl()) singleAmp else VibrationEffect.DEFAULT_AMPLITUDE
                    VibrationEffect.createOneShot(singleMs, amp)
                }
                vibrator.vibrate(effect)
            } else {
                @Suppress("DEPRECATION")
                if (timings.isNotEmpty()) {
                    vibrator.vibrate(timings, -1)
                } else {
                    vibrator.vibrate(singleMs)
                }
            }
        } catch (_: Throwable) {
            // Ignore vibrator errors on emulators or hardware without vibrator service.
        }
    }

    private fun synthesizeCue(kind: String): Pair<ShortArray, Long> {
        val notes = when (kind) {
            "tap" -> listOf(
                ToneNote(420.0, 0.0, 0.048, 0.16, 48.0),
            )
            "confirm" -> listOf(
                ToneNote(523.25, 0.0, 0.14, 0.24, 16.0),
                ToneNote(659.25, 0.095, 0.20, 0.26, 12.0),
            )
            "warning" -> listOf(
                ToneNote(329.63, 0.0, 0.15, 0.24, 14.0),
                ToneNote(261.63, 0.13, 0.22, 0.24, 11.0),
            )
            "queueCall" -> listOf(
                ToneNote(392.00, 0.0, 0.34, 0.34, 6.5),
                ToneNote(493.88, 0.22, 0.36, 0.34, 6.0),
                ToneNote(587.33, 0.44, 0.48, 0.36, 5.2),
            )
            "referralReady" -> listOf(
                ToneNote(523.25, 0.0, 0.24, 0.26, 9.0),
                ToneNote(659.25, 0.14, 0.26, 0.26, 8.5),
                ToneNote(783.99, 0.28, 0.36, 0.28, 7.0),
            )
            else -> listOf(
                ToneNote(420.0, 0.0, 0.048, 0.16, 48.0),
            )
        }

        val totalSec = notes.maxOf { it.startSec + it.durationSec } + 0.04
        val sampleCount = (totalSec * SAMPLE_RATE).toInt().coerceAtLeast(1)
        val pcm = ShortArray(sampleCount)

        for (i in 0 until sampleCount) {
            val t = i.toDouble() / SAMPLE_RATE
            var mix = 0.0
            for (note in notes) {
                val localT = t - note.startSec
                if (localT < 0.0 || localT > note.durationSec) continue
                val attack = (localT / 0.008).coerceIn(0.0, 1.0)
                val envelope = attack * exp(-note.decayRate * localT)
                val fundamental = sin(2.0 * PI * note.freqHz * localT)
                val warmOvertone = 0.18 * sin(2.0 * PI * (note.freqHz * 2.0) * localT)
                mix += (fundamental + warmOvertone) * envelope * note.peakGain
            }
            val clamped = mix.coerceIn(-0.92, 0.92)
            pcm[i] = (clamped * Short.MAX_VALUE).toInt().toShort()
        }

        val sleepMs = ((totalSec + 0.06) * 1000).toLong()
        return Pair(pcm, sleepMs)
    }

    fun playCue(kind: String) {
        val generation = playGeneration.incrementAndGet()
        val cacheKey = when (kind) {
            "tap", "confirm", "warning", "queueCall", "referralReady" -> kind
            else -> "tap"
        }
        executor.execute {
            if (cacheKey == "tap" && generation != playGeneration.get()) {
                return@execute
            }
            val (pcm, sleepMs) = pcmCache.getOrPut(cacheKey) { synthesizeCue(cacheKey) }
            var track: AudioTrack? = null
            try {
                val byteSize = pcm.size * 2
                track = AudioTrack.Builder()
                    .setAudioAttributes(
                        AudioAttributes.Builder()
                            .setUsage(AudioAttributes.USAGE_ASSISTANCE_SONIFICATION)
                            .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                            .build(),
                    )
                    .setAudioFormat(
                        AudioFormat.Builder()
                            .setSampleRate(SAMPLE_RATE)
                            .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                            .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                            .build(),
                    )
                    .setBufferSizeInBytes(byteSize)
                    .setTransferMode(AudioTrack.MODE_STATIC)
                    .build()

                track.write(pcm, 0, pcm.size)
                track.play()
                Thread.sleep(sleepMs)
                track.stop()
            } catch (_: Throwable) {
                // Ignore audio hardware failures cleanly on emulators/restricted devices.
            } finally {
                try {
                    track?.release()
                } catch (_: Throwable) {
                    // Ignore release errors.
                }
            }
        }
    }
}
