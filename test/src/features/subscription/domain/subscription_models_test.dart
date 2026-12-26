import 'package:checks/checks.dart';
import 'package:flutter_sample/src/features/subscription/domain/mock_billing_config.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_result.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Subscription domain models', () {
    final now = DateTime.utc(2026, 12, 26, 12);

    test('subscriptionProductCatalog に年額（おすすめ）と月額が含まれること', () {
      check(subscriptionProductCatalog.length).equals(2);
      check(subscriptionProductCatalog[0].id)
          .equals(SubscriptionPlanId.proYearly);
      check(subscriptionProductCatalog[0].billingPeriodDays).equals(365);
      check(subscriptionProductCatalog[0].isRecommended).isTrue();
      check(subscriptionProductCatalog[1].id)
          .equals(SubscriptionPlanId.proMonthly);
      check(subscriptionProductCatalog[1].billingPeriodDays).equals(30);
      check(subscriptionProductCatalog[1].isRecommended).isFalse();
    });

    test('SubscriptionEntitlement.free と JSON 往復が正しく動作すること', () {
      final free = SubscriptionEntitlement.free(isMock: false);
      check(free.plan).equals(SubscriptionPlanId.free);
      check(free.status).equals(SubscriptionStatus.free);
      check(free.isMock).isFalse();
      check(free.autoRenewing).isFalse();

      final active = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proYearly,
        status: SubscriptionStatus.active,
        purchasedAt: now,
        expiresAt: now.add(const Duration(days: 365)),
        autoRenewing: true,
      );
      final roundTrip = SubscriptionEntitlement.fromJson(active.toJson());
      check(roundTrip).equals(active);
    });

    test('isProAt と normalizeAt が期限境界を含め正しく判定すること', () {
      final future = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proMonthly,
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(seconds: 1)),
        autoRenewing: true,
      );
      check(future.isProAt(now)).isTrue();
      check(future.normalizeAt(now)).equals(future);

      const noExpiry = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proMonthly,
        status: SubscriptionStatus.active,
      );
      check(noExpiry.isProAt(now)).isTrue();
      check(noExpiry.normalizeAt(now)).equals(noExpiry);

      final exactExpiry = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proMonthly,
        status: SubscriptionStatus.active,
        expiresAt: now,
        autoRenewing: true,
      );
      check(exactExpiry.isProAt(now)).isFalse();
      final normalized = exactExpiry.normalizeAt(now);
      check(normalized.status).equals(SubscriptionStatus.expired);
      check(normalized.autoRenewing).isFalse();

      final free = SubscriptionEntitlement.free();
      check(free.isProAt(now)).isFalse();
      check(free.normalizeAt(now)).equals(free);
    });

    test('MockBillingConfig のデフォルト値と JSON 往復が正しく動作すること', () {
      const defaults = MockBillingConfig();
      check(defaults.purchaseScenario).equals(MockBillingScenario.success);
      check(defaults.restoreScenario)
          .equals(MockRestoreScenario.followPersisted);

      const custom = MockBillingConfig(
        purchaseScenario: MockBillingScenario.paymentError,
        restoreScenario: MockRestoreScenario.expiredReceipt,
      );
      check(MockBillingConfig.fromJson(custom.toJson())).equals(custom);
    });

    test('SubscriptionState.isPro と Result Union が正しく生成できること', () {
      final freeState = SubscriptionState(
        entitlement: SubscriptionEntitlement.free(),
      );
      check(freeState.isPro).isFalse();

      const activeFreePlan = SubscriptionState(
        entitlement: SubscriptionEntitlement(status: SubscriptionStatus.active),
      );
      check(activeFreePlan.isPro).isFalse();

      const proState = SubscriptionState(
        entitlement: SubscriptionEntitlement(
          plan: SubscriptionPlanId.proMonthly,
          status: SubscriptionStatus.active,
        ),
      );
      check(proState.isPro).isTrue();

      const cancelled = SubscriptionPurchaseResult.cancelled();
      const failed = SubscriptionPurchaseResult.failed(
        SubscriptionFailureReason.paymentError,
      );
      const restoredEmpty = SubscriptionRestoreResult.empty();
      const restoredFailed = SubscriptionRestoreResult.failed(
        SubscriptionFailureReason.notConfigured,
      );
      check(cancelled).isA<SubscriptionPurchaseCancelled>();
      check(failed).isA<SubscriptionPurchaseFailed>();
      check(restoredEmpty).isA<SubscriptionRestoreEmpty>();
      check(restoredFailed).isA<SubscriptionRestoreFailed>();
    });
  });
}
