/// Pure-Dart audio math for Ring30.
///
/// Everything in this file is free of Flutter and platform dependencies so it
/// can be unit-tested on any machine:
///
/// * [WaveformAnalyzer.parseWavPcm] — minimal RIFF/WAVE PCM decoder (8/16/24-bit)
/// * [WaveformAnalyzer.computePeaks] — bucket-max waveform envelope
/// * [WaveformAnalyzer.findHighlightStartFromSamples] /
///   [WaveformAnalyzer.findHighlightStartFromPeaks] — windowed RMS
///   "Auto Highlight" search for the loudest, most energetic segment
/// * [WaveformAnalyzer.gainAt] / [WaveformAnalyzer.buildGainEnvelope] — fade
///   in/out + volume boost envelope shared with the native exporters
library;

import 'dart:math' as math;
import 'dart:typed_data';

/// Decoded PCM WAV audio, mixed down to mono floats in `[-1, 1]`.
class WavPcm {
  const WavPcm({
    required this.sampleRate,
    required this.channels,
    required this.bitsPerSample,
    required this.mono,
  });

  final int sampleRate;
  final int channels;
  final int bitsPerSample;

  /// Mono mix-down of every frame (length == number of frames).
  final Float32List mono;

  int get frameCount => mono.length;

  int get durationMs =>
      sampleRate <= 0 ? 0 : (mono.length * 1000 / sampleRate).round();
}

class WaveformAnalyzer {
  WaveformAnalyzer._();

  /// Number of waveform bars the native analyzers return by default.
  static const int defaultPeakCount = 480;

  /// Ring30 never lets a selection be shorter than this.
  static const int minSelectionMs = 1000;

  /// Maximum ringtone length permitted by the editor (seconds).
  static const int maxRingtoneMs = 30000;

  /// Maximum notification sound length permitted by the editor (seconds).
  static const int maxNotificationMs = 5000;

  /// Parses a RIFF/WAVE file containing 8, 16 or 24-bit PCM.
  ///
  /// Throws a [FormatException] when the data is not a PCM WAV file.
  static WavPcm parseWavPcm(Uint8List bytes) {
    if (bytes.length < 44) {
      throw const FormatException('Not a WAV file');
    }
    final data = ByteData.sublistView(bytes);
    String tag(int offset) =>
        String.fromCharCodes(bytes.sublist(offset, offset + 4));

    if (tag(0) != 'RIFF' || tag(8) != 'WAVE') {
      throw const FormatException('Not a RIFF/WAVE file');
    }

    int? audioFormat;
    int? channels;
    int? sampleRate;
    int? bitsPerSample;
    var dataStart = -1;
    var dataLength = 0;

    var offset = 12;
    while (offset + 8 <= bytes.length) {
      final id = tag(offset);
      final size = data.getUint32(offset + 4, Endian.little);
      final body = offset + 8;

      if (id == 'fmt ' && body + 16 <= bytes.length) {
        audioFormat = data.getUint16(body, Endian.little);
        channels = data.getUint16(body + 2, Endian.little);
        sampleRate = data.getUint32(body + 4, Endian.little);
        bitsPerSample = data.getUint16(body + 14, Endian.little);
      } else if (id == 'data') {
        dataStart = body;
        dataLength = size;
        if (dataStart + dataLength > bytes.length) {
          dataLength = bytes.length - dataStart;
        }
        break;
      }
      offset = body + size + (size.isOdd ? 1 : 0);
    }

    if (audioFormat != 1 ||
        channels == null ||
        channels <= 0 ||
        sampleRate == null ||
        sampleRate <= 0 ||
        bitsPerSample == null) {
      throw const FormatException('Unsupported WAV header');
    }
    if (bitsPerSample != 8 && bitsPerSample != 16 && bitsPerSample != 24) {
      throw FormatException('Unsupported bit depth: $bitsPerSample');
    }
    if (dataStart < 0 || dataLength <= 0) {
      throw const FormatException('Missing data chunk');
    }

    final bytesPerSample = bitsPerSample ~/ 8;
    final frameBytes = bytesPerSample * channels;
    final frames = dataLength ~/ frameBytes;
    final mono = Float32List(frames);

    for (var frame = 0; frame < frames; frame++) {
      var sum = 0.0;
      final frameOffset = dataStart + frame * frameBytes;
      for (var channel = 0; channel < channels; channel++) {
        final o = frameOffset + channel * bytesPerSample;
        if (bitsPerSample == 16) {
          sum += data.getInt16(o, Endian.little) / 32768.0;
        } else if (bitsPerSample == 8) {
          sum += (bytes[o] - 128) / 128.0;
        } else {
          // 24-bit little-endian signed
          var value = bytes[o] | (bytes[o + 1] << 8) | (bytes[o + 2] << 16);
          if ((value & 0x800000) != 0) {
            value -= 0x1000000;
          }
          sum += value / 8388608.0;
        }
      }
      mono[frame] = sum / channels;
    }

    return WavPcm(
      sampleRate: sampleRate,
      channels: channels,
      bitsPerSample: bitsPerSample,
      mono: mono,
    );
  }

  /// Builds a normalized (`0..1`) bucket-max envelope with [peakCount] bars.
  static List<double> computePeaks(
    List<double> samples, {
    int peakCount = defaultPeakCount,
  }) {
    if (peakCount <= 0) return const <double>[];
    final peaks = List<double>.filled(peakCount, 0.0);
    final n = samples.length;
    if (n == 0) return peaks;

    for (var i = 0; i < peakCount; i++) {
      final start = (i * n) ~/ peakCount;
      var end = ((i + 1) * n) ~/ peakCount;
      if (end <= start) {
        end = math.min(n, start + 1);
      }
      var peak = 0.0;
      for (var j = start; j < end; j++) {
        final a = samples[j].abs();
        if (a > peak) peak = a;
      }
      peaks[i] = peak;
    }

    var maxPeak = 0.0;
    for (final p in peaks) {
      if (p > maxPeak) maxPeak = p;
    }
    if (maxPeak > 0) {
      for (var i = 0; i < peakCount; i++) {
        peaks[i] = (peaks[i] / maxPeak).clamp(0.0, 1.0).toDouble();
      }
    }
    return peaks;
  }

  /// Finds the start (in ms) of the loudest [windowMs] window in raw samples.
  static int findHighlightStartFromSamples(
    List<double> samples,
    int sampleRate, {
    int windowMs = maxRingtoneMs,
    int hopMs = 250,
  }) {
    if (samples.isEmpty || sampleRate <= 0 || windowMs <= 0) return 0;
    final durationMs = (samples.length * 1000 / sampleRate).round();
    if (durationMs <= windowMs) return 0;

    final hopFrames = (hopMs * sampleRate / 1000).round().clamp(
      1,
      samples.length,
    );
    final hopCount = (samples.length + hopFrames - 1) ~/ hopFrames;
    final hopEnergy = List<double>.filled(hopCount, 0.0);

    for (var h = 0; h < hopCount; h++) {
      final start = h * hopFrames;
      final end = math.min(samples.length, start + hopFrames);
      var sumSquares = 0.0;
      for (var i = start; i < end; i++) {
        sumSquares += samples[i] * samples[i];
      }
      final count = end - start;
      hopEnergy[h] = count == 0 ? 0.0 : math.sqrt(sumSquares / count);
    }

    return _bestWindowStart(
      hopEnergy,
      hopMs: hopMs,
      windowMs: windowMs,
      durationMs: durationMs,
    );
  }

  /// Finds the start (in ms) of the loudest [windowMs] window from a
  /// pre-computed `0..1` peak envelope (what the native analyzers return).
  static int findHighlightStartFromPeaks(
    List<double> peaks,
    int durationMs, {
    int windowMs = maxRingtoneMs,
    int hopMs = 250,
  }) {
    if (peaks.isEmpty || durationMs <= 0 || windowMs <= 0) return 0;
    if (durationMs <= windowMs) return 0;

    final effectiveHop = math.max(1, hopMs);
    final hopCount = math.max(1, (durationMs / effectiveHop).ceil());
    final hopEnergy = List<double>.filled(hopCount, 0.0);

    for (var h = 0; h < hopCount; h++) {
      final t0 = h * effectiveHop;
      final t1 = math.min(durationMs, t0 + effectiveHop);
      final i0 = ((t0 / durationMs) * peaks.length).floor().clamp(
        0,
        peaks.length - 1,
      );
      var i1 = ((t1 / durationMs) * peaks.length).ceil().clamp(1, peaks.length);
      if (i1 <= i0) i1 = math.min(peaks.length, i0 + 1);
      var sumSquares = 0.0;
      var count = 0;
      for (var i = i0; i < i1; i++) {
        final p = peaks[i];
        sumSquares += p * p;
        count++;
      }
      hopEnergy[h] = count == 0 ? 0.0 : math.sqrt(sumSquares / count);
    }

    return _bestWindowStart(
      hopEnergy,
      hopMs: effectiveHop,
      windowMs: windowMs,
      durationMs: durationMs,
    );
  }

  static int _bestWindowStart(
    List<double> hopEnergy, {
    required int hopMs,
    required int windowMs,
    required int durationMs,
  }) {
    if (hopEnergy.isEmpty) return 0;
    final hopsPerWindow = math.max(1, windowMs ~/ hopMs);
    if (hopEnergy.length <= hopsPerWindow) return 0;

    final prefix = List<double>.filled(hopEnergy.length + 1, 0.0);
    for (var i = 0; i < hopEnergy.length; i++) {
      prefix[i + 1] = prefix[i] + hopEnergy[i] * hopEnergy[i];
    }

    var bestScore = -1.0;
    final lastStartHop = hopEnergy.length - hopsPerWindow;
    for (var h = 0; h <= lastStartHop; h++) {
      final end = math.min(hopEnergy.length, h + hopsPerWindow);
      final score = prefix[end] - prefix[h];
      if (score > bestScore) {
        bestScore = score;
      }
    }
    // Silence (or an empty envelope): start at the beginning.
    if (bestScore <= 1e-12) return 0;

    // Several windows can tie for the maximum energy (for example every window
    // that fully contains a chorus). Among the best windows pick the one whose
    // energy is most centred, so the highlight sits in the middle of the clip
    // instead of leaving dead air on one side.
    var bestStartHop = 0;
    var bestBalance = double.infinity;
    for (var h = 0; h <= lastStartHop; h++) {
      final end = math.min(hopEnergy.length, h + hopsPerWindow);
      final score = prefix[end] - prefix[h];
      if (score < bestScore - 1e-9) continue;
      var weighted = 0.0;
      var energy = 0.0;
      for (var k = h; k < end; k++) {
        final e = hopEnergy[k] * hopEnergy[k];
        energy += e;
        weighted += e * (k - h + 0.5);
      }
      if (energy <= 0) continue;
      final centroid = weighted / energy;
      final balance = (centroid - (end - h) / 2).abs();
      if (balance < bestBalance - 1e-12) {
        bestBalance = balance;
        bestStartHop = h;
      }
    }

    var startMs = bestStartHop * hopMs;
    if (startMs + windowMs > durationMs) {
      startMs = math.max(0, durationMs - windowMs);
    }
    return startMs;
  }

  /// Gain factor applied to [frame] of [totalFrames] (matches the native
  /// Swift/Kotlin exporters exactly):
  ///
  /// * linear fade-in over [fadeInSeconds]
  /// * linear fade-out over [fadeOutSeconds] (never overlapping fade-in)
  /// * constant [volumeBoost] multiplier (clamped to `1.0..2.0`)
  static double gainAt({
    required int frame,
    required int totalFrames,
    required int sampleRate,
    double fadeInSeconds = 0,
    double fadeOutSeconds = 0,
    double volumeBoost = 1.0,
  }) {
    if (totalFrames <= 0 || sampleRate <= 0) return 0;
    final boost = volumeBoost.clamp(1.0, 2.0).toDouble();

    var fadeInFrames = (fadeInSeconds.clamp(0.0, 30.0) * sampleRate).round();
    var fadeOutFrames = (fadeOutSeconds.clamp(0.0, 30.0) * sampleRate).round();
    if (fadeInFrames > totalFrames) fadeInFrames = totalFrames;
    if (fadeOutFrames > totalFrames - fadeInFrames) {
      fadeOutFrames = totalFrames - fadeInFrames;
    }

    var gain = boost;
    if (fadeInFrames > 0 && frame < fadeInFrames) {
      gain *= frame / fadeInFrames;
    }
    if (fadeOutFrames > 0 && frame >= totalFrames - fadeOutFrames) {
      gain *= (totalFrames - frame) / fadeOutFrames;
    }
    return gain;
  }

  /// Builds the full per-frame gain envelope (see [gainAt]).
  static Float32List buildGainEnvelope(
    int totalFrames,
    int sampleRate, {
    double fadeInSeconds = 0,
    double fadeOutSeconds = 0,
    double volumeBoost = 1.0,
  }) {
    final envelope = Float32List(totalFrames < 0 ? 0 : totalFrames);
    for (var frame = 0; frame < envelope.length; frame++) {
      envelope[frame] = gainAt(
        frame: frame,
        totalFrames: envelope.length,
        sampleRate: sampleRate,
        fadeInSeconds: fadeInSeconds,
        fadeOutSeconds: fadeOutSeconds,
        volumeBoost: volumeBoost,
      );
    }
    return envelope;
  }
}
