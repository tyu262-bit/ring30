# Ring30 — 스토어 등록 문구 패키지 (App Store · Google Play, 5개 언어)

> 그대로 복사해 App Store Connect와 Google Play Console에 붙여넣을 수 있게 정리한 등록 문구입니다.
> 5개 언어: `ko` 한국어 · `en` English · `ja` 日本語 · `zh-Hans` 简体中文 · `zh-Hant` 繁體中文

---

## 0. 공통 정보

| 항목 | 값 |
|---|---|
| 앱 이름 (브랜드) | **Ring30** (링30) |
| Bundle ID / Application ID | `com.tyu262.ring30` |
| 버전 | `1.0.0` (빌드 `1`) |
| App Store 카테고리 | 주: Music / 보조: Utilities |
| Google Play 카테고리 | Music & Audio (앱 유형: 앱) |
| 연령 등급 | 4+ (Apple) / 전체이용가 (Play — 설문상 폭력·성·도박 등 없음) |
| 지원 기기 | iPhone (iOS 15.0+), Android (minSdk 24 = Android 7.0+) |
| 가격 모델 | **일회성 유료 다운로드** — 구독 없음, 인앱결제 없음, 광고 없음 |
| 계정 | 없음 (로그인·회원가입 없음) |
| 서버 | 없음 (모든 오디오 처리는 기기 내에서만 실행, 릴리스 앱에 `INTERNET` 권한 자체가 없음) |
| 지원 이메일 | `tyu262@naver.com` |
| 개인정보 처리방침 URL | 스토어 등록 시 필요 — 5장의 예문을 GitHub Pages/Notion 등에 게시해 URL로 등록 |

### 가격표 (Apple 가격 포인트 / Play 가격에 맞게 선택)

| 스토어 / 통화 | 권장 가격 | 비고 |
|---|---|---|
| 한국 (KRW) | **₩1,000** | Apple 가격 포인트 · Play 상품 가격 |
| 미국 (USD) | **$0.99** | 기준 가격 |
| 일본 (JPY) | **¥150** (최저 ¥120 티어도 가능) | Apple Japan 유료 티어 기준 ¥120–150 범위에서 선택 |
| 대만 (TWD) | **NT$30** | |
| 홍콩 (HKD) | **HK$8** | |
| 기타 국가 | Apple/Play 자동 환산 가격 사용 | 유료 앱 "Tier 1" 수준으로 일괄 설정 |

> **가격 문구 원칙**: "한 번 결제, 평생 사용 / No subscription, no in-app purchases"를 설명 곳곳에 일관되게 표기합니다.
> 앱 안에는 어떤 결제·광고 SDK도 넣지 않았으므로(App Store Connect / Play Console의 인앱 상품 등록 불필요) 심사 시 "구매 항목 없음"으로 그대로 통과됩니다.

---

## 1. 한국어 (ko)

### App Store
- **앱 이름 (30자 이내)**: `Ring30 - 원탭 벨소리 메이커` (19자)
- **부제 (30자 이내)**: `30초 벨소리·알림음 만들기` (15자)
- **프로모션 텍스트 (170자 이내)**:
  ```
  내 음악·영상에서 30초 벨소리를 만들고 바로 설정하세요. 계정·광고·서버 없이 100% 기기에서 처리됩니다. 한 번 결제로 평생 사용, 구독 없음.
  ```
- **키워드 (100자 이내, 쉼표 구분, 공백 없이)**:
  ```
  벨소리,벨소리만들기,알림음,알림소리,벨소리제작,소리편집,오디오자르기,영상소리추출,커스텀벨소리,링30
  ```
- **설명**:
  ```
  좋아하는 노래나 영상 속 소리를 30초 벨소리, 5초 알림음으로 바꿔 보세요.
  Ring30는 내 휴대폰에 있는 음악·영상 파일만 사용하며, 모든 처리를 기기 안에서 끝냅니다.

  ■ 주요 기능
  • 음악 가져오기 — MP3, M4A, WAV, AAC, FLAC, OGG
  • 영상에서 추출 — MP4, MOV, MKV의 오디오 트랙만 뽑아 벨소리로
  • 벨소리(최대 30초) / 알림음(최대 5초) 모드 전환
  • 확대·축소되는 인터랙티브 파형에서 시작·끝 핸들로 초 단위 정밀 자르기
  • 자동 하이라이트 ✨ — 가장 에너지 넘치는 구간(후렴 등)을 자동으로 찾아 이동
  • 페이드 인 / 페이드 아웃(0~3초), 볼륨 부스트(100~200%)
  • 선택 구간만 미리 듣기
  • 보관함 — 만든 벨소리 재생·이름 변경·공유·삭제
  • 다크 모드 지원

  ■ 안드로이드
  • 만든 벨소리를 Ringtones / Notifications 폴더에 저장하고 '벨소리로 설정'·'알림음으로 설정'을 한 번에
  • 시스템 설정 변경 권한을 한 번 허용하면 바로 적용됩니다

  ■ 아이폰
  • Apple 정책상 벨소리는 GarageBand를 통해 설정합니다. 앱 안의 3단계 그림 안내를 따라 약 1분이면 완료됩니다(.m4r 파일 제공)
  • 파일 앱·공유 시트로 바로 내보내기

  ■ 개인정보
  • 100% 기기 내 처리 — 어떤 파일도 휴대폰 밖으로 나가지 않습니다
  • 계정·회원가입 없음, 광고 없음, 분석/추적 도구 없음
  • 서버 비용이 없도록 설계되어 인터넷 권한을 사용하지 않습니다

  ■ 이용 안내
  • 본인이 소유하거나 사용 권한이 있는 음원·영상만 사용해 주세요. Ring30는 저작권 있는 음원을 앱에 포함하지 않습니다
  • 일회성 유료 앱입니다(구독·인앱결제 없음)
  ```
- **새로운 기능 (v1.0.0)**:
  ```
  Ring30 첫 출시! 음악·영상에서 30초 벨소리와 5초 알림음을 만들어 보세요. 한국어·영어·일본어·중국어(간체/번체) 지원.
  ```
- **개인정보 선언 (App Privacy 답변 요약)**:
  ```
  Data Not Collected — Ring30는 어떤 개인정보도 수집하지 않습니다. 계정·분석·광고·추적 없음. 사용자가 고른 파일은 기기 안에서만 처리되며 서버로 전송되지 않습니다.
  ```

### Google Play
- **앱 이름 (30자 이내)**: `Ring30 - 원탭 벨소리 메이커`
- **간단한 설명 (80자 이내)**:
  ```
  내 음악·영상에서 30초 벨소리·알림음을 만드세요. 100% 기기 처리, 서버·계정·광고 없음.
  ```
- **자세한 설명**: App Store 설명과 동일하게 붙여넣기 가능 (Google Play 4,000자 제한)
- **데이터 보안 (Data safety) 답변**:
  ```
  수집하는 데이터: 없음 / 공유하는 데이터: 없음 / 데이터 암호화: 해당 없음 / 삭제 요청: 해당 없음(수집 없음). 앱은 인터넷 권한을 요청하지 않습니다.
  ```

---

## 2. English (en)

### App Store
- **App Name (≤30)**: `Ring30 - Ringtone Maker` (23)
- **Subtitle (≤30)**: `Make ringtones in 30 seconds` (28)
- **Promotional Text (≤170)**:
  ```
  Turn any song or video into a custom ringtone or alert tone in seconds. 100% on your device — no account, no ads, no servers. Pay once, keep forever.
  ```
- **Keywords (≤100, comma-separated)**:
  ```
  ringtone maker,ringtone,notification sound,audio cutter,mp3 cutter,video to audio,tone maker
  ```
- **Description**:
  ```
  Turn the sounds you love into a 30-second ringtone or a 5-second alert tone.
  Ring30 only works with music and videos already on your phone, and does every bit of the processing right on your device.

  HIGHLIGHTS
  • Import music — MP3, M4A, WAV, AAC, FLAC, OGG
  • Extract from video — pull the audio track out of MP4, MOV or MKV
  • Ringtone (up to 30 s) and Notification (up to 5 s) modes
  • Zoomable interactive waveform with draggable start/end handles and a time ruler
  • Auto Highlight ✨ — finds the loudest, most energetic part (like the chorus) and jumps there
  • Fade in / fade out (0–3 s) and volume boost (100–200%)
  • Preview only the selected range
  • Library — play, rename, share or delete your tones
  • Light and dark themes

  ON ANDROID
  • Saves your tone to the Ringtones / Notifications folder
  • One-tap "Set as Ringtone" and "Set as Notification" (allow "Modify system settings" once when Android asks)

  ON IPHONE
  • Apple only allows ringtones to be set through GarageBand. Follow the 3-step illustrated guide inside the app — it takes about a minute (Ring30 hands over a ready .m4r file)
  • Export through the share sheet or the Files app

  PRIVACY FIRST
  • 100% on-device processing — no file ever leaves your phone
  • No account, no sign-in, no ads, no analytics, no tracking
  • No server and no internet permission: there is nothing to upload to

  GOOD TO KNOW
  • Please use only audio or video you own or have the right to use. Ring30 does not bundle any copyrighted music
  • One-time paid app — no subscription, no in-app purchases
  ```
- **What's New (v1.0.0)**:
  ```
  First release of Ring30! Create 30-second ringtones and 5-second alert tones from your own music and videos. Available in English, Korean, Japanese, Simplified and Traditional Chinese.
  ```
- **App Privacy declaration**:
  ```
  Data Not Collected — Ring30 collects no personal data. No accounts, no analytics, no ads, no tracking. Files you choose are processed only on your device and are never uploaded.
  ```

### Google Play
- **App name (≤30)**: `Ring30 - Ringtone Maker`
- **Short description (≤80)**:
  ```
  Make 30s ringtones and alert tones from your music or videos. 100% on-device, no ads.
  ```
- **Full description**: same as the App Store description above.
- **Data safety answers**:
  ```
  Data collected: none / Data shared: none / Encryption: not applicable / Deletion request: not applicable (no data collected). The app does not request the INTERNET permission.
  ```

---

## 3. 日本語 (ja)

### App Store
- **アプリ名 (30字以内)**: `Ring30 - 着信音メーカー` (16)
- **サブタイトル (30字以内)**: `30秒で作る着信音・通知音` (13)
- **プロモーションテキスト (170字以内)**:
  ```
  お気に入りの曲や動画から30秒の着信音・通知音を作成。アカウント不要、広告なし、すべて端末内で処理します。買い切りでずっと使えます。
  ```
- **キーワード (100字以内)**:
  ```
  着信音,着信音 作成,着信音 作り方,通知音,音声 編集,動画 音声 抽出,mp3 カッター,音 切り取り,着メロ,リミックス
  ```
- **説明**:
  ```
  好きな曲や動画の音を、30秒の着信音や5秒の通知音に変えてみませんか。
  Ring30 はスマホに入っている音楽・動画だけを使い、処理はすべて端末内で完結します。

  ■ 主な機能
  • 音楽を読み込む — MP3、M4A、WAV、AAC、FLAC、OGG
  • 動画から音声を抽出 — MP4、MOV、MKV の音声トラックだけを取り出して着信音に
  • 着信音（最大30秒）／通知音（最大5秒）モード切替
  • 拡大・縮小できる波形をドラッグして、開始・終了ハンドルで精密にトリム
  • 自動ハイライト ✨ — 一番盛り上がる部分（サビなど）を自動で見つけて移動
  • フェードイン／フェードアウト（0〜3秒）、音量ブースト（100〜200%）
  • 選択範囲だけの試聴
  • ライブラリ — 作成した着信音の再生・名前変更・共有・削除
  • ダークモード対応

  ■ Android
  • 作成した音を Ringtones／Notifications フォルダに保存し、「着信音に設定」「通知音に設定」をワンタップ
  • Android が求める「システム設定の変更許可」を一度オンにすればすぐに適用されます

  ■ iPhone
  • Apple の仕様により、着信音は GarageBand を経由して設定します。アプリ内の絵付き3ステップガイドで約1分で完了します（.m4r ファイルを渡します）
  • 共有シートや「ファイル」アプリから書き出し

  ■ プライバシー
  • 100% 端末内処理 — ファイルが端末の外に出ることはありません
  • アカウント・会員登録なし、広告なし、解析・トラッキングなし
  • サーバーを使わない設計で、インターネット権限も使用しません

  ■ ご利用にあたって
  • ご自身が所有している、または使用する権利のある音源・動画のみご利用ください。Ring30 は著作権のある楽曲を同梱していません
  • 買い切りの有料アプリです（サブスクリプション・アプリ内課金なし）
  ```
- **新機能 (v1.0.0)**:
  ```
  Ring30 リリース！ 音楽や動画から30秒の着信音と5秒の通知音を作れます。日本語・英語・韓国語・中国語（簡体字／繁体字）に対応。
  ```
- **プライバシー宣言**:
  ```
  Data Not Collected — Ring30 は個人データを一切収集しません。アカウント・解析・広告・トラッキングはありません。選択したファイルは端末内でのみ処理され、アップロードされません。
  ```

### Google Play
- **アプリ名 (30字以内)**: `Ring30 - 着信音メーカー`
- **短い説明 (80字以内)**:
  ```
  音楽・動画から30秒の着信音と通知音を作成。100% 端末内処理、広告・サーバーなし。
  ```
- **詳細な説明**: 上記 App Store の説明と同じ。
- **データ セーフティ**:
  ```
  収集するデータ：なし／共有するデータ：なし／暗号化：該当なし／削除リクエスト：該当なし（データ収集なし）。アプリはインターネット権限を要求しません。
  ```

---

## 4. 简体中文 (zh-Hans)

### App Store
- **App 名称 (≤30)**: `Ring30 - 铃声制作` (13)
- **副标题 (≤30)**: `30秒制作铃声与通知音` (11)
- **推广文本 (≤170)**:
  ```
  从自己的音乐或视频中截取30秒铃声与通知音。无需账号、没有广告，100% 在设备本地处理。一次付费，永久使用。
  ```
- **关键词 (≤100)**:
  ```
  铃声制作,铃声,通知音,音频剪辑,视频提取音频,mp3剪辑,铃声剪辑,自定义铃声,手机铃声,音频裁剪
  ```
- **描述**:
  ```
  把喜欢的声音做成 30 秒铃声或 5 秒通知音。
  Ring30 只使用你手机里已有的音乐和视频，所有处理都在设备本地完成。

  ■ 主要功能
  • 导入音乐 — MP3、M4A、WAV、AAC、FLAC、OGG
  • 从视频提取 — 从 MP4、MOV、MKV 中提取音轨制作铃声
  • 铃声（最长 30 秒）/ 通知音（最长 5 秒）模式切换
  • 可放大缩小的交互式波形，拖动手柄精确裁剪起止位置
  • 智能高光 ✨ — 自动找到最响亮、最精彩的部分（如副歌）并跳转
  • 淡入 / 淡出（0–3 秒）、音量增强（100–200%）
  • 仅试听所选片段
  • 铃声库 — 播放、重命名、分享、删除
  • 支持深色模式

  ■ Android
  • 将铃声保存到 Ringtones / Notifications 文件夹
  • 一键“设为铃声”和“设为通知音”（按提示开启一次“修改系统设置”权限即可）

  ■ iPhone
  • 受 Apple 规则限制，铃声需通过 GarageBand 设置。按应用内带有插图的 3 步指南操作，约一分钟即可完成（Ring30 会提供现成的 .m4r 文件）
  • 可通过分享面板或“文件”App 导出

  ■ 隐私保护
  • 100% 本地处理 — 任何文件都不会离开你的手机
  • 无需账号、无需登录、没有广告、没有数据分析与追踪
  • 不设服务器，也不申请网络权限

  ■ 使用提示
  • 请仅使用你拥有或有权使用的音频和视频。Ring30 不内置任何受版权保护的音乐
  • 一次性付费应用，无订阅、无应用内购买
  ```
- **新功能 (v1.0.0)**:
  ```
  Ring30 首次发布！从音乐和视频中制作 30 秒铃声与 5 秒通知音。支持简体中文、繁体中文、英语、韩语、日语。
  ```
- **隐私声明**:
  ```
  Data Not Collected — Ring30 不收集任何个人数据。没有账号、没有数据分析、没有广告、没有追踪。你选择的文件只在设备上处理，绝不会被上传。
  ```

### Google Play
- **应用名称 (≤30)**: `Ring30 - 铃声制作`
- **简短说明 (≤80)**:
  ```
  从音乐或视频制作 30 秒铃声与通知音。100% 本地处理，没有广告和服务器。
  ```
- **详细说明**: 同上。
- **数据安全**:
  ```
  收集的数据：无 / 共享的数据：无 / 加密：不适用 / 删除请求：不适用（不收集任何数据）。应用不申请网络权限。
  ```

---

## 5. 繁體中文 (zh-Hant)

### App Store
- **App 名稱 (≤30)**: `Ring30 - 鈴聲製作` (13)
- **副標題 (≤30)**: `30 秒製作鈴聲與通知音` (12)
- **促銷文字 (≤170)**:
  ```
  從自己的音樂或影片中擷取 30 秒鈴聲與通知音。無需帳號、沒有廣告，100% 在裝置本機處理。一次付費，永久使用。
  ```
- **關鍵字 (≤100)**:
  ```
  鈴聲製作,鈴聲,通知音,音訊剪輯,影片擷取音訊,mp3剪輯,鈴聲剪輯,自訂鈴聲,手機鈴聲,音訊裁剪
  ```
- **描述**:
  ```
  把喜歡的聲音做成 30 秒鈴聲或 5 秒通知音。
  Ring30 只使用你手機裡既有的音樂和影片，所有處理都在裝置本機完成。

  ■ 主要功能
  • 匯入音樂 — MP3、M4A、WAV、AAC、FLAC、OGG
  • 從影片擷取 — 從 MP4、MOV、MKV 擷取音軌製作鈴聲
  • 鈴聲（最長 30 秒）/ 通知音（最長 5 秒）模式切換
  • 可放大縮小的互動式波形，拖曳手柄精確裁剪起訖位置
  • 智慧精華 ✨ — 自動找到最響亮、最精彩的部分（如副歌）並跳轉
  • 淡入 / 淡出（0–3 秒）、音量增強（100–200%）
  • 僅試聽所選片段
  • 鈴聲庫 — 播放、重新命名、分享、刪除
  • 支援深色模式

  ■ Android
  • 將鈴聲儲存到 Ringtones / Notifications 資料夾
  • 一鍵「設為鈴聲」與「設為通知音」（依提示開啟一次「修改系統設定」權限即可）

  ■ iPhone
  • 受 Apple 規則限制，鈴聲需透過 GarageBand 設定。依照 App 內附插圖的 3 步驟指南操作，約一分鐘即可完成（Ring30 會提供現成的 .m4r 檔案）
  • 可透過分享面板或「檔案」App 匯出

  ■ 隱私權保護
  • 100% 本機處理 — 任何檔案都不會離開你的手機
  • 無需帳號、無需登入、沒有廣告、沒有數據分析與追蹤
  • 不設伺服器，也不要求網路權限

  ■ 使用提醒
  • 請僅使用你擁有或獲授權使用的音訊與影片。Ring30 不內建任何受著作權保護的音樂
  • 一次性付費 App，無訂閱、無 App 內購買
  ```
- **新功能 (v1.0.0)**:
  ```
  Ring30 首次推出！從音樂和影片製作 30 秒鈴聲與 5 秒通知音。支援繁體中文、簡體中文、英文、韓文、日文。
  ```
- **隱私宣告**:
  ```
  Data Not Collected — Ring30 不收集任何個人資料。沒有帳號、沒有數據分析、沒有廣告、沒有追蹤。你選擇的檔案只在裝置上處理，絕不會被上傳。
  ```

### Google Play
- **應用程式名稱 (≤30)**: `Ring30 - 鈴聲製作`
- **簡短說明 (≤80)**:
  ```
  從音樂或影片製作 30 秒鈴聲與通知音。100% 本機處理，沒有廣告和伺服器。
  ```
- **完整說明**: 同上。
- **資料安全性**:
  ```
  收集的資料：無 / 分享的資料：無 / 加密：不適用 / 刪除要求：不適用（不收集任何資料）。App 不要求網路權限。
  ```

---

## 6. App Privacy / Data Safety 공통 응답 가이드 (Console 입력용)

### App Store Connect → App Privacy
1. **Do you or your third-party partners collect data from this app?** → **No**
2. 결과: "Data Not Collected" 표시됨.
3. 추적(App Tracking) 없음 → ATT 권고창·`NSUserTrackingUsageDescription` 불필요.
4. **Age Rating**: 모든 문항 "None" → 4+.
5. **Category**: Primary `Music`, Secondary `Utilities`.
6. **Price**: 유료 앱 가격 선택 후 KR ₩1,000 / US $0.99 / JP ¥150 / TW NT$30 / HK HK$8.
7. **App Review Notes (심사 메모 — 영어로 복사해서 붙여넣기)**:
   ```
   Ring30 is a 100% on-device ringtone maker. No account or login is required and no network calls are made.
   - To test: open the app → tap "Import Music" (pick any local audio file, e.g. an MP3) or "Extract from Video" (pick any local video) → the waveform editor opens → tap "Auto Highlight" or drag the handles → tap "Create Ringtone".
   - Android: "Set as Ringtone" asks for the "Modify system settings" permission (WRITE_SETTINGS), which is the standard Android requirement for changing the default ringtone (RingtoneManager.setActualDefaultRingtoneUri).
   - iOS: Apple does not allow apps to set ringtones programmatically, so the app exports an .m4r file and shows a 3-step guide to complete the change in GarageBand.
   - No audio or video content is bundled, streamed or uploaded; the app contains no copyrighted music.
   ```
8. **Export Compliance**: `ITSAppUsesNonExemptEncryption = NO` (Info.plist에 이미 설정됨).

### Google Play Console → App content
1. **Data safety**: "Does your app collect or share any of the required user data types?" → **No**.
2. **Ads**: "Does your app contain ads?" → **No**.
3. **App access**: "All functionality is available without special access" → 예 (로그인 없음).
4. **Content rating (IARC 설문)**: 음악/오디오 유틸리티 — 모든 위험 항목 "아니요" → 만 7세 이상/전체이용가 수준.
5. **Target audience**: 13세 이상 권장 (성인·10대 모두 사용 가능한 유틸리티).
6. **Permissions declaration**: `WRITE_SETTINGS`은 특별 앱 접근(시스템 설정 변경) 권한으로, Play 정책상 "핵심 기능(벨소리 설정)"에 직접 필요하므로 별도 승인 양식 없음. `READ/WRITE_EXTERNAL_STORAGE`는 `maxSdkVersion`으로 구형 기기에만 제한되어 있음.

---

## 7. 개인정보 처리방침 예문 (스토어 URL용)

### English (short form)
```
Ring30 Privacy Policy

Ring30 is a 100% on-device ringtone maker. We do not operate any server and we do not collect, transmit, sell or share any personal data.

What stays on your device
• Files you select (audio, video) are read and processed only on your device to create ringtones.
• Your created ringtones, library list and settings are stored only on your device.
• The app has no account system, no ads, no analytics and no third-party tracking SDKs, and it does not request the internet permission on Android.

Permissions
• Android "Modify system settings" (WRITE_SETTINGS): used only when you tap "Set as Ringtone" or "Set as Notification" to change the system default sound.
• Android media/storage access: used only to read the file you picked and to save your finished tone to the Ringtones or Notifications folder.
• iOS Photos: used only when you choose a video to extract its audio.

Deleting your data
Deleting a ringtone in the Library removes the file and its entry from your device. Uninstalling the app removes everything.

Contact: tyu262@naver.com
```

### 한국어 (요약문)
```
Ring30 개인정보 처리방침

Ring30는 모든 기능을 기기 안에서 처리하는 벨소리 제작 앱입니다. 운영하는 서버가 없으며, 어떤 개인정보도 수집·전송·판매·공유하지 않습니다.

기기에만 저장되는 것
• 사용자가 선택한 음악·영상 파일은 기기 안에서만 읽고 처리하여 벨소리를 만듭니다.
• 만든 벨소리, 보관함 목록, 설정 값도 기기에만 저장됩니다.
• 계정·광고·분석 도구·추적 SDK가 없으며, 안드로이드에서는 인터넷 권한 자체를 요청하지 않습니다.

권한 사용 목적
• 안드로이드 '시스템 설정 변경'(WRITE_SETTINGS): '벨소리로 설정'·'알림음으로 설정'을 누를 때 기본 소리를 바꾸기 위해서만 사용합니다.
• 안드로이드 미디어/저장소 접근: 사용자가 고른 파일을 읽고, 완성한 소리를 Ringtones·Notifications 폴더에 저장할 때만 사용합니다.
• iOS 사진: 영상을 골라 소리를 추출할 때만 사용합니다.

데이터 삭제
보관함에서 벨소리를 삭제하면 기기의 파일과 목록에서 함께 지워집니다. 앱을 삭제하면 모든 데이터가 사라집니다.

문의: tyu262@naver.com
```
