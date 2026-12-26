import 'package:checks/checks.dart';
import 'package:flutter_sample/src/core/config/flavor_provider.dart';
import 'package:flutter_sample/src/core/storage/shared_preferences_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/subscription/data/mock_subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_local_store.dart';
import 'package:flutter_sample/src/features/subscription/data/unconfigured_subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/domain/mock_billing_config.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MockSharedPreferencesAsync extends Mock implements SharedPreferencesAsync;

void main() {
  late MockSharedPreferencesAsync mockPrefs;
  late Talker talker;
  late SubscriptionLocalStore localStore;
  late DateTime now;
  late MockSubscriptionGateway gateway;
  final storage = <String, String>{};

  setUp(() {
    storage.clear();
    now = DateTime.utc(2026, 12, 26, 12);
    mockPrefs = MockSharedPreferencesAsync();
    talker = Talker(settings: TalkerSettings(enabled: false));
    localStore = SubscriptionLocalStore(prefs: mockPrefs, talker: talker);
    gateway = MockSubscriptionGateway(
      localStore: localStore,
      clock: () => now,
      talker: talker,
      simulatedDelay: Duration.zero,
    );

    when(() => mockPrefs.getString(any()))
        .thenAnswer((inv) async => storage[inv.positionalArguments[0]]);
    when(() => mockPrefs.setString(any(), any())).thenAnswer((inv) async {
      storage[inv.positionalArguments[0] as String] =
          inv.positionalArguments[1] as String;
    });
    when(() => mockPrefs.remove(any())).thenAnswer((inv) async {
      storage.remove(inv.positionalArguments[0]);
    });
  });

  group('subscriptionGatewayProvider', () {
    test('Flavor に応じて Mock と Unconfigured を切り替えること', () {
      for (final flavor in [Flavor.local, Flavor.dev]) {
        final container = ProviderContainer(
          overrides: [
            flavorProvider.overrideWithValue(flavor),
            sharedPreferencesProvider.overrideWithValue(mockPrefs),
            clockProvider.overrideWithValue(() => now),
            loggerProvider.overrideWithValue(talker),
          ],
        );
        addTearDown(container.dispose);
        check(container.read(subscriptionGatewayProvider))
            .isA<MockSubscriptionGateway>();
      }

      for (final flavor in [Flavor.stg, Flavor.prod]) {
        final container = ProviderContainer(
          overrides: [
            flavorProvider.overrideWithValue(flavor),
            loggerProvider.overrideWithValue(talker),
          ],
        );
        addTearDown(container.dispose);
        check(container.read(subscriptionGatewayProvider))
            .isA<UnconfiguredSubscriptionGateway>();
      }
    });
  });

  group('MockSubscriptionGateway', () {
    test('fetchProducts と isMockEngine が正しい値を返すこと', () async {
      check(gateway.isMockEngine).isTrue();
      check(await gateway.fetchProducts())
          .deepEquals(subscriptionProductCatalog);
    });

    test('purchase: free プランは failed(unknown) を返すこと', () async {
      final result = await gateway.purchase(
        userId: 'u1',
        plan: SubscriptionPlanId.free,
      );
      check(result).equals(
        const SubscriptionPurchaseResult.failed(
          SubscriptionFailureReason.unknown,
        ),
      );
    });

    test('purchase: 成功（年額・月額）・遅延あり・キャンセル・エラー・即期限切れを再現できること', () async {
      final delayedGateway = MockSubscriptionGateway(
        localStore: localStore,
        clock: () => now,
        talker: talker,
        simulatedDelay: const Duration(milliseconds: 1),
      );
      final yearlyResult = await delayedGateway.purchase(
        userId: 'u1',
        plan: SubscriptionPlanId.proYearly,
      );
      final yearly =
          (yearlyResult as SubscriptionPurchaseSucceeded).entitlement;
      check(yearly.plan).equals(SubscriptionPlanId.proYearly);
      check(yearly.status).equals(SubscriptionStatus.active);
      check(yearly.expiresAt).equals(now.add(const Duration(days: 365)));
      check(yearly.autoRenewing).isTrue();

      final monthlyResult = await gateway.purchase(
        userId: 'u1',
        plan: SubscriptionPlanId.proMonthly,
      );
      final monthly =
          (monthlyResult as SubscriptionPurchaseSucceeded).entitlement;
      check(monthly.expiresAt).equals(now.add(const Duration(days: 30)));

      await gateway.saveMockConfig(
        userId: 'u1',
        config: const MockBillingConfig(
          purchaseScenario: MockBillingScenario.userCancelled,
        ),
      );
      check(
        await gateway.purchase(
          userId: 'u1',
          plan: SubscriptionPlanId.proMonthly,
        ),
      ).equals(const SubscriptionPurchaseResult.cancelled());

      await gateway.saveMockConfig(
        userId: 'u1',
        config: const MockBillingConfig(
          purchaseScenario: MockBillingScenario.paymentError,
        ),
      );
      check(
        await gateway.purchase(
          userId: 'u1',
          plan: SubscriptionPlanId.proMonthly,
        ),
      ).equals(
        const SubscriptionPurchaseResult.failed(
          SubscriptionFailureReason.paymentError,
        ),
      );

      await gateway.saveMockConfig(
        userId: 'u1',
        config: const MockBillingConfig(
          purchaseScenario: MockBillingScenario.expiredImmediately,
        ),
      );
      final expiredResult = await gateway.purchase(
        userId: 'u1',
        plan: SubscriptionPlanId.proMonthly,
      );
      final expired =
          (expiredResult as SubscriptionPurchaseSucceeded).entitlement;
      check(expired.status).equals(SubscriptionStatus.expired);
      check(expired.autoRenewing).isFalse();
    });

    test('loadEntitlement が期限切れを自動正規化して永続化すること', () async {
      final active = gateway.buildActiveEntitlement(
        plan: SubscriptionPlanId.proMonthly,
      );
      await gateway.applyEntitlementOverride(userId: 'u1', entitlement: active);
      check(await gateway.loadEntitlement(userId: 'u1')).equals(active);

      now = now.add(const Duration(days: 31));
      final loaded = await gateway.loadEntitlement(userId: 'u1');
      check(loaded.status).equals(SubscriptionStatus.expired);
      check(loaded.autoRenewing).isFalse();

      // 再度読み込んでも expired のまま維持されること
      check((await gateway.loadEntitlement(userId: 'u1')).status)
          .equals(SubscriptionStatus.expired);
    });

    test('restorePurchases: 全6シナリオが正しく動作すること', () async {
      // followPersisted: free -> empty
      check(await gateway.restorePurchases(userId: 'u1'))
          .equals(const SubscriptionRestoreResult.empty());

      // followPersisted: active -> restored
      await gateway.applyEntitlementOverride(
        userId: 'u1',
        entitlement: gateway.buildActiveEntitlement(
          plan: SubscriptionPlanId.proMonthly,
        ),
      );
      check(await gateway.restorePurchases(userId: 'u1'))
          .isA<SubscriptionRestoreSucceeded>();

      // followPersisted: expired by clock -> saves expired and returns expired
      now = now.add(const Duration(days: 40));
      check(await gateway.restorePurchases(userId: 'u1'))
          .isA<SubscriptionRestoreExpired>();

      // activeProMonthly
      await gateway.saveMockConfig(
        userId: 'u1',
        config: const MockBillingConfig(
          restoreScenario: MockRestoreScenario.activeProMonthly,
        ),
      );
      final restoredMonthly = await gateway.restorePurchases(
        userId: 'u1',
      ) as SubscriptionRestoreSucceeded;
      check(restoredMonthly.entitlement.plan)
          .equals(SubscriptionPlanId.proMonthly);

      // activeProYearly
      await gateway.saveMockConfig(
        userId: 'u1',
        config: const MockBillingConfig(
          restoreScenario: MockRestoreScenario.activeProYearly,
        ),
      );
      final restoredYearly = await gateway.restorePurchases(
        userId: 'u1',
      ) as SubscriptionRestoreSucceeded;
      check(restoredYearly.entitlement.plan)
          .equals(SubscriptionPlanId.proYearly);

      // expiredReceipt
      await gateway.saveMockConfig(
        userId: 'u1',
        config: const MockBillingConfig(
          restoreScenario: MockRestoreScenario.expiredReceipt,
        ),
      );
      check(await gateway.restorePurchases(userId: 'u1'))
          .isA<SubscriptionRestoreExpired>();

      // noPurchaseHistory
      await gateway.saveMockConfig(
        userId: 'u1',
        config: const MockBillingConfig(
          restoreScenario: MockRestoreScenario.noPurchaseHistory,
        ),
      );
      check(await gateway.restorePurchases(userId: 'u1'))
          .equals(const SubscriptionRestoreResult.empty());

      // restoreError
      await gateway.saveMockConfig(
        userId: 'u1',
        config: const MockBillingConfig(
          restoreScenario: MockRestoreScenario.restoreError,
        ),
      );
      check(await gateway.restorePurchases(userId: 'u1')).equals(
        const SubscriptionRestoreResult.failed(
          SubscriptionFailureReason.paymentError,
        ),
      );
    });

    test('DevTools 補助メソッドと clearUserData が正しく動作すること', () async {
      const config = MockBillingConfig(
        purchaseScenario: MockBillingScenario.paymentError,
      );
      await gateway.saveMockConfig(userId: 'u1', config: config);
      check(await gateway.loadMockConfig(userId: 'u1')).equals(config);

      final fallback = gateway.buildExpiredEntitlement(
        plan: SubscriptionPlanId.free,
      );
      check(fallback.status).equals(SubscriptionStatus.expired);

      await gateway.clearUserData(userId: 'u1');
      check(await gateway.loadMockConfig(userId: 'u1'))
          .equals(const MockBillingConfig());
    });
  });

  group('UnconfiguredSubscriptionGateway', () {
    test('未接続スタブが安全な結果を返すこと', () async {
      final stub = UnconfiguredSubscriptionGateway(talker: talker);
      check(stub.isMockEngine).isFalse();
      check(await stub.fetchProducts()).deepEquals(subscriptionProductCatalog);
      check(await stub.loadEntitlement(userId: 'u1'))
          .equals(SubscriptionEntitlement.free(isMock: false));
      check(
        await stub.purchase(userId: 'u1', plan: SubscriptionPlanId.proYearly),
      ).equals(
        const SubscriptionPurchaseResult.failed(
          SubscriptionFailureReason.notConfigured,
        ),
      );
      check(await stub.restorePurchases(userId: 'u1')).equals(
        const SubscriptionRestoreResult.failed(
          SubscriptionFailureReason.notConfigured,
        ),
      );
      await stub.clearUserData(userId: 'u1');
    });
  });
}
