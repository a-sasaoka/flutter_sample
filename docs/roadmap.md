# 今後の拡張案（Roadmap）

これまでのアップデートにより、レイヤードアーキテクチャの構築、Talkerを用いた統合ロギング、実践的なエラーハンドリング、ユニット/ウィジェットテストの基盤、そしてGitHub ActionsによるCI環境はすでに達成されています。

今後は、さらにエンタープライズ規模の実務で求められる「セキュリティ・オフライン対応・運用自動化」に向けた以下の拡張を想定しています。

| カテゴリ | 拡張内容 |
| --- | --- |
| 🔒 セキュリティ | `local_auth` および `flutter_secure_storage` によるアプリロック（PINパスコード＋Face ID / Touch ID / 指紋認証 / 顔認証）の導入 (✅ 完了) |
| 🚪 アカウント完全退会 | 2段階確認ダイアログ、ログイン鮮度チェック＆マルチプロバイダ再認証、4段階クラウド・ローカルデータ一括消去（Cloud Functions / モックサーバー両対応） (✅ 完了) |
| 👤 プロフィール | アバター写真の設定・円形切り抜き（`image_cropper`）・Firebase Storage へのアップロードと端末内自動キャッシュ (`AppCachedImage.circle`) (✅ 完了) |
| 🗺️ 位置情報・地図 | Google Maps (`google_maps_flutter`)、Geolocator、Geocoding、および Google Directions API による現在地表示・住所ランドマーク検索・2点間ルート検索・Polyline経路描画 (✅ 完了) |
| 📷 カメラ・QRコード | `mobile_scanner` によるリアルタイムQRスキャン、アルバム画像からのQR解析、および Drift (SQLite) によるスキャン履歴保存・管理 (✅ 完了) |
| 📢 SNSシェア | `share_plus` によるOS標準共有（テキスト・URL・画像）とiPadポップオーバー対応、特定SNS（X/LINE）直接投稿連携、アプリロック誤作動抑止 (✅ 完了) |
| 📱 ウィジェット連携 | iOS WidgetKit / Android AppWidget によるホーム画面ウィジェット連携、メモデータ自動同期、およびディープリンクタップ起動 (✅ 完了) |
| 📄 PDF・CSVレポート | `pdf` + `printing` + 同梱日本語フォントによるA4複数ページPDF生成、独自ズームプレビュー、OS印刷・共有、RFC 4180準拠＆UTF-8 BOM選択式CSV出力 (✅ 完了) |
| 💎 サブスクリプション | 抽象ゲートウェイ（DIP）による月額・年額ペイウォール画面、ローカルモック課金エンジン＆DevTools連動、ユーザーID別永続化・自律リセット・退会時削除、審査必須表記・購入復元・`ProFeatureGate`（Issue #329）(✅ 完了。※実課金SDK接続は今後対応) |
| 🤖 AI機能の拡張 | Gemini API のマルチモーダル対応（画像解析）(✅ 完了)、Function Calling によるアプリ操作エージェント機能（メモ操作・テーマ変更）(✅ 完了)、Structured Outputs（`responseSchema`）による写真からの自動入力スキャナー（Issue #328）(✅ 完了) |
| 🔔 通知・連携 | Firebase Cloud Messaging (FCM) の導入、ローカル通知 (`flutter_local_notifications`) とスケジュール予約（`timezone` / `flutter_timezone`）、メモのリマインダー連動・通知タップ時の編集ディープリンク遷移 (✅ 完了。※iOS Universal Links は今後対応) |
| 🧠 高度なテスト | Maestro による E2E テストの導入（iOS 達成）。今後はテストケースの拡充および CI (GitHub Actions) での自動実行の整備 |
| 🚀 自動デプロイ | Fastlane を組み合わせた、App Store / Google Play への完全自動リリース（CD）パイプラインの構築 |
| ☁️ API | GraphQL や gRPC など、REST以外の通信方式への対応・検証 |
| ⚡️ パフォーマンス | 画像キャッシュ戦略、アプリサイズの軽量化、Firebase Performance Monitoring を用いた実環境の監視、再ビルド最適化の検証 (✅ 完了) |
| ♿️ アクセシビリティ | Semantics を活用したスクリーンリーダー対応（一部達成）、アプリ全体への Semantics 適用とダイナミックタイプ対応 |
| 🎨 UX / デザイン | Lottie を用いたリッチなアニメーションの導入 (✅ 完了) |
| 🔍 検索・絞り込み UX | 入力待ち400msデバウンス検索（`Debouncer`）、複数タグ・カテゴリ絞り込み（`FilterChip`）、検索語ハイライト表示（`HighlightedText`）、0件時クリア機能の導入 (✅ 完了) |
| 📝 リストUI / メモ機能 | ユーザー一覧での無限スクロール（20件単位ページネーション・1ページ目TTLキャッシュ連携・世代競合防御・末尾エラー復旧UI）(✅ 完了)、`table_calendar` によるカレンダー表示・リマインダー編集対応、`ReorderableListView` によるドラッグ＆ドロップ並び替え（Drift永続化・Optimistic UI）、`Dismissible` による横スワイプ削除とSnackBarでのUndo復元機能の導入 (✅ 完了) |
| 🏗️ アーキテクチャ | Melosを用いたマルチパッケージ（Monorepo）構成の構築 |
| 📡 リアルタイム通信 | WebSocket や Server-Sent Events (SSE) を用いた完全な双方向リアルタイム通信の実装 |

---

📘 **このプロジェクトは、学習・実務両対応の最高品質な Flutter アプリ構成ガイドです。** チーム開発のベーステンプレート、教育用リファレンス、または個人開発の強力な基盤として、目的に応じて自由に活用・拡張してください。

---
