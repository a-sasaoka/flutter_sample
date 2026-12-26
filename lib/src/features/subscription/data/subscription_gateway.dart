import 'package:flutter_sample/src/core/config/flavor_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/subscription/data/mock_subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_local_store.dart';
import 'package:flutter_sample/src/features/subscription/data/unconfigured_subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_result.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_gateway.g.dart';

/// 課金SDK（RevenueCat / `in_app_purchase` / モック）を抽象化するゲートウェイ
abstract interface class SubscriptionGateway {
  /// モック課金エンジンで動作しているかどうか
  bool get isMockEngine;

  /// 利用可能な有料プラン商品一覧を取得する
  Future<List<SubscriptionProduct>> fetchProducts();

  /// 指定ユーザーの現在の利用権（Entitlement）を取得する
  Future<SubscriptionEntitlement> loadEntitlement({required String userId});

  /// 指定プランの購入処理を実行する
  Future<SubscriptionPurchaseResult> purchase({
    required String userId,
    required SubscriptionPlanId plan,
  });

  /// 過去の購入履歴を復元する
  Future<SubscriptionRestoreResult> restorePurchases({required String userId});

  /// 指定ユーザーに紐づくローカル課金データを削除する（退会時など）
  Future<void> clearUserData({required String userId});
}

/// Flavor に応じた [SubscriptionGateway] 実装を提供する DI プロバイダー
///
/// - `local` / `dev`: [MockSubscriptionGateway]
/// - `stg` / `prod`: [UnconfiguredSubscriptionGateway]
@Riverpod(keepAlive: true)
SubscriptionGateway subscriptionGateway(Ref ref) {
  final flavor = ref.watch(flavorProvider);
  final talker = ref.watch(loggerProvider);

  return switch (flavor) {
    Flavor.local || Flavor.dev => MockSubscriptionGateway(
      localStore: ref.watch(subscriptionLocalStoreProvider),
      clock: ref.watch(clockProvider),
      talker: talker,
    ),
    Flavor.stg ||
    Flavor.prod => UnconfiguredSubscriptionGateway(talker: talker),
  };
}
