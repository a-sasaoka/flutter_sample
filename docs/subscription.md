# サブスクリプション＆ペイウォール機能 (Subscription)

## 概要

月額・年額のサブスクリプション契約管理、ペイウォール画面（プラン比較・購入・復元・規約導線）、および再利用可能な Pro 機能ロック UI（`ProFeatureGate`）を提供する機能モジュールです。

有料のストア開発者アカウントや外部ダッシュボード契約がない環境でも動作確認・学習できるよう、課金処理をインターフェースで抽象化し、`local` / `dev` 環境では永続化＆シナリオ切替対応の **ローカルモック課金エンジン**、`stg` / `prod` 環境では **未接続スタブ** を Flavor ベースで自動切替します。

---

## 主な特徴

- **クリーンなインターフェース分離（DIP）**: 課金 SDK（RevenueCat や `in_app_purchase` 等）にビジネスロジックが直接依存しないよう、`SubscriptionGateway` インターフェースを境界にしています。
- **Flavor 別の DI 自動切替**: `local` / `dev` では `MockSubscriptionGateway`、`stg` / `prod` では `UnconfiguredSubscriptionGateway` を `subscriptionGatewayProvider` から提供します。
- **マルチユーザー完全分離**: 利用権（Entitlement）およびモック設定をユーザーID別の `SharedPreferencesAsync` キーで保存します。ログアウト時はメモリ状態を即リセットし、アカウント退会時には対象ユーザー分のローカルデータのみ削除します。
- **競合防御と自動期限チェック**: `_authGeneration` 世代カウンターによる認証切替中の遅延レスポンス破棄、二重タップ防止ガード、およびフォアグラウンド復帰時（`appLifecycleProvider`）の有効期限切れ自動降格を備えています。
- **アプリ誤ロック抑止**: 購入・復元処理やストア定期購入管理ページ起動を `lockSuppressionRunnerProvider`（`runWithLockSuppression`）で包み、OS決済シート・外部画面遷移時の誤ロックを防ぎます。
- **審査必須要素を網羅したペイウォール UI**: 「購入を復元」ボタンおよび利用規約（`/terms`）・プライバシーポリシー（`/privacy`）へのリンクを常設し、料金・請求期間・自動更新の説明は非加入時（Free / 期限切れ）に表示しています。
- **再利用可能なロック部品（`ProFeatureGate`）**: 既存機能は制限せず、`isProProvider` に連動してロック表示／解放表示を切り替える共通ウィジェットと体験デモを提供しています。

---

## プランと料金表記

- **Pro 年額プラン**（デフォルト選択・おすすめバッジ付き）: 日本語 `¥5,800 / 年`（月あたり約¥483・約29%お得）／英語 `$39.99 / year`（~$3.33/month・Save 33%）
- **Pro 月額プラン**: 日本語 `¥680 / 月`／英語 `$4.99 / month`
- 無料トライアル表記は含めないシンプルな 2 プラン構成です。

---

## 開発者ツール（モック課金シミュレーション）

画面は `prod` 環境以外で開き、モック操作（シナリオ切替・クイック状態切替）は `local` / `dev` 環境のみで利用できます（`stg` は未接続ゲートウェイを使用するためモック操作は表示されません）。`prod` 環境ではメニューを非表示にし、直接アクセスされた場合は `NotFoundScreen` を表示します。

- **現在の利用権モニター**: ユーザーID・プラン・ステータス・`isPro`・有効期限・課金エンジン種別の確認と再取得。
- **購入シミュレーション（4種）**: 成功／ユーザーキャンセル／決済エラー／即期限切れ。
- **復元シミュレーション（6種）**: 保存済みレシート参照（既定）／有効（月額）／有効（年額）／期限切れ／履歴なし／復元エラー。
- **クイック状態切替**: Pro 月額付与／Pro 年額付与／期限切れ化／Free へリセット。

※ ユーザーキャンセルは操作キャンセルとして `info` ログのみ出力し、システム障害と区別しています。

---

## 将来の実課金 SDK 移行ガイド

実課金 SDK（RevenueCat / `in_app_purchase` 等）を導入する際は、以下の 4 箇所を対応することで UI やビジネスロジックへの変更を最小限に抑えられます。

1. `SubscriptionGateway` を実装した実課金用ゲートウェイクラスを新規作成する。
2. `subscriptionGatewayProvider` の `Flavor.stg` / `Flavor.prod` 分岐で `UnconfiguredSubscriptionGateway` の代わりに実課金ゲートウェイを返す。
3. ストアから取得した価格・通貨・割引表示を `SubscriptionProduct` 経由でペイウォール画面へ渡し、翻訳ファイルの固定価格ではなく実価格を表示する。
4. `isMockEngine` だけの 2 値判定ではなく、モック・未接続・実課金の 3 状態を区別できるようにし、接続済み環境で未接続バナーを誤表示しないよう切り替える。

---

## 関連ファイル

- **Domain**:
  - [subscription_plan.dart](../lib/src/features/subscription/domain/subscription_plan.dart)
  - [subscription_entitlement.dart](../lib/src/features/subscription/domain/subscription_entitlement.dart)
  - [mock_billing_config.dart](../lib/src/features/subscription/domain/mock_billing_config.dart)
  - [subscription_result.dart](../lib/src/features/subscription/domain/subscription_result.dart)
  - [subscription_state.dart](../lib/src/features/subscription/domain/subscription_state.dart)
- **Data**:
  - [subscription_gateway.dart](../lib/src/features/subscription/data/subscription_gateway.dart)
  - [subscription_local_store.dart](../lib/src/features/subscription/data/subscription_local_store.dart)
  - [mock_subscription_gateway.dart](../lib/src/features/subscription/data/mock_subscription_gateway.dart)
  - [unconfigured_subscription_gateway.dart](../lib/src/features/subscription/data/unconfigured_subscription_gateway.dart)
- **Application**:
  - [subscription_notifier.dart](../lib/src/features/subscription/application/subscription_notifier.dart)
  - [subscription_dev_tools_notifier.dart](../lib/src/features/subscription/application/subscription_dev_tools_notifier.dart)
- **Presentation**:
  - [paywall_screen.dart](../lib/src/features/subscription/presentation/paywall_screen.dart)
  - [subscription_dev_tools_screen.dart](../lib/src/features/subscription/presentation/subscription_dev_tools_screen.dart)
  - [plan_option_card.dart](../lib/src/features/subscription/presentation/widgets/plan_option_card.dart)
  - [pro_feature_gate.dart](../lib/src/features/subscription/presentation/widgets/pro_feature_gate.dart)
- **連携箇所**:
  - [storage_keys.dart](../lib/src/app/constants/storage_keys.dart)
  - [analytics_event.dart](../lib/src/core/analytics/analytics_event.dart)
  - [auth_service.dart](../lib/src/features/auth/application/auth_service.dart)
  - [settings_screen.dart](../lib/src/features/settings/presentation/settings_screen.dart)
  - [home_screen.dart](../lib/src/features/home/presentation/home_screen.dart)
  - [home_tab_routes.dart](../lib/src/app/router/routes/home_tab_routes.dart)
  - [subscription_routes.dart](../lib/src/app/router/routes/subscription_routes.dart)
  - [dev_tools_routes.dart](../lib/src/app/router/routes/dev_tools_routes.dart)
- **テスト**:
  - [subscription_models_test.dart](../test/src/features/subscription/domain/subscription_models_test.dart)
  - [subscription_local_store_test.dart](../test/src/features/subscription/data/subscription_local_store_test.dart)
  - [mock_subscription_gateway_test.dart](../test/src/features/subscription/data/mock_subscription_gateway_test.dart)
  - [subscription_notifier_test.dart](../test/src/features/subscription/application/subscription_notifier_test.dart)
  - [subscription_dev_tools_notifier_test.dart](../test/src/features/subscription/application/subscription_dev_tools_notifier_test.dart)
  - [paywall_screen_test.dart](../test/src/features/subscription/presentation/paywall_screen_test.dart)
  - [subscription_dev_tools_screen_test.dart](../test/src/features/subscription/presentation/subscription_dev_tools_screen_test.dart)
  - [paywall_screen_golden_test.dart](../test/src/features/subscription/presentation/paywall_screen_golden_test.dart)
