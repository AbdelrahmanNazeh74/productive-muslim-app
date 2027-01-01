package com.example.productive_muslim

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.ContentValues
import android.content.Intent
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import android.provider.OpenableColumns
import android.webkit.MimeTypeMap
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import kotlin.concurrent.thread

/**
 * Lets the person use an adhan file of their own.
 *
 * A notification's sound is played by Android, not by the app, and it has to
 * work while the app is closed and after a restart. So the file is copied to
 * the phone's list of notification sounds, where Android can always read it.
 */
class OwnAdhan(private val activity: Activity, messenger: BinaryMessenger) {

    private val resolver = activity.applicationContext.contentResolver
    private var picking: MethodChannel.Result? = null

    init {
        MethodChannel(messenger, "productive_muslim/own_adhan")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSupported" ->
                        result.success(Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q)
                    "pick" -> pick(result)
                    "exists" -> result.success(exists(call.arguments as String))
                    "delete" -> {
                        delete(call.arguments as String)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun pick(result: MethodChannel.Result) {
        picking?.success(null)
        picking = result
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT)
            .addCategory(Intent.CATEGORY_OPENABLE)
            .setType("audio/*")
            .putExtra(Intent.EXTRA_MIME_TYPES, arrayOf("audio/*", "application/ogg"))
        try {
            activity.startActivityForResult(intent, REQUEST)
        } catch (e: ActivityNotFoundException) {
            picking = null
            result.error("no_picker", "No file picker", null)
        }
    }

    /** Returns true when the result was for this class. */
    fun onActivityResult(request: Int, resultCode: Int, data: Intent?): Boolean {
        if (request != REQUEST) return false
        val result = picking ?: return true
        picking = null
        val source = data?.data
        if (resultCode != Activity.RESULT_OK || source == null ||
            Build.VERSION.SDK_INT < Build.VERSION_CODES.Q
        ) {
            result.success(null)
            return true
        }
        thread {
            val copied = runCatching { copy(source) }
            activity.runOnUiThread {
                copied.fold(
                    { result.success(it) },
                    { result.error("unusable", "Can't use this file", null) }
                )
            }
        }
        return true
    }

    @RequiresApi(Build.VERSION_CODES.Q)
    private fun copy(source: Uri): Map<String, Any> {
        val seconds = MediaMetadataRetriever().run {
            try {
                setDataSource(activity.applicationContext, source)
                require(extractMetadata(MediaMetadataRetriever.METADATA_KEY_HAS_AUDIO) != null)
                extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)!!.toLong() / 1000
            } finally {
                release()
            }
        }
        require(seconds in 1..MAX_SECONDS)

        val name = displayName(source)
        val mime = requireNotNull(resolver.getType(source))
        val extension = MimeTypeMap.getSingleton().getExtensionFromMimeType(mime)
            ?: name.substringAfterLast('.')
        val collection =
            MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
        val values = ContentValues().apply {
            put(MediaStore.Audio.Media.DISPLAY_NAME,
                "adhan-${System.currentTimeMillis()}.$extension")
            put(MediaStore.Audio.Media.MIME_TYPE, mime)
            put(MediaStore.Audio.Media.RELATIVE_PATH,
                "${Environment.DIRECTORY_NOTIFICATIONS}/Productive Muslim")
            put(MediaStore.Audio.Media.IS_NOTIFICATION, 1)
            put(MediaStore.Audio.Media.IS_PENDING, 1)
        }
        val target = requireNotNull(resolver.insert(collection, values))
        try {
            requireNotNull(resolver.openInputStream(source)).use { from ->
                requireNotNull(resolver.openOutputStream(target)).use { to ->
                    val buffer = ByteArray(64 * 1024)
                    var total = 0L
                    while (true) {
                        val read = from.read(buffer)
                        if (read < 0) break
                        total += read
                        require(total <= MAX_BYTES)
                        to.write(buffer, 0, read)
                    }
                }
            }
            resolver.update(
                target,
                ContentValues().apply { put(MediaStore.Audio.Media.IS_PENDING, 0) },
                null, null
            )
        } catch (e: Exception) {
            resolver.delete(target, null, null)
            throw e
        }
        return mapOf(
            "uri" to target.toString(),
            "name" to name.substringBeforeLast('.'),
            "seconds" to seconds.toInt()
        )
    }

    private fun displayName(source: Uri): String =
        resolver.query(source, arrayOf(OpenableColumns.DISPLAY_NAME), null, null, null)
            ?.use { if (it.moveToFirst()) it.getString(0) else null }
            ?: "adhan"

    private fun exists(uri: String): Boolean = runCatching {
        resolver.openAssetFileDescriptor(Uri.parse(uri), "r")!!.close()
    }.isSuccess

    private fun delete(uri: String) {
        // Only what this app added can be deleted this way.
        runCatching { resolver.delete(Uri.parse(uri), null, null) }
    }

    private companion object {
        const val REQUEST = 7301
        const val MAX_SECONDS = 600L
        const val MAX_BYTES = 30L * 1024 * 1024
    }
}
