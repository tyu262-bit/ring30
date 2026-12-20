import 'package:flutter_test/flutter_test.dart';
import 'package:ring30/models/app_settings.dart';
import 'package:ring30/models/audio_models.dart';
import 'package:ring30/models/ringtone_item.dart';
import 'package:ring30/models/ringtone_mode.dart';

void main() {
  group('RingtoneMode', () {
    test('exposes the duration caps', () {
      expect(RingtoneMode.ringtone.maxDurationMs, 30000);
      expect(RingtoneMode.notification.maxDurationMs, 5000);
    });

    test('parses persisted names and falls back to ringtone', () {
      expect(RingtoneMode.fromName('notification'), RingtoneMode.notification);
      expect(RingtoneMode.fromName('ringtone'), RingtoneMode.ringtone);
      expect(RingtoneMode.fromName('unknown'), RingtoneMode.ringtone);
      expect(RingtoneMode.fromName(null), RingtoneMode.ringtone);
    });
  });

  group('RingtoneItem', () {
    final item = RingtoneItem(
      id: 'rt_1',
      name: 'My chorus',
      filePath: '/docs/Ring30/ringtones/My chorus_1.m4r',
      durationMs: 29500,
      sizeBytes: 471859,
      format: 'm4r',
      mode: RingtoneMode.ringtone,
      createdAt: DateTime(2026, 12, 20, 21, 30),
    );

    test('round-trips through JSON', () {
      final restored = RingtoneItem.fromJson(item.toJson());

      expect(restored.id, item.id);
      expect(restored.name, item.name);
      expect(restored.filePath, item.filePath);
      expect(restored.durationMs, item.durationMs);
      expect(restored.sizeBytes, item.sizeBytes);
      expect(restored.format, item.format);
      expect(restored.mode, item.mode);
      expect(restored.createdAt, item.createdAt);
      expect(restored.fileName, 'My chorus_1.m4r');
    });

    test('tolerates partial JSON', () {
      final restored = RingtoneItem.fromJson(<String, dynamic>{'id': 'x'});
      expect(restored.id, 'x');
      expect(restored.name, 'Ringtone');
      expect(restored.mode, RingtoneMode.ringtone);
      expect(restored.durationMs, 0);
    });

    test('copyWith only changes the name', () {
      final renamed = item.copyWith(name: 'New name');
      expect(renamed.name, 'New name');
      expect(renamed.id, item.id);
      expect(renamed.filePath, item.filePath);
      expect(renamed.durationMs, item.durationMs);
    });
  });

  group('AppSettings', () {
    test('defaults follow the system locale with ringtone mode', () {
      const settings = AppSettings();
      expect(settings.localeCode, 'system');
      expect(settings.defaultMode, RingtoneMode.ringtone);
      expect(settings.defaultFadeSeconds, 0.5);
      expect(AppSettings.localeOptions, <String>[
        'system',
        'ko',
        'en',
        'ja',
        'zh',
        'zh_Hant',
      ]);
    });

    test('copyWith updates selected fields', () {
      const settings = AppSettings();
      final updated = settings.copyWith(
        localeCode: 'zh_Hant',
        defaultMode: RingtoneMode.notification,
        defaultFadeSeconds: 1.0,
      );
      expect(updated.localeCode, 'zh_Hant');
      expect(updated.defaultMode, RingtoneMode.notification);
      expect(updated.defaultFadeSeconds, 1.0);
      expect(settings.localeCode, 'system');
    });
  });

  group('ExportRequest / ExportResult', () {
    test('serializes channel arguments', () {
      const request = ExportRequest(
        inputPath: '/in.mp4',
        outputPath: '/out.m4r',
        startMs: 1000,
        endMs: 30000,
        fadeInMs: 500,
        fadeOutMs: 750,
        volumeBoost: 1.25,
      );
      final args = request.toChannelArguments();
      expect(args['inputPath'], '/in.mp4');
      expect(args['outputPath'], '/out.m4r');
      expect(args['startMs'], 1000);
      expect(args['endMs'], 30000);
      expect(args['fadeInMs'], 500);
      expect(args['fadeOutMs'], 750);
      expect(args['volumeBoost'], 1.25);
    });

    test('parses native export results with fallback path', () {
      final result = ExportResult.fromMap(<Object?, Object?>{
        'outputPath': '/out.m4r',
        'durationMs': 29000,
        'sizeBytes': 123456,
      }, fallbackPath: '/fallback.m4r');
      expect(result.outputPath, '/out.m4r');
      expect(result.durationMs, 29000);
      expect(result.sizeBytes, 123456);

      final empty = ExportResult.fromMap(
        <Object?, Object?>{},
        fallbackPath: '/fallback.m4r',
      );
      expect(empty.outputPath, '/fallback.m4r');
      expect(empty.durationMs, 0);
    });
  });
}
