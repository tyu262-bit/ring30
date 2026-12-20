// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionClose => 'Close';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionDiscard => 'Discard';

  @override
  String get actionDone => 'Done';

  @override
  String get actionRetry => 'Try again';

  @override
  String get actionSave => 'Save';

  @override
  String get androidNeedPermissionBody =>
      'Android asks for permission to change system settings. On the next screen, turn on “Allow permission from this source”, then come back and tap again.';

  @override
  String get androidNeedPermissionTitle => 'One more permission needed';

  @override
  String get androidNotificationSet => 'Notification sound set!';

  @override
  String get androidOpenSettings => 'Open settings';

  @override
  String get androidRingtoneSet => 'Ringtone set!';

  @override
  String androidSavedToFolder(String folder) {
    return 'Also saved to your phone’s $folder folder.';
  }

  @override
  String androidSetFailed(String name) {
    return 'Couldn’t set it automatically. You can pick $name in Settings → Sound & vibration.';
  }

  @override
  String get androidSetNotification => 'Set as Notification';

  @override
  String get androidSetRingtone => 'Set as Ringtone';

  @override
  String get androidSettingInProgress => 'Applying…';

  @override
  String get appName => 'Ring30';

  @override
  String get appTagline =>
      'Turn any song or video into your ringtone in 30 seconds.';

  @override
  String get autoHighlight => 'Auto Highlight';

  @override
  String get autoHighlightApprox =>
      'Waveform not available — picked a section near the middle.';

  @override
  String autoHighlightDone(String time) {
    return 'Jumped to the highlight at $time';
  }

  @override
  String get autoHighlighting => 'Finding the best part…';

  @override
  String get createAnother => 'Create another';

  @override
  String get createNotification => 'Create Notification';

  @override
  String get createRingtone => 'Create Ringtone';

  @override
  String get creatingBody => 'Everything stays on your phone.';

  @override
  String get creatingTitle => 'Rendering your tone…';

  @override
  String get defaultRingtoneName => 'My ringtone';

  @override
  String get editorAnalyzeFailed => 'Could not read the audio in this file.';

  @override
  String get editorAnalyzing => 'Reading the audio…';

  @override
  String get editorExitBody => 'Your selection and settings will be lost.';

  @override
  String get editorExitTitle => 'Discard this edit?';

  @override
  String get editorTitle => 'Trim & Edit';

  @override
  String get exportDurationLabel => 'Duration';

  @override
  String get exportFailed => 'Could not create the ringtone. Please try again.';

  @override
  String get exportFormatLabel => 'Format';

  @override
  String get exportIosIntro =>
      'Apple only allows ringtones to be set through GarageBand. It takes about a minute:';

  @override
  String get exportIosSectionTitle => 'Set it on iPhone with GarageBand';

  @override
  String get exportPausePreview => 'Pause preview';

  @override
  String get exportPlayPreview => 'Play preview';

  @override
  String get exportPlaybackFailed => 'Could not play this file.';

  @override
  String get exportReadyHeadline => 'Your ringtone is ready!';

  @override
  String get exportSavedNote => 'Saved to your Ring30 library';

  @override
  String get exportSizeLabel => 'Size';

  @override
  String get exportTitle => 'Export & Apply';

  @override
  String get fadeIn => 'Fade in';

  @override
  String get fadeOut => 'Fade out';

  @override
  String get folderNotifications => 'Notifications';

  @override
  String get folderRingtones => 'Ringtones';

  @override
  String get homeEmptyBody =>
      'Import a song or a video clip to make your first ringtone.';

  @override
  String get homeEmptyTitle => 'No ringtones yet';

  @override
  String get homeHeadline => 'Your favorite sound, in 30 seconds';

  @override
  String get homeRecentTitle => 'Recently created';

  @override
  String get homeSeeAll => 'See all';

  @override
  String get homeSubhead =>
      'Cut a ringtone or notification sound from your own music and videos. Everything happens on your phone.';

  @override
  String get importFailed =>
      'Could not open that file. Please try another one.';

  @override
  String get importMusicSubtitle => 'MP3 · M4A · WAV · AAC · FLAC · OGG';

  @override
  String get importMusicTitle => 'Import Music';

  @override
  String get importVideoSubtitle =>
      'MP4 · MOV · MKV — audio is pulled out on device';

  @override
  String get importVideoTitle => 'Extract from Video';

  @override
  String get iosOpenGarageBand => 'Open in GarageBand';

  @override
  String get iosShareHint =>
      'GarageBand not installed? Share the file to Files, then import it in GarageBand later.';

  @override
  String get iosStep1Body =>
      'Tap “Open in GarageBand” below and choose GarageBand from the share sheet. Ring30 hands over a ready .m4r file.';

  @override
  String get iosStep1Title => 'Open in GarageBand';

  @override
  String get iosStep2Body =>
      'Long-press the track that appears, tap Share, then choose Ringtone.';

  @override
  String get iosStep2Title => 'Share as Ringtone';

  @override
  String get iosStep3Body =>
      'Go to Settings → Sounds & Haptics → Ringtone and select your new tone.';

  @override
  String get iosStep3Title => 'Choose it in Settings';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String libraryCountLabel(String count) {
    return '$count saved';
  }

  @override
  String libraryDeleteBody(String name) {
    return '“$name” will be removed from your phone.';
  }

  @override
  String get libraryDeleteTitle => 'Delete this ringtone?';

  @override
  String get libraryDeleted => 'Deleted';

  @override
  String get libraryEmptyAction => 'Create a ringtone';

  @override
  String get libraryEmptyBody => 'Ringtones you create will be saved here.';

  @override
  String get libraryEmptyTitle => 'Nothing here yet';

  @override
  String get libraryExportApply => 'Export & Apply';

  @override
  String get libraryFileMissing => 'File not found on this device';

  @override
  String libraryItemMeta(String duration, String size) {
    return '$duration · $size';
  }

  @override
  String get libraryRename => 'Rename';

  @override
  String get libraryRenameHint => 'Ringtone name';

  @override
  String get libraryRenameTitle => 'Rename ringtone';

  @override
  String get libraryRenamed => 'Renamed';

  @override
  String get libraryTitle => 'Library';

  @override
  String get maxDurationNotice => 'Ring30 ringtones can be up to 30 seconds.';

  @override
  String get maxDurationNoticeNotification =>
      'Notification sounds can be up to 5 seconds.';

  @override
  String get modeNotification => 'Notification';

  @override
  String get modeNotificationHint => 'Up to 5 seconds';

  @override
  String get modeRingtone => 'Ringtone';

  @override
  String get modeRingtoneHint => 'Up to 30 seconds';

  @override
  String get navHome => 'Home';

  @override
  String get navLibrary => 'Library';

  @override
  String get navSettings => 'Settings';

  @override
  String get outputNameHint => 'My ringtone';

  @override
  String get outputNameLabel => 'Ringtone name';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get pickerMusicDialogTitle => 'Choose an audio file';

  @override
  String get pickerVideoDialogTitle => 'Choose a video file';

  @override
  String get previewPlay => 'Preview';

  @override
  String get previewStop => 'Stop';

  @override
  String get privacyBadge => '100% on-device · No server';

  @override
  String get saveToLibrary => 'Save to Library';

  @override
  String get savedToLibrary => 'Saved to Library';

  @override
  String secondsValue(String value) {
    return '${value}s';
  }

  @override
  String selectedDuration(String duration) {
    return '$duration selected';
  }

  @override
  String get selectionLabel => 'Selection';

  @override
  String selectionRange(String end, String start) {
    return '$start – $end';
  }

  @override
  String get settingsAboutSection => 'About';

  @override
  String get settingsDefaultFade => 'Default fade in / out';

  @override
  String get settingsDefaultMode => 'Default cut length';

  @override
  String get settingsDefaultsSection => 'New ringtone defaults';

  @override
  String get settingsLanguageSection => 'Language';

  @override
  String get settingsPrivacyPoint1 =>
      'No server or upload — audio is processed locally.';

  @override
  String get settingsPrivacyPoint2 => 'No account or sign-in required.';

  @override
  String get settingsPrivacyPoint3 =>
      'No ads, no tracking, no data collection.';

  @override
  String get settingsPrivacySection => 'Privacy';

  @override
  String get settingsPrivacyStatement =>
      '100% processed on your device. No files leave your phone. No accounts, no ads, no analytics.';

  @override
  String get settingsSupport => 'Support';

  @override
  String get settingsSupportEmailLabel => 'Email';

  @override
  String get settingsTitle => 'Settings';

  @override
  String settingsVersion(String version) {
    return 'Version $version';
  }

  @override
  String get shareFile => 'Share';

  @override
  String get trimEndHandle => 'Trim end';

  @override
  String get trimStartHandle => 'Trim start';

  @override
  String get trimTooShort => 'Select at least 1 second.';

  @override
  String get volumeBoost => 'Volume boost';

  @override
  String get waveformFallback =>
      'Waveform preview isn’t available for this file, but trimming still works.';

  @override
  String get zoomIn => 'Zoom in';

  @override
  String get zoomOut => 'Zoom out';
}
