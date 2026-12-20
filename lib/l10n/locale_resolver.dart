import 'dart:ui' show Locale;

/// Locale codes stored in [AppSettings.localeCode] (`system` or a language).
const String localeCodeSystem = 'system';
const String localeCodeKorean = 'ko';
const String localeCodeEnglish = 'en';
const String localeCodeJapanese = 'ja';
const String localeCodeSimplifiedChinese = 'zh';
const String localeCodeTraditionalChinese = 'zh_Hant';

const Locale localeKorean = Locale('ko');
const Locale localeEnglish = Locale('en');
const Locale localeJapanese = Locale('ja');
const Locale localeSimplifiedChinese = Locale('zh');
const Locale localeTraditionalChinese = Locale.fromSubtags(
  languageCode: 'zh',
  scriptCode: 'Hant',
);

/// Maps a stored setting code to a concrete [Locale], or `null` for "system".
Locale? localeForCode(String code) {
  switch (code) {
    case localeCodeKorean:
      return localeKorean;
    case localeCodeEnglish:
      return localeEnglish;
    case localeCodeJapanese:
      return localeJapanese;
    case localeCodeSimplifiedChinese:
      return localeSimplifiedChinese;
    case localeCodeTraditionalChinese:
      return localeTraditionalChinese;
    default:
      return null;
  }
}

/// Maps a device locale to one of Ring30's five locales.
///
/// Chinese locales without an explicit script fall back to country heuristics
/// (TW / HK / MO → Traditional, everything else → Simplified). Any other
/// language returns `null` so the next device locale can be tried.
Locale? mapDeviceLocale(Locale locale) {
  switch (locale.languageCode) {
    case 'ko':
      return localeKorean;
    case 'ja':
      return localeJapanese;
    case 'en':
      return localeEnglish;
    case 'zh':
      final script = locale.scriptCode;
      final country = locale.countryCode;
      const traditionalCountries = <String>{'TW', 'HK', 'MO'};
      if (script == 'Hant' ||
          (script == null &&
              country != null &&
              traditionalCountries.contains(country))) {
        return localeTraditionalChinese;
      }
      return localeSimplifiedChinese;
    default:
      return null;
  }
}

/// `MaterialApp.localeListResolutionCallback`: follow the phone's locale list
/// automatically and fall back to English when nothing matches.
Locale resolveAppLocale(
  List<Locale>? deviceLocales,
  Iterable<Locale> supported,
) {
  final devices = deviceLocales ?? const <Locale>[];
  for (final device in devices) {
    final mapped = mapDeviceLocale(device);
    if (mapped != null) return mapped;
  }
  return localeEnglish;
}
