# Flutter Sample Project

Flutter開発のサンプルプロジェクトです。\
初学者から中級者まで、実践的なアプリ構成や開発環境の整備方法を学ぶことができます。

このREADMEはインデックスです。詳細な説明は `docs/` 以下の章を参照してください。

---

## 目次

### A. 基本情報

- [プロジェクト概要](docs/overview.md)
- [技術スタックと開発環境](docs/tech_stack.md)
- [ディレクトリ構成](docs/project_structure.md)

### B. 開発準備

- [初期セットアップ](docs/setup.md)
- [ローカルモックサーバー (json-server)](docs/mock_server.md)
- [ローカル自作APIサーバー (Firebase Functions)](docs/local_api_server.md)

### C. アプリ基盤

- [GoRouter（型安全ルーティング）](docs/routing.md)
- [DeepLink（ディープリンク設定）](docs/deeplink.md)
- [Flavor管理（マルチ環境対応）](docs/flavor.md)
- [多言語対応（Localization）](docs/localization.md)
- [API通信とエラーハンドリング（Dio）](docs/api_and_error_handling.md)
- [データ永続化・ローカルDB（SharedPreferences / Drift / Secure Storage）](docs/persistence.md)
- [テーマ設定（FlexColorScheme）](docs/theme.md)
- [共通ユーティリティ（ログ・通信状態・ライフサイクル・デバウンス・ハイライト等）](docs/core_utilities.md)

### D. 機能別実装

- [ユーザー一覧機能・無限スクロール・デバウンス検索 (User List)](docs/user.md)
- [ホーム画面 (Navigation Hub)](docs/home.md)
- [トークン認証（Bearer + Refresh）](docs/auth.md)
- [Firebase Authenticationによる認証対応](docs/firebase_authentication.md)
- [APIキャッシュ対応（SharedPreferencesAsyncベース）](docs/cache.md)
- [Firebase Crashlytics](docs/crashlytics.md)
- [Firebase Analytics](docs/analytics.md)
- [遠隔機能制御・バージョン通知（Firebase Remote Config）](docs/remote_config.md)
- [AIチャット機能・アプリ操作エージェント・構造化出力 (Firebase AI Logic)](docs/ai_chat.md)
- [fl_chart によるグラフ表示デモ](docs/chart.md)
- [オフラインメモ機能・AI自動入力・カレンダー表示・リマインダー・検索・並び替え（Memos）](docs/memos.md)
- [設定機能・アカウント完全退会（Settings）](docs/settings.md)
- [オンボーディング機能 (Onboarding)](docs/onboarding.md)
- [プロフィール登録・変更・アバター画像設定機能 (Profile)](docs/profile.md)
- [アプリロック機能 (App Lock)](docs/app_lock.md)
- [地図機能 (Google Maps)](docs/map.md)
- [リッチアニメーションとアセット管理 (Lottie & flutter_gen)](docs/animation.md)
- [Push通知・ローカル予約通知 & ディープリンク連携 (FCM / flutter_local_notifications / timezone)](docs/notification.md)
- [パフォーマンス最適化と監視 (画像キャッシュ / Firebase Performance / サイズ軽量化 / 再ビルド最適化)](docs/performance.md)
- [QRコードリーダー機能 (QR Scanner)](docs/qr_scanner.md)
- [利用規約・プライバシーポリシー閲覧機能 (Legal)](docs/legal.md)
- [SNSシェア機能 (SNS Share)](docs/share.md)
- [ホーム画面ウィジェット連携 (Home Widget)](docs/home_widget.md)
- [日本語PDFレポート＆CSV出力機能 (PDF Export)](docs/pdf_export.md)
- [サブスクリプション＆ペイウォール機能 (Subscription)](docs/subscription.md)

### E. 開発運用

- [コード生成コマンド](docs/code_generation.md)
- [テスト方針とゴールデンテスト](docs/testing.md)
- [ゴールデンテスト画面状態 詳細仕様書](docs/golden_test_details.md)
- [E2Eテスト (Maestro)](docs/e2e_testing_maestro.md)
- [iOSシミュレーター Push通知検証 (APNs)](tool/apns/README.md)
- [アプリアイコンの変更手順](docs/app_icon.md)
- [Firebase Hosting のデプロイ手順](docs/firebase_hosting_setup.md)
- [今後の拡張案](docs/roadmap.md)
