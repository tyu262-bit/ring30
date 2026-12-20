/// Target kind of an exported tone.
enum RingtoneMode {
  ringtone(maxDurationMs: 30000, apiName: 'ringtone'),
  notification(maxDurationMs: 5000, apiName: 'notification');

  const RingtoneMode({required this.maxDurationMs, required this.apiName});

  /// Maximum selection length enforced by the editor and native exporters.
  final int maxDurationMs;

  /// Stable identifier persisted in localStorage / JSON.
  final String apiName;

  static RingtoneMode fromName(String? name) {
    for (final mode in RingtoneMode.values) {
      if (mode.apiName == name) return mode;
    }
    return RingtoneMode.ringtone;
  }
}
