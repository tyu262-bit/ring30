import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

/// Small wrapper around [AudioPlayer] that previews a bounded segment.
///
/// Used by the editor (plays only the selected range), the export screen and
/// the library. Playback is local-only (`DeviceFileSource`).
class PreviewPlayer extends ChangeNotifier {
  PreviewPlayer({AudioPlayer? player}) : _player = player ?? AudioPlayer();

  final AudioPlayer _player;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<void>? _completeSubscription;

  bool _playing = false;
  bool _disposed = false;
  Duration _position = Duration.zero;
  Duration _start = Duration.zero;
  Duration _end = Duration.zero;
  String? _currentPath;
  double _volume = 1.0;

  bool get isPlaying => _playing;
  Duration get position => _position;
  Duration get start => _start;
  Duration get end => _end;
  String? get currentPath => _currentPath;

  /// Starts playing `[start, end)` of the file at [path].
  Future<void> playRange({
    required String path,
    required Duration start,
    required Duration end,
    double volume = 1.0,
  }) async {
    await _cancelSubscriptions();
    try {
      await _player.stop();
    } catch (_) {
      // Nothing was playing.
    }

    _currentPath = path;
    _start = start;
    _end = end;
    _position = start;
    _volume = volume.clamp(0.0, 1.0).toDouble();

    await _player.setReleaseMode(ReleaseMode.stop);
    await _player.setVolume(_volume);
    await _player.play(DeviceFileSource(path), position: start);

    _playing = true;
    _notify();

    _positionSubscription = _player.onPositionChanged.listen((position) {
      if (!_playing) return;
      if (position >= _end) {
        _position = _end;
        stop();
        return;
      }
      _position = position;
      _notify();
    });
    _completeSubscription = _player.onPlayerComplete.listen((_) {
      if (!_playing) return;
      _playing = false;
      _notify();
    });
  }

  Future<void> pause() async {
    if (!_playing) return;
    try {
      await _player.pause();
    } catch (_) {
      // Ignore pause failures on an already released player.
    }
    _playing = false;
    _notify();
  }

  Future<void> resume() async {
    if (_playing) return;
    final path = _currentPath;
    if (path == null) return;
    if (_position >= _end || _position <= _start) {
      await playRange(path: path, start: _start, end: _end, volume: _volume);
      return;
    }
    try {
      await _player.resume();
      _playing = true;
      _notify();
    } catch (_) {
      await playRange(path: path, start: _start, end: _end, volume: _volume);
    }
  }

  Future<void> stop() async {
    await _cancelSubscriptions();
    try {
      await _player.stop();
    } catch (_) {
      // Player may already be stopped.
    }
    if (_playing) {
      _playing = false;
    }
    _notify();
  }

  Future<void> _cancelSubscriptions() async {
    await _positionSubscription?.cancel();
    _positionSubscription = null;
    await _completeSubscription?.cancel();
    _completeSubscription = null;
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _positionSubscription?.cancel();
    _completeSubscription?.cancel();
    _player.dispose();
    super.dispose();
  }
}
