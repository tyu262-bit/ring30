// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get actionCancel => '取消';

  @override
  String get actionClose => '关闭';

  @override
  String get actionDelete => '删除';

  @override
  String get actionDiscard => '放弃';

  @override
  String get actionDone => '完成';

  @override
  String get actionRetry => '重试';

  @override
  String get actionSave => '保存';

  @override
  String get androidNeedPermissionBody =>
      'Android 需要“修改系统设置”权限。请在下一个页面开启“允许来自此来源的权限”，然后返回并再次点击。';

  @override
  String get androidNeedPermissionTitle => '还需要一项权限';

  @override
  String get androidNotificationSet => '已设为通知音！';

  @override
  String get androidOpenSettings => '打开设置';

  @override
  String get androidRingtoneSet => '已设为铃声！';

  @override
  String androidSavedToFolder(String folder) {
    return '同时已保存到手机的 $folder 文件夹。';
  }

  @override
  String androidSetFailed(String name) {
    return '无法自动设置，请在“设置 → 声音和振动”中手动选择 $name。';
  }

  @override
  String get androidSetNotification => '设为通知音';

  @override
  String get androidSetRingtone => '设为铃声';

  @override
  String get androidSettingInProgress => '正在应用…';

  @override
  String get appName => 'Ring30';

  @override
  String get appTagline => '任何歌曲或视频，30秒变成专属铃声。';

  @override
  String get autoHighlight => '智能高光';

  @override
  String get autoHighlightApprox => '无法获取波形，已为你选中中间附近的片段。';

  @override
  String autoHighlightDone(String time) {
    return '已跳到 $time 的高光片段';
  }

  @override
  String get autoHighlighting => '正在寻找最精彩的部分…';

  @override
  String get createAnother => '再做一个';

  @override
  String get createNotification => '制作通知音';

  @override
  String get createRingtone => '制作铃声';

  @override
  String get creatingBody => '所有内容都留在你的手机里。';

  @override
  String get creatingTitle => '正在生成铃声…';

  @override
  String get defaultRingtoneName => '我的铃声';

  @override
  String get editorAnalyzeFailed => '无法读取此文件中的音频。';

  @override
  String get editorAnalyzing => '正在读取音频…';

  @override
  String get editorExitBody => '所选片段和设置将会丢失。';

  @override
  String get editorExitTitle => '放弃本次编辑？';

  @override
  String get editorTitle => '裁剪与编辑';

  @override
  String get exportDurationLabel => '时长';

  @override
  String get exportFailed => '无法制作铃声，请重试。';

  @override
  String get exportFormatLabel => '格式';

  @override
  String get exportIosIntro => '按 Apple 的规则，铃声需要借助 GarageBand 设置，大约一分钟：';

  @override
  String get exportIosSectionTitle => '在 iPhone 上用 GarageBand 设置';

  @override
  String get exportPausePreview => '暂停';

  @override
  String get exportPlayPreview => '播放预览';

  @override
  String get exportPlaybackFailed => '无法播放此文件。';

  @override
  String get exportReadyHeadline => '铃声已就绪！';

  @override
  String get exportSavedNote => '已保存到 Ring30 铃声库';

  @override
  String get exportSizeLabel => '大小';

  @override
  String get exportTitle => '导出与应用';

  @override
  String get fadeIn => '淡入';

  @override
  String get fadeOut => '淡出';

  @override
  String get folderNotifications => 'Notifications';

  @override
  String get folderRingtones => 'Ringtones';

  @override
  String get homeEmptyBody => '导入一首歌或一段视频，制作你的第一个铃声吧。';

  @override
  String get homeEmptyTitle => '还没有铃声';

  @override
  String get homeHeadline => '喜欢的音乐，30秒变铃声';

  @override
  String get homeRecentTitle => '最近制作';

  @override
  String get homeSeeAll => '查看全部';

  @override
  String get homeSubhead => '从自己的音乐和视频中截取铃声或通知音，全程只在手机本地处理。';

  @override
  String get importFailed => '无法打开该文件，请换一个试试。';

  @override
  String get importMusicSubtitle => 'MP3 · M4A · WAV · AAC · FLAC · OGG';

  @override
  String get importMusicTitle => '导入音乐';

  @override
  String get importVideoSubtitle => 'MP4 · MOV · MKV — 在设备上提取音频';

  @override
  String get importVideoTitle => '从视频提取';

  @override
  String get iosOpenGarageBand => '用 GarageBand 打开';

  @override
  String get iosShareHint => '没有安装 GarageBand？可以先分享到“文件”，之后再导入 GarageBand。';

  @override
  String get iosStep1Body =>
      '点击下方“用 GarageBand 打开”，在分享菜单中选择 GarageBand。Ring30 会交出可直接使用的 .m4r 文件。';

  @override
  String get iosStep1Title => '用 GarageBand 打开';

  @override
  String get iosStep2Body => '长按出现的音轨，点击“分享”，然后选择“铃声”。';

  @override
  String get iosStep2Title => '分享为铃声';

  @override
  String get iosStep3Body => '前往“设置 → 声音与触感 → 电话铃声”，选择你的新铃声。';

  @override
  String get iosStep3Title => '在设置中选择';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get languageSystem => '跟随系统';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String libraryCountLabel(String count) {
    return '已保存 $count 个';
  }

  @override
  String libraryDeleteBody(String name) {
    return '“$name”将从手机中删除。';
  }

  @override
  String get libraryDeleteTitle => '删除这个铃声？';

  @override
  String get libraryDeleted => '已删除';

  @override
  String get libraryEmptyAction => '制作铃声';

  @override
  String get libraryEmptyBody => '你制作的铃声会保存在这里。';

  @override
  String get libraryEmptyTitle => '这里还是空的';

  @override
  String get libraryExportApply => '导出与应用';

  @override
  String get libraryFileMissing => '设备上找不到该文件';

  @override
  String libraryItemMeta(String duration, String size) {
    return '$duration · $size';
  }

  @override
  String get libraryRename => '重命名';

  @override
  String get libraryRenameHint => '铃声名称';

  @override
  String get libraryRenameTitle => '重命名铃声';

  @override
  String get libraryRenamed => '已重命名';

  @override
  String get libraryTitle => '铃声库';

  @override
  String get maxDurationNotice => 'Ring30 铃声最长可达 30 秒。';

  @override
  String get maxDurationNoticeNotification => '通知音最长可达 5 秒。';

  @override
  String get modeNotification => '通知音';

  @override
  String get modeNotificationHint => '最长 5 秒';

  @override
  String get modeRingtone => '铃声';

  @override
  String get modeRingtoneHint => '最长 30 秒';

  @override
  String get navHome => '首页';

  @override
  String get navLibrary => '铃声库';

  @override
  String get navSettings => '设置';

  @override
  String get outputNameHint => '我的铃声';

  @override
  String get outputNameLabel => '铃声名称';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get pickerMusicDialogTitle => '选择音频文件';

  @override
  String get pickerVideoDialogTitle => '选择视频文件';

  @override
  String get previewPlay => '试听';

  @override
  String get previewStop => '停止';

  @override
  String get privacyBadge => '100% 本地处理 · 无需服务器';

  @override
  String get saveToLibrary => '保存到铃声库';

  @override
  String get savedToLibrary => '已保存到铃声库';

  @override
  String secondsValue(String value) {
    return '$value 秒';
  }

  @override
  String selectedDuration(String duration) {
    return '已选 $duration';
  }

  @override
  String get selectionLabel => '选区';

  @override
  String selectionRange(String end, String start) {
    return '$start – $end';
  }

  @override
  String get settingsAboutSection => '关于';

  @override
  String get settingsDefaultFade => '默认淡入 / 淡出';

  @override
  String get settingsDefaultMode => '默认裁剪时长';

  @override
  String get settingsDefaultsSection => '新铃声默认设置';

  @override
  String get settingsLanguageSection => '语言';

  @override
  String get settingsPrivacyPoint1 => '无需服务器或上传 — 音频只在本地处理。';

  @override
  String get settingsPrivacyPoint2 => '无需账号或登录。';

  @override
  String get settingsPrivacyPoint3 => '没有广告、没有跟踪、不收集数据。';

  @override
  String get settingsPrivacySection => '隐私';

  @override
  String get settingsPrivacyStatement =>
      '100% 在设备上处理，文件不会离开你的手机。没有账号、没有广告、没有数据分析。';

  @override
  String get settingsSupport => '支持';

  @override
  String get settingsSupportEmailLabel => '邮箱';

  @override
  String get settingsTitle => '设置';

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get shareFile => '分享';

  @override
  String get trimEndHandle => '裁剪终点';

  @override
  String get trimStartHandle => '裁剪起点';

  @override
  String get trimTooShort => '请至少选择 1 秒。';

  @override
  String get volumeBoost => '音量增强';

  @override
  String get waveformFallback => '此文件无法显示波形预览，但仍可正常裁剪。';

  @override
  String get zoomIn => '放大';

  @override
  String get zoomOut => '缩小';
}

/// The translations for Chinese, using the Han script (`zh_Hant`).
class AppLocalizationsZhHant extends AppLocalizationsZh {
  AppLocalizationsZhHant() : super('zh_Hant');

  @override
  String get actionCancel => '取消';

  @override
  String get actionClose => '關閉';

  @override
  String get actionDelete => '刪除';

  @override
  String get actionDiscard => '放棄';

  @override
  String get actionDone => '完成';

  @override
  String get actionRetry => '重試';

  @override
  String get actionSave => '儲存';

  @override
  String get androidNeedPermissionBody =>
      'Android 需要「修改系統設定」權限。請在下一個畫面開啟「允許來自此來源的權限」，然後返回並再次點擊。';

  @override
  String get androidNeedPermissionTitle => '還需要一項權限';

  @override
  String get androidNotificationSet => '已設為通知音！';

  @override
  String get androidOpenSettings => '開啟設定';

  @override
  String get androidRingtoneSet => '已設為鈴聲！';

  @override
  String androidSavedToFolder(String folder) {
    return '同時已儲存到手機的 $folder 資料夾。';
  }

  @override
  String androidSetFailed(String name) {
    return '無法自動設定，請在「設定 → 音效與震動」中手動選擇 $name。';
  }

  @override
  String get androidSetNotification => '設為通知音';

  @override
  String get androidSetRingtone => '設為鈴聲';

  @override
  String get androidSettingInProgress => '正在套用…';

  @override
  String get appName => 'Ring30';

  @override
  String get appTagline => '任何歌曲或影片，30 秒變成專屬鈴聲。';

  @override
  String get autoHighlight => '智慧精華';

  @override
  String get autoHighlightApprox => '無法取得波形，已為你選取中間附近的片段。';

  @override
  String autoHighlightDone(String time) {
    return '已跳到 $time 的精華片段';
  }

  @override
  String get autoHighlighting => '正在尋找最精彩的部分…';

  @override
  String get createAnother => '再做一個';

  @override
  String get createNotification => '製作通知音';

  @override
  String get createRingtone => '製作鈴聲';

  @override
  String get creatingBody => '所有內容都留在你的手機裡。';

  @override
  String get creatingTitle => '正在產生鈴聲…';

  @override
  String get defaultRingtoneName => '我的鈴聲';

  @override
  String get editorAnalyzeFailed => '無法讀取此檔案中的音訊。';

  @override
  String get editorAnalyzing => '正在讀取音訊…';

  @override
  String get editorExitBody => '選取的片段與設定將會遺失。';

  @override
  String get editorExitTitle => '放棄本次編輯？';

  @override
  String get editorTitle => '裁剪與編輯';

  @override
  String get exportDurationLabel => '長度';

  @override
  String get exportFailed => '無法製作鈴聲，請再試一次。';

  @override
  String get exportFormatLabel => '格式';

  @override
  String get exportIosIntro => '依照 Apple 的規則，鈴聲需要透過 GarageBand 設定，大約一分鐘：';

  @override
  String get exportIosSectionTitle => '在 iPhone 上用 GarageBand 設定';

  @override
  String get exportPausePreview => '暫停';

  @override
  String get exportPlayPreview => '播放預覽';

  @override
  String get exportPlaybackFailed => '無法播放此檔案。';

  @override
  String get exportReadyHeadline => '鈴聲準備好了！';

  @override
  String get exportSavedNote => '已儲存到 Ring30 鈴聲庫';

  @override
  String get exportSizeLabel => '大小';

  @override
  String get exportTitle => '匯出與套用';

  @override
  String get fadeIn => '淡入';

  @override
  String get fadeOut => '淡出';

  @override
  String get folderNotifications => 'Notifications';

  @override
  String get folderRingtones => 'Ringtones';

  @override
  String get homeEmptyBody => '匯入一首歌或一段影片，製作你的第一個鈴聲吧。';

  @override
  String get homeEmptyTitle => '還沒有鈴聲';

  @override
  String get homeHeadline => '喜歡的音樂，30 秒變鈴聲';

  @override
  String get homeRecentTitle => '最近製作';

  @override
  String get homeSeeAll => '查看全部';

  @override
  String get homeSubhead => '從自己的音樂和影片中擷取鈴聲或通知音，全程只在手機本機處理。';

  @override
  String get importFailed => '無法開啟這個檔案，請換一個試試。';

  @override
  String get importMusicSubtitle => 'MP3 · M4A · WAV · AAC · FLAC · OGG';

  @override
  String get importMusicTitle => '匯入音樂';

  @override
  String get importVideoSubtitle => 'MP4 · MOV · MKV — 在裝置上擷取音訊';

  @override
  String get importVideoTitle => '從影片擷取';

  @override
  String get iosOpenGarageBand => '用 GarageBand 開啟';

  @override
  String get iosShareHint => '沒有安裝 GarageBand？可以先分享到「檔案」，之後再匯入 GarageBand。';

  @override
  String get iosStep1Body =>
      '點一下下方「用 GarageBand 開啟」，在分享選單中選擇 GarageBand。Ring30 會交付可直接使用的 .m4r 檔案。';

  @override
  String get iosStep1Title => '用 GarageBand 開啟';

  @override
  String get iosStep2Body => '長按出現的音軌，點一下「分享」，再選擇「鈴聲」。';

  @override
  String get iosStep2Title => '分享為鈴聲';

  @override
  String get iosStep3Body => '前往「設定 → 聲音與觸覺回饋 → 鈴聲」，選擇你的新鈴聲。';

  @override
  String get iosStep3Title => '在設定中選擇';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get languageSystem => '跟隨系統';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String libraryCountLabel(String count) {
    return '已儲存 $count 個';
  }

  @override
  String libraryDeleteBody(String name) {
    return '「$name」將從手機中刪除。';
  }

  @override
  String get libraryDeleteTitle => '刪除這個鈴聲？';

  @override
  String get libraryDeleted => '已刪除';

  @override
  String get libraryEmptyAction => '製作鈴聲';

  @override
  String get libraryEmptyBody => '你製作的鈴聲會儲存在這裡。';

  @override
  String get libraryEmptyTitle => '這裡還是空的';

  @override
  String get libraryExportApply => '匯出與套用';

  @override
  String get libraryFileMissing => '裝置上找不到此檔案';

  @override
  String libraryItemMeta(String duration, String size) {
    return '$duration · $size';
  }

  @override
  String get libraryRename => '重新命名';

  @override
  String get libraryRenameHint => '鈴聲名稱';

  @override
  String get libraryRenameTitle => '重新命名鈴聲';

  @override
  String get libraryRenamed => '已重新命名';

  @override
  String get libraryTitle => '鈴聲庫';

  @override
  String get maxDurationNotice => 'Ring30 鈴聲最長可達 30 秒。';

  @override
  String get maxDurationNoticeNotification => '通知音最長可達 5 秒。';

  @override
  String get modeNotification => '通知音';

  @override
  String get modeNotificationHint => '最長 5 秒';

  @override
  String get modeRingtone => '鈴聲';

  @override
  String get modeRingtoneHint => '最長 30 秒';

  @override
  String get navHome => '首頁';

  @override
  String get navLibrary => '鈴聲庫';

  @override
  String get navSettings => '設定';

  @override
  String get outputNameHint => '我的鈴聲';

  @override
  String get outputNameLabel => '鈴聲名稱';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get pickerMusicDialogTitle => '選擇音訊檔案';

  @override
  String get pickerVideoDialogTitle => '選擇影片檔案';

  @override
  String get previewPlay => '試聽';

  @override
  String get previewStop => '停止';

  @override
  String get privacyBadge => '100% 本機處理 · 無需伺服器';

  @override
  String get saveToLibrary => '儲存到鈴聲庫';

  @override
  String get savedToLibrary => '已儲存到鈴聲庫';

  @override
  String secondsValue(String value) {
    return '$value 秒';
  }

  @override
  String selectedDuration(String duration) {
    return '已選 $duration';
  }

  @override
  String get selectionLabel => '選取範圍';

  @override
  String selectionRange(String end, String start) {
    return '$start – $end';
  }

  @override
  String get settingsAboutSection => '關於';

  @override
  String get settingsDefaultFade => '預設淡入 / 淡出';

  @override
  String get settingsDefaultMode => '預設裁剪長度';

  @override
  String get settingsDefaultsSection => '新鈴聲預設設定';

  @override
  String get settingsLanguageSection => '語言';

  @override
  String get settingsPrivacyPoint1 => '無需伺服器或上傳 — 音訊只在本機處理。';

  @override
  String get settingsPrivacyPoint2 => '無需帳號或登入。';

  @override
  String get settingsPrivacyPoint3 => '沒有廣告、沒有追蹤、不收集資料。';

  @override
  String get settingsPrivacySection => '隱私權';

  @override
  String get settingsPrivacyStatement =>
      '100% 在裝置上處理，檔案不會離開你的手機。沒有帳號、沒有廣告、沒有數據分析。';

  @override
  String get settingsSupport => '支援';

  @override
  String get settingsSupportEmailLabel => '電子郵件';

  @override
  String get settingsTitle => '設定';

  @override
  String settingsVersion(String version) {
    return '版本 $version';
  }

  @override
  String get shareFile => '分享';

  @override
  String get trimEndHandle => '裁剪終點';

  @override
  String get trimStartHandle => '裁剪起點';

  @override
  String get trimTooShort => '請至少選取 1 秒。';

  @override
  String get volumeBoost => '音量增強';

  @override
  String get waveformFallback => '此檔案無法顯示波形預覽，但仍可正常裁剪。';

  @override
  String get zoomIn => '放大';

  @override
  String get zoomOut => '縮小';
}
