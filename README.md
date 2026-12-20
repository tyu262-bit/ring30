# Ring30 (링30) — 30초 벨소리 메이커

> 내 음악·영상에서 30초 벨소리와 5초 알림음을 만드는 **일회성 유료(₩1,000 / $0.99) 글로벌 앱** (iOS + Android).
> **서버 없음 · 계정 없음 · 광고 없음 · 추적 없음 · 100% 기기 내 처리.** 5개 언어(한국어 · English · 日本語 · 简体中文 · 繁體中文).

| | |
|---|---|
| 앱 이름 | **Ring30** (`링30`), 스토어 부제는 `store/listings.md` 참고 |
| Bundle ID / Application ID | `com.tyu262.ring30` |
| 버전 | `1.0.0+1` |
| 프레임워크 | Flutter 3.50.3 (stable) · Dart 3.14.3 · `material_ui` 1.14 |
| 최소 OS | iOS 15.0+ / Android 7.0 (API 24)+ |
| 지원 이메일 | `tyu262@naver.com` |

앱 아이콘: **`assets/icon/ring30_icon.png`** (1024×1024, 미리보기는 `assets/icon/ring30_icon_preview.png`)

---

## 1. 기능 요약

| 화면 | 파일 | 내용 |
|---|---|---|
| Home | `lib/screens/home_screen.dart` | 음악 가져오기 / 영상에서 추출 카드, 프라이버시 배지, 최근에 만든 벨소리 3개 |
| Waveform Editor | `lib/screens/editor_screen.dart` | 확대·축소 파형 트리머(`CustomPainter`), 시작/끝 핸들 드래그, 시간 눈금·재생 헤드, **자동 하이라이트**, 구간 미리 듣기, 페이드 인/아웃(0–3초), 볼륨 부스트(100–200%), 파일 이름 편집, 만들기 진행 시트 |
| Export & Apply | `lib/screens/export_screen.dart` | 결과 요약(길이·형식·용량), 미리 듣기, **Android**: `벨소리로 설정` / `알림음으로 설정`(WRITE_SETTINGS 안내), **iOS**: `.m4r` 공유 + **GarageBand 3단계 그림 가이드(5개 언어)**, 공유·보관함 저장 |
| Library | `lib/screens/library_screen.dart` | 보관함 목록, 인라인 재생, 이름 변경, 내보내기·적용, 공유, 삭제 확인 다이얼로그 |
| Settings | `lib/screens/settings_screen.dart` | 언어(시스템 + 5개 언어, `shared_preferences`에 저장), 기본 모드(30초/5초), 기본 페이드 길이, 개인정보 안내, 버전·지원 이메일 |

- 테마: Material 3, 에메랄드→틸 그라데이션(`lib/theme/app_theme.dart`), 라이트/다크 자동.
- 기본 언어: **휴대폰 시스템 로케일을 자동으로 따름**(지원하지 않는 언어는 English로 폴백). 설정에서 수동 변경 가능.
  - 중국어는 스크립트/국가를 감지해 간체(`zh`)와 번체(`zh_Hant`, TW/HK/MO)를 자동 선택합니다(`lib/l10n/locale_resolver.dart`).

---

## 2. 프로젝트 구조

```
ring30/
├── pubspec.yaml / l10n.yaml / analysis_options.yaml
├── assets/icon/                  # 1024px 마스터 + 적응형 아이콘 소스
├── lib/
│   ├── main.dart · app.dart · app_state.dart
│   ├── l10n/
│   │   ├── app_en.arb app_ko.arb app_ja.arb app_zh.arb app_zh_Hant.arb   # 5개 언어 (135키)
│   │   ├── locale_resolver.dart                                           # 시스템 로케일 → 5개 언어 매핑
│   │   └── generated/                                                     # `flutter gen-l10n` 산출물 (커밋됨)
│   ├── models/        ringtone_mode.dart · app_settings.dart · ringtone_item.dart · audio_models.dart
│   ├── services/      audio_processor.dart · waveform_analyzer.dart · file_name_utils.dart
│   │                  audio_player_service.dart · ringtone_setter.dart · library_repository.dart
│   │                  settings_repository.dart · share_service.dart · media_types.dart
│   ├── screens/       root_shell.dart · home_screen.dart · editor_screen.dart · export_screen.dart · library_screen.dart · settings_screen.dart
│   ├── widgets/       waveform_trimmer.dart · mode_selector.dart · garageband_guide.dart · privacy_badge.dart · ringtone_card.dart
│   ├── theme/         app_theme.dart
│   └── utils/         formatters.dart
├── test/              waveform_analyzer_test.dart · file_name_utils_test.dart · formatters_test.dart
│                      ringtone_models_test.dart · locale_resolver_test.dart · widget_smoke_test.dart
│                      app_smoke_test.dart (Ring30App 실행·탭 전환·언어 전환)
├── android/           Gradle(Kotlin DSL) · AndroidManifest.xml
│   └── app/src/main/kotlin/com/tyu262/ring30/
│        ├── MainActivity.kt   # MethodChannel + MediaStore + RingtoneManager + WRITE_SETTINGS
│        └── AudioHelper.kt    # MediaExtractor + MediaCodec + MediaMuxer (analyze/export)
├── ios/
│   ├── Runner/AppDelegate.swift   # FlutterImplicitEngineDelegate + AudioHelper 등록
│   ├── Runner/AudioHelper.swift   # AVFoundation: analyze/export (.m4r AAC)
│   ├── Runner/Info.plist          # 5개 언어 사용 설명·파일 공유·로컬라이제이션 목록
│   └── Runner.xcodeproj/…         # AudioHelper.swift가 Sources에 등록됨 (SwiftPM 구조)
├── store/listings.md   # App Store · Google Play 등록 문구 5개 언어 + 가격표 + 개인정보 선언
├── ci/                 # GitHub Actions 워크플로 (→ .github/workflows/ 로 복사)
└── tools/
    ├── generate_icon.py     # 마스터 아이콘에서 적응형 레이어·Android/iOS/web 아이콘 일괄 생성
    └── verify_project.py    # 정적 검증 스크립트 (Python 3 표준 라이브러리)
```

---

## 3. 요구 환경

| 도구 | 버전 |
|---|---|
| Flutter | **3.50.3 stable** (Dart 3.14.3) — `material_ui` 1.14 사용으로 Flutter ≥ 3.47 필요 |
| Android 빌드 | JDK 17 이상(CI는 21), Android SDK compileSdk 36, AGP 9.3.1, Kotlin 2.4.20, Gradle 9.5.0 |
| iOS 빌드 | macOS + Xcode 16 이상 (iOS 15.0 deployment target, Flutter 3.50 Swift Package Manager 기본) |
| 아이콘/검증 스크립트 | Python 3.12 (아이콘 생성은 Pillow·numpy 필요, 검증은 표준 라이브러리만) |

---

## 4. 빠른 시작

```bash
flutter pub get          # 의존성 설치 (gen-l10n 자동 실행)
flutter gen-l10n         # lib/l10n/*.arb → lib/l10n/generated/*.dart
flutter analyze          # 0 issues
flutter test             # 60 tests (단위 + 위젯)
flutter run              # 연결된 Android 기기 / iOS 시뮬레이터·기기
```

> 참고: 이 저장소에는 `lib/l10n/generated/`가 이미 생성되어 있어 바로 `flutter run` 할 수 있습니다.
> ARB를 수정하면 `flutter gen-l10n`을 다시 실행하세요.

### 5개 언어(l10n)

- 템플릿: `lib/l10n/app_en.arb` (`@key` 메타데이터·플레이스홀더 선언 포함)
- 번역: `app_ko.arb`, `app_ja.arb`, `app_zh.arb`(간체), `app_zh_Hant.arb`(번체)
- 모든 파일이 **135개 키 100% 동일**, 플레이스홀더(`{time}`, `{name}`, `{value}` …)도 5개 언어 100% 일치합니다. (`tools/verify_project.py`가 검사)
- 설정 화면에서 `시스템 설정 따르기 / 한국어 / English / 日本語 / 简体中文 / 繁體中文` 선택 → `AppSettings.localeCode`가 `shared_preferences`에 저장되고 즉시 반영.

---

## 5. 오디오 처리 아키텍처 (네이티브 · FFmpeg 없음)

```
Flutter (Dart)                                Native (기기 내)
┌──────────────────────────┐   MethodChannel   ┌─────────────────────────────────────────────┐
│ AudioProcessor.analyze   │ ────────────────▶ │ Android  AudioHelper.kt                     │
│ AudioProcessor.export    │  com.tyu262.      │  MediaExtractor → MediaCodec(PCM16) → 분석/  │
│ RingtoneSetter.*         │  ring30/audio     │  코드(MediaMuxer) → m4a(AAC-LC 128kbps)      │
│ PreviewPlayer(audioplayers) │                │  MainActivity.kt: MediaStore 저장 +         │
└──────────────────────────┘                   │  RingtoneManager.setActualDefaultRingtoneUri │
                                               │ iOS  AudioHelper.swift (AVFoundation)        │
                                               │  AVAssetReader(PCM float32 44.1k/2ch) →      │
                                               │  페이드·부스트 → AVAudioFile AAC → .m4r/.m4a  │
                                               └─────────────────────────────────────────────┘
```

- **FFmpegKit(중단된 포크 포함)를 쓰지 않아** 앱 크기가 작고(수 MB) 스토어 심사·유지보수가 단순합니다.
- `analyze` → `{durationMs, sampleRate, channels, peaks[480]}` (0..1 정규화 파형)
- `export` → `{outputPath, durationMs, sizeBytes}`
  - 인자: `inputPath, outputPath, startMs, endMs, fadeInMs, fadeOutMs, volumeBoost`
  - 출력 형식: **AAC-LC 128kbps, MP4 컨테이너**. iOS는 확장자 `.m4r`(Apple 벨소리 형식), Android는 `.m4a`.
- 라이브러리 메타데이터: `<앱 문서>/Ring30/ringtones.json`, 파일: `<앱 문서>/Ring30/ringtones/…`
  - iOS는 `UIFileSharingEnabled`/`LSSupportsOpeningDocumentsInPlace` 덕분에 **파일 앱 → Ring30**에서 이 폴더를 볼 수 있습니다.

### 순수 Dart 핵심 로직 (`lib/services/waveform_analyzer.dart`, 단위 테스트 대상)

| 함수 | 설명 |
|---|---|
| `parseWavPcm` | RIFF/WAVE PCM(8/16/24bit) 디코더 → 모노 float |
| `computePeaks` | 구간별 최대 진폭 → 0..1 정규화 파형(480개) |
| `findHighlightStartFromSamples` / `…FromPeaks` | **자동 하이라이트**: 250ms hop별 RMS 에너지를 구해 창(30초/5초) 에너지 합이 최대인 구간을 찾고, 동점(후렴이 창에 통째로 들어가는 경우 등)이면 **에너지 무게중심이 창 중앙에 오는 창**을 선택. 무음/짧은 파일은 0ms. |
| `gainAt` / `buildGainEnvelope` | 페이드 인: `frame/fadeInFrames`, 페이드 아웃: `(N-frame)/fadeOutFrames`, 부스트 ×1.0–2.0 (페이드 겹침 방지). **Swift·Kotlin 구현과 동일한 수식.** |

### 플랫폼 제약과 처리 방식 (README에 명시)

| 항목 | 동작 |
|---|---|
| **iOS 벨소리 설정** | Apple 정책상 앱이 벨소리를 직접 설정할 수 없습니다. Ring30는 `.m4r`을 만들어 **공유 시트로 GarageBand에 전달**하고, Export 화면에 5개 언어 그림 3단계 가이드(① GarageBand로 열기 → ② 길게 눌러 공유 → 벨소리 → ③ 설정 → 소리 및 촉각 → 벨소리)를 보여줍니다. |
| **Android 벨소리 설정** | `WRITE_SETTINGS`("시스템 설정 변경") 권한이 필요합니다. 파일은 먼저 `Ringtones/`(또는 `Notifications/`) 폴더에 저장되고, 권한이 없으면 `need_permission`을 반환해 앱이 안내 다이얼로그 → `ACTION_MANAGE_WRITE_SETTINGS` 화면을 엽니다. 다시 누르면 바로 설정됩니다. |
| **Android 10+ 저장** | MediaStore(`RELATIVE_PATH`)로 권한 없이 저장. Android 9 이하만 `READ/WRITE_EXTERNAL_STORAGE`(`maxSdkVersion` 제한) 사용. |
| **Android 권한** | 릴리스 매니페스트에 **`INTERNET` 권한이 없습니다**(디버그 매니페스트에만 핫 리로드용으로 존재). |
| **출력 포맷** | 네이티브 AAC 인코더 사용(M4A/M4R). MP3 출력은 라이선스·크기 문제로 미지원(추후 선택 옵션). |
| **DRM/스트리밍 음원** | 로컬 파일만 지원. 스포티파이·애플뮤직 스트리밍 파일 등 DRM 보호 파일은 열 수 없습니다. |
| **저작권** | 앱에 음원을 일절 포함하지 않으며, 사용자가 고른 로컬 파일만 처리합니다. 스토어 문구에도 "본인이 소유/사용 권한이 있는 파일만 사용" 안내를 5개 언어로 넣었습니다. |

---

## 6. 앱 아이콘

- 마스터: `assets/icon/ring30_icon.png` (1024×1024, A안 — 에메랄드→틸 그라데이션 배경 + 골드 어쿠스틱 기타·화이트 벨·발광 음표)
- 적응형: `ring30_icon_foreground.png`(투명, 주제를 잘라 66/108 안전영역 안에 자동 배치) · `ring30_icon_background.png`(마스터 배경에서 재구성한 그라데이션) · `ring30_icon_monochrome.png`(Android 13+ 테마 아이콘, 실루엣)
- **이미 생성 완료**: Android `mipmap-*`(레거시 + 적응형 5밀도)와 `mipmap-anydpi-v26/-v33/ic_launcher.xml`, iOS `AppIcon.appiconset` 전체 사이즈·`LaunchImage`, `web/icon.png`까지 채워져 있습니다.
- 아이콘을 바꾸려면: `assets/icon/ring30_icon.png`(1024×1024 RGB)만 교체하고 `python3 tools/generate_icon.py` 실행 (마스터에서 적응형 레이어·전 플랫폼 사이즈를 일괄 재생성) 또는 `dart run flutter_launcher_icons` (`pubspec.yaml`의 `flutter_launcher_icons:` 설정 사용).

---

## 7. 빌드 & 서명

### Android

```bash
flutter build apk --release        # build/app/outputs/flutter-apk/app-release.apk (설치용)
flutter build appbundle --release  # build/app/outputs/bundle/release/app-release.aab (Play 업로드용)
```

- 템플릿 그대로면 릴리스 빌드가 **디버그 키스토어**로 서명됩니다(직접 설치·테스트 OK).
- **Play 스토어 업로드용 업로드 키 설정**:
  1. 업로드 키 생성: `keytool -genkey -v -keystore ~/ring30-upload.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`
  2. `android/key.properties` 생성(저장소에 커밋 금지):
     ```properties
     storePassword=********
     keyPassword=********
     keyAlias=upload
     storeFile=/absolute/path/ring30-upload.jks
     ```
  3. `android/app/build.gradle.kts`에서 `signingConfigs`를 읽어 `release` 빌드에 연결:
     ```kotlin
     import java.util.Properties
     import java.io.FileInputStream
     val keystoreProperties = Properties()
     val keystorePropertiesFile = rootProject.file("key.properties")
     if (keystorePropertiesFile.exists()) {
         keystoreProperties.load(FileInputStream(keystorePropertiesFile))
     }
     android {
         signingConfigs {
             create("release") {
                 if (keystorePropertiesFile.exists()) {
                     keyAlias = keystoreProperties["keyAlias"] as String
                     keyPassword = keystoreProperties["keyPassword"] as String
                     storeFile = file(keystoreProperties["storeFile"] as String)
                     storePassword = keystoreProperties["storePassword"] as String
                 }
             }
         }
         buildTypes {
             release {
                 signingConfig = if (keystorePropertiesFile.exists())
                     signingConfigs.getByName("release") else signingConfigs.getByName("debug")
             }
         }
     }
     ```
  4. CI에서 서명하려면 keystore를 base64로 GitHub Secrets(`KEYSTORE_BASE64`, `KEY_PROPERTIES`)에 넣고 빌드 전에 복원하는 스텝을 추가합니다.

### iOS

```bash
flutter build ios --release               # Xcode 프로젝트 빌드 (서명은 Xcode/계정 설정 사용)
flutter build ipa --release               # App Store Connect 업로드용 .ipa (서명 필요)
flutter build ios --release --no-codesign # 미서명 빌드 (AltStore 등 사이드로드용)
```

- App Store 제출: Xcode에서 `Runner.xcworkspace`(또는 `Runner.xcodeproj`) 열기 → Signing & Capabilities에서 팀 선택(자동 서명) → Product ▸ Archive → Distribute App → App Store Connect.
- Swift Package Manager가 기본(Flutter 3.50)이라 `pod install`은 필요 없습니다.
- `Info.plist`에 `ITSAppUsesNonExemptEncryption=false`가 이미 들어 있어 수출 규정 질문을 건너뜁니다.

---

## 8. GitHub Actions CI

워크플로 파일은 GitHub App의 `workflows` 권한 제약 때문에 **`ci/` 폴더에 두었습니다.** 저장소를 만든 뒤 저장소 관리자가 아래처럼 복사해 커밋하면 활성화됩니다.

```bash
mkdir -p .github/workflows
cp ci/build-android.yml ci/build-ios.yml .github/workflows/
git add .github/workflows && git commit -m "ci: add Ring30 Android/iOS build workflows" && git push
```

| 워크플로 | 러너 | 하는 일 | 산출물 |
|---|---|---|---|
| `ci/build-android.yml` | ubuntu-latest | `pub get → gen-l10n → analyze → test` 후 APK + AAB 빌드 | `app-release.apk`, `app-release.aab` (artifact `ring30-android`) |
| `ci/build-ios.yml` | macos-latest | 같은 검증 후 `flutter build ios --release --no-codesign` → `Payload/` zip | `Ring30-unsigned.ipa` (artifact `ring30-ios-unsigned-ipa`, AltStore/Sideloadly 설치용) |

> 아직 원격 저장소가 없으므로 **어떤 GitHub 푸시도 하지 않았습니다.** 사용자 확인 후 저장소를 만들고 푸시하세요.

---

## 9. 스토어 제출 로드맵

1. **계정**: Apple Developer Program($99/년), Google Play Console($25 일회).
2. **스토어 문구**: `store/listings.md`의 5개 언어 문구를 그대로 붙여넣기.
3. **가격**: KR ₩1,000 / US $0.99 / JP ¥150 / TW NT$30 / HK HK$8 (일회성 유료, 인앱 상품 없음).
4. **개인정보 처리방침 URL**: `store/listings.md` 7장의 예문을 GitHub Pages·Notion 등에 게시 → URL 등록. App Privacy는 **Data Not Collected**, Play Data safety는 **수집·공유 없음**.
5. **스크린샷**: 각 스토어 규격(예: iPhone 6.9"/6.7", iPad 필요 시, Android 폰)을 5개 언어로 준비 — 홈, 파형 편집기(자동 하이라이트), Export(GarageBand 가이드/벨소리 설정), 보관함, 설정.
6. **빌드 업로드**: Play는 AAB(업로드 키 서명), Apple은 Xcode Archive → App Store Connect.
7. **심사 메모**: `store/listings.md` 6장의 Review Notes를 그대로 사용 (계정 없음, 네트워크 없음, GarageBand 안내, WRITE_SETTINGS 사용 목적).
8. **출시 후**: 5개 언어 스토어 리뷰 응대, 요청 시 MP3 출력·벨소리 미리듣기 등 로드맵 검토.

---

## 10. 검증 결과

| 검사 | 명령 | 결과 |
|---|---|---|
| 정적 프로젝트 검증 (ARB 키/플레이스홀더, Dart 괄호·import, 식별자·채널 계약, Info.plist·매니페스트, 아이콘, 문구 길이) | `python3 tools/verify_project.py` | **182 checks passed, 0 failed** |
| Dart 정적 분석 | `flutter analyze` | **No issues found** |
| 단위 + 위젯 테스트 | `flutter test` | **60 tests passed** — waveform analyzer 16 · file name 9 · formatters 5 · models 9 · locale/l10n 12 · widget smoke 7 · app smoke 2 (Flutter 3.50.3 / Dart 3.14.3에서 실행) |
| 로컬라이제이션 생성 | `flutter gen-l10n` | 5개 로케일 생성 성공 |
| Android Gradle 빌드 / iOS Xcode 빌드 | `flutter build apk` / `flutter build ios` | **이 Linux 환경에서는 실행 불가** (Android SDK·Xcode 없음) — CI(`ci/*.yml`)에서 검증 |

---

## 11. 라이선스·고지

- Ring30는 사용자가 선택한 로컬 파일만 처리하며 저작권 있는 음원을 포함하지 않습니다.
- 사용한 패키지: `material_ui`(Flutter 공식 Material), `flutter_localizations`, `shared_preferences`, `path_provider`, `path`, `file_picker`, `audioplayers`, `share_plus`, `intl` — 모두 BSD/Apache 계열 오픈소스.
