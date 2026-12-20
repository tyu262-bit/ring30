import 'package:path/path.dart' as p;

import 'ringtone_mode.dart';

/// A ringtone created by the user and stored on device.
class RingtoneItem {
  const RingtoneItem({
    required this.id,
    required this.name,
    required this.filePath,
    required this.durationMs,
    required this.sizeBytes,
    required this.format,
    required this.mode,
    required this.createdAt,
  });

  final String id;
  final String name;
  final String filePath;
  final int durationMs;
  final int sizeBytes;

  /// File extension without a dot (`m4r` on iOS, `m4a` on Android).
  final String format;
  final RingtoneMode mode;
  final DateTime createdAt;

  String get fileName => p.basename(filePath);

  RingtoneItem copyWith({String? name}) {
    return RingtoneItem(
      id: id,
      name: name ?? this.name,
      filePath: filePath,
      durationMs: durationMs,
      sizeBytes: sizeBytes,
      format: format,
      mode: mode,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'filePath': filePath,
      'durationMs': durationMs,
      'sizeBytes': sizeBytes,
      'format': format,
      'mode': mode.apiName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory RingtoneItem.fromJson(Map<String, dynamic> json) {
    return RingtoneItem(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? 'Ringtone',
      filePath: json['filePath'] as String? ?? '',
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
      sizeBytes: (json['sizeBytes'] as num?)?.toInt() ?? 0,
      format: json['format'] as String? ?? 'm4a',
      mode: RingtoneMode.fromName(json['mode'] as String?),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}
