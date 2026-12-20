import 'package:flutter/services.dart';

/// Outcome of a "Set as Ringtone / Notification" request on Android.
enum RingtoneApplyStatus {
  /// Saved to the device's Ringtones/Notifications folder and set as default.
  ok,

  /// The app lacks `WRITE_SETTINGS`; the caller should open system settings.
  needPermission,

  /// The file could not be saved or applied.
  failed,

  /// Not implemented on this platform (iOS uses the GarageBand flow).
  unsupported,
}

/// Talks to the Android ringtone setter in `MainActivity.kt`.
class RingtoneSetter {
  const RingtoneSetter({this.channel = _defaultChannel});

  static const MethodChannel _defaultChannel = MethodChannel(
    'com.tyu262.ring30/audio',
  );

  final MethodChannel channel;

  Future<RingtoneApplyStatus> setAsRingtone({
    required String filePath,
    required String displayName,
  }) {
    return _apply('setAsRingtone', filePath, displayName);
  }

  Future<RingtoneApplyStatus> setAsNotification({
    required String filePath,
    required String displayName,
  }) {
    return _apply('setAsNotification', filePath, displayName);
  }

  Future<RingtoneApplyStatus> _apply(
    String method,
    String filePath,
    String displayName,
  ) async {
    try {
      final result = await channel.invokeMethod<String>(
        method,
        <String, Object>{'path': filePath, 'name': displayName},
      );
      switch (result) {
        case 'ok':
          return RingtoneApplyStatus.ok;
        case 'need_permission':
          return RingtoneApplyStatus.needPermission;
        default:
          return RingtoneApplyStatus.failed;
      }
    } on PlatformException {
      return RingtoneApplyStatus.failed;
    } on MissingPluginException {
      return RingtoneApplyStatus.unsupported;
    }
  }

  /// Whether the app may change system ringtones (`Settings.System.canWrite`).
  Future<bool> canWriteSettings() async {
    try {
      return await channel.invokeMethod<bool>('canWriteSettings') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// Opens the system "Modify system settings" screen for Ring30.
  Future<bool> openWriteSettings() async {
    try {
      return await channel.invokeMethod<bool>('openWriteSettings') ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }
}
