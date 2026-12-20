import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../l10n/generated/app_localizations.dart';
import '../utils/formatters.dart';

/// Interactive, zoomable waveform trimmer.
///
/// * Drag the round handles to move the start / end of the selection.
/// * Drag inside the selection to move the whole segment.
/// * Drag outside the selection (when zoomed in) to pan the view.
/// * The time ruler and a live playhead are drawn by a [CustomPainter].
class WaveformTrimmer extends StatefulWidget {
  const WaveformTrimmer({
    super.key,
    required this.peaks,
    required this.durationMs,
    required this.startMs,
    required this.endMs,
    required this.maxDurationMs,
    required this.onChanged,
    this.playheadMs,
    this.minSelectionMs = 1000,
    this.height = 188,
  });

  /// Normalized `0..1` waveform bars. Empty list renders a soft placeholder.
  final List<double> peaks;
  final int durationMs;
  final double startMs;
  final double endMs;
  final int maxDurationMs;
  final double? playheadMs;
  final int minSelectionMs;
  final double height;
  final void Function(double startMs, double endMs) onChanged;

  @override
  State<WaveformTrimmer> createState() => _WaveformTrimmerState();
}

enum _DragMode { none, start, end, region, pan }

class _WaveformTrimmerState extends State<WaveformTrimmer> {
  static const double _minZoom = 1.0;
  static const double _maxZoom = 8.0;

  double _zoom = 1.0;
  double _viewStartMs = 0;
  double _width = 1;

  _DragMode _dragMode = _DragMode.none;
  double _dragAnchorTimeMs = 0;
  double _dragStartMs = 0;
  double _dragEndMs = 0;
  double _panAnchorViewStartMs = 0;

  double get _durationMs => math.max(1, widget.durationMs).toDouble();
  double get _viewDurationMs => _durationMs / _zoom;
  double get _maxViewStartMs => math.max(0.0, _durationMs - _viewDurationMs);

  double _clampViewStart(double value) =>
      value.clamp(0.0, _maxViewStartMs).toDouble();

  double _xToMs(double x) =>
      _viewStartMs + (x / math.max(1.0, _width)) * _viewDurationMs;

  @override
  void didUpdateWidget(covariant WaveformTrimmer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.durationMs != widget.durationMs) {
      _viewStartMs = _clampViewStart(_viewStartMs);
    }
    final selectionChanged =
        oldWidget.startMs != widget.startMs || oldWidget.endMs != widget.endMs;
    if (selectionChanged && _dragMode == _DragMode.none) {
      _revealSelection();
    }
  }

  void _revealSelection() {
    if (_zoom <= 1.0) {
      _viewStartMs = 0;
      return;
    }
    final viewEnd = _viewStartMs + _viewDurationMs;
    var next = _viewStartMs;
    if (widget.startMs < _viewStartMs) {
      next = widget.startMs;
    } else if (widget.endMs > viewEnd) {
      next = widget.endMs - _viewDurationMs;
    }
    _viewStartMs = _clampViewStart(next);
  }

  void _changeZoom(double next) {
    final clamped = next.clamp(_minZoom, _maxZoom).toDouble();
    if (clamped == _zoom) return;
    final center = (widget.startMs + widget.endMs) / 2;
    setState(() {
      _zoom = clamped;
      _viewStartMs = _clampViewStart(center - _viewDurationMs / 2);
      _revealSelection();
    });
  }

  void _onDragStart(DragStartDetails details) {
    final x = details.localPosition.dx;
    final startX = (widget.startMs - _viewStartMs) / _viewDurationMs * _width;
    final endX = (widget.endMs - _viewStartMs) / _viewDurationMs * _width;
    const handleSlop = 28.0;
    final distanceToStart = (x - startX).abs();
    final distanceToEnd = (x - endX).abs();
    if (distanceToStart <= handleSlop && distanceToStart <= distanceToEnd) {
      _dragMode = _DragMode.start;
    } else if (distanceToEnd <= handleSlop) {
      _dragMode = _DragMode.end;
    } else if (x > startX && x < endX) {
      _dragMode = _DragMode.region;
    } else {
      _dragMode = _DragMode.pan;
    }
    _dragAnchorTimeMs = _xToMs(x);
    _dragStartMs = widget.startMs;
    _dragEndMs = widget.endMs;
    _panAnchorViewStartMs = _viewStartMs;
  }

  void _onDragUpdate(DragUpdateDetails details) {
    final deltaMs = _xToMs(details.localPosition.dx) - _dragAnchorTimeMs;
    switch (_dragMode) {
      case _DragMode.none:
        return;
      case _DragMode.start:
        final minStart = math.max(
          0.0,
          _dragEndMs - widget.maxDurationMs.toDouble(),
        );
        final maxStart = _dragEndMs - widget.minSelectionMs;
        if (maxStart < minStart) return;
        final next = (_dragStartMs + deltaMs)
            .clamp(minStart, maxStart)
            .toDouble();
        widget.onChanged(next, _dragEndMs);
      case _DragMode.end:
        final minEnd = _dragStartMs + widget.minSelectionMs;
        final maxEnd = math.min(
          _durationMs,
          _dragStartMs + widget.maxDurationMs.toDouble(),
        );
        if (maxEnd < minEnd) return;
        final next = (_dragEndMs + deltaMs).clamp(minEnd, maxEnd).toDouble();
        widget.onChanged(_dragStartMs, next);
      case _DragMode.region:
        final shift = deltaMs
            .clamp(-_dragStartMs, _durationMs - _dragEndMs)
            .toDouble();
        widget.onChanged(_dragStartMs + shift, _dragEndMs + shift);
      case _DragMode.pan:
        setState(() {
          _viewStartMs = _clampViewStart(_panAnchorViewStartMs - deltaMs);
        });
    }
  }

  void _onDragEnd(DragEndDetails details) {
    _dragMode = _DragMode.none;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                l10n.selectionLabel,
                style: theme.textTheme.labelLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            _ZoomButton(
              icon: Icons.zoom_out_rounded,
              tooltip: l10n.zoomOut,
              onPressed: _zoom > _minZoom ? () => _changeZoom(_zoom / 2) : null,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                '${_zoom.toStringAsFixed(_zoom < 2 ? 1 : 0)}×',
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ),
            _ZoomButton(
              icon: Icons.zoom_in_rounded,
              tooltip: l10n.zoomIn,
              onPressed: _zoom < _maxZoom ? () => _changeZoom(_zoom * 2) : null,
            ),
          ],
        ),
        const SizedBox(height: 8),
        LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            _width = math.max(1.0, constraints.maxWidth);
            _viewStartMs = _clampViewStart(_viewStartMs);
            return Semantics(
              label: l10n.selectionLabel,
              value: l10n.selectionRange(
                formatClockPrecise(widget.startMs.round()),
                formatClockPrecise(widget.endMs.round()),
              ),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onHorizontalDragStart: _onDragStart,
                onHorizontalDragUpdate: _onDragUpdate,
                onHorizontalDragEnd: _onDragEnd,
                child: CustomPaint(
                  key: const ValueKey<String>('ring30-waveform-canvas'),
                  size: Size(_width, widget.height),
                  painter: _WaveformPainter(
                    peaks: widget.peaks,
                    durationMs: _durationMs,
                    viewStartMs: _viewStartMs,
                    viewDurationMs: _viewDurationMs,
                    startMs: widget.startMs,
                    endMs: widget.endMs,
                    playheadMs: widget.playheadMs,
                    activeColor: scheme.primary,
                    inactiveColor: scheme.onSurfaceVariant.withValues(
                      alpha: 0.30,
                    ),
                    placeholderColor: scheme.onSurfaceVariant.withValues(
                      alpha: 0.18,
                    ),
                    trackColor: scheme.surfaceContainerHighest.withValues(
                      alpha: isDark ? 0.55 : 0.8,
                    ),
                    selectionFill: scheme.primary.withValues(alpha: 0.09),
                    handleColor: scheme.primary,
                    gripColor: scheme.onPrimary,
                    textColor: scheme.onSurfaceVariant,
                    gridColor: scheme.outlineVariant.withValues(alpha: 0.7),
                    playheadColor: scheme.tertiary,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _ZoomButton extends StatelessWidget {
  const _ZoomButton({
    required this.icon,
    required this.tooltip,
    required this.onPressed,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      tooltip: tooltip,
      visualDensity: VisualDensity.compact,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      padding: EdgeInsets.zero,
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({
    required this.peaks,
    required this.durationMs,
    required this.viewStartMs,
    required this.viewDurationMs,
    required this.startMs,
    required this.endMs,
    required this.playheadMs,
    required this.activeColor,
    required this.inactiveColor,
    required this.placeholderColor,
    required this.trackColor,
    required this.selectionFill,
    required this.handleColor,
    required this.gripColor,
    required this.textColor,
    required this.gridColor,
    required this.playheadColor,
  });

  final List<double> peaks;
  final double durationMs;
  final double viewStartMs;
  final double viewDurationMs;
  final double startMs;
  final double endMs;
  final double? playheadMs;
  final Color activeColor;
  final Color inactiveColor;
  final Color placeholderColor;
  final Color trackColor;
  final Color selectionFill;
  final Color handleColor;
  final Color gripColor;
  final Color textColor;
  final Color gridColor;
  final Color playheadColor;

  static const double _rulerHeight = 24;
  static const double _bottomPadding = 10;

  @override
  void paint(Canvas canvas, Size size) {
    final width = size.width;
    final height = size.height;
    final track = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, width, height),
      const Radius.circular(18),
    );
    canvas.drawRRect(track, Paint()..color = trackColor);

    final waveTop = _rulerHeight + 8;
    final waveBottom = height - _bottomPadding;
    final waveHeight = waveBottom - waveTop;
    final midY = waveTop + waveHeight / 2;

    _paintRuler(canvas, width);

    final hasRealPeaks = peaks.isNotEmpty;
    const pitch = 5.0;
    const barWidth = 3.0;
    final columnCount = math.max(1, (width / pitch).floor());
    final barPaint = Paint()..strokeCap = StrokeCap.round;

    for (var i = 0; i < columnCount; i++) {
      final centerX = i * pitch + pitch / 2;
      final timeMs = viewStartMs + (centerX / width) * viewDurationMs;
      double value;
      if (hasRealPeaks) {
        final t0 = viewStartMs + (i * pitch / width) * viewDurationMs;
        final t1 = viewStartMs + ((i + 1) * pitch / width) * viewDurationMs;
        var i0 = ((t0 / durationMs) * peaks.length).floor().clamp(
          0,
          peaks.length - 1,
        );
        var i1 = ((t1 / durationMs) * peaks.length).ceil().clamp(
          1,
          peaks.length,
        );
        if (i1 <= i0) i1 = math.min(peaks.length, i0 + 1);
        value = 0;
        for (var k = i0; k < i1; k++) {
          if (peaks[k] > value) value = peaks[k];
        }
      } else {
        // Gentle deterministic placeholder wave so the editor never looks broken.
        value =
            0.22 +
            0.2 * (0.5 + 0.5 * math.sin(i * 0.55)) +
            0.14 * (0.5 + 0.5 * math.sin(i * 0.19 + 1.3));
      }
      final barHeight = math.max(
        4.0,
        value.clamp(0.0, 1.0) * waveHeight * 0.92,
      );
      final inside = timeMs >= startMs && timeMs <= endMs;
      barPaint.color = inside
          ? activeColor
          : (hasRealPeaks ? inactiveColor : placeholderColor);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(
            centerX - barWidth / 2,
            midY - barHeight / 2,
            barWidth,
            barHeight,
          ),
          const Radius.circular(1.5),
        ),
        barPaint,
      );
    }

    final xStart = ((startMs - viewStartMs) / viewDurationMs * width)
        .clamp(0.0, width)
        .toDouble();
    final xEnd = ((endMs - viewStartMs) / viewDurationMs * width)
        .clamp(0.0, width)
        .toDouble();
    if (xEnd > xStart) {
      final selectionRect = Rect.fromLTRB(
        xStart,
        waveTop - 4,
        xEnd,
        waveBottom + 4,
      );
      final selectionRRect = RRect.fromRectAndRadius(
        selectionRect,
        const Radius.circular(10),
      );
      canvas.drawRRect(selectionRRect, Paint()..color = selectionFill);
      canvas.drawRRect(
        selectionRRect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6
          ..color = activeColor.withValues(alpha: 0.7),
      );
    }

    _paintHandle(canvas, xStart, waveTop - 8, waveBottom + 8);
    _paintHandle(canvas, xEnd, waveTop - 8, waveBottom + 8);

    final playhead = playheadMs;
    if (playhead != null &&
        playhead >= viewStartMs &&
        playhead <= viewStartMs + viewDurationMs) {
      final x = ((playhead - viewStartMs) / viewDurationMs * width)
          .clamp(0.0, width)
          .toDouble();
      canvas.drawLine(
        Offset(x, _rulerHeight),
        Offset(x, waveBottom + 6),
        Paint()
          ..color = playheadColor
          ..strokeWidth = 2
          ..strokeCap = StrokeCap.round,
      );
      canvas.drawCircle(
        Offset(x, _rulerHeight),
        4.5,
        Paint()..color = playheadColor,
      );
    }
  }

  void _paintRuler(Canvas canvas, double width) {
    const steps = <int>[
      1000,
      2000,
      5000,
      10000,
      15000,
      30000,
      60000,
      120000,
      300000,
      600000,
      1200000,
    ];
    final msPerPixel = viewDurationMs / math.max(1.0, width);
    const minLabelSpacing = 64.0;
    var stepMs = steps.last;
    for (final step in steps) {
      if (step / msPerPixel >= minLabelSpacing) {
        stepMs = step;
        break;
      }
    }
    final firstTick = (viewStartMs / stepMs).ceil() * stepMs;
    final viewEnd = viewStartMs + viewDurationMs;
    final tickPaint = Paint()
      ..color = gridColor
      ..strokeWidth = 1.2;

    for (var t = firstTick; t <= viewEnd + 0.5; t += stepMs) {
      final x = ((t - viewStartMs) / viewDurationMs * width)
          .clamp(0.0, width)
          .toDouble();
      canvas.drawLine(Offset(x, 0), Offset(x, 5), tickPaint);
      final painter = TextPainter(
        text: TextSpan(
          text: formatClock(t.round()),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final labelX = (x + 4).clamp(0.0, width - painter.width).toDouble();
      painter.paint(canvas, Offset(labelX, 5));
    }
  }

  void _paintHandle(Canvas canvas, double x, double top, double bottom) {
    const handleWidth = 10.0;
    final rect = RRect.fromRectAndRadius(
      Rect.fromLTRB(x - handleWidth / 2, top, x + handleWidth / 2, bottom),
      const Radius.circular(6),
    );
    canvas.drawRRect(rect, Paint()..color = handleColor);
    final gripPaint = Paint()
      ..color = gripColor
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    final midY = (top + bottom) / 2;
    canvas.drawLine(
      Offset(x - 2, midY - 6),
      Offset(x - 2, midY + 6),
      gripPaint,
    );
    canvas.drawLine(
      Offset(x + 2, midY - 6),
      Offset(x + 2, midY + 6),
      gripPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _WaveformPainter oldDelegate) {
    return oldDelegate.peaks != peaks ||
        oldDelegate.durationMs != durationMs ||
        oldDelegate.viewStartMs != viewStartMs ||
        oldDelegate.viewDurationMs != viewDurationMs ||
        oldDelegate.startMs != startMs ||
        oldDelegate.endMs != endMs ||
        oldDelegate.playheadMs != playheadMs ||
        oldDelegate.activeColor != activeColor ||
        oldDelegate.inactiveColor != inactiveColor ||
        oldDelegate.placeholderColor != placeholderColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.selectionFill != selectionFill ||
        oldDelegate.handleColor != handleColor ||
        oldDelegate.gripColor != gripColor ||
        oldDelegate.textColor != textColor ||
        oldDelegate.gridColor != gridColor ||
        oldDelegate.playheadColor != playheadColor;
  }
}
