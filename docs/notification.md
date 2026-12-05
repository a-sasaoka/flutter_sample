# 🔔 Push通知 & ディープリンク連携仕様書 (Push Notification & Deep Link)

このドキュメントでは、**Firebase Cloud Messaging (FCM)** と **ローカル通知 (`flutter_local_notifications` + `timezone` + `flutter_timezone`)** を使ったPush通知の受信、スケジュール予約通知（メモリマインダー連動）、バナー表示、およびタップ時の **GoRouter ディープリンク画面遷移** の仕組みを解説します。

---

## 1. 概要とアーキテクチャ

アプリがフォアグラウンド（開いている状態）、バックグラウンド（裏で動いている状態）、または終了している状態のいずれであっても、通知を受け取り、通知をタップした際に指定された画面へ自動で遷移（ディープリンク）できる基盤を構築しています。

```mermaid
flowchart TD
    M[main.dart起動時] -->|バックグラウンド自動初期化| E[NotificationNotifier]
    E -->|1. トークン & 権限ステータス取得| S[PushNotificationService]
    H[ホーム画面 / NotificationPromptBanner] -->|2. 通知パーミッション要求| E
    A[FCM サーバー] -->|Push通知送信| B(端末)
    B -->|3. フォアグラウンド受信| S
    S -->|ローカル通知バナー表示| D[flutter_local_notifications]
    D -->|バナータップ| E
    B -->|4. バックグラウンド / 終了状態からタップ| E
    E -->|5. GoRouter ディープリンク遷移| F[該当画面へ遷移 /chat, /memos など]
```

### 主な特徴

1. **アプリ起動時の自動初期化**: `mainCommon` でバックグラウンド初期化を開始し、UI描画を妨げずにトークン取得・通知リスナー・タップ待機を準備。
2. **ホーム画面プロンプトバナー (`NotificationPromptBanner`)**: 通知が未許可（未設定または拒否）のユーザーに対して、ホーム画面上部で自然に許可や設定誘導を促す控えめな案内バナーを提供。
3. **FCM & ローカル通知の統合管理**: `PushNotificationService` が通知の受信・チャンネル設定・バナー表示を一括管理。
4. **多言語化（ARB）完全対応**: 通知チャンネル名・説明・デフォルト通知文言を `app_ja.arb` / `app_en.arb` で動的に切り替え。
5. **Freezed Sealed Union 状態管理**: `NotificationState`（`loading`, `data`, `error`）により安全な状態遷移を実現。
6. **型安全なディープリンク遷移**: 通知のデータペイロードに含まれる `path`（例: `/chat`, `/memos`）を検知し、GoRouter で自動ルーティング。
7. **開発者向け検証メニュー**: `/dev-tools/notification` から実機・シミュレータでトークンコピー、権限リクエスト、即時／10秒後スケジュールテスト通知発火、予約済み通知一覧の確認・個別キャンセルが可能。
8. **ローカルスケジュール予約・メモリマインダー連携**: `timezone` + `flutter_timezone` により端末タイムゾーンで予約日時を変換し、Android は `canScheduleExactNotifications()` に応じて `exactAllowWhileIdle` / `inexactAllowWhileIdle` を自動切替（再起動後復元レシーバー含む）。`MemoReminderCoordinator` がログインユーザーの未来リマインダーを同期・再予約・差分キャンセル。
9. **アプリアイコンバッジの自動クリア**: iOS ネイティブ（`AppDelegate.swift`）にて、アプリ起動時およびフォアグラウンド復帰時にバッジカウントを自動リセット（0）し、バッジの残留を防止。
10. **iOS ネイティブ通知デリゲート登録**: `AppDelegate.swift` にて `UNUserNotificationCenterDelegate` を登録し、アプリ起動中（フォアグラウンド）でもバナー通知を確実に表示。

---

## 2. ディレクトリ構成

Feature-Driven Architecture に従い、`lib/src/features/notification/` に機能を集約しています。

```text
lib/src/features/notification/
├── application/
│   ├── memo_reminder_coordinator.dart              # メモの未来リマインダーとローカル通知予約の同期調停
│   ├── notification_notifier.dart                  # 通知の状態管理・スケジュール操作・ディープリンク遷移
│   └── notification_state.dart                     # Freezed Sealed Union 状態モデル
├── data/
│   ├── firebase_messaging_background_handler.dart  # バックグラウンドメッセージ用トップレベルハンドラ
│   ├── push_notification_service.dart              # FCM / ローカル通知・予約通知の低レイヤー制御
│   ├── push_notification_service_provider.dart     # 多言語化テキスト注入プロバイダ
│   └── timezone_initializer.dart                   # timezone DB初期化と端末タイムゾーン解決・フォールバック
└── domain/
    ├── notification_id_helper.dart                 # 安定通知ID決定（ハッシュ衝突・ビット幅制御）とメモ詳細抽出
    └── notification_payload.dart                   # 通知ペイロード（path, title, body 等）モデル
```

---

## 3. 主要クラスとコード解説

### 1. `NotificationPayload` (ドメインモデル)

通知の表示メタデータ（タイトル・本文）およびデータ部（`data`）に含まれる遷移先パスやカスタムデータを統合して保持するイミュータブルなデータモデルです。実装詳細は [notification_payload.dart](../lib/src/features/notification/domain/notification_payload.dart) を参照してください。

- **通知メタデータ (`title` / `body`)**: FCM の `message.notification` やローカル通知から渡される、ユーザー向けの表示用テキストです。`NotificationPayload.fromMap()` の名前付き引数経由で設定されます。
- **データペイロード (`path` / `data`)**: FCM の `message.data` に含まれるカスタムデータです。画面遷移パスや追加パラメータが保持されます。

> **💡 ペイロードキーの柔軟な解決 (`_readPath`)**:
> FCM ペイロードのデータ部（`data`）において、`path`, `route`, `deep_link` のいずれのキーでパスが指定されていても、`_readPath` により自動的に前後の空白を除去した上で `path` フィールドへマッピングされます。また、`fromMap` を介して `data` マップ全体も安全に保持されます。

### 2. `PushNotificationService` (データ層)

Firebase Messaging と `FlutterLocalNotificationsPlugin` のやり取りをラップします。`flutterLocalNotificationsPluginProvider` からローカル通知プラグインを受け取り、`FirebaseMessaging` と共にコンストラクタで必須注入（DI）する安全な設計を採用しています。実装詳細は [push_notification_service.dart](../lib/src/features/notification/data/push_notification_service.dart) および [push_notification_service_provider.dart](../lib/src/features/notification/data/push_notification_service_provider.dart) を参照してください。

- **フォアグラウンド受信時**: `FirebaseMessaging.onMessage` を検知し、ローカル通知（高優先度バナー）を即座に表示します。
- **バックグラウンド・終了時のデータ受信**: `mainCommon` の `Firebase.initializeApp()` 直後に `@pragma('vm:entry-point')` のトップレベルハンドラ `firebaseMessagingBackgroundHandler` が登録され、バックグラウンドでのメッセージ受信時に呼び出されます（※独立した Isolate で動作するため、UI 操作や Riverpod による状態管理は行えません）。
- **通知タップ時**: `onNotificationTap` コールバックを通じて `NotificationPayload` を上位（Notifier）へ伝達します。
- **アプリ終了状態からの起動時**: `getInitialNotification()` により Firebase 及びローカル通知の起動情報を取得し、初期通知ペイロードとして保持します。
- **トークン削除 (`deleteToken`)**: サインアウト時やアカウント変更時に Firebase サーバー上の FCM トークンを失効・削除し、旧ユーザー宛ての不要な通知配信を停止します。
- **通知の一括消去 (`cancelAllNotifications`)**: サインアウト時やアカウント変更時に、端末の通知トレイや予約キューに残存しているローカル通知を一括消去し、成否（`bool`）を返却します。
- **スケジュール予約・解除・一覧取得 (`scheduleNotification` / `cancelNotification` / `getPendingNotifications`)**: `tz.TZDateTime.from(scheduledAt, tz.local)` を用いて指定日時にローカル通知を予約します。過去日時ガードや Android の `canScheduleExactNotifications()` 判定による `exactAllowWhileIdle` / `inexactAllowWhileIdle` 自動フォールバックを備え、`cancelNotification` は成否（`bool`）を返し、`getPendingNotifications` は失敗時に例外を再スローして正常な空一覧と区別できるようにしています。Android では [AndroidManifest.xml](../android/app/src/main/AndroidManifest.xml) に `SCHEDULE_EXACT_ALARM`・`RECEIVE_BOOT_COMPLETED` および再起動時復元用レシーバーを宣言しています。
- **Android ネイティブ高重要度チャンネル初期化**: アプリ未起動（terminated）状態でのFCM通知受信時にも高重要度（バナー/サウンド）で確実に表示されるよう、`MainApplication.kt` の `onCreate()` で `high_importance_channel` をネイティブ初期化しています。
- **iOS ネイティブ通知デリゲート登録**: フォアグラウンドでのローカル通知・リモート通知バナーを正しく表示するため、`AppDelegate.swift` で `UNUserNotificationCenterDelegate` に適合し、起動時にデリゲートを登録しています。実装詳細は [AppDelegate.swift](../ios/Runner/AppDelegate.swift) を参照してください。

### 3. `NotificationNotifier` (アプリケーション層)

Riverpod の `@Riverpod(keepAlive: true)` Notifier として動作し、FCMトークンの取得や通知状態の管理・更新を担当します（実際のディープリンク画面遷移はルーターリスナーが実行します）。実装詳細は [notification_notifier.dart](../lib/src/features/notification/application/notification_notifier.dart) を参照してください。

- **初期化 (`_init`)・権限再取得 (`refreshPermissionStatus`)**: トークン取得、アプリ起動時通知（`initialPayload`）の1回取得、および権限ステータス確認を非同期で実行します。開始時の認証世代・ユーザー状態を保持し、`await` 完了後に一致する場合のみ `state` を更新して旧ユーザー結果による上書きを防止します。また、未認証起動時に取得された起動時通知は内部保持して認証復元後に引き継ぎ（明示的なサインアウト／別アカウント切替時は破棄）、設定アプリ等からの復帰時にはフォーム等から `refreshPermissionStatus()` を呼び出して OS 側の最新権限を再反映できます（初期化中に更新された新しい権限も古い値で上書きしません）。
- **サインアウト・アカウント変更時の自律クリーンアップ**:
  - [auth_service.dart](../lib/src/features/auth/application/auth_service.dart) の `currentUserIdProvider` および `isAuthenticatedProvider` をリアクティブに監視（`ref.listen`）します。独自認証環境でもJWTの `sub` クレームから取得した `customUserId` が提供されるため、Firebase認証と同様にアカウント変更（`previousUserId != nextUserId`）が即座に検知されます（Issue #314）。
  - ログアウト時または別アカウントへの切り替えを検知すると、`_cleanupQueue` による直列実行と未完了件数管理（重複サインアウト抑止および連続アカウント切替時の順次完了待ち）のもとで、FCMトークンの破棄（`deleteToken()`）、端末通知の一括消去（`cancelAllNotifications()`）、および状態リセット（`fcmToken: null`、ペイロード初期化）を実行します。全消去が失敗した場合は `NotificationCleanupEpoch` を進めず、`notificationRetryDelayProvider` の待機後に最大3回まで再試行し、成功した時点でのみ待機を解除して再初期化を行います。リトライ上限到達後に未完了状態のまま停止した場合は、次回再ログイン時に一括消去を再開した上で初期化へ進みます。
  - その後、再ログイン（または別ユーザーとしてのログイン）を検知した場合は、進行中クリーンアップの完了確認後に自動的に `_init()` を実行して新しいユーザー用の FCM トークンを取得・再初期化します。
- **ペイロード消費 (`consumeInitialPayload` / `consumeLatestPayload`)**: 画面遷移処理の重複を防ぐため、一度遷移に使われたペイロードをクリア（消費）します。
- **通知タップ処理 (`handleNotificationTap`)**: 通知タップ時にペイロードを受け取り、状態（`latestPayload`, `lastReceivedPayload`）を更新します。非同期初期化中のタップは一時バッファリングされます。
- **スケジュールテスト操作・クリーンアップ世代通知**: 開発者メニューからのテスト予約・個別キャンセル（成否を `bool` 返却）・予約一覧取得を提供するほか、サインアウト／アカウント切替時の一括消去がすべて成功した時点でのみ `NotificationCleanupEpoch` を進めて `MemoReminderCoordinator` とのレースを防止します。

### 4. `TimezoneInitializer` & `NotificationIdHelper`（タイムゾーン・ID解決）

- **`TimezoneInitializer`**: [timezone_initializer.dart](../lib/src/features/notification/data/timezone_initializer.dart) にて `timezone` のデータベースを初期化し、`FlutterTimezone.getLocalTimezone()` で端末の IANA タイムゾーン名を取得して `tz.local` に設定します（取得失敗時は現在のオフセット一致または `UTC` へ安全にフォールバック）。
- **`NotificationIdHelper`**: [notification_id_helper.dart](../lib/src/features/notification/domain/notification_id_helper.dart) にて `memoId`（同じメモIDならユーザーに依存せず同一ID）から31bit 正整数範囲の安定したメモ用通知ID（開発用予約IDとの衝突回避）を生成し、既存予約の差分キャンセル判定用にメモ詳細を抽出します。

### 5. `MemoReminderCoordinator`（リマインダー同期調停）

[memo_reminder_coordinator.dart](../lib/src/features/notification/application/memo_reminder_coordinator.dart) が `mainCommon` 起動直後から動作し、UI上の検索・タグ絞り込み状態に左右されない `memoRepository.watchAllMemos(userId)` と認証状態・`notificationCleanupEpochProvider` を監視します。連続アカウント切替や失敗リトライを含む一括消去がすべて完了するまで新ユーザーの予約開始を待機し、予約完了後にも `_canRunForUser` を再確認して認証変化時の漏れ予約を即時キャンセルします（取得済みの `PushNotificationService` を受け渡し、破棄後でも初回取り消しを実行）。さらに、一覧スナップショットごとのリビジョン管理による不要予約取消ループ・新規予約ループ（タイムゾーン初期化後および予約完了後の不要分即時取消含む）・旧一覧再試行・旧一覧による過去化キャンセルの抑止、待機中過去化時の旧未来予約解除、取消失敗時の漏れ通知メタデータ（ユーザー・世代・メモID・リマインダー時刻）保持と最大3回再試行（再試行前に同一ユーザー・同一世代で同じメモ・同一リマインダー時刻が復元された場合の不要キャンセル抑止、および完了または上限到達・警告出力まで新ユーザー同期の先行を抑止）、および一覧取得・キャンセル・予約失敗時の自動再同期を備えています。

> **💡 アーキテクチャのポイント (単方向データフロー & 確認用履歴の保持)**:
> `NotificationNotifier` はルーター（`routerProvider`）に直接依存せず、状態の更新のみを担当します。画面遷移トリガー用の `latestPayload` は `app_router.dart` の `ref.listen` によって二重遷移防止のために即座に消費（`consumeLatestPayload()`）されますが、確認・デバッグ専用の `lastReceivedPayload` は消去されずに保持されるため、画面遷移後もデモ画面等で直近の通知ペイロードを安全に確認できます。また、非同期初期化中に発生した通知タップもバッファリングされ、初期化完了時に安全に画面遷移がトリガーされます。

---

## 4. 開発者メニュー（Push通知デモ画面）

開発・動作確認用に `/dev-tools/notification`（`PushNotificationDemoScreen`）が用意されています。

<img src="../test/src/features/dev_tools/presentation/goldens/macos/push_notification_demo_screen.png" width="390" alt="PushNotificationDemoScreen">

- **FCM トークン確認 & コピー**: 端末の FCM トークンを表示し、ワンタップでクリップボードへコピー（SnackBar 表示）。
- **通知権限リクエスト**: 現在の権限ステータス（許可 / 拒否 / 仮許可 / 未設定）を確認し、OS のパーミッションダイアログを要求。
- **テスト通知発火（ディープリンク検証）**:
  - 💬 **AIチャット通知テスト**: バナーをタップすると `/chat` へ遷移
  - 📝 **メモ詳細通知テスト**: バナーをタップすると `/memos` へ遷移
  - 👤 **プロフィール通知テスト**: バナーをタップすると `/settings/profile` へ遷移
  - ⏰ **10秒後スケジュール通知テスト**: 現在時刻の10秒後にローカル通知を予約（タップ時 `/memos` へ遷移）
- **予約済み通知一覧**: OS に予約登録されている `PendingNotificationRequest`（通知ID・タイトル・本文）の一覧表示、再読込、個別キャンセルを実行可能。リクエスト連番と `context.mounted` ガードにより逆順完了や破棄後の状態更新を防ぎ、一覧取得失敗時は既存一覧を保持したままエラー表示（空一覧と区別）を行い、個別キャンセル成功時のみ再読込します（実装詳細は [push_notification_demo_screen.dart](../lib/src/features/dev_tools/presentation/push_notification_demo_screen.dart) を参照）。

---

## 5. テスト仕様

- **単体テスト (`checks`)**:
  - `NotificationPayload`: JSON 変換、Map 変換の完全性テスト
  - `TimezoneInitializer`: 端末タイムゾーン解決、オフセット／UTC フォールバックのテスト（`timezone_initializer_test.dart`）
  - `NotificationIdHelper`: 安定ID決定、開発用予約IDとの衝突回避、メモ詳細抽出のテスト（`notification_id_helper_test.dart`）
  - `PushNotificationService`: `FakeFlutterLocalNotificationsPlugin` を用いた初期化、フォアグラウンド受信、通知タップ、エラーハンドリング、トークン削除（`deleteToken`）、通知一括消去（`cancelAllNotifications` の成否返却）、スケジュール予約（Android 正確/不正確権限分岐・過去日時スキップ・再試行フォールバック含む）・個別キャンセル（成否返却）・一覧取得（例外再スロー）のテスト
  - `NotificationNotifier`: トークン自動リフレッシュ、パーミッション要求・最新権限再取得（`refreshPermissionStatus`）・初期化中更新権限の非上書き、初期化中のユーザー切替上書き防止、起動時初期通知の認証復元保持と切替時破棄、テスト通知発火、10秒テスト予約・キャンセル（成否透過）・一覧取得、ディープリンク遷移、サインアウト・連続アカウント切替の直列クリーンアップ・二重発火抑止・`cancelAllNotifications` 失敗再試行＆上限警告（`Completer` 完了同期）・未完了停止後の再ログイン再開（Firebase／自前認証両方）と再初期化テスト
  - `MemoReminderCoordinator`: 認証ユーザー変化・連続切替のクリーンアップ連携、未来リマインダー予約・重複維持・削除/過去化メモの差分キャンセル（切替時の古い予約キャンセル抑止＆不要予約取消/新規予約前/予約完了後/待機中過去化時の版確認含む）、`scheduleNotification` 後の競合取り消し（コンテナ破棄後初回取消含む）および取り消し失敗時の保留・再試行（`Completer` 同期＆保留ガード先行確認、再試行前の同一ユーザー・同一世代での同一メモ・同一時刻復元時のキャンセル抑止および別時刻変更時の再試行キャンセル、上限警告・待機解除後の予約再開含む）、旧リビジョン再試行抑止、一覧取得・キャンセル・予約失敗時の自動再同期と上限警告の検証（[memo_reminder_coordinator_test.dart](../test/src/features/notification/application/memo_reminder_coordinator_test.dart)）
  - `pushNotificationServiceProvider`: Firebase 未初期化環境での安全なフォールバックテスト
- **ウィジェットテスト**: `PushNotificationDemoScreen` のローディング、エラー、データ表示、コピー操作、各テスト通知／10秒後予約テストボタン押下、予約済み通知一覧の表示・ローディング・更新・個別キャンセル・キャンセル失敗表示・取得失敗時の既存一覧保持＆エラー表示・逆順完了＆破棄ガード・空表示の完全網羅
- **ゴールデンテスト**: `PushNotificationDemoScreenGoldenTest`（ライト / ダークモード、予約済み通知表示含む）
- **カバレッジ**: 通知機能関連ファイル **100%**

---

## 6. 動作確認手順 (Verification Guide)

### 🚀 1. アプリ内でのテスト通知・ディープリンク確認（Firebase設定不要）

特別な Firebase の追加設定なしで、シミュレータや実機ですぐに動作確認が可能です。

#### A. ホーム画面プロンプトバナーでの権限リクエスト確認

1. 通知が未許可（初期状態）の状態でホーム画面を開きます。
2. 画面上部に **「通知をオンにして最新情報を受け取ろう」** の案内バナーが表示されることを確認します。
3. **「通知をオンにする」** ボタンをタップし、OSの「通知を許可しますか？」ダイアログが表示されることを確認します（許可後はバナーが自動で非表示になります）。
4. 通知が拒否（denied）されている場合は **「設定を開く」** ボタンが表示され、タップするとOSの設定画面へ遷移できることを確認します。

#### B. 開発者画面でのテスト通知 & ディープリンク確認

1. アプリを起動し、ホーム画面の **「🔔 Push通知・ディープリンク検証」** をタップします。
2. 上部のステータスに現在の権限（`許可 (Authorized)` など）が表示されていることを確認します。
3. **「AIチャット通知テスト」** または **「メモ詳細通知テスト」** ボタンをタップします。
4. 画面上部にローカル通知バナーが表示されます。
5. バナーをタップすると、自動で `/chat` や `/memos` 画面へ遷移（ディープリンク）することを確認します。

---

### 🍎 2. iOSシミュレーターでの APNs リモートプッシュ通知テスト（Firebase設定不要）

iOSシミュレーターでは、有料の Apple Developer アカウントや APNs サーバーがなくても、`.apns` ファイルまたは送信スクリプト（`tool/apns/send_push.sh`）を使って本番同等のリモートプッシュ通知とディープリンクの動作確認が可能です。

詳細なマニュアルは [tool/apns/README.md](../tool/apns/README.md) を参照してください。

#### A. ドラッグ＆ドロップで送信

1. アプリを iOS シミュレーターで起動（local フレーバー）し、通知権限を許可します。
2. `tool/apns/chat_local.apns` または `tool/apns/memos_local.apns` などのファイルをシミュレーター画面へ直接ドラッグ＆ドロップします。
3. 画面上部にプッシュ通知バナーが表示され、タップすると `/chat` や `/memos` へ自動遷移します。

#### B. 送信スクリプト（`send_push.sh`）で送信

1. ターミナルでスクリプトを実行します（対話型メニューで直感的に操作可能）。

   ```bash
   ./tool/apns/send_push.sh
   ```

2. または CLI 引数で即座に送信します。

   ```bash
   ./tool/apns/send_push.sh -p /chat -t "💬 チャット通知" -b "新しいメッセージがあります"
   ```

---

### 📱 3. Firebase Console からの FCM Push通知テスト（Firebase設定が必要）

Firebase Console から直接 Push 通知を送信して実機で受信確認を行う手順です。

#### 事前準備

- **Android**: `android/app/google-services.json` が配置されていること。
- **iOS**:
  - Apple Developer Program（有料）の APNs 認証キー（`.p8`）が Firebase Console に登録されていること（実機受信の場合）。
  - Xcode（`ios/Runner.xcworkspace`）の **Runner** ターゲット ➔ **Signing & Capabilities** にて **「Push Notifications」** 機能（Capability）が追加されていること（`Runner.entitlements` の生成）。

#### 送信テスト手順

1. アプリを起動し、`/dev-tools/notification` 画面を開きます。
2. 表示されている **FCM トークン** の「コピー」ボタンをタップします。
3. [Firebase Console](https://console.firebase.google.com/) ➔ **「Run」** ➔ **「Messaging」** を開きます。
4. **「新しいキャンペーン」** ➔ **「通知」** を選択します。
5. タイトルと本文を入力し、**「テストメッセージを送信」** をクリックします。
6. コピーした FCM トークンを貼り付けて追加し、**「テスト」** を実行します。
7. （ディープリンク検証を行う場合）追加データに キー: `path`、値: `/chat` などを指定して送信し、通知タップで画面遷移することを確認します。

---

### 🛡️ 4. Firebase 未接続環境でのセーフガード

Firebase が初期化されていない環境（Local Flavor や一部のテスト環境など）でも、`Firebase.apps.isNotEmpty` による自動セーフガードが働くため、アプリがクラッシュすることなく安全に動作します。
