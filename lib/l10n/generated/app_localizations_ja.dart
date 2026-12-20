// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get actionCancel => 'キャンセル';

  @override
  String get actionClose => '閉じる';

  @override
  String get actionDelete => '削除';

  @override
  String get actionDiscard => '破棄';

  @override
  String get actionDone => '完了';

  @override
  String get actionRetry => '再試行';

  @override
  String get actionSave => '保存';

  @override
  String get androidNeedPermissionBody =>
      'Android がシステム設定の変更許可を求めています。次の画面で「この提供元のアプリを許可」をオンにして戻り、もう一度タップしてください。';

  @override
  String get androidNeedPermissionTitle => 'あと1つだけ権限が必要です';

  @override
  String get androidNotificationSet => '通知音に設定しました！';

  @override
  String get androidOpenSettings => '設定を開く';

  @override
  String get androidRingtoneSet => '着信音に設定しました！';

  @override
  String androidSavedToFolder(String folder) {
    return '端末の $folder フォルダにも保存しました。';
  }

  @override
  String androidSetFailed(String name) {
    return '自動で設定できませんでした。「設定 → サウンドとバイブレーション」から $name を選んでください。';
  }

  @override
  String get androidSetNotification => '通知音に設定';

  @override
  String get androidSetRingtone => '着信音に設定';

  @override
  String get androidSettingInProgress => '適用中…';

  @override
  String get appName => 'Ring30';

  @override
  String get appTagline => 'どんな曲も動画も、30秒で着信音に。';

  @override
  String get autoHighlight => '自動ハイライト';

  @override
  String get autoHighlightApprox => '波形を取得できなかったため、中央付近の区間を選びました。';

  @override
  String autoHighlightDone(String time) {
    return '$time のハイライトへ移動しました';
  }

  @override
  String get autoHighlighting => '一番盛り上がる部分を探しています…';

  @override
  String get createAnother => 'もう1つ作成';

  @override
  String get createNotification => '通知音を作成';

  @override
  String get createRingtone => '着信音を作成';

  @override
  String get creatingBody => '処理はすべて端末内で行われます。';

  @override
  String get creatingTitle => '着信音を作成しています…';

  @override
  String get defaultRingtoneName => 'マイ着信音';

  @override
  String get editorAnalyzeFailed => 'このファイルの音声を読み込めませんでした。';

  @override
  String get editorAnalyzing => '音声を読み込んでいます…';

  @override
  String get editorExitBody => '選択範囲と設定が失われます。';

  @override
  String get editorExitTitle => '編集を破棄しますか？';

  @override
  String get editorTitle => 'トリムと編集';

  @override
  String get exportDurationLabel => '長さ';

  @override
  String get exportFailed => '着信音を作成できませんでした。もう一度お試しください。';

  @override
  String get exportFormatLabel => '形式';

  @override
  String get exportIosIntro =>
      'Apple の仕様により、着信音は GarageBand を経由して設定します。1分ほどで完了します：';

  @override
  String get exportIosSectionTitle => 'iPhone では GarageBand で設定します';

  @override
  String get exportPausePreview => '一時停止';

  @override
  String get exportPlayPreview => 'プレビュー再生';

  @override
  String get exportPlaybackFailed => 'このファイルを再生できませんでした。';

  @override
  String get exportReadyHeadline => '着信音ができました！';

  @override
  String get exportSavedNote => 'Ring30 ライブラリに保存しました';

  @override
  String get exportSizeLabel => 'サイズ';

  @override
  String get exportTitle => '書き出しと適用';

  @override
  String get fadeIn => 'フェードイン';

  @override
  String get fadeOut => 'フェードアウト';

  @override
  String get folderNotifications => 'Notifications';

  @override
  String get folderRingtones => 'Ringtones';

  @override
  String get homeEmptyBody => '曲や動画クリップを読み込んで、最初の着信音を作りましょう。';

  @override
  String get homeEmptyTitle => '着信音はまだありません';

  @override
  String get homeHeadline => 'お気に入りの音を、30秒の着信音に';

  @override
  String get homeRecentTitle => '最近作成した着信音';

  @override
  String get homeSeeAll => 'すべて見る';

  @override
  String get homeSubhead => '自分の音楽や動画から着信音・通知音を切り出せます。処理はすべて端末内で完結します。';

  @override
  String get importFailed => 'ファイルを開けませんでした。別のファイルでお試しください。';

  @override
  String get importMusicSubtitle => 'MP3 · M4A · WAV · AAC · FLAC · OGG';

  @override
  String get importMusicTitle => '音楽を読み込む';

  @override
  String get importVideoSubtitle => 'MP4 · MOV · MKV — 端末内で音声だけを取り出します';

  @override
  String get importVideoTitle => '動画から音声を抽出';

  @override
  String get iosOpenGarageBand => 'GarageBand で開く';

  @override
  String get iosShareHint =>
      'GarageBand がない場合は「ファイル」に共有し、後から GarageBand に読み込めます。';

  @override
  String get iosStep1Body =>
      '下の「GarageBand で開く」をタップし、共有シートから GarageBand を選びます。Ring30 がそのまま使える .m4r ファイルを渡します。';

  @override
  String get iosStep1Title => 'GarageBand で開く';

  @override
  String get iosStep2Body => '表示されたトラックを長押しし、「共有」→「着信音」を選びます。';

  @override
  String get iosStep2Title => '着信音として共有';

  @override
  String get iosStep3Body => '「設定 → サウンドと触覚 → 着信音」を開き、新しい着信音を選びます。';

  @override
  String get iosStep3Title => '設定で選択';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get languageSystem => 'システムの言語';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String libraryCountLabel(String count) {
    return '$count 件保存';
  }

  @override
  String libraryDeleteBody(String name) {
    return '「$name」を端末から削除します。';
  }

  @override
  String get libraryDeleteTitle => 'この着信音を削除しますか？';

  @override
  String get libraryDeleted => '削除しました';

  @override
  String get libraryEmptyAction => '着信音を作成する';

  @override
  String get libraryEmptyBody => '作成した着信音がここに保存されます。';

  @override
  String get libraryEmptyTitle => 'まだ何もありません';

  @override
  String get libraryExportApply => '書き出し・適用';

  @override
  String get libraryFileMissing => '端末内にファイルが見つかりません';

  @override
  String libraryItemMeta(String duration, String size) {
    return '$duration · $size';
  }

  @override
  String get libraryRename => '名前を変更';

  @override
  String get libraryRenameHint => '着信音の名前';

  @override
  String get libraryRenameTitle => '着信音の名前を変更';

  @override
  String get libraryRenamed => '名前を変更しました';

  @override
  String get libraryTitle => 'ライブラリ';

  @override
  String get maxDurationNotice => '着信音は最大30秒まで作成できます。';

  @override
  String get maxDurationNoticeNotification => '通知音は最大5秒まで作成できます。';

  @override
  String get modeNotification => '通知音';

  @override
  String get modeNotificationHint => '最大5秒';

  @override
  String get modeRingtone => '着信音';

  @override
  String get modeRingtoneHint => '最大30秒';

  @override
  String get navHome => 'ホーム';

  @override
  String get navLibrary => 'ライブラリ';

  @override
  String get navSettings => '設定';

  @override
  String get outputNameHint => 'マイ着信音';

  @override
  String get outputNameLabel => '着信音の名前';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get pickerMusicDialogTitle => '音声ファイルを選択';

  @override
  String get pickerVideoDialogTitle => '動画ファイルを選択';

  @override
  String get previewPlay => '試聴';

  @override
  String get previewStop => '停止';

  @override
  String get privacyBadge => '100% 端末内処理 · サーバー不要';

  @override
  String get saveToLibrary => 'ライブラリに保存';

  @override
  String get savedToLibrary => 'ライブラリに保存済み';

  @override
  String secondsValue(String value) {
    return '$value秒';
  }

  @override
  String selectedDuration(String duration) {
    return '$duration 選択中';
  }

  @override
  String get selectionLabel => '選択範囲';

  @override
  String selectionRange(String end, String start) {
    return '$start – $end';
  }

  @override
  String get settingsAboutSection => 'このアプリについて';

  @override
  String get settingsDefaultFade => 'デフォルトのフェードイン / アウト';

  @override
  String get settingsDefaultMode => 'デフォルトの切り出し長さ';

  @override
  String get settingsDefaultsSection => '新規着信音のデフォルト';

  @override
  String get settingsLanguageSection => '言語';

  @override
  String get settingsPrivacyPoint1 => 'サーバーもアップロードもなし — 音声は端末内だけで処理されます。';

  @override
  String get settingsPrivacyPoint2 => 'アカウントやログインは不要です。';

  @override
  String get settingsPrivacyPoint3 => '広告・トラッキング・データ収集はありません。';

  @override
  String get settingsPrivacySection => 'プライバシー';

  @override
  String get settingsPrivacyStatement =>
      '処理は100%端末内で行われます。ファイルが端末の外に出ることはありません。アカウント・広告・解析ツールもありません。';

  @override
  String get settingsSupport => 'サポート';

  @override
  String get settingsSupportEmailLabel => 'メール';

  @override
  String get settingsTitle => '設定';

  @override
  String settingsVersion(String version) {
    return 'バージョン $version';
  }

  @override
  String get shareFile => '共有';

  @override
  String get trimEndHandle => '終了位置';

  @override
  String get trimStartHandle => '開始位置';

  @override
  String get trimTooShort => '1秒以上を選択してください。';

  @override
  String get volumeBoost => '音量ブースト';

  @override
  String get waveformFallback => 'このファイルは波形プレビューを表示できませんが、トリムは可能です。';

  @override
  String get zoomIn => '拡大';

  @override
  String get zoomOut => '縮小';
}
