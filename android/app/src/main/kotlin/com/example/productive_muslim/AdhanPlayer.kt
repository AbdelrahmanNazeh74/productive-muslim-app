package com.example.productive_muslim

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.net.Uri
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel

/** Plays one adhan at a time, from res/raw or the person's own file, for the page where a voice is chosen. */
class AdhanPlayer(private val context: Context, messenger: BinaryMessenger) {

    private val channel = MethodChannel(messenger, "productive_muslim/adhan_player")
    private val audio = context.getSystemService(Context.AUDIO_SERVICE) as AudioManager
    private val attributes = AudioAttributes.Builder()
        .setUsage(AudioAttributes.USAGE_MEDIA)
        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
        .build()
    private val onFocusChange = AudioManager.OnAudioFocusChangeListener { change ->
        if (change < 0) stop()
    }
    private var focus: AudioFocusRequest? = null
    private var player: MediaPlayer? = null

    init {
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "play" -> if (play(call.arguments as? String)) {
                    result.success(null)
                } else {
                    result.error("unplayable", "No such recording", null)
                }
                "stop" -> {
                    release()
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun play(name: String?): Boolean {
        release()
        val session = audio.generateAudioSessionId()
        val next = when {
            name == null -> null
            name.startsWith("content://media/") ->
                MediaPlayer.create(context, Uri.parse(name), null, attributes, session)
            name.startsWith("adhan_") -> {
                val id = context.resources.getIdentifier(name, "raw", context.packageName)
                if (id == 0) null else MediaPlayer.create(context, id, attributes, session)
            }
            else -> null
        } ?: return false
        requestFocus()
        next.setOnCompletionListener { stop() }
        next.start()
        player = next
        return true
    }

    /** Stops for a reason that Flutter doesn't know about yet. */
    fun stop() {
        if (player == null) return
        release()
        channel.invokeMethod("stopped", null)
    }

    private fun release() {
        player?.release()
        player = null
        abandonFocus()
    }

    private fun requestFocus() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN_TRANSIENT)
                .setAudioAttributes(attributes)
                .setOnAudioFocusChangeListener(onFocusChange)
                .build()
                .also { audio.requestAudioFocus(it) }
        } else {
            @Suppress("DEPRECATION")
            audio.requestAudioFocus(
                onFocusChange,
                AudioManager.STREAM_MUSIC,
                AudioManager.AUDIOFOCUS_GAIN_TRANSIENT
            )
        }
    }

    private fun abandonFocus() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focus?.let { audio.abandonAudioFocusRequest(it) }
            focus = null
        } else {
            @Suppress("DEPRECATION")
            audio.abandonAudioFocus(onFocusChange)
        }
    }
}
