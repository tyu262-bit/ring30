/// Result of analyzing a local audio or video file (duration + waveform).
class AudioAnalysis {
  const AudioAnalysis({
    required this.sourcePath,
    required this.displayName,
    required this.isVideo,
    required this.durationMs,
    required this.sampleRate,
    required this.channels,
    required this.peaks,
  });

  final String sourcePath;
  final String displayName;
  final bool isVideo;
  final int durationMs;
  final int sampleRate;
  final int channels;

  /// Normalized `0..1` peak envelope, or empty when decoding failed.
  final List<double> peaks;

  bool get hasWaveform => peaks.isNotEmpty;
}

/// Parameters handed to the native exporter (`export` method).
class ExportRequest {
  const ExportRequest({
    required this.inputPath,
    required this.outputPath,
    required this.startMs,
    required this.endMs,
    required this.fadeInMs,
    required this.fadeOutMs,
    required this.volumeBoost,
  });

  final String inputPath;
  final String outputPath;
  final int startMs;
  final int endMs;
  final int fadeInMs;
  final int fadeOutMs;

  /// 1.0 (100%) – 2.0 (200%).
  final double volumeBoost;

  Map<String, Object> toChannelArguments() {
    return <String, Object>{
      'inputPath': inputPath,
      'outputPath': outputPath,
      'startMs': startMs,
      'endMs': endMs,
      'fadeInMs': fadeInMs,
      'fadeOutMs': fadeOutMs,
      'volumeBoost': volumeBoost,
    };
  }
}

/// Result returned by the native exporter.
class ExportResult {
  const ExportResult({
    required this.outputPath,
    required this.durationMs,
    required this.sizeBytes,
  });

  final String outputPath;
  final int durationMs;
  final int sizeBytes;

  factory ExportResult.fromMap(
    Map<Object?, Object?> map, {
    required String fallbackPath,
  }) {
    return ExportResult(
      outputPath: map['outputPath'] as String? ?? fallbackPath,
      durationMs: (map['durationMs'] as num?)?.toInt() ?? 0,
      sizeBytes: (map['sizeBytes'] as num?)?.toInt() ?? 0,
    );
  }
}
