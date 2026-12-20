import 'package:material_ui/material_ui.dart';

/// Compact pill that reminds the user everything runs on device.
class PrivacyBadge extends StatelessWidget {
  const PrivacyBadge({super.key, required this.label, this.onGradient = false});

  final String label;

  /// When true the badge is rendered for use on top of the brand gradient.
  final bool onGradient;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = onGradient
        ? Colors.white.withValues(alpha: 0.18)
        : scheme.primaryContainer.withValues(alpha: 0.6);
    final foreground = onGradient ? Colors.white : scheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
        border: onGradient
            ? Border.all(color: Colors.white.withValues(alpha: 0.28))
            : null,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(Icons.lock_rounded, size: 14, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: foreground,
                letterSpacing: 0.1,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
