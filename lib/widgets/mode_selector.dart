import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../models/ringtone_mode.dart';

/// Ringtone (30s) / Notification (5s) toggle used in the editor and settings.
class ModeSelector extends StatelessWidget {
  const ModeSelector({super.key, required this.mode, required this.onChanged});

  final RingtoneMode mode;
  final ValueChanged<RingtoneMode> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return SegmentedButton<RingtoneMode>(
      segments: <ButtonSegment<RingtoneMode>>[
        ButtonSegment<RingtoneMode>(
          value: RingtoneMode.ringtone,
          icon: const Icon(Icons.ring_volume_rounded, size: 18),
          label: Text(l10n.modeRingtone),
        ),
        ButtonSegment<RingtoneMode>(
          value: RingtoneMode.notification,
          icon: const Icon(Icons.notifications_active_rounded, size: 18),
          label: Text(l10n.modeNotification),
        ),
      ],
      selected: <RingtoneMode>{mode},
      onSelectionChanged: (Set<RingtoneMode> selection) {
        if (selection.isNotEmpty) onChanged(selection.first);
      },
      showSelectedIcon: false,
      style: const ButtonStyle(
        visualDensity: VisualDensity.comfortable,
        padding: WidgetStatePropertyAll<EdgeInsetsGeometry>(
          EdgeInsets.symmetric(horizontal: 12),
        ),
      ),
    );
  }
}
