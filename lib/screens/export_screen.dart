import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/ringtone_item.dart';
import '../services/audio_player_service.dart';
import '../services/ringtone_setter.dart';
import '../services/share_service.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/garageband_guide.dart';

/// Export & Apply: preview the result, set it (Android) or follow the
/// GarageBand guide (iOS), share or save it.
class ExportScreen extends StatefulWidget {
  const ExportScreen({super.key, required this.item});

  final RingtoneItem item;

  @override
  State<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends State<ExportScreen> {
  final PreviewPlayer _player = PreviewPlayer();

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  Future<void> _togglePreview() async {
    if (_player.isPlaying) {
      await _player.stop();
      return;
    }
    try {
      await _player.playRange(
        path: widget.item.filePath,
        start: Duration.zero,
        end: Duration(milliseconds: widget.item.durationMs),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).exportPlaybackFailed),
          ),
        );
      }
    }
  }

  Future<void> _share() async {
    try {
      await shareRingtoneFile(context, widget.item);
    } catch (_) {
      // The user can still use the Android buttons or the GarageBand flow.
    }
  }

  Future<void> _saveToLibrary() async {
    final l10n = AppLocalizations.of(context);
    await AppScope.of(context).addRingtone(widget.item);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.savedToLibrary)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final item = widget.item;
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    final isAndroid = defaultTargetPlatform == TargetPlatform.android;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.exportTitle)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
        children: <Widget>[
          const SizedBox(height: 6),
          Center(
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: AppTheme.brandGradient,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: AppTheme.teal.withValues(alpha: 0.32),
                    blurRadius: 22,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.check_rounded,
                color: Colors.white,
                size: 42,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            l10n.exportReadyHeadline,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium?.copyWith(
              color: scheme.onSurfaceVariant,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            item.name,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              Icon(Icons.check_circle_rounded, size: 15, color: scheme.primary),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  l10n.exportSavedNote,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: scheme.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: <Widget>[
              Expanded(
                child: _InfoTile(
                  label: l10n.exportDurationLabel,
                  value: formatClock(item.durationMs),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTile(
                  label: l10n.exportFormatLabel,
                  value: item.format.toUpperCase(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _InfoTile(
                  label: l10n.exportSizeLabel,
                  value: formatBytes(item.sizeBytes),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListenableBuilder(
            listenable: _player,
            builder: (BuildContext context, Widget? child) {
              final playing = _player.isPlaying;
              return FilledButton.tonalIcon(
                onPressed: _togglePreview,
                icon: Icon(
                  playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(
                  playing ? l10n.previewStop : l10n.exportPlayPreview,
                ),
              );
            },
          ),
          const SizedBox(height: 22),
          if (isAndroid) ...<Widget>[
            _AndroidApplySection(item: item),
            const SizedBox(height: 22),
          ] else if (isIOS) ...<Widget>[
            _IosApplySection(item: item),
            const SizedBox(height: 22),
          ],
          Row(
            children: <Widget>[
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _share,
                  icon: const Icon(Icons.ios_share_rounded, size: 19),
                  label: Text(l10n.shareFile),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: _saveToLibrary,
                  icon: const Icon(Icons.bookmark_added_rounded, size: 19),
                  label: Text(l10n.saveToLibrary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Center(
            child: TextButton(
              onPressed: () {
                Navigator.of(context)
                    .popUntil((Route<dynamic> route) => route.isFirst);
              },
              child: Text(l10n.createAnother),
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: <Widget>[
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.labelSmall?.copyWith(
              color: scheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _AndroidApplySection extends StatefulWidget {
  const _AndroidApplySection({required this.item});

  final RingtoneItem item;

  @override
  State<_AndroidApplySection> createState() => _AndroidApplySectionState();
}

class _AndroidApplySectionState extends State<_AndroidApplySection> {
  static const RingtoneSetter _setter = RingtoneSetter();

  bool _busy = false;

  Future<void> _apply({required bool notification}) async {
    if (_busy) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _busy = true);
    final displayName = '${widget.item.name}.${widget.item.format}';
    final RingtoneApplyStatus status;
    if (notification) {
      status = await _setter.setAsNotification(
        filePath: widget.item.filePath,
        displayName: displayName,
      );
    } else {
      status = await _setter.setAsRingtone(
        filePath: widget.item.filePath,
        displayName: displayName,
      );
    }
    if (!mounted) return;
    setState(() => _busy = false);
    final messenger = ScaffoldMessenger.of(context);

    switch (status) {
      case RingtoneApplyStatus.ok:
        final folder = notification
            ? l10n.folderNotifications
            : l10n.folderRingtones;
        final headline = notification
            ? l10n.androidNotificationSet
            : l10n.androidRingtoneSet;
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(
              content: Text('$headline ${l10n.androidSavedToFolder(folder)}'),
            ),
          );
      case RingtoneApplyStatus.needPermission:
        final go = await showDialog<bool>(
          context: context,
          builder: (BuildContext ctx) => AlertDialog(
            title: Text(l10n.androidNeedPermissionTitle),
            content: Text(l10n.androidNeedPermissionBody),
            actions: <Widget>[
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(false),
                child: Text(l10n.actionCancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(ctx).pop(true),
                child: Text(l10n.androidOpenSettings),
              ),
            ],
          ),
        );
        if (go == true) {
          await _setter.openWriteSettings();
        }
      case RingtoneApplyStatus.failed:
      case RingtoneApplyStatus.unsupported:
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(l10n.androidSetFailed(widget.item.name))),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          onPressed: _busy ? null : () => _apply(notification: false),
          icon: _busy
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.ring_volume_rounded),
          label: Text(
            _busy ? l10n.androidSettingInProgress : l10n.androidSetRingtone,
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: _busy ? null : () => _apply(notification: true),
          icon: const Icon(Icons.notifications_active_rounded),
          label: Text(l10n.androidSetNotification),
        ),
      ],
    );
  }
}

class _IosApplySection extends StatelessWidget {
  const _IosApplySection({required this.item});

  final RingtoneItem item;

  Future<void> _openInGarageBand(BuildContext context) async {
    try {
      await shareRingtoneFile(context, item);
    } catch (_) {
      // Nothing else to do; the Share button below is a fallback.
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(
          l10n.exportIosSectionTitle,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          l10n.exportIosIntro,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 14),
        const GarageBandGuide(),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () => _openInGarageBand(context),
          icon: const Icon(Icons.library_music_rounded),
          label: Text(l10n.iosOpenGarageBand),
        ),
        const SizedBox(height: 8),
        Text(
          l10n.iosShareHint,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}
