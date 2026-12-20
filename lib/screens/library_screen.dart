import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../app.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/ringtone_item.dart';
import '../services/audio_player_service.dart';
import '../services/file_name_utils.dart';
import '../services/share_service.dart';
import '../utils/formatters.dart';
import 'export_screen.dart';

enum _LibraryAction { exportApply, rename, share, delete }

/// Saved ringtones with inline play, rename, export, share and delete.
class LibraryScreen extends StatefulWidget {
  const LibraryScreen({super.key, required this.onCreate});

  final VoidCallback onCreate;

  @override
  State<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends State<LibraryScreen> {
  final PreviewPlayer _player = PreviewPlayer();
  String? _playingId;
  bool _startingPlayback = false;

  @override
  void initState() {
    super.initState();
    _player.addListener(_onPlayerChanged);
  }

  @override
  void dispose() {
    _player.removeListener(_onPlayerChanged);
    _player.dispose();
    super.dispose();
  }

  void _onPlayerChanged() {
    if (!mounted) return;
    if (!_startingPlayback && _playingId != null && !_player.isPlaying) {
      setState(() => _playingId = null);
    }
  }

  Future<void> _toggle(RingtoneItem item) async {
    final l10n = AppLocalizations.of(context);
    if (_playingId == item.id && _player.isPlaying) {
      await _player.stop();
      if (mounted) setState(() => _playingId = null);
      return;
    }
    if (!File(item.filePath).existsSync()) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.libraryFileMissing)));
      return;
    }
    _startingPlayback = true;
    setState(() => _playingId = item.id);
    try {
      await _player.playRange(
        path: item.filePath,
        start: Duration.zero,
        end: Duration(milliseconds: item.durationMs),
      );
    } catch (_) {
      if (mounted) {
        setState(() => _playingId = null);
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.exportPlaybackFailed)));
      }
    } finally {
      _startingPlayback = false;
    }
    if (mounted && _playingId == item.id && !_player.isPlaying) {
      setState(() => _playingId = null);
    }
  }

  Future<void> _openExport(RingtoneItem item) async {
    await _player.stop();
    if (mounted) setState(() => _playingId = null);
    if (!mounted) return;
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => ExportScreen(item: item)));
  }

  Future<void> _rename(RingtoneItem item) async {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.read(context);
    final newName = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initialName: item.name),
    );
    if (newName == null || newName.trim().isEmpty) return;
    final safeName = sanitizeFileName(newName, fallback: item.name);
    await state.renameRingtone(item.id, safeName);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.libraryRenamed)));
  }

  Future<void> _delete(RingtoneItem item) async {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.read(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) {
        final scheme = Theme.of(ctx).colorScheme;
        return AlertDialog(
          title: Text(l10n.libraryDeleteTitle),
          content: Text(l10n.libraryDeleteBody(item.name)),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(false),
              child: Text(l10n.actionCancel),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(true),
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              child: Text(l10n.actionDelete),
            ),
          ],
        );
      },
    );
    if (confirmed != true) return;
    if (_playingId == item.id) {
      await _player.stop();
      if (mounted) setState(() => _playingId = null);
    }
    await state.deleteRingtone(item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.libraryDeleted)));
  }

  Future<void> _share(RingtoneItem item) async {
    try {
      await shareRingtoneFile(context, item);
    } catch (_) {
      // Sharing is optional; ignore sheet failures.
    }
  }

  void _onAction(_LibraryAction action, RingtoneItem item) {
    switch (action) {
      case _LibraryAction.exportApply:
        _openExport(item);
      case _LibraryAction.rename:
        _rename(item);
      case _LibraryAction.share:
        _share(item);
      case _LibraryAction.delete:
        _delete(item);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final items = AppScope.of(context).library;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.libraryTitle)),
      body: items.isEmpty
          ? _EmptyLibrary(
              title: l10n.libraryEmptyTitle,
              body: l10n.libraryEmptyBody,
              actionLabel: l10n.libraryEmptyAction,
              onCreate: widget.onCreate,
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(4, 0, 4, 10),
                  child: Text(
                    l10n.libraryCountLabel(items.length.toString()),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                for (final item in items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _LibraryItemCard(
                      item: item,
                      isPlaying: _playingId == item.id && _player.isPlaying,
                      onPlay: () => _toggle(item),
                      onAction: (_LibraryAction action) =>
                          _onAction(action, item),
                    ),
                  ),
              ],
            ),
    );
  }
}

class _LibraryItemCard extends StatelessWidget {
  const _LibraryItemCard({
    required this.item,
    required this.isPlaying,
    required this.onPlay,
    required this.onAction,
  });

  final RingtoneItem item;
  final bool isPlaying;
  final VoidCallback onPlay;
  final ValueChanged<_LibraryAction> onAction;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isNotification = item.mode.apiName == 'notification';

    return Container(
      padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          IconButton.filledTonal(
            onPressed: onPlay,
            tooltip: isPlaying ? l10n.previewStop : l10n.previewPlay,
            icon: Icon(
              isPlaying ? Icons.stop_rounded : Icons.play_arrow_rounded,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  item.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: <Widget>[
                    Icon(
                      isNotification
                          ? Icons.notifications_rounded
                          : Icons.ring_volume_rounded,
                      size: 13,
                      color: scheme.primary,
                    ),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text(
                        l10n.libraryItemMeta(
                          formatClock(item.durationMs),
                          formatBytes(item.sizeBytes),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          PopupMenuButton<_LibraryAction>(
            icon: const Icon(Icons.more_vert_rounded),
            tooltip: item.name,
            onSelected: onAction,
            itemBuilder: (BuildContext context) =>
                <PopupMenuEntry<_LibraryAction>>[
                  PopupMenuItem<_LibraryAction>(
                    value: _LibraryAction.exportApply,
                    child: _MenuRow(
                      icon: Icons.ios_share_rounded,
                      label: l10n.libraryExportApply,
                    ),
                  ),
                  PopupMenuItem<_LibraryAction>(
                    value: _LibraryAction.rename,
                    child: _MenuRow(
                      icon: Icons.edit_rounded,
                      label: l10n.libraryRename,
                    ),
                  ),
                  PopupMenuItem<_LibraryAction>(
                    value: _LibraryAction.share,
                    child: _MenuRow(
                      icon: Icons.share_rounded,
                      label: l10n.shareFile,
                    ),
                  ),
                  PopupMenuItem<_LibraryAction>(
                    value: _LibraryAction.delete,
                    child: _MenuRow(
                      icon: Icons.delete_outline_rounded,
                      label: l10n.actionDelete,
                      color: scheme.error,
                    ),
                  ),
                ],
          ),
        ],
      ),
    );
  }
}

class _MenuRow extends StatelessWidget {
  const _MenuRow({required this.icon, required this.label, this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final effectiveColor = color ?? Theme.of(context).colorScheme.onSurface;
    return Row(
      children: <Widget>[
        Icon(icon, size: 19, color: effectiveColor),
        const SizedBox(width: 10),
        Text(label, style: TextStyle(color: effectiveColor)),
      ],
    );
  }
}

class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initialName});

  final String initialName;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return AlertDialog(
      title: Text(l10n.libraryRenameTitle),
      content: TextField(
        controller: _controller,
        autofocus: true,
        maxLength: 48,
        textInputAction: TextInputAction.done,
        decoration: InputDecoration(
          hintText: l10n.libraryRenameHint,
          counterText: '',
        ),
        onSubmitted: (String value) => Navigator.of(context).pop(value),
      ),
      actions: <Widget>[
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text),
          child: Text(l10n.actionSave),
        ),
      ],
    );
  }
}

class _EmptyLibrary extends StatelessWidget {
  const _EmptyLibrary({
    required this.title,
    required this.body,
    required this.actionLabel,
    required this.onCreate,
  });

  final String title;
  final String body;
  final String actionLabel;
  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.library_music_outlined,
              size: 46,
              color: scheme.primary.withValues(alpha: 0.8),
            ),
            const SizedBox(height: 14),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: scheme.onSurfaceVariant,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: onCreate,
              icon: const Icon(Icons.add_rounded),
              label: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
