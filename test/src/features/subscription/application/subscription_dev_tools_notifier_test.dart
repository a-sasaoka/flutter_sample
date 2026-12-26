import 'dart:async';

import 'package:checks/checks.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/subscription/application/subscription_dev_tools_notifier.dart';
import 'package:flutter_sample/src/features/subscription/application/subscription_notifier.dart';
import 'package:flutter_sample/src/features/subscription/data/mock_subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_local_store.dart';
import 'package:flutter_sample/src/features/subscription/data/unconfigured_subscription_gateway.dart';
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
  late DateTime now;
  late MockSubscriptionGateway mockGateway;
  final storage = <String, String>{};

  setUp(() {
    storage.clear();
    now = DateTime.utc(2026, 12, 26, 12);
    mockPrefs = MockSharedPreferencesAsync();
    talker = Talker(settings: TalkerSettings(enabled: false));

    when(() => mockPrefs.getString(any()))
        .thenAnswer((inv) async => storage[inv.positionalArguments[0]]);
    when(() => mockPrefs.setString(any(), any())).thenAnswer((inv) async {
      storage[inv.positionalArguments[0] as String] =
          inv.positionalArguments[1] as String;
    });
    when(() => mockPrefs.remove(any())).thenAnswer((inv) async {
      storage.remove(inv.positionalArguments[0]);
    });

    mockGateway = MockSubscriptionGateway(
      localStore: SubscriptionLocalStore(prefs: mockPrefs, talker: talker),
      clock: () => now,
      talker: talker,
      simulatedDelay: Duration.zero,
    );
  });

  ProviderContainer createContainer({
    String? userId = 'dev-user',
    SubscriptionGateway? gateway,
  }) {
    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWithValue(userId),
        subscriptionGatewayProvider.overrideWithValue(gateway ?? mockGateway),
        clockProvider.overrideWithValue(() => now),
        loggerProvider.overrideWithValue(talker),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('SubscriptionDevToolsNotifier', () {
    test('未ログインまたは非モックゲートウェイ時は null を返し、全操作が安全にスキップされること', () async {
      final unconfigured = UnconfiguredSubscriptionGateway(talker: talker);
      final container = createContainer(gateway: unconfigured);
      final sub = container.listen(subscriptionDevToolsProvider, (_, _) {});
      addTearDown(sub.close);

      check(await container.read(subscriptionDevToolsProvider.future)).isNull();
      final notifier = container.read(subscriptionDevToolsProvider.notifier);
      await notifier.setPurchaseScenario(MockBillingScenario.paymentError);
      await notifier.setRestoreScenario(MockRestoreScenario.noPurchaseHistory);
      await notifier.grantMonthlyPro();
      await notifier.grantYearlyPro();
      await notifier.expireNow();
      await notifier.resetToFree();
    });

    test('シナリオ設定変更およびクイック状態切替が SubscriptionNotifier へ即座に反映されること', () async {
      final container = createContainer();
      final devSub = container.listen(subscriptionDevToolsProvider, (_, _) {});
      final subSub = container.listen(subscriptionProvider, (_, _) {});
      addTearDown(() {
        devSub.close();
        subSub.close();
      });

      await container.read(subscriptionProvider.future);
      final initial = await container.read(subscriptionDevToolsProvider.future);
      check(initial).equals(const MockBillingConfig());

      final notifier = container.read(subscriptionDevToolsProvider.notifier);
      await notifier.setPurchaseScenario(MockBillingScenario.userCancelled);
      await notifier.setRestoreScenario(MockRestoreScenario.expiredReceipt);
      check(container.read(subscriptionDevToolsProvider).value).equals(
        const MockBillingConfig(
          purchaseScenario: MockBillingScenario.userCancelled,
          restoreScenario: MockRestoreScenario.expiredReceipt,
        ),
      );

      // Free 状態から expireNow（proMonthly として期限切れ化）
      await notifier.expireNow();
      check(container.read(subscriptionProvider).value?.entitlement.status)
          .equals(SubscriptionStatus.expired);
      check(container.read(subscriptionProvider).value?.entitlement.plan)
          .equals(SubscriptionPlanId.proMonthly);

      // Pro 月額付与
      await notifier.grantMonthlyPro();
      check(container.read(isProProvider)).isTrue();
      check(container.read(subscriptionProvider).value?.entitlement.plan)
          .equals(SubscriptionPlanId.proMonthly);

      // Pro 年額付与
      await notifier.grantYearlyPro();
      check(container.read(isProProvider)).isTrue();
      check(container.read(subscriptionProvider).value?.entitlement.plan)
          .equals(SubscriptionPlanId.proYearly);

      // 年額状態から expireNow（proYearly のまま期限切れ化）
      await notifier.expireNow();
      check(container.read(subscriptionProvider).value?.entitlement.plan)
          .equals(SubscriptionPlanId.proYearly);
      check(container.read(subscriptionProvider).value?.entitlement.status)
          .equals(SubscriptionStatus.expired);

      // Free リセット
      await notifier.resetToFree();
      check(container.read(isProProvider)).isFalse();
      check(container.read(subscriptionProvider).value?.entitlement.status)
          .equals(SubscriptionStatus.free);
    });

    test('state.value が null（読込完了前）でも保存済み設定を読み込んで更新できること', () async {
      await mockGateway.saveMockConfig(
        userId: 'dev-user',
        config: const MockBillingConfig(
          restoreScenario: MockRestoreScenario.noPurchaseHistory,
        ),
      );

      final container = createContainer();
      final devSub = container.listen(subscriptionDevToolsProvider, (_, _) {});
      addTearDown(devSub.close);

      // 初期化完了（future）を待たずに更新を呼び、loadMockConfig フォールバックを通す
      await container
          .read(subscriptionDevToolsProvider.notifier)
          .setPurchaseScenario(MockBillingScenario.paymentError);

      check(await mockGateway.loadMockConfig(userId: 'dev-user')).equals(
        const MockBillingConfig(
          purchaseScenario: MockBillingScenario.paymentError,
          restoreScenario: MockRestoreScenario.noPurchaseHistory,
        ),
      );
      check(container.read(subscriptionDevToolsProvider).value).equals(
        const MockBillingConfig(
          purchaseScenario: MockBillingScenario.paymentError,
          restoreScenario: MockRestoreScenario.noPurchaseHistory,
        ),
      );
    });

    test('並行のシナリオ変更が直列化され、失敗後も後続更新が継続し、破棄後も再取得できること', () async {
      final container = createContainer();
      final devSub = container.listen(subscriptionDevToolsProvider, (_, _) {});
      final subSub = container.listen(subscriptionProvider, (_, _) {});
      await container.read(subscriptionProvider.future);
      await container.read(subscriptionDevToolsProvider.future);

      // 並行実行でも双方の変更が失われないこと
      final notifier = container.read(subscriptionDevToolsProvider.notifier);
      await Future.wait([
        notifier.setPurchaseScenario(MockBillingScenario.paymentError),
        notifier.setRestoreScenario(MockRestoreScenario.restoreError),
      ]);
      check(await mockGateway.loadMockConfig(userId: 'dev-user')).equals(
        const MockBillingConfig(
          purchaseScenario: MockBillingScenario.paymentError,
          restoreScenario: MockRestoreScenario.restoreError,
        ),
      );

      // 保存失敗が伝播しても、次のキュー処理は正常に継続すること
      var failOnce = true;
      when(() => mockPrefs.setString(any(), any())).thenAnswer((inv) async {
        if (failOnce) {
          failOnce = false;
          throw Exception('write failed');
        }
        storage[inv.positionalArguments[0] as String] =
            inv.positionalArguments[1] as String;
      });
      await check(
        notifier.setPurchaseScenario(MockBillingScenario.userCancelled),
      ).throws<Exception>();
      await notifier.setRestoreScenario(MockRestoreScenario.expiredReceipt);
      check(
        (await mockGateway.loadMockConfig(userId: 'dev-user')).restoreScenario,
      ).equals(MockRestoreScenario.expiredReceipt);

      // 保存待機中に DevTools が破棄されても UnmountedRefException なく refresh されること
      final saveCompleter = Completer<void>();
      when(() => mockPrefs.setString(any(), any())).thenAnswer((inv) async {
        storage[inv.positionalArguments[0] as String] =
            inv.positionalArguments[1] as String;
        await saveCompleter.future;
      });
      final inflightGrant = notifier.grantYearlyPro();
      devSub.close();
      await Future<void>.delayed(const Duration(milliseconds: 10));
      saveCompleter.complete();
      await inflightGrant;
      check(container.read(isProProvider)).isTrue();
      check(container.read(subscriptionProvider).value?.entitlement.plan)
          .equals(SubscriptionPlanId.proYearly);
      subSub.close();
    });

    test('更新中に clearUserData が割り込んだ場合は state を上書きせず再作成もしないこと', () async {
      final container = createContainer();
      final devSub = container.listen(subscriptionDevToolsProvider, (_, _) {});
      addTearDown(devSub.close);
      final initial = await container.read(subscriptionDevToolsProvider.future);
      check(initial).equals(const MockBillingConfig());

      final readCompleter = Completer<String?>();
      final readStarted = Completer<void>();
      when(() => mockPrefs.getString(any())).thenAnswer((inv) async {
        final key = inv.positionalArguments[0] as String;
        if (key.endsWith('dev-user')) {
          if (!readStarted.isCompleted) {
            readStarted.complete();
          }
          return await readCompleter.future;
        }
        return storage[key];
      });

      final inflightUpdate = container
          .read(subscriptionDevToolsProvider.notifier)
          .setPurchaseScenario(MockBillingScenario.paymentError);
      await readStarted.future;
      final clearFuture = mockGateway.clearUserData(userId: 'dev-user');
      readCompleter.complete(null);
      await Future.wait([inflightUpdate, clearFuture]);

      check(container.read(subscriptionDevToolsProvider).value)
          .equals(const MockBillingConfig());
      check(storage.keys.where((k) => k.endsWith('dev-user'))).isEmpty();
    });
  });
}
