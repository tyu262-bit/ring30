import 'ringtone_mode.dart';

/// User-configurable app preferences (persisted locally).
class AppSettings {
  const AppSettings({
    this.localeCode = localeSystem,
    this.defaultMode = RingtoneMode.ringtone,
    this.defaultFadeSeconds = 0.5,
  });

  /// App version shown in Settings (kept in sync with pubspec.yaml).
  static const String appVersion = '1.0.0';

  /// Support contact shown in Settings.
  static const String supportEmail = 'tyu262@naver.com';

  static const String localeSystem = 'system';
  static const String localeKorean = 'ko';
  static const String localeEnglish = 'en';
  static const String localeJapanese = 'ja';
  static const String localeSimplifiedChinese = 'zh';
  static const String localeTraditionalChinese = 'zh_Hant';

  /// All selectable language codes, in display order.
  static const List<String> localeOptions = <String>[
    localeSystem,
    localeKorean,
    localeEnglish,
    localeJapanese,
    localeSimplifiedChinese,
    localeTraditionalChinese,
  ];

  /// `system` or one of the five locale codes above.
  final String localeCode;

  /// Cut length applied when a new file is opened in the editor.
  final RingtoneMode defaultMode;

  /// Default fade-in / fade-out duration (seconds, 0.0–3.0).
  final double defaultFadeSeconds;

  AppSettings copyWith({
    String? localeCode,
    RingtoneMode? defaultMode,
    double? defaultFadeSeconds,
  }) {
    return AppSettings(
      localeCode: localeCode ?? this.localeCode,
      defaultMode: defaultMode ?? this.defaultMode,
      defaultFadeSeconds: defaultFadeSeconds ?? this.defaultFadeSeconds,
    );
  }
}
