import 'package:checks/checks.dart';
import 'package:flutter_sample/src/app/constants/storage_keys.dart';
import 'package:flutter_sample/src/core/storage/shared_preferences_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_local_store.dart';
import 'package:flutter_sample/src/features/subscription/domain/mock_billing_config.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MockSharedPreferencesAsync extends Mock implements SharedPreferencesAsync;

void main() {
  late MockSharedPreferencesAsync mockPrefs;
  late Talker talker;
  late SubscriptionLocalStore store;
  final storage = <String, String>{};

  setUp(() {
    storage.clear();
    mockPrefs = MockSharedPreferencesAsync();
    talker = Talker(settings: TalkerSettings(enabled: false));
    store = SubscriptionLocalStore(prefs: mockPrefs, talker: talker);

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

  group('SubscriptionLocalStore', () {
    test('subscriptionLocalStoreProvider がインスタンスを生成すること', () {
      final container = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(mockPrefs),
          loggerProvider.overrideWithValue(talker),
        ],
      );
      addTearDown(container.dispose);

      check(container.read(subscriptionLocalStoreProvider))
          .isA<SubscriptionLocalStore>();
    });

    test('空白 userId の場合はデフォルト値を返し保存・削除しないこと', () async {
      check(await store.loadEntitlement(userId: '  '))
          .equals(SubscriptionEntitlement.free());
      check(await store.loadMockConfig(userId: ''))
          .equals(const MockBillingConfig());

      await store.saveEntitlement(
        userId: ' ',
        entitlement: const SubscriptionEntitlement(
          plan: SubscriptionPlanId.proYearly,
          status: SubscriptionStatus.active,
        ),
      );
      await store.saveMockConfig(
        userId: '',
        config: const MockBillingConfig(
          purchaseScenario: MockBillingScenario.paymentError,
        ),
      );
      await store.clearUserData(userId: '  ');

      check(storage).isEmpty();
    });

    test('ユーザーID別に利用権とモック設定を分離保存・削除できること', () async {
      final proA = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proYearly,
        status: SubscriptionStatus.active,
        expiresAt: DateTime.utc(2027, 12, 26),
        autoRenewing: true,
      );
      const configA = MockBillingConfig(
        purchaseScenario: MockBillingScenario.userCancelled,
        restoreScenario: MockRestoreScenario.expiredReceipt,
      );

      await store.saveEntitlement(userId: 'user-a', entitlement: proA);
      await store.saveMockConfig(userId: 'user-a', config: configA);

      check(await store.loadEntitlement(userId: 'user-a')).equals(proA);
      check(await store.loadEntitlement(userId: 'user-b'))
          .equals(SubscriptionEntitlement.free());
      check(await store.loadMockConfig(userId: 'user-a')).equals(configA);
      check(await store.loadMockConfig(userId: 'user-b'))
          .equals(const MockBillingConfig());

      await store.clearUserData(userId: 'user-a');
      check(await store.loadEntitlement(userId: 'user-a'))
          .equals(SubscriptionEntitlement.free());
      check(await store.loadMockConfig(userId: 'user-a'))
          .equals(const MockBillingConfig());
    });

    test('破損した JSON や非オブジェクト JSON の場合はキーを削除しデフォルトへ戻すこと', () async {
      const entKey = '${SharedPrefKeys.subscriptionEntitlementPrefix}u1';
      const cfgKey = '${SharedPrefKeys.subscriptionMockConfigPrefix}u1';

      storage[entKey] = '{broken';
      check(await store.loadEntitlement(userId: 'u1'))
          .equals(SubscriptionEntitlement.free());
      check(storage.containsKey(entKey)).isFalse();

      storage[entKey] = '["not-an-object"]';
      check(await store.loadEntitlement(userId: 'u1'))
          .equals(SubscriptionEntitlement.free());
      check(storage.containsKey(entKey)).isFalse();

      storage[cfgKey] = '{broken';
      check(await store.loadMockConfig(userId: 'u1'))
          .equals(const MockBillingConfig());
      check(storage.containsKey(cfgKey)).isFalse();

      storage[cfgKey] = '"string-value"';
      check(await store.loadMockConfig(userId: 'u1'))
          .equals(const MockBillingConfig());
      check(storage.containsKey(cfgKey)).isFalse();
    });
  });
}
