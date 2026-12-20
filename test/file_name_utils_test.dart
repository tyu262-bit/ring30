import 'package:flutter_test/flutter_test.dart';
import 'package:ring30/services/file_name_utils.dart';

void main() {
  group('sanitizeFileName', () {
    test('replaces illegal characters and collapses whitespace', () {
      expect(sanitizeFileName('  My/Song: "Best" <1>?  '), 'My Song Best 1');
      expect(sanitizeFileName(r'back\slash|pipe*name'), 'back slash pipe name');
    });

    test('trims dots and spaces at both ends', () {
      expect(sanitizeFileName('...song...'), 'song');
      expect(sanitizeFileName('  . hidden . '), 'hidden');
    });

    test('keeps unicode names intact', () {
      expect(sanitizeFileName('내 벨소리 01'), '내 벨소리 01');
      expect(sanitizeFileName('着信音・テスト'), '着信音・テスト');
      expect(sanitizeFileName('我的铃声'), '我的铃声');
    });

    test('limits length by runes, not by UTF-16 units', () {
      final long = '가' * 80;
      final result = sanitizeFileName(long);
      expect(result.runes.length, 48);
      expect(result, '가' * 48);
    });

    test('falls back when nothing is left', () {
      expect(sanitizeFileName(''), 'ringtone');
      expect(sanitizeFileName('   '), 'ringtone');
      expect(sanitizeFileName('///'), 'ringtone');
      expect(sanitizeFileName('???', fallback: '내 벨소리'), '내 벨소리');
      expect(sanitizeFileName('', fallback: ''), 'ringtone');
    });
  });

  group('stripExtension', () {
    test('removes the last extension only', () {
      expect(stripExtension('song.mp3'), 'song');
      expect(stripExtension('my.cool.song.m4a'), 'my.cool.song');
    });

    test('leaves names without an extension untouched', () {
      expect(stripExtension('song'), 'song');
      expect(stripExtension('.hidden'), '.hidden');
      expect(stripExtension(''), '');
    });
  });

  group('buildRingtoneFileName', () {
    test('builds a safe timestamped file name', () {
      expect(
        buildRingtoneFileName(
          displayName: 'My Ringtone',
          extension: 'M4R',
          timestampMs: 1730000000000,
        ),
        'My Ringtone_1730000000000.m4r',
      );
    });

    test('sanitizes the display name and extension', () {
      expect(
        buildRingtoneFileName(
          displayName: 'a/b:c',
          extension: '.m4a!',
          timestampMs: 42,
        ),
        'a b c_42.m4a',
      );
      expect(
        buildRingtoneFileName(displayName: '', extension: '', timestampMs: 7),
        'ringtone_7',
      );
    });
  });
}
