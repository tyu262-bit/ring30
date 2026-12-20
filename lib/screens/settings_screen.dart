import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/app_settings.dart';
import '../utils/formatters.dart';
import '../widgets/mode_selector.dart';

/// Settings: language (System + 5 locales), new-ringtone defaults, privacy
/// statement and app info.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  String _languageLabel(AppLocalizations l10n, String code) {
    switch (code) {
      case AppSettings.localeKorean:
        return l10n.languageKorean;
      case AppSettings.localeEnglish:
        return l10n.languageEnglish;
      case AppSettings.localeJapanese:
        return l10n.languageJapanese;
      case AppSettings.localeSimplifiedChinese:
        return l10n.languageSimplifiedChinese;
      case AppSettings.localeTraditionalChinese:
        return l10n.languageTraditionalChinese;
      default:
        return l10n.languageSystem;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final state = AppScope.of(context);
    final settings = state.settings;
    final locales = AppSettings.localeOptions;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: <Widget>[
          _SectionTitle(text: l10n.settingsLanguageSection),
          _SettingsCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                for (var i = 0; i < locales.length; i++) ...<Widget>[
                  if (i > 0) Divider(height: 1, indent: 16, endIndent: 16),
                  _LanguageTile(
                    label: _languageLabel(l10n, locales[i]),
                    selected: settings.localeCode == locales[i],
                    onTap: () => state.setLocaleCode(locales[i]),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(text: l10n.settingsDefaultsSection),
          _SettingsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  l10n.settingsDefaultMode,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 10),
                ModeSelector(
                  mode: settings.defaultMode,
                  onChanged: (mode) => state.setDefaultMode(mode),
                ),
                const SizedBox(height: 18),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        l10n.settingsDefaultFade,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Text(
                      l10n.secondsValue(
                        formatSecondsCompact(settings.defaultFadeSeconds),
                      ),
                      style: theme.textTheme.labelLarge?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: scheme.primary,
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: settings.defaultFadeSeconds.clamp(0.0, 3.0).toDouble(),
                  min: 0,
                  max: 3,
                  divisions: 12,
                  onChanged: (double value) => state.setDefaultFade(value),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(text: l10n.settingsPrivacySection),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: scheme.primaryContainer.withValues(alpha: 0.55),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Icon(
                      Icons.shield_outlined,
                      color: scheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        l10n.settingsPrivacyStatement,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: scheme.onPrimaryContainer,
                          height: 1.45,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                _PrivacyPoint(text: l10n.settingsPrivacyPoint1),
                const SizedBox(height: 8),
                _PrivacyPoint(text: l10n.settingsPrivacyPoint2),
                const SizedBox(height: 8),
                _PrivacyPoint(text: l10n.settingsPrivacyPoint3),
              ],
            ),
          ),
          const SizedBox(height: 24),
          _SectionTitle(text: l10n.settingsAboutSection),
          _SettingsCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: Text(l10n.settingsVersion(AppSettings.appVersion)),
                ),
                const Divider(height: 1, indent: 16, endIndent: 16),
                ListTile(
                  leading: const Icon(Icons.mail_outline_rounded),
                  title: Text(l10n.settingsSupport),
                  subtitle: const SelectableText(AppSettings.supportEmail),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 0, 4, 8),
      child: Text(
        text,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w800,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
      ),
      child: child,
    );
  }
}

class _LanguageTile extends StatelessWidget {
  const _LanguageTile({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
        child: Row(
          children: <Widget>[
            Icon(
              selected
                  ? Icons.check_circle_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 22,
              color: selected ? scheme.primary : scheme.outline,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PrivacyPoint extends StatelessWidget {
  const _PrivacyPoint({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.only(top: 2),
          child: Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: scheme.onPrimaryContainer,
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            text,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onPrimaryContainer,
              height: 1.4,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
