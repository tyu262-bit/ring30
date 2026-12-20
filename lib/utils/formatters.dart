/// Pure-Dart formatting helpers shared across Ring30 screens.
library;

/// Formats a millisecond duration as `m:ss` (for example `0:07`, `2:30`).
String formatClock(int milliseconds) {
  final totalSeconds = (milliseconds < 0 ? 0 : milliseconds) ~/ 1000;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  return '$minutes:${seconds.toString().padLeft(2, '0')}';
}

/// Formats a millisecond position as `m:ss.d` (for example `0:12.5`).
String formatClockPrecise(int milliseconds) {
  final safe = milliseconds < 0 ? 0 : milliseconds;
  final totalSeconds = safe ~/ 1000;
  final minutes = totalSeconds ~/ 60;
  final seconds = totalSeconds % 60;
  final tenths = (safe % 1000) ~/ 100;
  return '$minutes:${seconds.toString().padLeft(2, '0')}.$tenths';
}

/// Formats a byte count as `512 B`, `845 KB` or `1.24 MB`.
String formatBytes(int bytes) {
  if (bytes < 0) return '0 B';
  if (bytes < 1024) return '$bytes B';
  final kb = bytes / 1024;
  if (kb < 1024) {
    return '${kb.toStringAsFixed(kb < 10 ? 1 : 0)} KB';
  }
  final mb = kb / 1024;
  return '${mb.toStringAsFixed(mb < 10 ? 2 : 1)} MB';
}

/// Formats a seconds value without trailing `.0` (for example `2`, `1.5`).
String formatSecondsCompact(double seconds) {
  final rounded = (seconds * 100).round() / 100;
  if (rounded == rounded.roundToDouble()) {
    return rounded.round().toString();
  }
  final text = rounded.toStringAsFixed(2);
  return text.replaceFirst(RegExp(r'0+$'), '').replaceFirst(RegExp(r'\.$'), '');
}
