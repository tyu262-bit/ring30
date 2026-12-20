package com.tyu262.ring30

import android.content.Context
import android.media.MediaCodec
import android.media.MediaCodecInfo
import android.media.MediaExtractor
import android.media.MediaFormat
import android.media.MediaMetadataRetriever
import android.media.MediaMuxer
import android.net.Uri
import java.io.ByteArrayOutputStream
import java.io.File
import java.nio.ByteBuffer
import java.nio.ByteOrder
import kotlin.math.abs
import kotlin.math.ceil
import kotlin.math.floor
import kotlin.math.max
import kotlin.math.min
import kotlin.math.roundToInt

/**
 * On-device audio pipeline for Ring30 (Android).
 *
 * Uses only platform APIs — no FFmpeg, no network, no bundled binaries:
 *
 *  * [MediaExtractor] + [MediaCodec] decode any supported audio or video
 *    container (MP3, M4A/AAC, WAV, FLAC, OGG, MP4, MOV, MKV, …) to PCM 16-bit.
 *  * [analyze] derives the duration and a normalized waveform envelope.
 *  * [export] trims the selection, applies fade in/out + volume boost and
 *    encodes AAC-LC in an MP4 container (`m4a`/`m4r`).
 *  * [MediaMuxer] writes the encoded stream.
 */
object AudioHelper {
    private const val TIMEOUT_US = 10_000L
    private const val DEFAULT_PEAK_COUNT = 480
    private const val MAX_EXPORT_MS = 30_000L
    private const val AAC_BIT_RATE = 128_000

    private class DecodedPcm(
        val sampleRate: Int,
        val channelCount: Int,
        val pcm: ByteArray,
    ) {
        val bytesPerFrame: Int get() = channelCount * 2
        val frameCount: Int get() = if (bytesPerFrame > 0) pcm.size / bytesPerFrame else 0
    }

    // ---------------------------------------------------------------------
    // analyze
    // ---------------------------------------------------------------------

    fun analyze(context: Context, path: String, peakCount: Int): Map<String, Any> {
        var durationMs = readDurationMs(context, path)
        var sampleRate = 44100
        var channels = 2
        val peaks = ArrayList<Double>()

        try {
            val decoded = decodeToPcm(context, path, 0L, null)
            sampleRate = decoded.sampleRate
            channels = decoded.channelCount
            if (durationMs <= 0L && sampleRate > 0) {
                durationMs = decoded.frameCount * 1000L / sampleRate
            }
            val count = if (peakCount > 0) peakCount else DEFAULT_PEAK_COUNT
            peaks.addAll(computePeaks(decoded, count))
        } catch (_: Exception) {
            // Waveform extraction can fail for unusual containers. The editor
            // falls back to a placeholder waveform and trimming still works.
        }

        if (durationMs <= 0L) {
            throw IllegalStateException("This file has no readable audio")
        }
        return mapOf(
            "durationMs" to durationMs,
            "sampleRate" to sampleRate,
            "channels" to channels,
            "peaks" to peaks,
        )
    }

    private fun readDurationMs(context: Context, path: String): Long {
        val retriever = MediaMetadataRetriever()
        return try {
            if (path.startsWith("content://")) {
                retriever.setDataSource(context, Uri.parse(path))
            } else {
                retriever.setDataSource(path)
            }
            retriever.extractMetadata(MediaMetadataRetriever.METADATA_KEY_DURATION)
                ?.toLongOrNull() ?: -1L
        } catch (_: Exception) {
            -1L
        } finally {
            try {
                retriever.release()
            } catch (_: Exception) {
            }
        }
    }

    private fun computePeaks(decoded: DecodedPcm, peakCount: Int): List<Double> {
        val count = peakCount.coerceIn(8, 4096)
        val peaks = DoubleArray(count)
        val frames = decoded.frameCount
        val channels = decoded.channelCount
        if (frames <= 0 || channels <= 0) return peaks.toList()

        val buffer = ByteBuffer.wrap(decoded.pcm).order(ByteOrder.LITTLE_ENDIAN)
        val bytesPerFrame = decoded.bytesPerFrame
        for (i in 0 until count) {
            val startFrame = (i.toLong() * frames / count).toInt()
            var endFrame = ((i + 1).toLong() * frames / count).toInt()
            if (endFrame <= startFrame) endFrame = min(frames, startFrame + 1)
            var peak = 0
            for (frame in startFrame until endFrame) {
                val base = frame * bytesPerFrame
                var mixed = 0
                for (c in 0 until channels) {
                    mixed += abs(buffer.getShort(base + c * 2).toInt())
                }
                mixed /= channels
                if (mixed > peak) peak = mixed
            }
            peaks[i] = peak / 32768.0
        }

        var maxPeak = 0.0
        for (p in peaks) {
            if (p > maxPeak) maxPeak = p
        }
        if (maxPeak > 0) {
            for (i in peaks.indices) {
                peaks[i] = (peaks[i] / maxPeak).coerceIn(0.0, 1.0)
            }
        }
        return peaks.toList()
    }

    // ---------------------------------------------------------------------
    // export
    // ---------------------------------------------------------------------

    fun export(
        context: Context,
        inputPath: String,
        outputPath: String,
        startMs: Long,
        endMs: Long,
        fadeInMs: Long,
        fadeOutMs: Long,
        volumeBoost: Double,
    ): Map<String, Any> {
        val startUs = startMs.coerceAtLeast(0L) * 1000L
        var endUs = endMs.coerceAtLeast(0L) * 1000L
        if (endUs <= startUs) throw IllegalArgumentException("Invalid selection")
        val maxSpanUs = MAX_EXPORT_MS * 1000L
        if (endUs - startUs > maxSpanUs) endUs = startUs + maxSpanUs

        val decoded = decodeToPcm(context, inputPath, startUs, endUs)
        applyEnvelope(decoded, fadeInMs, fadeOutMs, volumeBoost)

        val outputFile = File(outputPath)
        outputFile.parentFile?.mkdirs()
        if (outputFile.exists()) outputFile.delete()

        encodeAac(decoded, outputPath)

        val durationMs = if (decoded.sampleRate > 0) {
            decoded.frameCount * 1000L / decoded.sampleRate
        } else {
            0L
        }
        return mapOf(
            "outputPath" to outputPath,
            "durationMs" to durationMs,
            "sizeBytes" to outputFile.length(),
        )
    }

    /**
     * Decodes the audio track of [path] to PCM 16-bit, trimmed to
     * `[startUs, endUs)`. Works for both audio files and videos (audio track).
     */
    private fun decodeToPcm(
        context: Context,
        path: String,
        startUs: Long?,
        endUs: Long?,
    ): DecodedPcm {
        val extractor = MediaExtractor()
        var decoder: MediaCodec? = null
        try {
            if (path.startsWith("content://")) {
                extractor.setDataSource(context, Uri.parse(path), null)
            } else {
                extractor.setDataSource(path)
            }

            var audioTrack = -1
            var inputFormat: MediaFormat? = null
            for (i in 0 until extractor.trackCount) {
                val format = extractor.getTrackFormat(i)
                val mime = format.getString(MediaFormat.KEY_MIME) ?: continue
                if (mime.startsWith("audio/")) {
                    audioTrack = i
                    inputFormat = format
                    break
                }
            }
            if (audioTrack < 0 || inputFormat == null) {
                throw IllegalStateException("No audio track was found in this file")
            }
            extractor.selectTrack(audioTrack)
            if (startUs != null && startUs > 0L) {
                extractor.seekTo(startUs, MediaExtractor.SEEK_TO_PREVIOUS_SYNC)
            }

            val mime = inputFormat.getString(MediaFormat.KEY_MIME)!!
            val codec = MediaCodec.createDecoderByType(mime)
            decoder = codec
            codec.configure(inputFormat, null, null, 0)
            codec.start()

            var sampleRate = inputFormat.intOr(MediaFormat.KEY_SAMPLE_RATE, 44100)
            var channels = inputFormat.intOr(MediaFormat.KEY_CHANNEL_COUNT, 2)
            val out = ByteArrayOutputStream()
            val info = MediaCodec.BufferInfo()
            var inputDone = false
            var outputDone = false
            var lastPtsUs = 0L

            while (!outputDone) {
                if (!inputDone) {
                    val inIndex = codec.dequeueInputBuffer(TIMEOUT_US)
                    if (inIndex >= 0) {
                        val inputBuffer = codec.getInputBuffer(inIndex)
                        if (inputBuffer == null) {
                            codec.queueInputBuffer(inIndex, 0, 0, lastPtsUs, 0)
                        } else {
                            val size = extractor.readSampleData(inputBuffer, 0)
                            val ptsUs = extractor.sampleTime
                            if (size < 0 || (endUs != null && ptsUs > endUs)) {
                                codec.queueInputBuffer(
                                    inIndex,
                                    0,
                                    0,
                                    if (ptsUs > 0L) ptsUs else lastPtsUs,
                                    MediaCodec.BUFFER_FLAG_END_OF_STREAM,
                                )
                                inputDone = true
                            } else {
                                codec.queueInputBuffer(inIndex, 0, size, ptsUs, 0)
                                lastPtsUs = ptsUs
                                extractor.advance()
                            }
                        }
                    }
                }

                val outIndex = codec.dequeueOutputBuffer(info, TIMEOUT_US)
                when {
                    outIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                        val outputFormat = codec.outputFormat
                        sampleRate = outputFormat.intOr(MediaFormat.KEY_SAMPLE_RATE, sampleRate)
                        channels = outputFormat.intOr(MediaFormat.KEY_CHANNEL_COUNT, channels)
                    }

                    outIndex >= 0 -> {
                        if (info.size > 0) {
                            val outputBuffer = codec.getOutputBuffer(outIndex)
                            if (outputBuffer != null) {
                                val bytes = ByteArray(info.size)
                                outputBuffer.position(info.offset)
                                outputBuffer.get(bytes, 0, info.size)
                                appendTrimmed(
                                    out, bytes, info.presentationTimeUs,
                                    sampleRate, channels, startUs, endUs,
                                )
                            }
                        }
                        codec.releaseOutputBuffer(outIndex, false)
                        if ((info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
                            outputDone = true
                        }
                    }
                }
            }

            val pcm = out.toByteArray()
            if (pcm.isEmpty()) throw IllegalStateException("Decoded audio is empty")
            return DecodedPcm(sampleRate, channels, pcm)
        } finally {
            try {
                decoder?.stop()
            } catch (_: Exception) {
            }
            try {
                decoder?.release()
            } catch (_: Exception) {
            }
            try {
                extractor.release()
            } catch (_: Exception) {
            }
        }
    }

    /** Keeps only the frames of [bytes] that fall inside `[startUs, endUs)`. */
    private fun appendTrimmed(
        out: ByteArrayOutputStream,
        bytes: ByteArray,
        ptsUs: Long,
        sampleRate: Int,
        channels: Int,
        startUs: Long?,
        endUs: Long?,
    ) {
        val bytesPerFrame = channels * 2
        if (bytesPerFrame <= 0 || sampleRate <= 0) return
        val frames = bytes.size / bytesPerFrame
        if (frames <= 0) return

        val bufferStartUs = ptsUs.toDouble()
        val bufferEndUs = bufferStartUs + frames * 1_000_000.0 / sampleRate
        var fromFrame = 0
        var toFrame = frames
        if (startUs != null && bufferStartUs < startUs) {
            fromFrame = ceil((startUs - bufferStartUs) * sampleRate / 1_000_000.0)
                .toInt().coerceIn(0, frames)
        }
        if (endUs != null && bufferEndUs > endUs) {
            toFrame = floor((endUs - bufferStartUs) * sampleRate / 1_000_000.0)
                .toInt().coerceIn(0, frames)
        }
        if (toFrame > fromFrame) {
            out.write(bytes, fromFrame * bytesPerFrame, (toFrame - fromFrame) * bytesPerFrame)
        }
    }

    /**
     * Applies fade-in, fade-out and volume boost in place. Same math as
     * `WaveformAnalyzer.gainAt` in Dart and the Swift exporter.
     */
    private fun applyEnvelope(
        decoded: DecodedPcm,
        fadeInMs: Long,
        fadeOutMs: Long,
        volumeBoost: Double,
    ) {
        val frames = decoded.frameCount
        val sampleRate = decoded.sampleRate
        val channels = decoded.channelCount
        if (frames <= 0 || sampleRate <= 0 || channels <= 0) return

        val boost = volumeBoost.coerceIn(1.0, 2.0)
        var fadeInFrames = (fadeInMs.coerceAtLeast(0L) * sampleRate / 1000L).toInt().coerceAtMost(frames)
        var fadeOutFrames = (fadeOutMs.coerceAtLeast(0L) * sampleRate / 1000L).toInt()
        if (fadeOutFrames > frames - fadeInFrames) fadeOutFrames = frames - fadeInFrames
        if (boost == 1.0 && fadeInFrames <= 0 && fadeOutFrames <= 0) return

        val shorts = ShortArray(frames * channels)
        ByteBuffer.wrap(decoded.pcm).order(ByteOrder.LITTLE_ENDIAN).asShortBuffer().get(shorts)

        for (frame in 0 until frames) {
            var gain = boost
            if (fadeInFrames > 0 && frame < fadeInFrames) {
                gain *= frame.toDouble() / fadeInFrames
            }
            if (fadeOutFrames > 0 && frame >= frames - fadeOutFrames) {
                gain *= (frames - frame).toDouble() / fadeOutFrames
            }
            if (gain == 1.0) continue
            val base = frame * channels
            for (c in 0 until channels) {
                val value = (shorts[base + c] * gain).roundToInt().coerceIn(-32768, 32767)
                shorts[base + c] = value.toShort()
            }
        }
        ByteBuffer.wrap(decoded.pcm).order(ByteOrder.LITTLE_ENDIAN).asShortBuffer().put(shorts)
    }

    /** Encodes PCM 16-bit to AAC-LC in an MP4 container using [MediaMuxer]. */
    private fun encodeAac(decoded: DecodedPcm, outputPath: String) {
        val mime = MediaFormat.MIMETYPE_AUDIO_AAC
        val sampleRate = decoded.sampleRate
        val channels = decoded.channelCount
        val format = MediaFormat.createAudioFormat(mime, sampleRate, channels).apply {
            setInteger(MediaFormat.KEY_AAC_PROFILE, MediaCodecInfo.CodecProfileLevel.AACObjectLC)
            setInteger(MediaFormat.KEY_BIT_RATE, AAC_BIT_RATE)
            setInteger(MediaFormat.KEY_MAX_INPUT_SIZE, 16384)
        }

        val encoder = MediaCodec.createEncoderByType(mime)
        val muxer = MediaMuxer(outputPath, MediaMuxer.OutputFormat.MUXER_OUTPUT_MPEG_4)
        var muxerStarted = false
        try {
            encoder.configure(format, null, null, MediaCodec.CONFIGURE_FLAG_ENCODE)
            encoder.start()

            val pcm = decoded.pcm
            val bytesPerFrame = decoded.bytesPerFrame
            val totalFrames = decoded.frameCount
            var frameOffset = 0
            var inputDone = false
            var outputDone = false
            var trackIndex = -1
            val info = MediaCodec.BufferInfo()

            while (!outputDone) {
                if (!inputDone) {
                    val inIndex = encoder.dequeueInputBuffer(TIMEOUT_US)
                    if (inIndex >= 0) {
                        val inputBuffer = encoder.getInputBuffer(inIndex)
                        if (inputBuffer == null) {
                            encoder.queueInputBuffer(inIndex, 0, 0, 0, 0)
                        } else {
                            inputBuffer.clear()
                            val remainingFrames = totalFrames - frameOffset
                            val ptsUs = frameOffset * 1_000_000L / sampleRate
                            if (remainingFrames <= 0) {
                                encoder.queueInputBuffer(
                                    inIndex, 0, 0, ptsUs, MediaCodec.BUFFER_FLAG_END_OF_STREAM,
                                )
                                inputDone = true
                            } else {
                                val maxFrames = inputBuffer.capacity() / bytesPerFrame
                                val chunkFrames = min(remainingFrames, max(1, maxFrames))
                                val chunkBytes = chunkFrames * bytesPerFrame
                                inputBuffer.put(pcm, frameOffset * bytesPerFrame, chunkBytes)
                                encoder.queueInputBuffer(inIndex, 0, chunkBytes, ptsUs, 0)
                                frameOffset += chunkFrames
                            }
                        }
                    }
                }

                val outIndex = encoder.dequeueOutputBuffer(info, TIMEOUT_US)
                when {
                    outIndex == MediaCodec.INFO_OUTPUT_FORMAT_CHANGED -> {
                        if (!muxerStarted) {
                            trackIndex = muxer.addTrack(encoder.outputFormat)
                            muxer.start()
                            muxerStarted = true
                        }
                    }

                    outIndex >= 0 -> {
                        val outputBuffer = encoder.getOutputBuffer(outIndex)
                        if (outputBuffer != null) {
                            if ((info.flags and MediaCodec.BUFFER_FLAG_CODEC_CONFIG) != 0) {
                                // Codec config is carried in the muxer's track format.
                                info.size = 0
                            }
                            if (info.size > 0 && muxerStarted && trackIndex >= 0) {
                                outputBuffer.position(info.offset)
                                outputBuffer.limit(info.offset + info.size)
                                muxer.writeSampleData(trackIndex, outputBuffer, info)
                            }
                        }
                        encoder.releaseOutputBuffer(outIndex, false)
                        if ((info.flags and MediaCodec.BUFFER_FLAG_END_OF_STREAM) != 0) {
                            outputDone = true
                        }
                    }
                }
            }
        } finally {
            try {
                encoder.stop()
            } catch (_: Exception) {
            }
            try {
                encoder.release()
            } catch (_: Exception) {
            }
            if (muxerStarted) {
                try {
                    muxer.stop()
                } catch (_: Exception) {
                }
            }
            try {
                muxer.release()
            } catch (_: Exception) {
            }
        }
    }

    private fun MediaFormat.intOr(key: String, fallback: Int): Int {
        return if (containsKey(key)) {
            try {
                getInteger(key)
            } catch (_: Exception) {
                fallback
            }
        } else {
            fallback
        }
    }
}
