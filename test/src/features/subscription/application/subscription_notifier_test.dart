import 'dart:async';

import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_sample/src/core/analytics/analytics_event.dart';
import 'package:flutter_sample/src/core/analytics/analytics_service.dart';
import 'package:flutter_sample/src/core/services/lock_suppression_handler.dart';
import 'package:flutter_sample/src/core/utils/app_lifecycle_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/subscription/application/subscription_notifier.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MockSubscriptionGateway extends Mock implements SubscriptionGateway;

class MockAnalyticsService extends Mock implements AnalyticsService;

class _FakeUserIdNotifier extends Notifier<String?> {
  new(this._initial);
  final String? _initial;

  @override
  String? build() => _initial;

  String? get userId => state;
  set userId(String? next) => state = next;
}

class _FakeAppLifecycle extends AppLifecycle {
  @override
  AppLifecycleState build() => AppLifecycleState.resumed;

  AppLifecycleState get lifecycleState => state;
  set lifecycleState(AppLifecycleState next) => state = next;
}

void main() {
  late MockSubscriptionGateway mockGateway;
  late MockAnalyticsService mockAnalytics;
  late Talker talker;
  late DateTime now;
  late bool lockSuppressionCalled;
  bool? lastLockSuppressionIsSuccess;

  setUpAll(() {
    registerFallbackValue(SubscriptionPlanId.proYearly);
    registerFallbackValue(AnalyticsEvent.subscriptionPurchased);
  });

  setUp(() {
    mockGateway = MockSubscriptionGateway();
    mockAnalytics = MockAnalyticsService();
    talker = Talker(settings: TalkerSettings(enabled: false));
    now = DateTime.utc(2026, 12, 26, 12);
    lockSuppressionCalled = false;
    lastLockSuppressionIsSuccess = null;

    when(() => mockGateway.isMockEngine).thenReturn(true);
    when(() => mockGateway.fetchProducts())
        .thenAnswer((_) async => subscriptionProductCatalog);
    when(() => mockGateway.loadEntitlement(userId: any(named: 'userId')))
        .thenAnswer((_) async => SubscriptionEntitlement.free());
    when(
      () => mockAnalytics.logEvent(
        event: any(named: 'event'),
        parameters: any(named: 'parameters'),
      ),
    ).thenAnswer((_) async {});
  });

  ProviderContainer createContainer({
    String? initialUserId = 'user-1',
    _FakeUserIdNotifier? userNotifier,
    _FakeAppLifecycle? lifecycle,
  }) {
    final effectiveUserNotifier =
        userNotifier ?? _FakeUserIdNotifier(initialUserId);
    final userProvider = NotifierProvider<_FakeUserIdNotifier, String?>(
      () => effectiveUserNotifier,
    );
    final effectiveLifecycle = lifecycle ?? _FakeAppLifecycle();

    final container = ProviderContainer(
      overrides: [
        currentUserIdProvider.overrideWith((ref) => ref.watch(userProvider)),
        subscriptionGatewayProvider.overrideWithValue(mockGateway),
        analyticsServiceProvider.overrideWithValue(mockAnalytics),
        loggerProvider.overrideWithValue(talker),
        clockProvider.overrideWithValue(() => now),
        appLifecycleProvider.overrideWith(() => effectiveLifecycle),
        lockSuppressionRunnerProvider.overrideWithValue(<T>(
          action, {
          isSuccess,
        }) async {
          lockSuppressionCalled = true;
          final result = await action();
          lastLockSuppressionIsSuccess = isSuccess?.call(result);
          return result;
        }),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  group('SubscriptionNotifier', () {
    test('未ログイン時は Free 状態・isPro == false を返すこと', () async {
      final container = createContainer(initialUserId: null);
      final state = await container.read(subscriptionProvider.future);
      check(state.isPro).isFalse();
      check(state.products).isEmpty();
      check(container.read(isProProvider)).isFalse();
    });

    test('purchase: 成功・即期限切れ・キャンセル・失敗・例外・連打ガード・未ログインを検証すること', () async {
      final container = createContainer();
      final sub = container.listen(subscriptionProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(subscriptionProvider.future);

      final active = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proYearly,
        status: SubscriptionStatus.active,
        purchasedAt: now,
        expiresAt: now.add(const Duration(days: 365)),
        autoRenewing: true,
      );
      when(
        () => mockGateway.purchase(
          userId: 'user-1',
          plan: SubscriptionPlanId.proYearly,
        ),
      ).thenAnswer((_) async => SubscriptionPurchaseResult.purchased(active));

      final result = await container
          .read(subscriptionProvider.notifier)
          .purchase(SubscriptionPlanId.proYearly);
      check(result).equals(SubscriptionPurchaseResult.purchased(active));
      check(lockSuppressionCalled).isTrue();
      check(lastLockSuppressionIsSuccess).equals(true);
      check(container.read(isProProvider)).isTrue();
      verify(
        () => mockAnalytics.logEvent(
          event: AnalyticsEvent.subscriptionPurchased,
          parameters: {'plan': 'proYearly', 'is_mock': 'true'},
        ),
      ).called(1);

      // 即期限切れは Analytics を送らないこと
      final expired = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proMonthly,
        status: SubscriptionStatus.expired,
        expiresAt: now.subtract(const Duration(minutes: 1)),
      );
      when(
        () => mockGateway.purchase(
          userId: 'user-1',
          plan: SubscriptionPlanId.proMonthly,
        ),
      ).thenAnswer((_) async => SubscriptionPurchaseResult.purchased(expired));
      final expResult = await container
          .read(subscriptionProvider.notifier)
          .purchase(SubscriptionPlanId.proMonthly);
      check(expResult).equals(SubscriptionPurchaseResult.purchased(expired));
      check(lastLockSuppressionIsSuccess).equals(false);
      check(container.read(isProProvider)).isFalse();

      // キャンセル
      when(
        () => mockGateway.purchase(
          userId: 'user-1',
          plan: SubscriptionPlanId.proMonthly,
        ),
      ).thenAnswer((_) async => const SubscriptionPurchaseResult.cancelled());
      check(
        await container
            .read(subscriptionProvider.notifier)
            .purchase(SubscriptionPlanId.proMonthly),
      ).equals(const SubscriptionPurchaseResult.cancelled());
      check(lastLockSuppressionIsSuccess).equals(false);

      // 失敗
      when(
        () => mockGateway.purchase(
          userId: 'user-1',
          plan: SubscriptionPlanId.proMonthly,
        ),
      ).thenAnswer(
        (_) async => const SubscriptionPurchaseResult.failed(
          SubscriptionFailureReason.paymentError,
        ),
      );
      check(
        await container
            .read(subscriptionProvider.notifier)
            .purchase(SubscriptionPlanId.proMonthly),
      ).equals(
        const SubscriptionPurchaseResult.failed(
          SubscriptionFailureReason.paymentError,
        ),
      );

      // 予期せぬ例外
      when(
        () => mockGateway.purchase(
          userId: 'user-1',
          plan: SubscriptionPlanId.proMonthly,
        ),
      ).thenThrow(Exception('boom'));
      check(
        await container
            .read(subscriptionProvider.notifier)
            .purchase(SubscriptionPlanId.proMonthly),
      ).equals(
        const SubscriptionPurchaseResult.failed(
          SubscriptionFailureReason.unknown,
        ),
      );

      // 二重タップガード（処理中）
      final completer = Completer<SubscriptionPurchaseResult>();
      when(
        () => mockGateway.purchase(
          userId: 'user-1',
          plan: SubscriptionPlanId.proYearly,
        ),
      ).thenAnswer((_) => completer.future);
      final first = container
          .read(subscriptionProvider.notifier)
          .purchase(SubscriptionPlanId.proYearly);
      final second = await container
          .read(subscriptionProvider.notifier)
          .purchase(SubscriptionPlanId.proYearly);
      check(second).equals(const SubscriptionPurchaseResult.cancelled());
      completer.complete(const SubscriptionPurchaseResult.cancelled());
      await first;

      // 未ログイン
      final loggedOut = createContainer(initialUserId: null);
      await loggedOut.read(subscriptionProvider.future);
      check(
        await loggedOut
            .read(subscriptionProvider.notifier)
            .purchase(SubscriptionPlanId.proYearly),
      ).equals(
        const SubscriptionPurchaseResult.failed(
          SubscriptionFailureReason.unauthenticated,
        ),
      );
    });

    test('restorePurchases: 全分岐と未ログイン・例外・二重実行を検証すること', () async {
      final container = createContainer();
      final sub = container.listen(subscriptionProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(subscriptionProvider.future);

      final active = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proMonthly,
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(days: 30)),
        autoRenewing: true,
      );
      when(() => mockGateway.restorePurchases(userId: 'user-1'))
          .thenAnswer((_) async => SubscriptionRestoreResult.restored(active));
      check(
        await container.read(subscriptionProvider.notifier).restorePurchases(),
      ).equals(SubscriptionRestoreResult.restored(active));
      check(lastLockSuppressionIsSuccess).equals(true);
      check(container.read(isProProvider)).isTrue();
      verify(
        () => mockAnalytics.logEvent(
          event: AnalyticsEvent.subscriptionRestored,
          parameters: {'plan': 'proMonthly', 'is_mock': 'true'},
        ),
      ).called(1);

      // restored だが現在時刻で期限切れ
      final expiredActive = active.copyWith(
        expiresAt: now.subtract(const Duration(seconds: 1)),
      );
      when(() => mockGateway.restorePurchases(userId: 'user-1')).thenAnswer(
        (_) async => SubscriptionRestoreResult.restored(expiredActive),
      );
      check(
        await container.read(subscriptionProvider.notifier).restorePurchases(),
      ).isA<SubscriptionRestoreExpired>();

      // expired
      final expired = expiredActive.copyWith(
        status: SubscriptionStatus.expired,
        autoRenewing: false,
      );
      when(() => mockGateway.restorePurchases(userId: 'user-1'))
          .thenAnswer((_) async => SubscriptionRestoreResult.expired(expired));
      check(
        await container.read(subscriptionProvider.notifier).restorePurchases(),
      ).equals(SubscriptionRestoreResult.expired(expired));

      // empty
      when(() => mockGateway.restorePurchases(userId: 'user-1'))
          .thenAnswer((_) async => const SubscriptionRestoreResult.empty());
      check(
        await container.read(subscriptionProvider.notifier).restorePurchases(),
      ).equals(const SubscriptionRestoreResult.empty());
      check(lastLockSuppressionIsSuccess).equals(false);

      // failed
      when(() => mockGateway.restorePurchases(userId: 'user-1')).thenAnswer(
        (_) async => const SubscriptionRestoreResult.failed(
          SubscriptionFailureReason.paymentError,
        ),
      );
      check(
        await container.read(subscriptionProvider.notifier).restorePurchases(),
      ).equals(
        const SubscriptionRestoreResult.failed(
          SubscriptionFailureReason.paymentError,
        ),
      );

      // 例外
      when(() => mockGateway.restorePurchases(userId: 'user-1'))
          .thenThrow(Exception('restore boom'));
      check(
        await container.read(subscriptionProvider.notifier).restorePurchases(),
      ).equals(
        const SubscriptionRestoreResult.failed(
          SubscriptionFailureReason.unknown,
        ),
      );

      // 二重タップガード
      final completer = Completer<SubscriptionRestoreResult>();
      when(() => mockGateway.restorePurchases(userId: 'user-1'))
          .thenAnswer((_) => completer.future);
      final first = container
          .read(subscriptionProvider.notifier)
          .restorePurchases();
      final second = await container
          .read(subscriptionProvider.notifier)
          .restorePurchases();
      check(second).equals(const SubscriptionRestoreResult.empty());
      completer.complete(const SubscriptionRestoreResult.empty());
      await first;

      // 未ログイン
      final loggedOut = createContainer(initialUserId: null);
      await loggedOut.read(subscriptionProvider.future);
      check(
        await loggedOut.read(subscriptionProvider.notifier).restorePurchases(),
      ).equals(
        const SubscriptionRestoreResult.failed(
          SubscriptionFailureReason.unauthenticated,
        ),
      );
    });

    test('認証切り替え時の自律リセットと遅延レスポンス競合防御が動作すること', () async {
      final userNotifier = _FakeUserIdNotifier('user-a');
      final container = createContainer(userNotifier: userNotifier);
      final sub = container.listen(subscriptionProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(subscriptionProvider.future);

      final purchaseCompleter = Completer<SubscriptionPurchaseResult>();
      final proA = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proYearly,
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(days: 365)),
        autoRenewing: true,
      );
      when(
        () => mockGateway.purchase(
          userId: 'user-a',
          plan: SubscriptionPlanId.proYearly,
        ),
      ).thenAnswer((_) => purchaseCompleter.future);

      final inflightPurchase = container
          .read(subscriptionProvider.notifier)
          .purchase(SubscriptionPlanId.proYearly);

      // 処理中に user-b へ切り替え（user-b は Free）
      userNotifier.userId = 'user-b';
      await container.read(subscriptionProvider.future);
      purchaseCompleter.complete(SubscriptionPurchaseResult.purchased(proA));
      final staleResult = await inflightPurchase;

      // user-a の購入結果が user-b に混入せず、superseded として返ること
      check(staleResult).isA<SubscriptionPurchaseSuperseded>();
      check(container.read(isProProvider)).isFalse();

      // 復元処理中にユーザーを切り替えた場合も superseded として返ること
      final restoreCompleter = Completer<SubscriptionRestoreResult>();
      when(() => mockGateway.restorePurchases(userId: 'user-b'))
          .thenAnswer((_) => restoreCompleter.future);
      final inflightRestore = container
          .read(subscriptionProvider.notifier)
          .restorePurchases();
      userNotifier.userId = 'user-a';
      await container.read(subscriptionProvider.future);
      restoreCompleter.complete(SubscriptionRestoreResult.restored(proA));
      check(await inflightRestore).isA<SubscriptionRestoreSuperseded>();

      // refresh: 未ログイン時
      userNotifier.userId = null;
      await container.read(subscriptionProvider.notifier).refresh();
      check(container.read(isProProvider)).isFalse();

      // refresh: ログイン時
      userNotifier.userId = 'user-a';
      when(() => mockGateway.loadEntitlement(userId: 'user-a'))
          .thenAnswer((_) async => proA);
      await container.read(subscriptionProvider.notifier).refresh();
      check(container.read(isProProvider)).isTrue();

      // build 途中の認証切り替え
      final slowLoadCompleter = Completer<SubscriptionEntitlement>();
      when(() => mockGateway.loadEntitlement(userId: 'user-c'))
          .thenAnswer((_) => slowLoadCompleter.future);
      userNotifier.userId = 'user-c';
      await Future<void>.delayed(Duration.zero);
      userNotifier.userId = null;
      slowLoadCompleter.complete(proA);
      await container.read(subscriptionProvider.future);
      check(container.read(isProProvider)).isFalse();
    });

    test('フォアグラウンド復帰時に期限切れを自動降格すること', () async {
      final lifecycle = _FakeAppLifecycle();
      final active = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proMonthly,
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(days: 30)),
        autoRenewing: true,
      );
      when(() => mockGateway.loadEntitlement(userId: 'user-1'))
          .thenAnswer((_) async => active);

      final container = createContainer(lifecycle: lifecycle);
      final sub = container.listen(subscriptionProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(subscriptionProvider.future);
      check(container.read(isProProvider)).isTrue();

      // 期限前は何もしない
      lifecycle
        ..lifecycleState = AppLifecycleState.paused
        ..lifecycleState = AppLifecycleState.resumed;
      await Future<void>.delayed(Duration.zero);
      check(container.read(isProProvider)).isTrue();

      // 期限経過後の resumed で再取得・降格
      now = now.add(const Duration(days: 31));
      when(() => mockGateway.loadEntitlement(userId: 'user-1')).thenAnswer(
        (_) async => active.copyWith(
          status: SubscriptionStatus.expired,
          autoRenewing: false,
        ),
      );
      lifecycle
        ..lifecycleState = AppLifecycleState.paused
        ..lifecycleState = AppLifecycleState.resumed;
      await Future<void>.delayed(Duration.zero);
      check(container.read(isProProvider)).isFalse();
    });

    test('checkExpiration と refresh が世代変更後に状態を上書きしないこと', () async {
      final userNotifier = _FakeUserIdNotifier('user-1');
      final active = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proMonthly,
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(days: 1)),
        autoRenewing: true,
      );
      when(() => mockGateway.loadEntitlement(userId: 'user-1'))
          .thenAnswer((_) async => active);
      final container = createContainer(userNotifier: userNotifier);
      final sub = container.listen(subscriptionProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(subscriptionProvider.future);

      final refreshCompleter = Completer<SubscriptionEntitlement>();
      when(() => mockGateway.loadEntitlement(userId: 'user-1'))
          .thenAnswer((_) => refreshCompleter.future);

      final inflightRefresh = container
          .read(subscriptionProvider.notifier)
          .refresh();
      userNotifier.userId = null;
      refreshCompleter.complete(active);
      await inflightRefresh;
      await container.read(subscriptionProvider.future);
      check(container.read(isProProvider)).isFalse();

      // checkExpiration 途中のユーザー変更
      userNotifier.userId = 'user-1';
      when(() => mockGateway.loadEntitlement(userId: 'user-1'))
          .thenAnswer((_) async => active);
      await container.read(subscriptionProvider.notifier).refresh();
      now = now.add(const Duration(days: 5));
      final expireCompleter = Completer<SubscriptionEntitlement>();
      when(() => mockGateway.loadEntitlement(userId: 'user-1'))
          .thenAnswer((_) => expireCompleter.future);
      final inflightExpire = container
          .read(subscriptionProvider.notifier)
          .checkExpiration();
      userNotifier.userId = null;
      expireCompleter.complete(active);
      await inflightExpire;
      await container.read(subscriptionProvider.future);
      check(container.read(isProProvider)).isFalse();
    });

    test('refresh が進行中の購入フラグを解除せず、処理中の期限確認は完了後に実行され、 '
        '期限確認中に開始された購入フラグも保持すること', () async {
      final lifecycle = _FakeAppLifecycle();
      final active = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proMonthly,
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(days: 1)),
        autoRenewing: true,
      );
      when(() => mockGateway.loadEntitlement(userId: 'user-1'))
          .thenAnswer((_) async => active);

      final container = createContainer(lifecycle: lifecycle);
      final sub = container.listen(subscriptionProvider, (_, _) {});
      addTearDown(sub.close);
      await container.read(subscriptionProvider.future);

      // 1. 復元待機中に refresh() と期限超過 + resumed を発生させる
      final restoreCompleter = Completer<SubscriptionRestoreResult>();
      when(() => mockGateway.restorePurchases(userId: 'user-1'))
          .thenAnswer((_) => restoreCompleter.future);
      final inflightRestore = container
          .read(subscriptionProvider.notifier)
          .restorePurchases();

      await container.read(subscriptionProvider.notifier).refresh();
      check(container.read(subscriptionProvider).value?.isProcessing)
          .equals(true);

      now = now.add(const Duration(days: 2));
      when(() => mockGateway.loadEntitlement(userId: 'user-1')).thenAnswer(
        (_) async => active.copyWith(
          status: SubscriptionStatus.expired,
          autoRenewing: false,
        ),
      );
      lifecycle
        ..lifecycleState = AppLifecycleState.paused
        ..lifecycleState = AppLifecycleState.resumed;

      // 復元が empty で終わると保留していた期限確認が自動実行され expired へ降格すること
      restoreCompleter.complete(const SubscriptionRestoreResult.empty());
      await inflightRestore;
      await Future<void>.delayed(Duration.zero);
      await Future<void>.delayed(Duration.zero);
      check(container.read(isProProvider)).isFalse();
      check(container.read(subscriptionProvider).value?.isProcessing)
          .equals(false);

      // 2. checkExpiration() 待機中に購入が始まった場合も isProcessing: true を保持すること
      now = DateTime.utc(2026, 12, 26, 12);
      when(() => mockGateway.loadEntitlement(userId: 'user-1'))
          .thenAnswer((_) async => active);
      await container.read(subscriptionProvider.notifier).refresh();
      check(container.read(isProProvider)).isTrue();

      now = now.add(const Duration(days: 2));
      final expireCompleter = Completer<SubscriptionEntitlement>();
      when(() => mockGateway.loadEntitlement(userId: 'user-1'))
          .thenAnswer((_) => expireCompleter.future);
      final inflightExpire = container
          .read(subscriptionProvider.notifier)
          .checkExpiration();

      final purchaseCompleter = Completer<SubscriptionPurchaseResult>();
      when(
        () => mockGateway.purchase(
          userId: 'user-1',
          plan: SubscriptionPlanId.proYearly,
        ),
      ).thenAnswer((_) => purchaseCompleter.future);
      final inflightPurchase = container
          .read(subscriptionProvider.notifier)
          .purchase(SubscriptionPlanId.proYearly);

      expireCompleter.complete(
        active.copyWith(
          status: SubscriptionStatus.expired,
          autoRenewing: false,
        ),
      );
      await inflightExpire;
      check(container.read(subscriptionProvider).value?.isProcessing)
          .equals(true);

      purchaseCompleter.complete(const SubscriptionPurchaseResult.cancelled());
      await inflightPurchase;
      check(container.read(subscriptionProvider).value?.isProcessing)
          .equals(false);
    });
  });
}
