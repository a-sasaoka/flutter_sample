import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_result.dart';
import 'package:talker_flutter/talker_flutter.dart';

/// `stg` / `prod` 環境向けの未接続スタブ課金ゲートウェイ
///
/// 将来 RevenueCat や `in_app_purchase` 等の実課金SDKを導入する際の
/// 差し替えポイントとして機能し、本番環境へのモック誤混入を防ぎます。
class UnconfiguredSubscriptionGateway implements SubscriptionGateway {
  /// コンストラクタ
  const new({required this._talker});

  final Talker _talker;

  @override
  bool get isMockEngine => false;

  @override
  Future<List<SubscriptionProduct>> fetchProducts() async {
    return subscriptionProductCatalog;
  }

  @override
  Future<SubscriptionEntitlement> loadEntitlement({
    required String userId,
  }) async {
    return SubscriptionEntitlement.free(isMock: false);
  }

  @override
  Future<SubscriptionPurchaseResult> purchase({
    required String userId,
    required SubscriptionPlanId plan,
  }) async {
    _talker.warning(
      '[UnconfiguredSubscriptionGateway] Purchase attempted before billing '
      'SDK configuration.',
    );
    return const SubscriptionPurchaseResult.failed(
      SubscriptionFailureReason.notConfigured,
    );
  }

  @override
  Future<SubscriptionRestoreResult> restorePurchases({
    required String userId,
  }) async {
    _talker.warning(
      '[UnconfiguredSubscriptionGateway] Restore attempted before billing '
      'SDK configuration.',
    );
    return const SubscriptionRestoreResult.failed(
      SubscriptionFailureReason.notConfigured,
    );
  }

  @override
  Future<void> clearUserData({required String userId}) async {}
}
