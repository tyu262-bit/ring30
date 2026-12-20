package com.tyu262.ring30

import android.content.ContentUris
import android.content.ContentValues
import android.content.Intent
import android.media.MediaScannerConnection
import android.media.RingtoneManager
import android.net.Uri
import android.os.Build
import android.os.Environment
import android.os.Handler
import android.os.Looper
import android.provider.MediaStore
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.util.concurrent.Executors

/**
 * Hosts the `com.tyu262.ring30/audio` MethodChannel.
 *
 * Heavy audio work (analyze / export) runs on a background executor inside
 * [AudioHelper]. This class adds Android's ringtone plumbing: saving the
 * exported file to `Ringtones/` or `Notifications/` through MediaStore and
 * setting it as the default sound via [RingtoneManager].
 */
class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.tyu262.ring30/audio"
    }

    private val executor = Executors.newSingleThreadExecutor()
    private val mainHandler = Handler(Looper.getMainLooper())

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "analyze" -> {
                        val path = call.argument<String>("path")
                        val peakCount = call.argument<Int>("peakCount") ?: 480
                        if (path == null) {
                            result.error("INVALID_ARGS", "path is required", null)
                            return@setMethodCallHandler
                        }
                        executor.execute {
                            try {
                                val analysis = AudioHelper.analyze(this, path, peakCount)
                                mainHandler.post { result.success(analysis) }
                            } catch (e: Exception) {
                                mainHandler.post {
                                    result.error("ANALYZE_FAILED", e.message ?: "Could not analyze audio", null)
                                }
                            }
                        }
                    }

                    "export" -> {
                        val inputPath = call.argument<String>("inputPath")
                        val outputPath = call.argument<String>("outputPath")
                        val startMs = call.argument<Number>("startMs")?.toLong() ?: 0L
                        val endMs = call.argument<Number>("endMs")?.toLong() ?: 0L
                        val fadeInMs = call.argument<Number>("fadeInMs")?.toLong() ?: 0L
                        val fadeOutMs = call.argument<Number>("fadeOutMs")?.toLong() ?: 0L
                        val volumeBoost = call.argument<Number>("volumeBoost")?.toDouble() ?: 1.0
                        if (inputPath == null || outputPath == null) {
                            result.error("INVALID_ARGS", "inputPath and outputPath are required", null)
                            return@setMethodCallHandler
                        }
                        executor.execute {
                            try {
                                val exported = AudioHelper.export(
                                    this,
                                    inputPath,
                                    outputPath,
                                    startMs,
                                    endMs,
                                    fadeInMs,
                                    fadeOutMs,
                                    volumeBoost,
                                )
                                mainHandler.post { result.success(exported) }
                            } catch (e: Exception) {
                                mainHandler.post {
                                    result.error("EXPORT_FAILED", e.message ?: "Could not export audio", null)
                                }
                            }
                        }
                    }

                    "setAsRingtone" -> handleSet(
                        call.argument<String>("path"),
                        call.argument<String>("name"),
                        notification = false,
                        result = result,
                    )

                    "setAsNotification" -> handleSet(
                        call.argument<String>("path"),
                        call.argument<String>("name"),
                        notification = true,
                        result = result,
                    )

                    "canWriteSettings" -> result.success(Settings.System.canWrite(this))
                    "openWriteSettings" -> result.success(openWriteSettings())
                    else -> result.notImplemented()
                }
            }
    }

    private fun handleSet(
        path: String?,
        name: String?,
        notification: Boolean,
        result: MethodChannel.Result,
    ) {
        if (path == null || name == null) {
            result.error("INVALID_ARGS", "path and name are required", null)
            return
        }
        executor.execute {
            val status = try {
                saveAndApply(path, name, notification)
            } catch (e: Exception) {
                "failed"
            }
            mainHandler.post { result.success(status) }
        }
    }

    /**
     * Copies the exported file into shared storage and makes it the default
     * ringtone / notification sound.
     *
     * Returns `"ok"`, `"need_permission"` (file was saved; the user must allow
     * "Modify system settings") or `"failed"`.
     */
    @Suppress("DEPRECATION")
    private fun saveAndApply(sourcePath: String, displayName: String, notification: Boolean): String {
        val source = File(sourcePath)
        if (!source.exists()) return "failed"

        val folderName =
            if (notification) Environment.DIRECTORY_NOTIFICATIONS else Environment.DIRECTORY_RINGTONES
        val mimeType = "audio/mp4"

        val savedUri: Uri = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            val values = ContentValues().apply {
                put(MediaStore.Audio.Media.DISPLAY_NAME, displayName)
                put(MediaStore.Audio.Media.MIME_TYPE, mimeType)
                put(MediaStore.Audio.Media.RELATIVE_PATH, folderName)
                put(MediaStore.Audio.Media.IS_RINGTONE, !notification)
                put(MediaStore.Audio.Media.IS_NOTIFICATION, notification)
                put(MediaStore.Audio.Media.IS_ALARM, false)
                put(MediaStore.Audio.Media.IS_MUSIC, false)
            }
            val collection = MediaStore.Audio.Media.getContentUri(MediaStore.VOLUME_EXTERNAL_PRIMARY)
            val uri = contentResolver.insert(collection, values) ?: return "failed"
            val out = contentResolver.openOutputStream(uri)
            if (out == null) {
                contentResolver.delete(uri, null, null)
                return "failed"
            }
            try {
                out.use { stream -> source.inputStream().use { input -> input.copyTo(stream) } }
            } catch (e: Exception) {
                contentResolver.delete(uri, null, null)
                return "failed"
            }
            uri
        } else {
            // Android 9 and lower: copy directly into the public folder and
            // ask the MediaScanner to index it.
            val directory = Environment.getExternalStoragePublicDirectory(folderName)
            if (!directory.exists() && !directory.mkdirs()) return "failed"
            val target = File(directory, displayName)
            try {
                source.copyTo(target, overwrite = true)
            } catch (e: Exception) {
                return "failed"
            }
            MediaScannerConnection.scanFile(this, arrayOf(target.absolutePath), arrayOf(mimeType), null)

            val collection = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
            var found: Uri? = null
            contentResolver.query(
                collection,
                arrayOf(MediaStore.Audio.Media._ID),
                "${MediaStore.Audio.Media.DATA} = ?",
                arrayOf(target.absolutePath),
                null,
            )?.use { cursor ->
                if (cursor.moveToFirst()) {
                    found = ContentUris.withAppendedId(collection, cursor.getLong(0))
                }
            }
            found ?: return "failed"
        }

        if (!Settings.System.canWrite(this)) {
            // The tone is safely saved in Ringtones/Notifications; the user
            // just needs to allow "Modify system settings" once.
            return "need_permission"
        }

        val ringtoneType =
            if (notification) RingtoneManager.TYPE_NOTIFICATION else RingtoneManager.TYPE_RINGTONE
        return try {
            RingtoneManager.setActualDefaultRingtoneUri(this, ringtoneType, savedUri)
            "ok"
        } catch (e: Exception) {
            "failed"
        }
    }

    private fun openWriteSettings(): Boolean {
        return try {
            val intent = Intent(
                Settings.ACTION_MANAGE_WRITE_SETTINGS,
                Uri.parse("package:$packageName"),
            )
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (e: Exception) {
            false
        }
    }
}
