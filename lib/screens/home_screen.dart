import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../app.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/ringtone_item.dart';
import '../services/audio_player_service.dart';
import '../services/file_name_utils.dart';
import '../services/media_types.dart';
import '../theme/app_theme.dart';
import '../widgets/privacy_badge.dart';
import '../widgets/ringtone_card.dart';
import 'editor_screen.dart';
import 'export_screen.dart';

/// Home: two import cards, privacy badge and the three most recent ringtones.
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onOpenLibrary,
    required this.onOpenSettings,
  });

  final VoidCallback onOpenLibrary;
  final VoidCallback onOpenSettings;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PreviewPlayer _player = PreviewPlayer();
  bool _importing = false;
  bool _startingPlayback = false;
  String? _playingId;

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

  Future<void> _import({required bool video}) async {
    if (_importing) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _importing = true);
    try {
      final file = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: video ? kVideoExtensions : kAudioExtensions,
        dialogTitle: video
            ? l10n.pickerVideoDialogTitle
            : l10n.pickerMusicDialogTitle,
      );
      if (file == null) return;

      var path = file.path;
      if (path == null) {
        // Some document providers only hand over bytes: copy to a temp file.
        final bytes = await file.readAsBytes();
        final temp = await getTemporaryDirectory();
        final directory = Directory(p.join(temp.path, 'ring30_imports'));
        if (!await directory.exists()) {
          await directory.create(recursive: true);
        }
        final target = File(
          p.join(
            directory.path,
            '${DateTime.now().millisecondsSinceEpoch}_${sanitizeFileName(file.name)}',
          ),
        );
        await target.writeAsBytes(bytes, flush: true);
        path = target.path;
      }
      if (!mounted) return;
      final resolvedPath = path;
      await Navigator.of(context).push(
        MaterialPageRoute<void>(
          builder: (_) => EditorScreen(
            sourcePath: resolvedPath,
            displayName: file.name,
            isVideo: video,
          ),
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.importFailed)));
      }
    } finally {
      if (mounted) setState(() => _importing = false);
    }
  }

  Future<void> _togglePlayback(RingtoneItem item) async {
    if (_playingId == item.id && _player.isPlaying) {
      await _player.stop();
      if (mounted) setState(() => _playingId = null);
      return;
    }
    if (!File(item.filePath).existsSync()) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).libraryFileMissing),
          ),
        );
      }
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
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(AppLocalizations.of(context).exportPlaybackFailed),
          ),
        );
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final state = AppScope.of(context);
    final theme = Theme.of(context);
    final recent = state.recent;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset(
                'assets/icon/ring30_icon.png',
                width: 32,
                height: 32,
                filterQuality: FilterQuality.medium,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              l10n.appName,
              style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20),
            ),
          ],
        ),
        actions: <Widget>[
          IconButton(
            onPressed: widget.onOpenSettings,
            tooltip: l10n.navSettings,
            icon: const Icon(Icons.settings_rounded),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: <Widget>[
          _HeroHeader(
            headline: l10n.homeHeadline,
            subhead: l10n.homeSubhead,
            badge: l10n.privacyBadge,
          ),
          if (_importing) ...<Widget>[
            const SizedBox(height: 16),
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: const LinearProgressIndicator(minHeight: 4),
            ),
          ],
          const SizedBox(height: 20),
          _ActionCard(
            title: l10n.importMusicTitle,
            subtitle: l10n.importMusicSubtitle,
            icon: Icons.music_note_rounded,
            gradient: AppTheme.brandGradient,
            onTap: _importing ? null : () => _import(video: false),
          ),
          const SizedBox(height: 12),
          _ActionCard(
            title: l10n.importVideoTitle,
            subtitle: l10n.importVideoSubtitle,
            icon: Icons.video_library_rounded,
            gradient: AppTheme.videoGradient,
            onTap: _importing ? null : () => _import(video: true),
          ),
          const SizedBox(height: 28),
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  l10n.homeRecentTitle,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              TextButton(
                onPressed: widget.onOpenLibrary,
                child: Text(l10n.homeSeeAll),
              ),
            ],
          ),
          const SizedBox(height: 4),
          if (recent.isEmpty)
            _EmptyRecent(title: l10n.homeEmptyTitle, body: l10n.homeEmptyBody)
          else
            for (final item in recent)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: RingtoneCard(
                  item: item,
                  isPlaying: _playingId == item.id && _player.isPlaying,
                  onPlayPressed: () => _togglePlayback(item),
                  onTap: () => _openExport(item),
                ),
              ),
        ],
      ),
    );
  }
}

class _HeroHeader extends StatelessWidget {
  const _HeroHeader({
    required this.headline,
    required this.subhead,
    required this.badge,
  });

  final String headline;
  final String subhead;
  final String badge;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: AppTheme.brandGradient,
        borderRadius: BorderRadius.circular(28),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: AppTheme.teal.withValues(alpha: 0.28),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -36,
            top: -46,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.10),
              ),
            ),
          ),
          Positioned(
            right: 34,
            bottom: -60,
            child: Container(
              width: 110,
              height: 110,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.08),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                headline,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  height: 1.25,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                subhead,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.92),
                  fontSize: 14,
                  height: 1.45,
                ),
              ),
              const SizedBox(height: 16),
              PrivacyBadge(label: badge, onGradient: true),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
    required this.onTap,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Gradient gradient;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Opacity(
      opacity: onTap == null ? 0.6 : 1.0,
      child: Material(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: <Widget>[
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: gradient,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: scheme.onSurfaceVariant,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.chevron_right_rounded,
                  color: scheme.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyRecent extends StatelessWidget {
  const _EmptyRecent({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 26),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: scheme.outlineVariant.withValues(alpha: 0.5)),
      ),
      child: Column(
        children: <Widget>[
          Icon(
            Icons.graphic_eq_rounded,
            size: 34,
            color: scheme.primary.withValues(alpha: 0.8),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            body,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurfaceVariant,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
