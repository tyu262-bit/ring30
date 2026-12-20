// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get actionCancel => '취소';

  @override
  String get actionClose => '닫기';

  @override
  String get actionDelete => '삭제';

  @override
  String get actionDiscard => '나가기';

  @override
  String get actionDone => '완료';

  @override
  String get actionRetry => '다시 시도';

  @override
  String get actionSave => '저장';

  @override
  String get androidNeedPermissionBody =>
      '안드로이드에서 시스템 설정 변경 권한을 요청해요. 다음 화면에서 ‘이 출처의 앱 허용’을 켜고 돌아와 다시 눌러 주세요.';

  @override
  String get androidNeedPermissionTitle => '권한 하나만 더 허용해 주세요';

  @override
  String get androidNotificationSet => '알림음을 설정했어요!';

  @override
  String get androidOpenSettings => '설정 열기';

  @override
  String get androidRingtoneSet => '벨소리를 설정했어요!';

  @override
  String androidSavedToFolder(String folder) {
    return '휴대폰의 $folder 폴더에도 저장됐어요.';
  }

  @override
  String androidSetFailed(String name) {
    return '자동으로 설정하지 못했어요. 설정 → 소리 및 진동에서 $name을(를) 직접 선택할 수 있어요.';
  }

  @override
  String get androidSetNotification => '알림음으로 설정';

  @override
  String get androidSetRingtone => '벨소리로 설정';

  @override
  String get androidSettingInProgress => '적용하는 중…';

  @override
  String get appName => 'Ring30';

  @override
  String get appTagline => '어떤 노래든 영상이든, 30초면 벨소리로.';

  @override
  String get autoHighlight => '자동 하이라이트';

  @override
  String get autoHighlightApprox => '파형을 불러오지 못해 중간쯤 구간을 선택했어요.';

  @override
  String autoHighlightDone(String time) {
    return '$time 부분으로 이동했어요';
  }

  @override
  String get autoHighlighting => '가장 좋은 부분을 찾는 중…';

  @override
  String get createAnother => '하나 더 만들기';

  @override
  String get createNotification => '알림음 만들기';

  @override
  String get createRingtone => '벨소리 만들기';

  @override
  String get creatingBody => '모든 작업은 휴대폰 안에서 처리됩니다.';

  @override
  String get creatingTitle => '벨소리를 만드는 중…';

  @override
  String get defaultRingtoneName => '내 벨소리';

  @override
  String get editorAnalyzeFailed => '이 파일의 오디오를 읽을 수 없어요.';

  @override
  String get editorAnalyzing => '오디오를 읽는 중…';

  @override
  String get editorExitBody => '선택한 구간과 설정이 사라집니다.';

  @override
  String get editorExitTitle => '편집을 취소할까요?';

  @override
  String get editorTitle => '자르기 및 편집';

  @override
  String get exportDurationLabel => '길이';

  @override
  String get exportFailed => '벨소리를 만들지 못했어요. 다시 시도해 주세요.';

  @override
  String get exportFormatLabel => '형식';

  @override
  String get exportIosIntro =>
      '애플 정책상 벨소리는 GarageBand를 거쳐야만 설정할 수 있어요. 1분이면 충분해요:';

  @override
  String get exportIosSectionTitle => '아이폰에서는 GarageBand로 설정해요';

  @override
  String get exportPausePreview => '일시정지';

  @override
  String get exportPlayPreview => '미리 듣기';

  @override
  String get exportPlaybackFailed => '이 파일을 재생할 수 없어요.';

  @override
  String get exportReadyHeadline => '벨소리가 준비됐어요!';

  @override
  String get exportSavedNote => 'Ring30 보관함에 저장됐어요';

  @override
  String get exportSizeLabel => '용량';

  @override
  String get exportTitle => '내보내기 및 적용';

  @override
  String get fadeIn => '페이드 인';

  @override
  String get fadeOut => '페이드 아웃';

  @override
  String get folderNotifications => 'Notifications';

  @override
  String get folderRingtones => 'Ringtones';

  @override
  String get homeEmptyBody => '노래나 영상 클립을 가져와 첫 벨소리를 만들어 보세요.';

  @override
  String get homeEmptyTitle => '아직 벨소리가 없어요';

  @override
  String get homeHeadline => '좋아하는 소리를 30초 벨소리로';

  @override
  String get homeRecentTitle => '최근에 만든 벨소리';

  @override
  String get homeSeeAll => '전체 보기';

  @override
  String get homeSubhead =>
      '내 음악과 영상에서 벨소리·알림음을 잘라 보세요. 모든 작업은 휴대폰 안에서만 처리됩니다.';

  @override
  String get importFailed => '파일을 열 수 없어요. 다른 파일로 다시 시도해 주세요.';

  @override
  String get importMusicSubtitle => 'MP3 · M4A · WAV · AAC · FLAC · OGG';

  @override
  String get importMusicTitle => '음악 가져오기';

  @override
  String get importVideoSubtitle => 'MP4 · MOV · MKV — 기기에서 소리만 뽑아냅니다';

  @override
  String get importVideoTitle => '영상에서 추출';

  @override
  String get iosOpenGarageBand => 'GarageBand로 열기';

  @override
  String get iosShareHint =>
      'GarageBand가 없다면 파일 앱으로 공유한 뒤 GarageBand에서 나중에 가져와도 돼요.';

  @override
  String get iosStep1Body =>
      '아래 ‘GarageBand로 열기’를 누르고 공유 화면에서 GarageBand를 선택하세요. Ring30가 곧바로 쓸 수 있는 .m4r 파일을 넘겨드려요.';

  @override
  String get iosStep1Title => 'GarageBand로 열기';

  @override
  String get iosStep2Body => '나타난 트랙을 길게 누르고 공유 → 벨소리를 선택하세요.';

  @override
  String get iosStep2Title => '벨소리로 공유';

  @override
  String get iosStep3Body => '설정 → 소리 및 촉각 → 벨소리에서 새 벨소리를 선택하세요.';

  @override
  String get iosStep3Title => '설정에서 고르기';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageJapanese => '日本語';

  @override
  String get languageKorean => '한국어';

  @override
  String get languageSimplifiedChinese => '简体中文';

  @override
  String get languageSystem => '시스템 설정 따르기';

  @override
  String get languageTraditionalChinese => '繁體中文';

  @override
  String libraryCountLabel(String count) {
    return '$count개 저장됨';
  }

  @override
  String libraryDeleteBody(String name) {
    return '‘$name’이(가) 휴대폰에서 삭제돼요.';
  }

  @override
  String get libraryDeleteTitle => '이 벨소리를 삭제할까요?';

  @override
  String get libraryDeleted => '삭제했어요';

  @override
  String get libraryEmptyAction => '벨소리 만들기';

  @override
  String get libraryEmptyBody => '만든 벨소리가 여기에 저장돼요.';

  @override
  String get libraryEmptyTitle => '아직 아무것도 없어요';

  @override
  String get libraryExportApply => '내보내기 및 적용';

  @override
  String get libraryFileMissing => '기기에서 파일을 찾을 수 없어요';

  @override
  String libraryItemMeta(String duration, String size) {
    return '$duration · $size';
  }

  @override
  String get libraryRename => '이름 바꾸기';

  @override
  String get libraryRenameHint => '벨소리 이름';

  @override
  String get libraryRenameTitle => '벨소리 이름 바꾸기';

  @override
  String get libraryRenamed => '이름을 바꿨어요';

  @override
  String get libraryTitle => '보관함';

  @override
  String get maxDurationNotice => 'Ring30 벨소리는 최대 30초까지 만들 수 있어요.';

  @override
  String get maxDurationNoticeNotification => '알림음은 최대 5초까지 만들 수 있어요.';

  @override
  String get modeNotification => '알림음';

  @override
  String get modeNotificationHint => '최대 5초';

  @override
  String get modeRingtone => '벨소리';

  @override
  String get modeRingtoneHint => '최대 30초';

  @override
  String get navHome => '홈';

  @override
  String get navLibrary => '보관함';

  @override
  String get navSettings => '설정';

  @override
  String get outputNameHint => '내 벨소리';

  @override
  String get outputNameLabel => '벨소리 이름';

  @override
  String percentValue(String value) {
    return '$value%';
  }

  @override
  String get pickerMusicDialogTitle => '오디오 파일 선택';

  @override
  String get pickerVideoDialogTitle => '동영상 파일 선택';

  @override
  String get previewPlay => '미리 듣기';

  @override
  String get previewStop => '정지';

  @override
  String get privacyBadge => '100% 기기 내 처리 · 서버 없음';

  @override
  String get saveToLibrary => '보관함에 저장';

  @override
  String get savedToLibrary => '보관함에 저장됨';

  @override
  String secondsValue(String value) {
    return '$value초';
  }

  @override
  String selectedDuration(String duration) {
    return '$duration 선택됨';
  }

  @override
  String get selectionLabel => '선택 구간';

  @override
  String selectionRange(String end, String start) {
    return '$start – $end';
  }

  @override
  String get settingsAboutSection => '정보';

  @override
  String get settingsDefaultFade => '기본 페이드 인 / 아웃';

  @override
  String get settingsDefaultMode => '기본 자르기 길이';

  @override
  String get settingsDefaultsSection => '새 벨소리 기본값';

  @override
  String get settingsLanguageSection => '언어';

  @override
  String get settingsPrivacyPoint1 => '서버나 업로드 없음 — 오디오는 기기에서만 처리돼요.';

  @override
  String get settingsPrivacyPoint2 => '계정이나 로그인이 필요 없어요.';

  @override
  String get settingsPrivacyPoint3 => '광고·추적·데이터 수집이 없어요.';

  @override
  String get settingsPrivacySection => '개인정보';

  @override
  String get settingsPrivacyStatement =>
      '모든 처리는 기기에서 이뤄집니다. 어떤 파일도 휴대폰 밖으로 나가지 않아요. 계정도, 광고도, 분석 도구도 없습니다.';

  @override
  String get settingsSupport => '지원';

  @override
  String get settingsSupportEmailLabel => '이메일';

  @override
  String get settingsTitle => '설정';

  @override
  String settingsVersion(String version) {
    return '버전 $version';
  }

  @override
  String get shareFile => '공유';

  @override
  String get trimEndHandle => '끝 위치';

  @override
  String get trimStartHandle => '시작 위치';

  @override
  String get trimTooShort => '최소 1초 이상 선택해 주세요.';

  @override
  String get volumeBoost => '볼륨 부스트';

  @override
  String get waveformFallback => '이 파일은 파형 미리보기를 표시할 수 없지만 자르기는 그대로 됩니다.';

  @override
  String get zoomIn => '확대';

  @override
  String get zoomOut => '축소';
}
