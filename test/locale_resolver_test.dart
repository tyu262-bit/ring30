import 'dart:ui' show Locale;

import 'package:flutter_test/flutter_test.dart';
import 'package:ring30/l10n/generated/app_localizations.dart';
import 'package:ring30/l10n/locale_resolver.dart';

void main() {
  group('localeForCode', () {
    test('maps manual language codes', () {
      expect(localeForCode('ko'), localeKorean);
      expect(localeForCode('en'), localeEnglish);
      expect(localeForCode('ja'), localeJapanese);
      expect(localeForCode('zh'), localeSimplifiedChinese);
      expect(localeForCode('zh_Hant'), localeTraditionalChinese);
    });

    test('returns null for system or unknown codes', () {
      expect(localeForCode('system'), isNull);
      expect(localeForCode('fr'), isNull);
    });
  });

  group('mapDeviceLocale', () {
    test('maps ko / en / ja directly', () {
      expect(mapDeviceLocale(const Locale('ko', 'KR')), localeKorean);
      expect(mapDeviceLocale(const Locale('en', 'US')), localeEnglish);
      expect(mapDeviceLocale(const Locale('ja', 'JP')), localeJapanese);
    });

    test('picks Traditional Chinese for Hant script and TW / HK / MO', () {
      expect(
        mapDeviceLocale(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
        ),
        localeTraditionalChinese,
      );
      expect(
        mapDeviceLocale(const Locale('zh', 'TW')),
        localeTraditionalChinese,
      );
      expect(
        mapDeviceLocale(const Locale('zh', 'HK')),
        localeTraditionalChinese,
      );
      expect(
        mapDeviceLocale(const Locale('zh', 'MO')),
        localeTraditionalChinese,
      );
    });

    test('picks Simplified Chinese for Hans script and other regions', () {
      expect(
        mapDeviceLocale(
          const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
        ),
        localeSimplifiedChinese,
      );
      expect(
        mapDeviceLocale(const Locale('zh', 'CN')),
        localeSimplifiedChinese,
      );
      expect(
        mapDeviceLocale(const Locale('zh', 'SG')),
        localeSimplifiedChinese,
      );
      expect(mapDeviceLocale(const Locale('zh')), localeSimplifiedChinese);
    });

    test('returns null for unsupported languages', () {
      expect(mapDeviceLocale(const Locale('fr', 'FR')), isNull);
      expect(mapDeviceLocale(const Locale('de')), isNull);
    });
  });

  group('resolveAppLocale', () {
    test('uses the first supported device locale', () {
      expect(
        resolveAppLocale(<Locale>[
          const Locale('fr', 'FR'),
          const Locale('ja', 'JP'),
        ], AppLocalizations.supportedLocales),
        localeJapanese,
      );
    });

    test('resolves Traditional Chinese devices to zh_Hant', () {
      final resolved = resolveAppLocale(<Locale>[
        const Locale('zh', 'TW'),
      ], AppLocalizations.supportedLocales);
      expect(resolved, localeTraditionalChinese);
      expect(resolved.scriptCode, 'Hant');
    });

    test('falls back to English when nothing matches', () {
      expect(
        resolveAppLocale(<Locale>[
          const Locale('fr', 'FR'),
        ], AppLocalizations.supportedLocales),
        localeEnglish,
      );
      expect(
        resolveAppLocale(null, AppLocalizations.supportedLocales),
        localeEnglish,
      );
    });
  });

  group('generated AppLocalizations', () {
    test('ships all five locales', () {
      expect(AppLocalizations.supportedLocales.length, 5);
      expect(
        AppLocalizations.supportedLocales.map((Locale l) => l.toString()),
        containsAll(<String>['en', 'ko', 'ja', 'zh', 'zh_Hant']),
      );
    });

    test('loads every locale and applies placeholders', () async {
      for (final locale in AppLocalizations.supportedLocales) {
        final l10n = await AppLocalizations.delegate.load(locale);
        expect(l10n.appName, 'Ring30');
        expect(l10n.navHome, isNotEmpty);
        expect(l10n.autoHighlightDone('0:30'), contains('0:30'));
        expect(l10n.libraryDeleteBody('Test'), contains('Test'));
        expect(l10n.settingsVersion('1.0.0'), contains('1.0.0'));
      }
    });

    test('each locale has distinct translations', () async {
      final ko = await AppLocalizations.delegate.load(const Locale('ko'));
      final en = await AppLocalizations.delegate.load(const Locale('en'));
      final ja = await AppLocalizations.delegate.load(const Locale('ja'));
      final zh = await AppLocalizations.delegate.load(const Locale('zh'));
      final hant = await AppLocalizations.delegate.load(
        localeTraditionalChinese,
      );
      final words = <String>{
        ko.homeHeadline,
        en.homeHeadline,
        ja.homeHeadline,
        zh.homeHeadline,
        hant.homeHeadline,
      };
      expect(words.length, 5);
      expect(hant.modeRingtone, '鈴聲');
      expect(zh.modeRingtone, '铃声');
      expect(ja.modeRingtone, '着信音');
      expect(ko.modeRingtone, '벨소리');
    });
  });
}
