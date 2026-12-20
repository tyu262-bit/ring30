import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';

/// Fully localized, illustrated 3-step guide for setting an `.m4r` ringtone on
/// iPhone through GarageBand (Apple does not allow apps to set ringtones
/// directly).
class GarageBandGuide extends StatelessWidget {
  const GarageBandGuide({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final steps = <_GuideStep>[
      _GuideStep(
        icon: Icons.library_music_rounded,
        title: l10n.iosStep1Title,
        body: l10n.iosStep1Body,
      ),
      _GuideStep(
        icon: Icons.ios_share_rounded,
        title: l10n.iosStep2Title,
        body: l10n.iosStep2Body,
      ),
      _GuideStep(
        icon: Icons.tune_rounded,
        title: l10n.iosStep3Title,
        body: l10n.iosStep3Body,
      ),
    ];

    return Column(
      children: <Widget>[
        for (var i = 0; i < steps.length; i++) ...<Widget>[
          _StepCard(number: i + 1, step: steps[i]),
          if (i < steps.length - 1)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: Icon(
                Icons.arrow_downward_rounded,
                size: 20,
                color: Theme.of(context).colorScheme.onSurfaceVariant
                    .withValues(alpha: 0.6),
              ),
            ),
        ],
      ],
    );
  }
}

class _GuideStep {
  const _GuideStep({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;
}

class _StepCard extends StatelessWidget {
  const _StepCard({required this.number, required this.step});

  final int number;
  final _GuideStep step;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.6)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: scheme.shadow.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          // Numbered gradient medallion
          Container(
            width: 36,
            height: 36,
            alignment: Alignment.center,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: <Color>[Color(0xFF18DEA6), Color(0xFF0A8C93)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Text(
              '$number',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w800,
                fontSize: 16,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(step.icon, size: 18, color: scheme.primary),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        step.title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  step.body,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.45,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
