import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:ring30/services/waveform_analyzer.dart';

/// Builds a tiny 16-bit PCM WAV file for parser tests.
Uint8List buildWav(
  List<int> pcm16, {
  int sampleRate = 8000,
  int channels = 1,
  int bitsPerSample = 16,
}) {
  final bytesPerSample = bitsPerSample ~/ 8;
  final dataLength = pcm16.length * bytesPerSample;
  final bytes = Uint8List(44 + dataLength);
  final view = ByteData.sublistView(bytes);

  void writeTag(int offset, String tag) {
    for (var i = 0; i < 4; i++) {
      bytes[offset + i] = tag.codeUnitAt(i);
    }
  }

  writeTag(0, 'RIFF');
  view.setUint32(4, 36 + dataLength, Endian.little);
  writeTag(8, 'WAVE');
  writeTag(12, 'fmt ');
  view.setUint32(16, 16, Endian.little);
  view.setUint16(20, 1, Endian.little); // PCM
  view.setUint16(22, channels, Endian.little);
  view.setUint32(24, sampleRate, Endian.little);
  view.setUint32(28, sampleRate * channels * bytesPerSample, Endian.little);
  view.setUint16(32, channels * bytesPerSample, Endian.little);
  view.setUint16(34, bitsPerSample, Endian.little);
  writeTag(36, 'data');
  view.setUint32(40, dataLength, Endian.little);

  for (var i = 0; i < pcm16.length; i++) {
    if (bitsPerSample == 16) {
      view.setInt16(44 + i * 2, pcm16[i], Endian.little);
    } else if (bitsPerSample == 8) {
      bytes[44 + i] = pcm16[i] & 0xFF;
    }
  }
  return bytes;
}

/// Generates [seconds] of mono samples with a loud sine burst in [from, to).
List<double> buildSamples({
  required int seconds,
  required int sampleRate,
  required double from,
  required double to,
  double silenceAmplitude = 0.02,
  double loudAmplitude = 0.9,
}) {
  final total = seconds * sampleRate;
  final samples = List<double>.filled(total, 0);
  final start = (from * sampleRate).round();
  final end = (to * sampleRate).round();
  for (var i = 0; i < total; i++) {
    final amplitude = (i >= start && i < end)
        ? loudAmplitude
        : silenceAmplitude;
    samples[i] = amplitude * math.sin(2 * math.pi * 440 * i / sampleRate);
  }
  return samples;
}

void main() {
  group('parseWavPcm', () {
    test('parses mono 16-bit PCM and normalizes samples', () {
      final wav = buildWav(<int>[
        0,
        16384,
        -16384,
        32767,
        -32768,
      ], sampleRate: 16000);
      final pcm = WaveformAnalyzer.parseWavPcm(wav);

      expect(pcm.sampleRate, 16000);
      expect(pcm.channels, 1);
      expect(pcm.bitsPerSample, 16);
      expect(pcm.frameCount, 5);
      expect(pcm.mono[0], closeTo(0.0, 1e-4));
      expect(pcm.mono[1], closeTo(0.5, 1e-3));
      expect(pcm.mono[2], closeTo(-0.5, 1e-3));
      expect(pcm.mono[3], closeTo(1.0, 1e-3));
      expect(pcm.mono[4], closeTo(-1.0, 1e-3));
      // 5 frames at 16 kHz is 0.3 ms → rounds to 0 ms.
      expect(pcm.durationMs, 0);
    });

    test('mixes stereo down to mono', () {
      // Interleaved L/R frames: (L=32767, R=-32768) → ~0; (L=16384, R=16384) → 0.5
      final wav = buildWav(
        <int>[32767, -32768, 16384, 16384],
        sampleRate: 8000,
        channels: 2,
      );
      final pcm = WaveformAnalyzer.parseWavPcm(wav);

      expect(pcm.channels, 2);
      expect(pcm.frameCount, 2);
      expect(pcm.mono[0].abs(), lessThan(0.001));
      expect(pcm.mono[1], closeTo(0.5, 1e-3));
    });

    test('supports 8-bit PCM', () {
      final wav = buildWav(
        <int>[128, 255, 0],
        sampleRate: 8000,
        bitsPerSample: 8,
      );
      final pcm = WaveformAnalyzer.parseWavPcm(wav);
      expect(pcm.bitsPerSample, 8);
      expect(pcm.mono[0], closeTo(0.0, 1e-3));
      expect(pcm.mono[1], closeTo(127 / 128, 1e-3));
      expect(pcm.mono[2], closeTo(-1.0, 1e-3));
    });

    test('rejects non-WAV data', () {
      expect(
        () => WaveformAnalyzer.parseWavPcm(
          Uint8List.fromList(List<int>.filled(64, 0)),
        ),
        throwsFormatException,
      );
    });
  });

  group('computePeaks', () {
    test('returns zeros for empty or silent input', () {
      expect(
        WaveformAnalyzer.computePeaks(const <double>[], peakCount: 16),
        everyElement(0.0),
      );
      expect(
        WaveformAnalyzer.computePeaks(
          List<double>.filled(1000, 0),
          peakCount: 16,
        ),
        everyElement(0.0),
      );
    });

    test('normalizes the loudest bucket to 1.0 and keeps requested length', () {
      final samples = List<double>.filled(1000, 0.1);
      // Put a big impulse in the middle.
      samples[500] = 0.8;
      final peaks = WaveformAnalyzer.computePeaks(samples, peakCount: 10);

      expect(peaks.length, 10);
      expect(peaks[5], closeTo(1.0, 1e-9));
      expect(peaks[0], closeTo(0.1 / 0.8, 1e-6));
      expect(peaks.every((p) => p >= 0 && p <= 1), isTrue);
    });
  });

  group('findHighlightStartFromSamples (RMS)', () {
    const sampleRate = 8000;

    test('jumps to the loud section', () {
      // 20 s clip, loud between 12 s and 14 s.
      final samples = buildSamples(
        seconds: 20,
        sampleRate: sampleRate,
        from: 12,
        to: 14,
      );
      final start = WaveformAnalyzer.findHighlightStartFromSamples(
        samples,
        sampleRate,
        windowMs: 1500,
        hopMs: 100,
      );
      // Window must overlap the loud 12–14 s region and start close to it.
      expect(start, greaterThanOrEqualTo(11500));
      expect(start, lessThanOrEqualTo(13000));
      expect(start + 1500, greaterThanOrEqualTo(13000));
    });

    test('returns 0 when the clip is shorter than the window', () {
      final samples = buildSamples(
        seconds: 10,
        sampleRate: sampleRate,
        from: 3,
        to: 5,
      );
      expect(
        WaveformAnalyzer.findHighlightStartFromSamples(
          samples,
          sampleRate,
          windowMs: 30000,
        ),
        0,
      );
    });

    test('returns 0 for silent audio or invalid input', () {
      expect(
        WaveformAnalyzer.findHighlightStartFromSamples(
          List<double>.filled(8000 * 20, 0),
          sampleRate,
          windowMs: 5000,
        ),
        0,
      );
      expect(
        WaveformAnalyzer.findHighlightStartFromSamples(
          const <double>[],
          sampleRate,
        ),
        0,
      );
    });
  });

  group('findHighlightStartFromPeaks', () {
    test('centres a 30 s window on a loud 10 s chorus at 60–70 s', () {
      const durationMs = 120000;
      const peakCount = 480;
      final peaks = List<double>.filled(peakCount, 0.05);
      for (var i = 0; i < peakCount; i++) {
        final ms = i * durationMs / peakCount;
        if (ms >= 60000 && ms < 70000) peaks[i] = 1.0;
      }

      final start = WaveformAnalyzer.findHighlightStartFromPeaks(
        peaks,
        durationMs,
        windowMs: 30000,
        hopMs: 250,
      );
      expect(start, 50000);
    });

    test('clamps to the end when the loud part is at the end of the clip', () {
      const durationMs = 60000;
      final peaks = List<double>.generate(120, (int i) {
        final ms = i * durationMs / 120;
        return ms >= 50000 ? 1.0 : 0.05;
      });
      final start = WaveformAnalyzer.findHighlightStartFromPeaks(
        peaks,
        durationMs,
        windowMs: 30000,
        hopMs: 250,
      );
      expect(start, 30000);
      expect(start + 30000, lessThanOrEqualTo(durationMs));
    });

    test('returns 0 for short clips, empty peaks or silence', () {
      expect(
        WaveformAnalyzer.findHighlightStartFromPeaks(
          List<double>.filled(50, 0.5),
          4000,
          windowMs: 30000,
        ),
        0,
      );
      expect(
        WaveformAnalyzer.findHighlightStartFromPeaks(const <double>[], 60000),
        0,
      );
      expect(
        WaveformAnalyzer.findHighlightStartFromPeaks(
          List<double>.filled(100, 0),
          60000,
        ),
        0,
      );
    });
  });

  group('gain envelope', () {
    const sampleRate = 1000; // 1 frame == 1 ms, keeps the math obvious

    test('constant boost without fades', () {
      expect(
        WaveformAnalyzer.gainAt(
          frame: 500,
          totalFrames: 1000,
          sampleRate: sampleRate,
          volumeBoost: 1.5,
        ),
        1.5,
      );
      // Boost is clamped to 1.0–2.0.
      expect(
        WaveformAnalyzer.gainAt(
          frame: 500,
          totalFrames: 1000,
          sampleRate: sampleRate,
          volumeBoost: 5.0,
        ),
        2.0,
      );
    });

    test('linear fade in and fade out', () {
      double gain(int frame) => WaveformAnalyzer.gainAt(
        frame: frame,
        totalFrames: 5000,
        sampleRate: sampleRate,
        fadeInSeconds: 1,
        fadeOutSeconds: 1,
        volumeBoost: 2,
      );

      expect(gain(0), 0.0);
      expect(gain(250), closeTo(0.5, 1e-9)); // 0.25 * 2
      expect(gain(500), closeTo(1.0, 1e-9)); // 0.5 * 2
      expect(gain(1000), closeTo(2.0, 1e-9)); // fade-in finished
      expect(gain(2500), closeTo(2.0, 1e-9)); // middle
      expect(gain(4000), closeTo(2.0, 1e-9)); // fade-out starts at (5000-1000)
      expect(gain(4500), closeTo(1.0, 1e-9)); // half way out
      expect(gain(4999), closeTo(0.002, 1e-9)); // almost silent
    });

    test('fade-out never overlaps fade-in', () {
      // 1 s clip with 1 s fade-in and 1 s fade-out: fade-out gets no frames.
      final gain = WaveformAnalyzer.gainAt(
        frame: 500,
        totalFrames: 1000,
        sampleRate: sampleRate,
        fadeInSeconds: 1,
        fadeOutSeconds: 1,
      );
      expect(gain, closeTo(0.5, 1e-9));
      expect(
        WaveformAnalyzer.gainAt(
          frame: 999,
          totalFrames: 1000,
          sampleRate: sampleRate,
          fadeInSeconds: 1,
          fadeOutSeconds: 1,
        ),
        closeTo(0.999, 1e-9),
      );
    });

    test('buildGainEnvelope matches gainAt per frame', () {
      final envelope = WaveformAnalyzer.buildGainEnvelope(
        100,
        sampleRate,
        fadeInSeconds: 0.02,
        fadeOutSeconds: 0.03,
        volumeBoost: 1.25,
      );
      expect(envelope.length, 100);
      expect(envelope.first, 0.0);
      for (final frame in <int>[0, 1, 10, 20, 50, 70, 99]) {
        expect(
          envelope[frame],
          closeTo(
            WaveformAnalyzer.gainAt(
              frame: frame,
              totalFrames: 100,
              sampleRate: sampleRate,
              fadeInSeconds: 0.02,
              fadeOutSeconds: 0.03,
              volumeBoost: 1.25,
            ),
            1e-6,
          ),
        );
      }
      expect(
        WaveformAnalyzer.gainAt(
          frame: 50,
          totalFrames: 100,
          sampleRate: sampleRate,
          fadeInSeconds: 0.02,
          fadeOutSeconds: 0.03,
          volumeBoost: 1.25,
        ),
        1.25,
      );
    });
  });
}
