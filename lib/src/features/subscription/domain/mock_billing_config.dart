import 'package:freezed_annotation/freezed_annotation.dart';

part 'mock_billing_config.freezed.dart';
part 'mock_billing_config.g.dart';

/// モック購入時に再現するシナリオ
enum MockBillingScenario {
  /// 決済成功（通常通り有効なProプランを付与）
  @JsonValue('success')
  success,

  /// ユーザーが決済シートをキャンセル
  @JsonValue('user_cancelled')
  userCancelled,

  /// 決済エラー（カード承認失敗・ストアエラー等）
  @JsonValue('payment_error')
  paymentError,

  /// 即座に期限切れ状態のレシートとして記録
  @JsonValue('expired_immediately')
  expiredImmediately,
}

/// モック「購入を復元」時に再現するシナリオ
enum MockRestoreScenario {
  /// 保存済みレシートの状態に従って復元判定する（既定）
  @JsonValue('follow_persisted')
  followPersisted,

  /// 有効な Pro 月額レシートが見つかる
  @JsonValue('active_pro_monthly')
  activeProMonthly,

  /// 有効な Pro 年額レシートが見つかる
  @JsonValue('active_pro_yearly')
  activeProYearly,

  /// 期限切れレシートが見つかる
  @JsonValue('expired_receipt')
  expiredReceipt,

  /// 過去購入履歴が存在しない
  @JsonValue('no_purchase_history')
  noPurchaseHistory,

  /// 復元処理中にエラーが発生する
  @JsonValue('restore_error')
  restoreError,
}

/// ユーザー単位で永続化するモック課金シミュレーション設定
@freezed
sealed class MockBillingConfig with _$MockBillingConfig {
  /// コンストラクタ
  const factory({
    /// 購入操作時のシミュレーション設定
    @Default(MockBillingScenario.success) MockBillingScenario purchaseScenario,

    /// 購入復元操作時のシミュレーション設定
    @Default(MockRestoreScenario.followPersisted)
    MockRestoreScenario restoreScenario,
  }) = _MockBillingConfig;

  /// JSONマップからインスタンスを生成する
  factory fromJson(Map<String, dynamic> json) =>
      _$MockBillingConfigFromJson(json);
}
