import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/subscription/application/subscription_notifier.dart';
import 'package:flutter_sample/src/features/subscription/data/mock_subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/domain/mock_billing_config.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'subscription_dev_tools_notifier.g.dart';

/// 開発者ツール（モック課金シミュレーション）用の設定・クイック状態操作 Notifier
@riverpod
class SubscriptionDevToolsNotifier extends _$SubscriptionDevToolsNotifier {
  /// 設定の読込・変換・保存を直列化して並行更新による上書き消失を防ぐキュー
  Future<void> _configQueue = Future<void>.value();

  @override
  Future<MockBillingConfig?> build() async {
    final userId = ref.watch(currentUserIdProvider);
    final gateway = ref.watch(subscriptionGatewayProvider);
    if (userId == null || gateway is! MockSubscriptionGateway) {
      return null;
    }
    return await gateway.loadMockConfig(userId: userId);
  }

  /// 購入シミュレーション設定を更新して永続化する
  Future<void> setPurchaseScenario(MockBillingScenario scenario) {
    return _updateConfig(
      (config) => config.copyWith(purchaseScenario: scenario),
    );
  }

  /// 復元シミュレーション設定を更新して永続化する
  Future<void> setRestoreScenario(MockRestoreScenario scenario) {
    return _updateConfig(
      (config) => config.copyWith(restoreScenario: scenario),
    );
  }

  /// クイック操作: Pro 月額プランを即座に有効化する
  Future<void> grantMonthlyPro() async {
    final context = _resolveContext();
    if (context == null) return;
    final subscriptionNotifier = ref.read(subscriptionProvider.notifier);
    await context.gateway.applyEntitlementOverride(
      userId: context.userId,
      entitlement: context.gateway.buildActiveEntitlement(
        plan: SubscriptionPlanId.proMonthly,
      ),
    );
    await subscriptionNotifier.refresh();
  }

  /// クイック操作: Pro 年額プランを即座に有効化する
  Future<void> grantYearlyPro() async {
    final context = _resolveContext();
    if (context == null) return;
    final subscriptionNotifier = ref.read(subscriptionProvider.notifier);
    await context.gateway.applyEntitlementOverride(
      userId: context.userId,
      entitlement: context.gateway.buildActiveEntitlement(
        plan: SubscriptionPlanId.proYearly,
      ),
    );
    await subscriptionNotifier.refresh();
  }

  /// クイック操作: 即座に有効期限切れ状態にする
  Future<void> expireNow() async {
    final context = _resolveContext();
    if (context == null) return;
    final subscriptionNotifier = ref.read(subscriptionProvider.notifier);
    final currentPlan =
        ref.read(subscriptionProvider).value?.entitlement.plan ??
        SubscriptionPlanId.proMonthly;
    final targetPlan = currentPlan == SubscriptionPlanId.free
        ? SubscriptionPlanId.proMonthly
        : currentPlan;
    await context.gateway.applyEntitlementOverride(
      userId: context.userId,
      entitlement: context.gateway.buildExpiredEntitlement(plan: targetPlan),
    );
    await subscriptionNotifier.refresh();
  }

  /// クイック操作: 無料プラン（履歴なし）へリセットする
  Future<void> resetToFree() async {
    final context = _resolveContext();
    if (context == null) return;
    final subscriptionNotifier = ref.read(subscriptionProvider.notifier);
    await context.gateway.applyEntitlementOverride(
      userId: context.userId,
      entitlement: SubscriptionEntitlement.free(),
    );
    await subscriptionNotifier.refresh();
  }

  Future<void> _updateConfig(
    MockBillingConfig Function(MockBillingConfig current) transform,
  ) {
    final context = _resolveContext();
    if (context == null) return Future<void>.value();
    final operationRef = ref;
    final nextTask = _configQueue.then((_) async {
      final latest = await context.gateway.loadMockConfig(
        userId: context.userId,
      );
      final updated = transform(latest);
      await context.gateway.saveMockConfig(
        userId: context.userId,
        config: updated,
      );
      // 認証切替で再構築された古い世代の Ref からの状態上書きを防ぐ
      if (operationRef.mounted) {
        state = AsyncData(updated);
      }
    });
    _configQueue = nextTask.then<void>((_) {}, onError: (Object _) {});
    return nextTask;
  }

  ({String userId, MockSubscriptionGateway gateway})? _resolveContext() {
    final userId = ref.read(currentUserIdProvider);
    final gateway = ref.read(subscriptionGatewayProvider);
    if (userId == null || gateway is! MockSubscriptionGateway) {
      return null;
    }
    return (userId: userId, gateway: gateway);
  }
}
