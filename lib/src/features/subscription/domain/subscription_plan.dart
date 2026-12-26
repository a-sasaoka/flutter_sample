import 'package:freezed_annotation/freezed_annotation.dart';

part 'subscription_plan.freezed.dart';

/// サブスクリプションプランの識別子
enum SubscriptionPlanId {
  /// 無料プラン
  @JsonValue('free')
  free,

  /// Pro 月額プラン
  @JsonValue('pro_monthly')
  proMonthly,

  /// Pro 年額プラン
  @JsonValue('pro_yearly')
  proYearly,
}

/// ストア／カタログから提供される有料プラン商品モデル
@freezed
sealed class SubscriptionProduct with _$SubscriptionProduct {
  /// コンストラクタ
  const factory({
    /// プラン識別子
    required SubscriptionPlanId id,

    /// ストア側の商品ID（将来の実課金SDK連携時に使用）
    required String storeProductId,

    /// 課金サイクルの日数（月額: 30日 / 年額: 365日）
    required int billingPeriodDays,

    /// おすすめプランとして強調表示するかどうか
    @Default(false) bool isRecommended,
  }) = _SubscriptionProduct;
}

/// アプリ内で取り扱う標準サブスクリプション商品カタログ
const List<SubscriptionProduct> subscriptionProductCatalog = [
  SubscriptionProduct(
    id: SubscriptionPlanId.proYearly,
    storeProductId: 'pro_yearly',
    billingPeriodDays: 365,
    isRecommended: true,
  ),
  SubscriptionProduct(
    id: SubscriptionPlanId.proMonthly,
    storeProductId: 'pro_monthly',
    billingPeriodDays: 30,
  ),
];
