import 'package:flutter/services.dart';

import '../models/audio_models.dart';
import 'waveform_analyzer.dart';

/// Thrown when the native audio pipeline could not analyze or export a file.
class AudioProcessingException implements Exception {
  const AudioProcessingException(this.message);

  final String message;

  @override
  String toString() => 'AudioProcessingException: $message';
}

/// Bridge to the on-device audio pipeline.
///
/// All heavy lifting happens natively so the app ships without an FFmpeg
/// binary and stays small:
///
/// * **iOS** — `ios/Runner/AudioHelper.swift` (AVFoundation)
/// * **Android** — `android/app/src/main/kotlin/com/tyu262/ring30/AudioHelper.kt`
///   (MediaExtractor + MediaCodec + MediaMuxer)
///
/// Nothing is uploaded anywhere; the channel only touches local file paths.
class AudioProcessor {
  const AudioProcessor({this.channel = _defaultChannel});

  static const String channelName = 'com.tyu262.ring30/audio';
  static const MethodChannel _defaultChannel = MethodChannel(channelName);

  final MethodChannel channel;

  /// Decodes [path] far enough to measure its duration and waveform peaks.
  Future<AudioAnalysis> analyze({
    required String path,
    required String displayName,
    required bool isVideo,
    int peakCount = WaveformAnalyzer.defaultPeakCount,
  }) async {
    try {
      final raw = await channel.invokeMapMethod<String, dynamic>(
        'analyze',
        <String, Object>{'path': path, 'peakCount': peakCount},
      );
      if (raw == null) {
        throw const AudioProcessingException('Empty analyze response');
      }
      final peaks = <double>[];
      final rawPeaks = raw['peaks'];
      if (rawPeaks is List) {
        for (final value in rawPeaks) {
          if (value is num) {
            peaks.add(value.toDouble().clamp(0.0, 1.0).toDouble());
          }
        }
      }
      return AudioAnalysis(
        sourcePath: path,
        displayName: displayName,
        isVideo: isVideo,
        durationMs: (raw['durationMs'] as num?)?.toInt() ?? 0,
        sampleRate: (raw['sampleRate'] as num?)?.toInt() ?? 44100,
        channels: (raw['channels'] as num?)?.toInt() ?? 2,
        peaks: peaks,
      );
    } on PlatformException catch (error) {
      throw AudioProcessingException(error.message ?? error.code);
    } on MissingPluginException {
      throw const AudioProcessingException(
        'Audio processing is not available on this platform',
      );
    }
  }

  /// Trims [ExportRequest.inputPath] to `[startMs, endMs]`, applies fade and
  /// volume boost and writes an AAC (`m4a` / `m4r`) file to
  /// [ExportRequest.outputPath].
  Future<ExportResult> export(ExportRequest request) async {
    try {
      final raw = await channel.invokeMapMethod<String, dynamic>(
        'export',
        request.toChannelArguments(),
      );
      if (raw == null) {
        throw const AudioProcessingException('Empty export response');
      }
      return ExportResult.fromMap(raw, fallbackPath: request.outputPath);
    } on PlatformException catch (error) {
      throw AudioProcessingException(error.message ?? error.code);
    } on MissingPluginException {
      throw const AudioProcessingException(
        'Audio processing is not available on this platform',
      );
    }
  }
}
