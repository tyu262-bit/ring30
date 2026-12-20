import 'dart:io';

import 'package:flutter/foundation.dart';

import 'models/app_settings.dart';
import 'models/ringtone_item.dart';
import 'models/ringtone_mode.dart';
import 'services/library_repository.dart';
import 'services/settings_repository.dart';

/// App-wide state: persisted settings + the on-device ringtone library.
class AppState extends ChangeNotifier {
  AppState({
    LibraryRepository? libraryRepository,
    SettingsRepository? settingsRepository,
  }) : _libraryRepository = libraryRepository ?? const LibraryRepository(),
       _settingsRepository = settingsRepository ?? const SettingsRepository();

  final LibraryRepository _libraryRepository;
  final SettingsRepository _settingsRepository;

  AppSettings _settings = const AppSettings();
  List<RingtoneItem> _library = <RingtoneItem>[];
  bool _isLoaded = false;

  AppSettings get settings => _settings;
  List<RingtoneItem> get library => List<RingtoneItem>.unmodifiable(_library);
  bool get isLoaded => _isLoaded;

  /// Up to three most recent ringtones for the Home screen preview.
  List<RingtoneItem> get recent => _library.take(3).toList(growable: false);

  Future<void> load() async {
    final settings = await _settingsRepository.load();
    final library = await _libraryRepository.load();
    _settings = settings;
    _library = library;
    _isLoaded = true;
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings next) async {
    _settings = next;
    notifyListeners();
    await _settingsRepository.save(next);
  }

  Future<void> setLocaleCode(String code) {
    return updateSettings(_settings.copyWith(localeCode: code));
  }

  Future<void> setDefaultMode(RingtoneMode mode) {
    return updateSettings(_settings.copyWith(defaultMode: mode));
  }

  Future<void> setDefaultFade(double seconds) {
    return updateSettings(
      _settings.copyWith(
        defaultFadeSeconds: seconds.clamp(0.0, 3.0).toDouble(),
      ),
    );
  }

  /// Folder where exported ringtone files are written.
  Future<Directory> ringtonesDirectory() =>
      _libraryRepository.ringtonesDirectory();

  Future<void> addRingtone(RingtoneItem item) async {
    _library = <RingtoneItem>[
      item,
      ..._library.where((existing) => existing.id != item.id),
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    notifyListeners();
    await _libraryRepository.save(_library);
  }

  Future<void> renameRingtone(String id, String newName) async {
    _library = <RingtoneItem>[
      for (final item in _library)
        if (item.id == id) item.copyWith(name: newName) else item,
    ];
    notifyListeners();
    await _libraryRepository.save(_library);
  }

  Future<void> deleteRingtone(String id) async {
    final removed = _library.where((item) => item.id == id).toList();
    _library = _library.where((item) => item.id != id).toList();
    notifyListeners();
    await _libraryRepository.save(_library);
    for (final item in removed) {
      await _libraryRepository.deleteFile(item.filePath);
    }
  }

  bool containsRingtone(String id) => _library.any((item) => item.id == id);
}
