import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_state.freezed.dart';

/// サブスクリプション機能全体の画面・ビジネス状態
@freezed
sealed class SubscriptionState with _$SubscriptionState {
  /// コンストラクタ
  const factory({
    /// 現在の利用権状態
    required SubscriptionEntitlement entitlement,

    /// 利用可能な有料プラン商品一覧
    @Default(<SubscriptionProduct>[]) List<SubscriptionProduct> products,

    /// 購入または復元処理の実行中フラグ（連打防止用）
    @Default(false) bool isProcessing,

    /// モック課金エンジンで動作中かどうか
    @Default(false) bool isMockEngine,
  }) = _SubscriptionState;

  const new _();

  /// Pro 機能が有効状態かどうか
  bool get isPro =>
      entitlement.status == SubscriptionStatus.active &&
      entitlement.plan != SubscriptionPlanId.free;
}
