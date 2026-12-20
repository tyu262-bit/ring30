import 'dart:async' show unawaited;
import 'dart:io' show Platform;
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;

import '../app.dart';
import '../l10n/generated/app_localizations.dart';
import '../models/audio_models.dart';
import '../models/ringtone_item.dart';
import '../models/ringtone_mode.dart';
import '../services/audio_player_service.dart';
import '../services/audio_processor.dart';
import '../services/file_name_utils.dart';
import '../services/waveform_analyzer.dart';
import '../utils/formatters.dart';
import '../widgets/mode_selector.dart';
import '../widgets/waveform_trimmer.dart';
import 'export_screen.dart';

/// Core hero screen: waveform trimmer, Auto Highlight, fade/boost tuning.
class EditorScreen extends StatefulWidget {
  const EditorScreen({
    super.key,
    required this.sourcePath,
    required this.displayName,
    required this.isVideo,
  });

  final String sourcePath;
  final String displayName;
  final bool isVideo;

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  static const AudioProcessor _processor = AudioProcessor();

  final PreviewPlayer _player = PreviewPlayer();
  final TextEditingController _nameController = TextEditingController();

  AudioAnalysis? _analysis;
  RingtoneMode _mode = RingtoneMode.ringtone;
  int _durationMs = 0;
  double _startMs = 0;
  double _endMs = 0;
  double _fadeIn = 0.5;
  double _fadeOut = 0.5;
  double _volumeBoost = 1.0;

  bool _loading = true;
  bool _error = false;
  bool _autoHighlighting = false;
  bool _creating = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _player.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _error = false;
    });
    try {
      final analysis = await _processor.analyze(
        path: widget.sourcePath,
        displayName: widget.displayName,
        isVideo: widget.isVideo,
      );
      if (!mounted) return;
      if (analysis.durationMs <= 0) {
        setState(() {
          _loading = false;
          _error = true;
        });
        return;
      }
      final state = AppScope.of(context);
      final l10n = AppLocalizations.of(context);
      final mode = state.settings.defaultMode;
      final durationMs = analysis.durationMs;
      final endMs = math.min(durationMs, mode.maxDurationMs).toDouble();
      final fade = state.settings.defaultFadeSeconds.clamp(0.0, 3.0).toDouble();
      final baseName = sanitizeFileName(
        stripExtension(widget.displayName),
        fallback: l10n.defaultRingtoneName,
      );
      _nameController.text = baseName;
      setState(() {
        _analysis = analysis;
        _mode = mode;
        _durationMs = durationMs;
        _startMs = 0;
        _endMs = endMs;
        _fadeIn = fade;
        _fadeOut = fade;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = true;
      });
    }
  }

  Future<void> _stopPreview() async {
    if (_player.isPlaying) {
      await _player.stop();
    }
  }

  void _onSelectionChanged(double startMs, double endMs) {
    if (_player.isPlaying) {
      _player.stop();
    }
    setState(() {
      _startMs = startMs;
      _endMs = endMs;
    });
  }

  void _onModeChanged(RingtoneMode mode) {
    if (mode == _mode) return;
    _stopPreview();
    setState(() {
      _mode = mode;
      final maxMs = mode.maxDurationMs.toDouble();
      if (_endMs - _startMs > maxMs) {
        _endMs = _startMs + maxMs;
        if (_endMs > _durationMs) {
          _endMs = _durationMs.toDouble();
          _startMs = math.max(0.0, _durationMs - maxMs).toDouble();
        }
      }
    });
  }

  Future<void> _togglePreview() async {
    if (_player.isPlaying) {
      await _player.stop();
      return;
    }
    final start = Duration(milliseconds: _startMs.round());
    final end = Duration(milliseconds: _endMs.round());
    if (end - start < const Duration(milliseconds: 300)) return;
    try {
      await _player.playRange(path: widget.sourcePath, start: start, end: end);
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

  Future<void> _autoHighlight() async {
    if (_autoHighlighting || _analysis == null) return;
    final l10n = AppLocalizations.of(context);
    await _stopPreview();
    setState(() => _autoHighlighting = true);
    // Let the spinner paint before the (very fast) math runs.
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (!mounted) return;
    final analysis = _analysis!;
    final windowMs = math.min(_mode.maxDurationMs, _durationMs);
    final int startMs;
    final bool approximate;
    if (analysis.hasWaveform) {
      startMs = WaveformAnalyzer.findHighlightStartFromPeaks(
        analysis.peaks,
        _durationMs,
        windowMs: windowMs,
      );
      approximate = false;
    } else {
      final maxStart = math.max(0, _durationMs - windowMs);
      startMs = ((maxStart * 0.4).round()).clamp(0, maxStart).toInt();
      approximate = true;
    }
    final endMs = math.min(_durationMs, startMs + _mode.maxDurationMs);
    setState(() {
      _startMs = startMs.toDouble();
      _endMs = endMs.toDouble();
      _autoHighlighting = false;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            approximate
                ? l10n.autoHighlightApprox
                : l10n.autoHighlightDone(formatClock(startMs)),
          ),
        ),
      );
  }

  Future<bool> _confirmExit() async {
    final l10n = AppLocalizations.of(context);
    final result = await showDialog<bool>(
      context: context,
      builder: (BuildContext ctx) => AlertDialog(
        title: Text(l10n.editorExitTitle),
        content: Text(l10n.editorExitBody),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(l10n.actionCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(l10n.actionDiscard),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  Future<void> _create() async {
    final l10n = AppLocalizations.of(context);
    final selectedMs = (_endMs - _startMs).round();
    if (selectedMs < WaveformAnalyzer.minSelectionMs) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.trimTooShort)));
      return;
    }
    await _stopPreview();
    if (!mounted) return;

    final state = AppScope.of(context);
    final safeName = sanitizeFileName(
      _nameController.text,
      fallback: l10n.defaultRingtoneName,
    );
    final extension = Platform.isIOS ? 'm4r' : 'm4a';
    final now = DateTime.now();
    final directory = await state.ringtonesDirectory();
    final outputPath = p.join(
      directory.path,
      buildRingtoneFileName(
        displayName: safeName,
        extension: extension,
        timestampMs: now.millisecondsSinceEpoch,
      ),
    );
    if (!mounted) return;

    setState(() => _creating = true);
    final navigator = Navigator.of(context);
    unawaited(
      showModalBottomSheet<void>(
        context: context,
        isDismissible: false,
        enableDrag: false,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (_) =>
            _CreatingSheet(title: l10n.creatingTitle, body: l10n.creatingBody),
      ),
    );

    try {
      final result = await _processor.export(
        ExportRequest(
          inputPath: widget.sourcePath,
          outputPath: outputPath,
          startMs: _startMs.round(),
          endMs: _endMs.round(),
          fadeInMs: (_fadeIn * 1000).round(),
          fadeOutMs: (_fadeOut * 1000).round(),
          volumeBoost: _volumeBoost,
        ),
      );
      final item = RingtoneItem(
        id: 'rt_${now.millisecondsSinceEpoch}',
        name: safeName,
        filePath: result.outputPath.isEmpty ? outputPath : result.outputPath,
        durationMs: result.durationMs > 0 ? result.durationMs : selectedMs,
        sizeBytes: result.sizeBytes,
        format: extension,
        mode: _mode,
        createdAt: now,
      );
      await state.addRingtone(item);
      if (!mounted) return;
      navigator.pop(); // Close the progress sheet.
      setState(() => _creating = false);
      await navigator.pushReplacement(
        MaterialPageRoute<void>(builder: (_) => ExportScreen(item: item)),
      );
    } catch (_) {
      if (!mounted) return;
      navigator.pop();
      setState(() => _creating = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(l10n.exportFailed)));
    }
  }

  Future<void> _handlePop(bool didPop) async {
    if (didPop) return;
    if (_creating) return;
    if (_loading || _error) {
      Navigator.of(context).pop();
      return;
    }
    final leave = await _confirmExit();
    if (leave && mounted) {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (bool didPop, Object? result) {
        _handlePop(didPop);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(l10n.editorTitle)),
        body: _loading
            ? _LoadingView(
                title: l10n.editorAnalyzing,
                fileName: widget.displayName,
              )
            : _error
            ? _ErrorView(
                message: l10n.editorAnalyzeFailed,
                retryLabel: l10n.actionRetry,
                backLabel: l10n.actionClose,
                onRetry: _load,
                onBack: () => Navigator.of(context).pop(),
              )
            : _buildEditor(context),
        bottomNavigationBar: (!_loading && !_error)
            ? SafeArea(
                minimum: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: FilledButton.icon(
                  onPressed: _creating ? null : _create,
                  icon: const Icon(Icons.graphic_eq_rounded),
                  label: Text(
                    _mode == RingtoneMode.ringtone
                        ? l10n.createRingtone
                        : l10n.createNotification,
                  ),
                ),
              )
            : null,
      ),
    );
  }

  Widget _buildEditor(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final analysis = _analysis!;
    final selectedMs = math.max(0, (_endMs - _startMs).round());

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: <Widget>[
        SizedBox(
          width: double.infinity,
          child: ModeSelector(mode: _mode, onChanged: _onModeChanged),
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Icon(
              _mode == RingtoneMode.ringtone
                  ? Icons.ring_volume_rounded
                  : Icons.notifications_rounded,
              size: 15,
              color: scheme.primary,
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                _mode == RingtoneMode.ringtone
                    ? l10n.modeRingtoneHint
                    : l10n.modeNotificationHint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          _mode == RingtoneMode.ringtone
              ? l10n.maxDurationNotice
              : l10n.maxDurationNoticeNotification,
          style: theme.textTheme.bodySmall?.copyWith(
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              ListenableBuilder(
                listenable: _player,
                builder: (BuildContext context, Widget? child) {
                  return WaveformTrimmer(
                    peaks: analysis.peaks,
                    durationMs: _durationMs,
                    startMs: _startMs,
                    endMs: _endMs,
                    maxDurationMs: _mode.maxDurationMs,
                    minSelectionMs: WaveformAnalyzer.minSelectionMs,
                    playheadMs: _player.isPlaying
                        ? _player.position.inMilliseconds.toDouble()
                        : null,
                    onChanged: _onSelectionChanged,
                  );
                },
              ),
              const SizedBox(height: 12),
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          l10n.selectionRange(
                            formatClockPrecise(_startMs.round()),
                            formatClockPrecise(_endMs.round()),
                          ),
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          l10n.selectedDuration(
                            l10n.secondsValue(
                              formatSecondsCompact(selectedMs / 1000),
                            ),
                          ),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              FilledButton.tonalIcon(
                onPressed: _autoHighlighting ? null : _autoHighlight,
                icon: _autoHighlighting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome_rounded, size: 18),
                label: Text(
                  _autoHighlighting
                      ? l10n.autoHighlighting
                      : l10n.autoHighlight,
                ),
              ),
            ],
          ),
        ),
        if (!analysis.hasWaveform)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(
                  Icons.info_outline_rounded,
                  size: 15,
                  color: scheme.onSurfaceVariant,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    l10n.waveformFallback,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 14),
        Center(
          child: ListenableBuilder(
            listenable: _player,
            builder: (BuildContext context, Widget? child) {
              final playing = _player.isPlaying;
              return OutlinedButton.icon(
                onPressed: _togglePreview,
                icon: Icon(
                  playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                ),
                label: Text(playing ? l10n.previewStop : l10n.previewPlay),
              );
            },
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
          decoration: BoxDecoration(
            color: scheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            children: <Widget>[
              _SliderTile(
                label: l10n.fadeIn,
                icon: Icons.trending_up_rounded,
                valueText: l10n.secondsValue(formatSecondsCompact(_fadeIn)),
                value: _fadeIn,
                min: 0,
                max: 3,
                divisions: 12,
                onChanged: (double value) {
                  _stopPreview();
                  setState(() => _fadeIn = value);
                },
              ),
              _SliderTile(
                label: l10n.fadeOut,
                icon: Icons.trending_down_rounded,
                valueText: l10n.secondsValue(formatSecondsCompact(_fadeOut)),
                value: _fadeOut,
                min: 0,
                max: 3,
                divisions: 12,
                onChanged: (double value) {
                  _stopPreview();
                  setState(() => _fadeOut = value);
                },
              ),
              _SliderTile(
                label: l10n.volumeBoost,
                icon: Icons.volume_up_rounded,
                valueText: l10n.percentValue(
                  (_volumeBoost * 100).round().toString(),
                ),
                value: _volumeBoost,
                min: 1,
                max: 2,
                divisions: 10,
                onChanged: (double value) {
                  _stopPreview();
                  setState(() => _volumeBoost = value);
                },
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          l10n.outputNameLabel,
          style: theme.textTheme.labelLarge?.copyWith(
            fontWeight: FontWeight.w700,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _nameController,
          maxLength: 48,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            hintText: l10n.outputNameHint,
            counterText: '',
            prefixIcon: const Icon(Icons.edit_rounded, size: 20),
          ),
        ),
      ],
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.label,
    required this.icon,
    required this.valueText,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.onChanged,
  });

  final String label;
  final IconData icon;
  final String valueText;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Icon(icon, size: 17, color: scheme.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              valueText,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w800,
                color: scheme.primary,
              ),
            ),
          ],
        ),
        SliderTheme(
          data: SliderTheme.of(context).copyWith(trackHeight: 4),
          child: Slider(
            value: value.clamp(min, max).toDouble(),
            min: min,
            max: max,
            divisions: divisions,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }
}

class _LoadingView extends StatelessWidget {
  const _LoadingView({required this.title, required this.fileName});

  final String title;
  final String fileName;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const CircularProgressIndicator(),
            const SizedBox(height: 20),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              fileName,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({
    required this.message,
    required this.retryLabel,
    required this.backLabel,
    required this.onRetry,
    required this.onBack,
  });

  final String message;
  final String retryLabel;
  final String backLabel;
  final VoidCallback onRetry;
  final VoidCallback onBack;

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
            Icon(Icons.error_outline_rounded, size: 44, color: scheme.error),
            const SizedBox(height: 14),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                OutlinedButton(onPressed: onBack, child: Text(backLabel)),
                const SizedBox(width: 12),
                FilledButton(onPressed: onRetry, child: Text(retryLabel)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CreatingSheet extends StatelessWidget {
  const _CreatingSheet({required this.title, required this.body});

  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return PopScope(
      canPop: false,
      child: Material(
        color: scheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                const SizedBox(
                  width: 44,
                  height: 44,
                  child: CircularProgressIndicator(strokeWidth: 4),
                ),
                const SizedBox(height: 18),
                Text(
                  title,
                  textAlign: TextAlign.center,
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
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
