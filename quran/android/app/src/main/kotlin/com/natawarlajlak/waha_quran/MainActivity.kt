package com.natawarlajlak.waha_quran

import android.content.Intent
import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.PlaybackParams
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * The app's small bridge to Android: where to keep the saved state,
 * playing one ayah's recitation from a URL, and sharing text.
 * No third-party plugins are used.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var player: MediaPlayer? = null
    private var speed = 1.0f
    private var token = 0

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "waha_quran/native")
        channel = ch
        ch.setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "filesDir" -> result.success(filesDir.absolutePath)
                    "play" -> { play(call.argument<String>("url")!!); result.success(true) }
                    "pause" -> { player?.let { if (it.isPlaying) it.pause() }; result.success(true) }
                    "resume" -> { player?.start(); result.success(true) }
                    "stop" -> { releasePlayer(); result.success(true) }
                    "speed" -> {
                        speed = (call.argument<Double>("value") ?: 1.0).toFloat()
                        applySpeed()
                        result.success(true)
                    }
                    "share" -> {
                        val send = Intent(Intent.ACTION_SEND).apply {
                            type = "text/plain"
                            putExtra(Intent.EXTRA_TEXT, call.argument<String>("text"))
                        }
                        startActivity(Intent.createChooser(send, call.argument<String>("title")))
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            } catch (e: Exception) {
                result.error("native", e.message, null)
            }
        }
    }

    private fun play(url: String) {
        releasePlayer()
        val my = ++token
        val mp = MediaPlayer()
        player = mp
        mp.setAudioAttributes(
            AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                .build()
        )
        mp.setOnPreparedListener {
            if (my == token) { applySpeed(); it.start(); channel?.invokeMethod("audioStarted", null) }
        }
        mp.setOnCompletionListener { if (my == token) channel?.invokeMethod("audioDone", null) }
        mp.setOnErrorListener { _, _, _ ->
            if (my == token) channel?.invokeMethod("audioError", null)
            true
        }
        mp.setDataSource(url)
        mp.prepareAsync()
    }

    private fun applySpeed() {
        val mp = player ?: return
        try {
            val wasPlaying = mp.isPlaying
            mp.playbackParams = PlaybackParams().setSpeed(speed)
            if (!wasPlaying) mp.pause()
        } catch (_: Exception) {
        }
    }

    private fun releasePlayer() {
        token++
        player?.let {
            try { it.stop() } catch (_: Exception) {}
            it.releasePlayer()
        }
        player = null
    }

    override fun onDestroy() {
        releasePlayer()
        super.onDestroy()
    }
}
