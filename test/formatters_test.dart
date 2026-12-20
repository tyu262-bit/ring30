import 'package:flutter_test/flutter_test.dart';
import 'package:ring30/utils/formatters.dart';

void main() {
  group('formatClock', () {
    test('formats durations as m:ss', () {
      expect(formatClock(0), '0:00');
      expect(formatClock(7500), '0:07');
      expect(formatClock(30000), '0:30');
      expect(formatClock(150000), '2:30');
      expect(formatClock(600000), '10:00');
    });

    test('clamps negative values to zero', () {
      expect(formatClock(-500), '0:00');
    });
  });

  group('formatClockPrecise', () {
    test('formats positions with tenths', () {
      expect(formatClockPrecise(0), '0:00.0');
      expect(formatClockPrecise(12500), '0:12.5');
      expect(formatClockPrecise(99999), '1:39.9');
    });
  });

  group('formatBytes', () {
    test('uses B, KB and MB', () {
      expect(formatBytes(0), '0 B');
      expect(formatBytes(512), '512 B');
      expect(formatBytes(1024), '1.0 KB');
      expect(formatBytes(512 * 1024), '512 KB');
      expect(formatBytes(1024 * 1024), '1.00 MB');
      expect(formatBytes((12.5 * 1024 * 1024).round()), '12.5 MB');
    });
  });

  group('formatSecondsCompact', () {
    test('drops trailing zeros', () {
      expect(formatSecondsCompact(2.0), '2');
      expect(formatSecondsCompact(1.5), '1.5');
      expect(formatSecondsCompact(0.25), '0.25');
      expect(formatSecondsCompact(0.0), '0');
      expect(formatSecondsCompact(3.0), '3');
    });
  });
}
