/// Pure-Dart file name helpers used when naming exported ringtones.
library;

final RegExp _illegalCharacters = RegExp(r'[\\/:*?"<>|\x00-\x1F\x7F]');
final RegExp _whitespace = RegExp(r'\s+');
final RegExp _leadingOrTrailingDots = RegExp(r'^[.\s]+|[.\s]+$');

/// Removes a single trailing extension from [fileName] (`song.mp3` → `song`).
String stripExtension(String fileName) {
  final index = fileName.lastIndexOf('.');
  if (index <= 0) return fileName;
  return fileName.substring(0, index);
}

/// Makes [input] safe to use as a file name on Android, iOS, macOS and Windows.
///
/// Illegal characters are replaced with spaces, whitespace is collapsed, dots
/// at either end are trimmed, the result is limited to [maxLength] runes and
/// an empty result falls back to [fallback].
String sanitizeFileName(
  String input, {
  String fallback = 'ringtone',
  int maxLength = 48,
}) {
  var name = input.replaceAll(_illegalCharacters, ' ');
  name = name.replaceAll(_whitespace, ' ').trim();
  name = name.replaceAll(_leadingOrTrailingDots, '');
  if (name.runes.length > maxLength) {
    name = String.fromCharCodes(name.runes.take(maxLength)).trim();
    name = name.replaceAll(_leadingOrTrailingDots, '');
  }
  if (name.isEmpty) {
    return sanitizeFileName(
      fallback,
      fallback: 'ringtone',
      maxLength: maxLength,
    );
  }
  return name;
}

/// Builds the on-disk file name for a newly exported ringtone.
String buildRingtoneFileName({
  required String displayName,
  required String extension,
  required int timestampMs,
}) {
  final stem = sanitizeFileName(displayName, fallback: 'ringtone');
  final safeExtension = extension
      .replaceAll(RegExp(r'[^a-zA-Z0-9]'), '')
      .toLowerCase();
  final suffix = safeExtension.isEmpty ? '' : '.$safeExtension';
  return '${stem}_$timestampMs$suffix';
}
