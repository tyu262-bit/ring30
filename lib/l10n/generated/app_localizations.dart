import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
    Locale('ko'),
    Locale('zh'),
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  ];

  /// No description provided for @actionCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get actionCancel;

  /// No description provided for @actionClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get actionClose;

  /// No description provided for @actionDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get actionDelete;

  /// No description provided for @actionDiscard.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get actionDiscard;

  /// No description provided for @actionDone.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get actionDone;

  /// No description provided for @actionRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get actionRetry;

  /// No description provided for @actionSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get actionSave;

  /// No description provided for @androidNeedPermissionBody.
  ///
  /// In en, this message translates to:
  /// **'Android asks for permission to change system settings. On the next screen, turn on “Allow permission from this source”, then come back and tap again.'**
  String get androidNeedPermissionBody;

  /// No description provided for @androidNeedPermissionTitle.
  ///
  /// In en, this message translates to:
  /// **'One more permission needed'**
  String get androidNeedPermissionTitle;

  /// No description provided for @androidNotificationSet.
  ///
  /// In en, this message translates to:
  /// **'Notification sound set!'**
  String get androidNotificationSet;

  /// No description provided for @androidOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get androidOpenSettings;

  /// No description provided for @androidRingtoneSet.
  ///
  /// In en, this message translates to:
  /// **'Ringtone set!'**
  String get androidRingtoneSet;

  /// androidSavedToFolder
  ///
  /// In en, this message translates to:
  /// **'Also saved to your phone’s {folder} folder.'**
  String androidSavedToFolder(String folder);

  /// androidSetFailed
  ///
  /// In en, this message translates to:
  /// **'Couldn’t set it automatically. You can pick {name} in Settings → Sound & vibration.'**
  String androidSetFailed(String name);

  /// No description provided for @androidSetNotification.
  ///
  /// In en, this message translates to:
  /// **'Set as Notification'**
  String get androidSetNotification;

  /// No description provided for @androidSetRingtone.
  ///
  /// In en, this message translates to:
  /// **'Set as Ringtone'**
  String get androidSetRingtone;

  /// No description provided for @androidSettingInProgress.
  ///
  /// In en, this message translates to:
  /// **'Applying…'**
  String get androidSettingInProgress;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Ring30'**
  String get appName;

  /// No description provided for @appTagline.
  ///
  /// In en, this message translates to:
  /// **'Turn any song or video into your ringtone in 30 seconds.'**
  String get appTagline;

  /// No description provided for @autoHighlight.
  ///
  /// In en, this message translates to:
  /// **'Auto Highlight'**
  String get autoHighlight;

  /// No description provided for @autoHighlightApprox.
  ///
  /// In en, this message translates to:
  /// **'Waveform not available — picked a section near the middle.'**
  String get autoHighlightApprox;

  /// autoHighlightDone
  ///
  /// In en, this message translates to:
  /// **'Jumped to the highlight at {time}'**
  String autoHighlightDone(String time);

  /// No description provided for @autoHighlighting.
  ///
  /// In en, this message translates to:
  /// **'Finding the best part…'**
  String get autoHighlighting;

  /// No description provided for @createAnother.
  ///
  /// In en, this message translates to:
  /// **'Create another'**
  String get createAnother;

  /// No description provided for @createNotification.
  ///
  /// In en, this message translates to:
  /// **'Create Notification'**
  String get createNotification;

  /// No description provided for @createRingtone.
  ///
  /// In en, this message translates to:
  /// **'Create Ringtone'**
  String get createRingtone;

  /// No description provided for @creatingBody.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on your phone.'**
  String get creatingBody;

  /// No description provided for @creatingTitle.
  ///
  /// In en, this message translates to:
  /// **'Rendering your tone…'**
  String get creatingTitle;

  /// No description provided for @defaultRingtoneName.
  ///
  /// In en, this message translates to:
  /// **'My ringtone'**
  String get defaultRingtoneName;

  /// No description provided for @editorAnalyzeFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not read the audio in this file.'**
  String get editorAnalyzeFailed;

  /// No description provided for @editorAnalyzing.
  ///
  /// In en, this message translates to:
  /// **'Reading the audio…'**
  String get editorAnalyzing;

  /// No description provided for @editorExitBody.
  ///
  /// In en, this message translates to:
  /// **'Your selection and settings will be lost.'**
  String get editorExitBody;

  /// No description provided for @editorExitTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard this edit?'**
  String get editorExitTitle;

  /// No description provided for @editorTitle.
  ///
  /// In en, this message translates to:
  /// **'Trim & Edit'**
  String get editorTitle;

  /// No description provided for @exportDurationLabel.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get exportDurationLabel;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not create the ringtone. Please try again.'**
  String get exportFailed;

  /// No description provided for @exportFormatLabel.
  ///
  /// In en, this message translates to:
  /// **'Format'**
  String get exportFormatLabel;

  /// No description provided for @exportIosIntro.
  ///
  /// In en, this message translates to:
  /// **'Apple only allows ringtones to be set through GarageBand. It takes about a minute:'**
  String get exportIosIntro;

  /// No description provided for @exportIosSectionTitle.
  ///
  /// In en, this message translates to:
  /// **'Set it on iPhone with GarageBand'**
  String get exportIosSectionTitle;

  /// No description provided for @exportPausePreview.
  ///
  /// In en, this message translates to:
  /// **'Pause preview'**
  String get exportPausePreview;

  /// No description provided for @exportPlayPreview.
  ///
  /// In en, this message translates to:
  /// **'Play preview'**
  String get exportPlayPreview;

  /// No description provided for @exportPlaybackFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not play this file.'**
  String get exportPlaybackFailed;

  /// No description provided for @exportReadyHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your ringtone is ready!'**
  String get exportReadyHeadline;

  /// No description provided for @exportSavedNote.
  ///
  /// In en, this message translates to:
  /// **'Saved to your Ring30 library'**
  String get exportSavedNote;

  /// No description provided for @exportSizeLabel.
  ///
  /// In en, this message translates to:
  /// **'Size'**
  String get exportSizeLabel;

  /// No description provided for @exportTitle.
  ///
  /// In en, this message translates to:
  /// **'Export & Apply'**
  String get exportTitle;

  /// No description provided for @fadeIn.
  ///
  /// In en, this message translates to:
  /// **'Fade in'**
  String get fadeIn;

  /// No description provided for @fadeOut.
  ///
  /// In en, this message translates to:
  /// **'Fade out'**
  String get fadeOut;

  /// No description provided for @folderNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get folderNotifications;

  /// No description provided for @folderRingtones.
  ///
  /// In en, this message translates to:
  /// **'Ringtones'**
  String get folderRingtones;

  /// No description provided for @homeEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Import a song or a video clip to make your first ringtone.'**
  String get homeEmptyBody;

  /// No description provided for @homeEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No ringtones yet'**
  String get homeEmptyTitle;

  /// No description provided for @homeHeadline.
  ///
  /// In en, this message translates to:
  /// **'Your favorite sound, in 30 seconds'**
  String get homeHeadline;

  /// No description provided for @homeRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recently created'**
  String get homeRecentTitle;

  /// No description provided for @homeSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get homeSeeAll;

  /// No description provided for @homeSubhead.
  ///
  /// In en, this message translates to:
  /// **'Cut a ringtone or notification sound from your own music and videos. Everything happens on your phone.'**
  String get homeSubhead;

  /// No description provided for @importFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not open that file. Please try another one.'**
  String get importFailed;

  /// No description provided for @importMusicSubtitle.
  ///
  /// In en, this message translates to:
  /// **'MP3 · M4A · WAV · AAC · FLAC · OGG'**
  String get importMusicSubtitle;

  /// No description provided for @importMusicTitle.
  ///
  /// In en, this message translates to:
  /// **'Import Music'**
  String get importMusicTitle;

  /// No description provided for @importVideoSubtitle.
  ///
  /// In en, this message translates to:
  /// **'MP4 · MOV · MKV — audio is pulled out on device'**
  String get importVideoSubtitle;

  /// No description provided for @importVideoTitle.
  ///
  /// In en, this message translates to:
  /// **'Extract from Video'**
  String get importVideoTitle;

  /// No description provided for @iosOpenGarageBand.
  ///
  /// In en, this message translates to:
  /// **'Open in GarageBand'**
  String get iosOpenGarageBand;

  /// No description provided for @iosShareHint.
  ///
  /// In en, this message translates to:
  /// **'GarageBand not installed? Share the file to Files, then import it in GarageBand later.'**
  String get iosShareHint;

  /// No description provided for @iosStep1Body.
  ///
  /// In en, this message translates to:
  /// **'Tap “Open in GarageBand” below and choose GarageBand from the share sheet. Ring30 hands over a ready .m4r file.'**
  String get iosStep1Body;

  /// No description provided for @iosStep1Title.
  ///
  /// In en, this message translates to:
  /// **'Open in GarageBand'**
  String get iosStep1Title;

  /// No description provided for @iosStep2Body.
  ///
  /// In en, this message translates to:
  /// **'Long-press the track that appears, tap Share, then choose Ringtone.'**
  String get iosStep2Body;

  /// No description provided for @iosStep2Title.
  ///
  /// In en, this message translates to:
  /// **'Share as Ringtone'**
  String get iosStep2Title;

  /// No description provided for @iosStep3Body.
  ///
  /// In en, this message translates to:
  /// **'Go to Settings → Sounds & Haptics → Ringtone and select your new tone.'**
  String get iosStep3Body;

  /// No description provided for @iosStep3Title.
  ///
  /// In en, this message translates to:
  /// **'Choose it in Settings'**
  String get iosStep3Title;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageJapanese.
  ///
  /// In en, this message translates to:
  /// **'日本語'**
  String get languageJapanese;

  /// No description provided for @languageKorean.
  ///
  /// In en, this message translates to:
  /// **'한국어'**
  String get languageKorean;

  /// No description provided for @languageSimplifiedChinese.
  ///
  /// In en, this message translates to:
  /// **'简体中文'**
  String get languageSimplifiedChinese;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageTraditionalChinese.
  ///
  /// In en, this message translates to:
  /// **'繁體中文'**
  String get languageTraditionalChinese;

  /// libraryCountLabel
  ///
  /// In en, this message translates to:
  /// **'{count} saved'**
  String libraryCountLabel(String count);

  /// libraryDeleteBody
  ///
  /// In en, this message translates to:
  /// **'“{name}” will be removed from your phone.'**
  String libraryDeleteBody(String name);

  /// No description provided for @libraryDeleteTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this ringtone?'**
  String get libraryDeleteTitle;

  /// No description provided for @libraryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Deleted'**
  String get libraryDeleted;

  /// No description provided for @libraryEmptyAction.
  ///
  /// In en, this message translates to:
  /// **'Create a ringtone'**
  String get libraryEmptyAction;

  /// No description provided for @libraryEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Ringtones you create will be saved here.'**
  String get libraryEmptyBody;

  /// No description provided for @libraryEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here yet'**
  String get libraryEmptyTitle;

  /// No description provided for @libraryExportApply.
  ///
  /// In en, this message translates to:
  /// **'Export & Apply'**
  String get libraryExportApply;

  /// No description provided for @libraryFileMissing.
  ///
  /// In en, this message translates to:
  /// **'File not found on this device'**
  String get libraryFileMissing;

  /// libraryItemMeta
  ///
  /// In en, this message translates to:
  /// **'{duration} · {size}'**
  String libraryItemMeta(String duration, String size);

  /// No description provided for @libraryRename.
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get libraryRename;

  /// No description provided for @libraryRenameHint.
  ///
  /// In en, this message translates to:
  /// **'Ringtone name'**
  String get libraryRenameHint;

  /// No description provided for @libraryRenameTitle.
  ///
  /// In en, this message translates to:
  /// **'Rename ringtone'**
  String get libraryRenameTitle;

  /// No description provided for @libraryRenamed.
  ///
  /// In en, this message translates to:
  /// **'Renamed'**
  String get libraryRenamed;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get libraryTitle;

  /// No description provided for @maxDurationNotice.
  ///
  /// In en, this message translates to:
  /// **'Ring30 ringtones can be up to 30 seconds.'**
  String get maxDurationNotice;

  /// No description provided for @maxDurationNoticeNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification sounds can be up to 5 seconds.'**
  String get maxDurationNoticeNotification;

  /// No description provided for @modeNotification.
  ///
  /// In en, this message translates to:
  /// **'Notification'**
  String get modeNotification;

  /// No description provided for @modeNotificationHint.
  ///
  /// In en, this message translates to:
  /// **'Up to 5 seconds'**
  String get modeNotificationHint;

  /// No description provided for @modeRingtone.
  ///
  /// In en, this message translates to:
  /// **'Ringtone'**
  String get modeRingtone;

  /// No description provided for @modeRingtoneHint.
  ///
  /// In en, this message translates to:
  /// **'Up to 30 seconds'**
  String get modeRingtoneHint;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @outputNameHint.
  ///
  /// In en, this message translates to:
  /// **'My ringtone'**
  String get outputNameHint;

  /// No description provided for @outputNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Ringtone name'**
  String get outputNameLabel;

  /// percentValue
  ///
  /// In en, this message translates to:
  /// **'{value}%'**
  String percentValue(String value);

  /// No description provided for @pickerMusicDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose an audio file'**
  String get pickerMusicDialogTitle;

  /// No description provided for @pickerVideoDialogTitle.
  ///
  /// In en, this message translates to:
  /// **'Choose a video file'**
  String get pickerVideoDialogTitle;

  /// No description provided for @previewPlay.
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get previewPlay;

  /// No description provided for @previewStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get previewStop;

  /// No description provided for @privacyBadge.
  ///
  /// In en, this message translates to:
  /// **'100% on-device · No server'**
  String get privacyBadge;

  /// No description provided for @saveToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Save to Library'**
  String get saveToLibrary;

  /// No description provided for @savedToLibrary.
  ///
  /// In en, this message translates to:
  /// **'Saved to Library'**
  String get savedToLibrary;

  /// secondsValue
  ///
  /// In en, this message translates to:
  /// **'{value}s'**
  String secondsValue(String value);

  /// selectedDuration
  ///
  /// In en, this message translates to:
  /// **'{duration} selected'**
  String selectedDuration(String duration);

  /// No description provided for @selectionLabel.
  ///
  /// In en, this message translates to:
  /// **'Selection'**
  String get selectionLabel;

  /// selectionRange
  ///
  /// In en, this message translates to:
  /// **'{start} – {end}'**
  String selectionRange(String end, String start);

  /// No description provided for @settingsAboutSection.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settingsAboutSection;

  /// No description provided for @settingsDefaultFade.
  ///
  /// In en, this message translates to:
  /// **'Default fade in / out'**
  String get settingsDefaultFade;

  /// No description provided for @settingsDefaultMode.
  ///
  /// In en, this message translates to:
  /// **'Default cut length'**
  String get settingsDefaultMode;

  /// No description provided for @settingsDefaultsSection.
  ///
  /// In en, this message translates to:
  /// **'New ringtone defaults'**
  String get settingsDefaultsSection;

  /// No description provided for @settingsLanguageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settingsLanguageSection;

  /// No description provided for @settingsPrivacyPoint1.
  ///
  /// In en, this message translates to:
  /// **'No server or upload — audio is processed locally.'**
  String get settingsPrivacyPoint1;

  /// No description provided for @settingsPrivacyPoint2.
  ///
  /// In en, this message translates to:
  /// **'No account or sign-in required.'**
  String get settingsPrivacyPoint2;

  /// No description provided for @settingsPrivacyPoint3.
  ///
  /// In en, this message translates to:
  /// **'No ads, no tracking, no data collection.'**
  String get settingsPrivacyPoint3;

  /// No description provided for @settingsPrivacySection.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settingsPrivacySection;

  /// No description provided for @settingsPrivacyStatement.
  ///
  /// In en, this message translates to:
  /// **'100% processed on your device. No files leave your phone. No accounts, no ads, no analytics.'**
  String get settingsPrivacyStatement;

  /// No description provided for @settingsSupport.
  ///
  /// In en, this message translates to:
  /// **'Support'**
  String get settingsSupport;

  /// No description provided for @settingsSupportEmailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get settingsSupportEmailLabel;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// settingsVersion
  ///
  /// In en, this message translates to:
  /// **'Version {version}'**
  String settingsVersion(String version);

  /// No description provided for @shareFile.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareFile;

  /// No description provided for @trimEndHandle.
  ///
  /// In en, this message translates to:
  /// **'Trim end'**
  String get trimEndHandle;

  /// No description provided for @trimStartHandle.
  ///
  /// In en, this message translates to:
  /// **'Trim start'**
  String get trimStartHandle;

  /// No description provided for @trimTooShort.
  ///
  /// In en, this message translates to:
  /// **'Select at least 1 second.'**
  String get trimTooShort;

  /// No description provided for @volumeBoost.
  ///
  /// In en, this message translates to:
  /// **'Volume boost'**
  String get volumeBoost;

  /// No description provided for @waveformFallback.
  ///
  /// In en, this message translates to:
  /// **'Waveform preview isn’t available for this file, but trimming still works.'**
  String get waveformFallback;

  /// No description provided for @zoomIn.
  ///
  /// In en, this message translates to:
  /// **'Zoom in'**
  String get zoomIn;

  /// No description provided for @zoomOut.
  ///
  /// In en, this message translates to:
  /// **'Zoom out'**
  String get zoomOut;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja', 'ko', 'zh'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+script codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.scriptCode) {
          case 'Hant':
            return AppLocalizationsZhHant();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
