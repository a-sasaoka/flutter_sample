# ホーム画面 (HomeScreen)

## 概要

ホーム画面は、アプリの主要機能へのアクセスを提供するセントラルハブとしての役割を持ちます。\
また、開発者向けツールやアプリ情報の確認、クラッシュテストなどのデバッグ機能も集約されています。

---

## 主な機能と構成

最新の UI デザイン基準に基づき、情報は 3 つの主要なカテゴリ（Card）に整理されています。

### 1. メイン機能へのアクセス

AI チャット、グラフ、メモ帳、ユーザー一覧などの主要な機能モジュールには画面下部のボトムナビゲーションからアクセスし、地図機能やQRコードリーダー機能へはホーム画面内の各リストタイルのタップでアクセスします。  
ホーム画面自体には、開発・デバッグに必要なツールやアプリ情報の確認機能が集約されています。

### 2. 開発・デバッグツール (Developer Tools)

アプリの品質管理やデバッグを補助する機能です。

- **QRコードリーダー (QrScannerScreen)**: カメラによるリアルタイムスキャン、アルバム画像からのQR解析、およびDriftによるスキャン履歴の閲覧・削除を行えます（Firebase Remote Config の `enable_qr_scanner` フラグにより遠隔で表示/非表示を動的制御）。
- **統合ログ (TalkerScreen)**: 通信履歴やエラーログをアプリ上で確認できます（`prod` 環境以外で表示）。
- **ローカルストレージ管理 (DeveloperStorageScreen)**: `SharedPreferences` や `FlutterSecureStorage` に保存されたキーと値の確認・編集・削除が行えます。
- **画像キャッシュデモ (ImageCacheDemoScreen)**: 画像キャッシュ（CachedNetworkImage）の通常・角丸・アバター形状、Shimmer、エラー/未設定フォールバック、キャッシュの一括クリアを検証できます。
- **Lottie アニメーションデモ (LottieDemoScreen)**: プロジェクト内の Lottie アセットの再生・一時停止・シーク操作・ループ切り替え、ネットワークからのアニメーション読み込み、および状態連動Lottieボタン（InteractiveLottieButton）の実機挙動を検証できます。
- **Push通知・ディープリンク検証 (PushNotificationDemoScreen)**: FCM トークンの確認・コピー、通知パーミッション要求、テスト通知発火（`/chat`, `/memos`, `/settings/profile`）によるディープリンク検証を行えます。
- **再ビルド最適化検証 (RebuildDemoScreen)**: 不要な再描画の撲滅（Badモード vs Goodモード）を比較し、再ビルド回数バッジで視覚的に検証できます。
- **SNSシェア機能 (ShareDemoScreen)**: テキスト・URL・画像のOS標準シェアシート起動、X / LINE への直接投稿リンク、およびiPadポップオーバー座標制御とアプリロック誤作動抑止を検証できます。
- **PDF・CSVレポート出力 (PdfExportScreen)**: メモ一覧および売上集計データの日本語PDF（A4複数ページ）プレビュー、OS標準印刷、PDF/CSV（UTF-8 BOM切替対応）共有・保存を検証できます（`prod` 環境以外で表示）。
- **サブスクリプション検証 (SubscriptionDevToolsScreen)**: 画面は `prod` 環境以外で表示し、モック操作（購入・復元シナリオ切替、クイック状態切替）は `local` / `dev` 環境のみで利用できます（`stg` 環境では利用不可メッセージを表示、`ProFeatureGate` とペイウォール遷移は確認可能）。
- **クラッシュテスト**: Firebase Crashlytics が正しく動作するかを検証するための強制クラッシュ機能。
- **分析テスト**: Firebase Analytics へのイベント送信をテストします。

### 3. アプリ情報 (App Information)

実行環境（Flavor）やパッケージ情報の確認が可能です。

- **環境チップ**: 現在の Flavor（LOCAL, DEV, STG, PROD）を視覚的に判別できます。
- **PackageInfo 連携**: ボタンタップにより、アプリ名や Bundle ID を OS から取得して表示します。

### 4. 通知プロンプトバナー (NotificationPromptBanner)

オンボーディングをスキップしたユーザーや通知が未許可（`notDetermined` / `denied`）のユーザーに対して、ホーム画面上部に控えめな案内バナーを表示します。

- **未設定時**: 「通知をオンにする」ボタンからダイアログを表示して即時有効化。
- **拒否時**: 「設定を開く」ボタンから端末の通知設定画面へ直接誘導。
- **閉じる（✕）操作**: ユーザーの意思で一時的に非表示にすることが可能。
- **許可済み時**: 自動的に非表示となり、不要なUI要素を出さない設計。

### 5. 動的お知らせバナー (AnnouncementBanner)

Firebase Remote Config の `announcement_banner_text` に設定されたメッセージを、ホーム画面の最上部に目立つカード形式で動的表示します。

- **空文字時**: `SizedBox.shrink()` となり、既存レイアウトに余計な余白を与えません。
- **リアルタイム反映**: Firebase Console で文言を変更・公開すると、起動中のアプリへ即座に反映されます。

---

## 状態管理とロジック

### フィーチャーフラグ・動的バナーの統合

`featureFlagsProvider` を監視し、`isQrScannerEnabled` フラグによるメニューの表示/非表示や、`announcementMessage` によるバナー表示を制御します。In-App Defaults が設定されているため、オフライン時や起動時も画面のちらつきなく即座に初期表示されます。

### バージョンアップ通知の統合

`updateRequestControllerProvider` を監視し、新しいバージョンが必要な場合に `VersionUpDialog` を自動的に表示します。

- `ref.listen` を使用して、アプリ起動中やフォアグラウンド復帰時の状態変化をリアルタイムに検知します。
- 一度「後で」を選択した場合は、セッション中（あるいは永続化状態に応じて）再表示を抑制する制御が行われています。

### 堅牢な UI 描画

アップデート情報の取得に失敗（`AsyncError`）した場合でも、メインのメニュー表示を阻害しないよう、エラーハンドリングとフォールバック描画が徹底されています。

---

## テスト

この機能には、以下の包括的なテストが含まれています。

- **Widget Test**:
  - 各デバッグメニュー項目の表示と動作。
  - Flavor ごとのメニューの出し分け。
  - アップデートダイアログの表示パターン（オプション／必須／キャンセル済み）。
  - エラー発生時の UI 継続性。
  - スクロールを伴うタップ操作の安定性（ビューポート固定による検証）。
- **Golden Test**:
  - `HomeScreen`: ライトモード/ダークモードでの画面全体の表示確認。

---

## 関連ファイル

- `lib/src/features/home/presentation/home_screen.dart`
- `test/src/features/home/presentation/home_screen_test.dart`
- `lib/src/features/map/presentation/map_screen.dart`
- `docs/map.md`
- `docs/animation.md`
- `lib/src/features/qr_scanner/presentation/qr_scanner_screen.dart`
- `docs/qr_scanner.md`
- `lib/src/features/dev_tools/presentation/rebuild_demo_screen.dart`
- `lib/src/features/share/presentation/share_demo_screen.dart`
- `docs/share.md`
- `lib/src/features/pdf_export/presentation/pdf_export_screen.dart`
- `docs/pdf_export.md`
- `lib/src/features/subscription/presentation/subscription_dev_tools_screen.dart`
- `docs/subscription.md`
