import 'dart:convert';
import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/ringtone_item.dart';

/// Stores Ring30's library metadata in a local JSON file:
/// `<app documents>/Ring30/ringtones.json`
///
/// Exported tones live in `<app documents>/Ring30/ringtones/`.
class LibraryRepository {
  const LibraryRepository();

  Future<Directory> _baseDirectory() async {
    final documents = await getApplicationDocumentsDirectory();
    final directory = Directory(p.join(documents.path, 'Ring30'));
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  /// Directory that holds exported ringtone files.
  Future<Directory> ringtonesDirectory() async {
    final base = await _baseDirectory();
    final directory = Directory(p.join(base.path, 'ringtones'));
    if (!await directory.exists()) {
      await directory.create(recursive: true);
    }
    return directory;
  }

  Future<File> _libraryFile() async {
    final base = await _baseDirectory();
    return File(p.join(base.path, 'ringtones.json'));
  }

  Future<List<RingtoneItem>> load() async {
    try {
      final file = await _libraryFile();
      if (!await file.exists()) return <RingtoneItem>[];
      final decoded = jsonDecode(await file.readAsString());
      if (decoded is! List) return <RingtoneItem>[];
      final items = <RingtoneItem>[];
      for (final raw in decoded) {
        if (raw is Map) {
          items.add(RingtoneItem.fromJson(Map<String, dynamic>.from(raw)));
        }
      }
      items.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      return items;
    } catch (_) {
      return <RingtoneItem>[];
    }
  }

  Future<void> save(List<RingtoneItem> items) async {
    final file = await _libraryFile();
    final temp = File('${file.path}.tmp');
    await temp.writeAsString(
      jsonEncode(items.map((item) => item.toJson()).toList()),
      flush: true,
    );
    if (await file.exists()) {
      await file.delete();
    }
    await temp.rename(file.path);
  }

  Future<void> deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Best effort: metadata is already gone.
    }
  }
}
