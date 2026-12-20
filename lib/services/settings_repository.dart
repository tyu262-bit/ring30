import 'package:shared_preferences/shared_preferences.dart';

import '../models/app_settings.dart';
import '../models/ringtone_mode.dart';

/// Persists [AppSettings] in `shared_preferences` (no network involved).
class SettingsRepository {
  const SettingsRepository();

  static const String _keyLocale = 'settings.locale';
  static const String _keyDefaultMode = 'settings.defaultMode';
  static const String _keyDefaultFade = 'settings.defaultFadeSeconds';

  Future<AppSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final locale = prefs.getString(_keyLocale) ?? AppSettings.localeSystem;
      final mode = RingtoneMode.fromName(prefs.getString(_keyDefaultMode));
      final fade = (prefs.getDouble(_keyDefaultFade) ?? 0.5)
          .clamp(0.0, 3.0)
          .toDouble();
      return AppSettings(
        localeCode: AppSettings.localeOptions.contains(locale)
            ? locale
            : AppSettings.localeSystem,
        defaultMode: mode,
        defaultFadeSeconds: fade,
      );
    } catch (_) {
      return const AppSettings();
    }
  }

  Future<void> save(AppSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_keyLocale, settings.localeCode);
      await prefs.setString(_keyDefaultMode, settings.defaultMode.apiName);
      await prefs.setDouble(_keyDefaultFade, settings.defaultFadeSeconds);
    } catch (_) {
      // Settings remain active for this session even if persistence fails.
    }
  }
}
