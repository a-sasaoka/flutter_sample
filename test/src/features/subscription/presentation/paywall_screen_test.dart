import 'dart:async';

import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/analytics/analytics_event.dart';
import 'package:flutter_sample/src/core/analytics/analytics_service.dart';
import 'package:flutter_sample/src/core/services/url_launcher_service.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_result.dart';
import 'package:flutter_sample/src/features/subscription/presentation/paywall_screen.dart';
import 'package:flutter_sample/src/features/subscription/presentation/widgets/pro_feature_gate.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MockSubscriptionGateway extends Mock implements SubscriptionGateway;

class MockAnalyticsService extends Mock implements AnalyticsService;

class MockUrlLauncherService extends Mock implements UrlLauncherService;

void main() {
  late MockSubscriptionGateway mockGateway;
  late MockAnalyticsService mockAnalytics;
  late MockUrlLauncherService mockUrlLauncher;
  late Talker talker;
  late DateTime now;

  setUpAll(() {
    registerFallbackValue(SubscriptionPlanId.proYearly);
    registerFallbackValue(AnalyticsEvent.subscriptionPurchased);
  });

  setUp(() {
    mockGateway = MockSubscriptionGateway();
    mockAnalytics = MockAnalyticsService();
    mockUrlLauncher = MockUrlLauncherService();
    talker = Talker(settings: TalkerSettings(enabled: false));
    now = DateTime.utc(2026, 12, 26, 12);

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

  Widget buildApp({
    SubscriptionEntitlement? initialEntitlement,
    bool isMockEngine = true,
    Future<List<SubscriptionProduct>> Function()? fetchProducts,
    Widget? homeOverride,
    TargetPlatform? platform,
  }) {
    when(() => mockGateway.isMockEngine).thenReturn(isMockEngine);
    if (initialEntitlement != null) {
      when(() => mockGateway.loadEntitlement(userId: any(named: 'userId')))
          .thenAnswer((_) async => initialEntitlement);
    }
    if (fetchProducts != null) {
      when(() => mockGateway.fetchProducts())
          .thenAnswer((_) => fetchProducts());
    }

    final router = GoRouter(
      initialLocation: '/settings/subscription',
      routes: [
        GoRoute(
          path: '/settings/subscription',
          builder: (_, _) => homeOverride ?? const PaywallScreen(),
        ),
        GoRoute(
          path: '/terms',
          builder: (_, _) => Scaffold(
            appBar: AppBar(title: const Text('Terms')),
            body: const Text('Terms Destination'),
          ),
        ),
        GoRoute(
          path: '/privacy',
          builder: (_, _) => Scaffold(
            appBar: AppBar(title: const Text('Privacy')),
            body: const Text('Privacy Destination'),
          ),
        ),
      ],
    );

    return ProviderScope(
      retry: (_, _) => null,
      overrides: [
        currentUserIdProvider.overrideWithValue('test-user'),
        subscriptionGatewayProvider.overrideWithValue(mockGateway),
        analyticsServiceProvider.overrideWithValue(mockAnalytics),
        urlLauncherServiceProvider.overrideWithValue(mockUrlLauncher),
        loggerProvider.overrideWithValue(talker),
        clockProvider.overrideWithValue(() => now),
      ],
      child: MaterialApp.router(
        routerConfig: router,
        theme: ThemeData(platform: platform ?? TargetPlatform.iOS),
        locale: const Locale('ja'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
      ),
    );
  }

  void setPhoneSize(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  group('PaywallScreen', () {
    testWidgets('Free状態で年額デフォルト選択・モックバナー・ロックデモ・規約リンク遷移が動作すること', (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      check(find.byKey(const Key('mock_engine_banner'))).findsOne();

      // ロックデモカードまでスクロールして確認
      final lockedGate = find.byKey(const Key('pro_feature_gate_locked'));
      await tester.dragUntilVisible(
        lockedGate,
        find.byType(ListView),
        const Offset(0, -300),
      );
      check(lockedGate).findsOne();

      // 月額カードへ切り替え（上にスクロール）
      final monthlyCard = find.byKey(const Key('plan_option_proMonthly'));
      await tester.dragUntilVisible(
        monthlyCard,
        find.byType(ListView),
        const Offset(0, 300),
      );
      await tester.tap(monthlyCard);
      await tester.pumpAndSettle();

      // 利用規約リンクへ遷移
      final termsLink = find.byKey(const Key('paywall_terms_link'));
      await tester.dragUntilVisible(
        termsLink,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(termsLink);
      await tester.pumpAndSettle();
      check(find.text('Terms Destination')).findsOne();

      // 戻ってプライバシーポリシーリンクへ遷移
      Navigator.of(tester.element(find.text('Terms Destination'))).pop();
      await tester.pumpAndSettle();
      final privacyLink = find.byKey(const Key('paywall_privacy_link'));
      await tester.dragUntilVisible(
        privacyLink,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(privacyLink);
      await tester.pumpAndSettle();
      check(find.text('Privacy Destination')).findsOne();
    });

    testWidgets('購入成功でLottieダイアログが表示され、Pro加入中画面と解放デモへ切り替わること', (tester) async {
      setPhoneSize(tester);
      final active = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proYearly,
        status: SubscriptionStatus.active,
        purchasedAt: now,
        expiresAt: now.add(const Duration(days: 365)),
        autoRenewing: true,
      );
      when(
        () => mockGateway.purchase(
          userId: 'test-user',
          plan: SubscriptionPlanId.proYearly,
        ),
      ).thenAnswer((_) async => SubscriptionPurchaseResult.purchased(active));

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      final purchaseBtn = find.byKey(const Key('purchase_button'));
      await tester.dragUntilVisible(
        purchaseBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(purchaseBtn);
      await tester.pumpAndSettle();

      check(find.byKey(const Key('purchase_success_dialog'))).findsOne();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      check(find.byKey(const Key('active_plan_summary_card'))).findsOne();
      final unlockedGate = find.byKey(const Key('pro_feature_gate_unlocked'));
      await tester.dragUntilVisible(
        unlockedGate,
        find.byType(ListView),
        const Offset(0, -300),
      );
      check(unlockedGate).findsOne();
    });

    testWidgets('購入の即期限切れ・キャンセル・決済エラー・未接続の各結果をSnackBar表示すること', (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      final purchaseBtn = find.byKey(const Key('purchase_button'));
      await tester.dragUntilVisible(
        purchaseBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );

      // 即期限切れ
      when(
        () => mockGateway.purchase(
          userId: 'test-user',
          plan: SubscriptionPlanId.proYearly,
        ),
      ).thenAnswer(
        (_) async => SubscriptionPurchaseResult.purchased(
          SubscriptionEntitlement(
            plan: SubscriptionPlanId.proYearly,
            status: SubscriptionStatus.expired,
            expiresAt: now.subtract(const Duration(minutes: 1)),
          ),
        ),
      );
      await tester.tap(purchaseBtn);
      await tester.pumpAndSettle();
      check(find.text('期限切れ状態のモックレシートとして記録されました')).findsOne();

      // キャンセル
      when(
        () => mockGateway.purchase(
          userId: 'test-user',
          plan: SubscriptionPlanId.proYearly,
        ),
      ).thenAnswer((_) async => const SubscriptionPurchaseResult.cancelled());
      await tester.tap(purchaseBtn);
      await tester.pumpAndSettle();
      check(find.text('購入がキャンセルされました')).findsOne();

      // 認証切替で無効化（SnackBar が出ないこと）
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pumpAndSettle();
      when(
        () => mockGateway.purchase(
          userId: 'test-user',
          plan: SubscriptionPlanId.proYearly,
        ),
      ).thenAnswer((_) async => const SubscriptionPurchaseResult.superseded());
      await tester.tap(purchaseBtn);
      await tester.pumpAndSettle();
      check(find.byType(SnackBar)).findsNothing();

      // 決済エラー
      when(
        () => mockGateway.purchase(
          userId: 'test-user',
          plan: SubscriptionPlanId.proYearly,
        ),
      ).thenAnswer(
        (_) async => const SubscriptionPurchaseResult.failed(
          SubscriptionFailureReason.paymentError,
        ),
      );
      await tester.tap(purchaseBtn);
      await tester.pumpAndSettle();
      check(find.text('決済処理に失敗しました。時間をおいて再度お試しください。')).findsOne();
    });

    testWidgets('復元ボタンの全分岐（成功・期限切れ・履歴なし・未接続失敗）を処理できること', (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp(isMockEngine: false));
      await tester.pumpAndSettle();

      check(find.byKey(const Key('unconfigured_banner'))).findsOne();

      final restoreBtn = find.byKey(const Key('restore_purchases_button'));
      await tester.dragUntilVisible(
        restoreBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );

      // notConfigured
      when(() => mockGateway.restorePurchases(userId: 'test-user')).thenAnswer(
        (_) async => const SubscriptionRestoreResult.failed(
          SubscriptionFailureReason.notConfigured,
        ),
      );
      await tester.tap(restoreBtn);
      await tester.pumpAndSettle();
      check(find.text('現在この環境では課金機能が未接続のため利用できません。')).findsOne();

      // empty
      when(() => mockGateway.restorePurchases(userId: 'test-user'))
          .thenAnswer((_) async => const SubscriptionRestoreResult.empty());
      await tester.tap(restoreBtn);
      await tester.pumpAndSettle();
      check(find.text('復元できる購入履歴が見つかりませんでした')).findsOne();

      // expired
      when(() => mockGateway.restorePurchases(userId: 'test-user')).thenAnswer(
        (_) async => SubscriptionRestoreResult.expired(
          SubscriptionEntitlement(
            plan: SubscriptionPlanId.proMonthly,
            status: SubscriptionStatus.expired,
            expiresAt: now.subtract(const Duration(days: 1)),
          ),
        ),
      );
      await tester.tap(restoreBtn);
      await tester.pumpAndSettle();
      check(find.text('購入履歴は見つかりましたが、有効期限が切れています')).findsOne();

      // restored
      when(() => mockGateway.restorePurchases(userId: 'test-user')).thenAnswer(
        (_) async => SubscriptionRestoreResult.restored(
          SubscriptionEntitlement(
            plan: SubscriptionPlanId.proMonthly,
            status: SubscriptionStatus.active,
            expiresAt: now.add(const Duration(days: 30)),
            autoRenewing: true,
          ),
        ),
      );
      await tester.tap(restoreBtn);
      await tester.pumpAndSettle();
      check(find.text('購入を復元しました')).findsOne();

      // 復元が認証切替で無効化された場合は通知を出さないこと
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pumpAndSettle();
      when(
        () => mockGateway.restorePurchases(userId: 'test-user'),
      ).thenAnswer((_) async => const SubscriptionRestoreResult.superseded());
      await tester.tap(restoreBtn);
      await tester.pumpAndSettle();
      check(find.byType(SnackBar)).findsNothing();
    });

    testWidgets('管理ボタン: モック時は案内SnackBar、非モック時はストアURL起動（失敗時はエラー表示）を行うこと', (
      tester,
    ) async {
      setPhoneSize(tester);
      final pro = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proMonthly,
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(days: 30)),
      );

      // モック時
      await tester.pumpWidget(buildApp(initialEntitlement: pro));
      await tester.pumpAndSettle();
      final manageBtn = find.byKey(const Key('manage_subscription_button'));
      await tester.dragUntilVisible(
        manageBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(manageBtn);
      await tester.pumpAndSettle();
      check(find.text('シミュレーションモードのため、OSストアの定期購入管理画面は開かれません。')).findsOne();

      // 非モック時（iOS URL + 失敗ケース）
      when(() => mockUrlLauncher.openUrl(any())).thenAnswer((_) async => false);
      await tester.pumpWidget(
        buildApp(
          initialEntitlement: pro,
          isMockEngine: false,
          platform: TargetPlatform.iOS,
        ),
      );
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        manageBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(manageBtn);
      await tester.pumpAndSettle();
      verify(
        () => mockUrlLauncher.openUrl(
          'https://apps.apple.com/account/subscriptions',
        ),
      ).called(1);
      check(find.text('リンクを開けませんでした')).findsOne();
    });

    testWidgets('非モック管理ボタンが Android URL を開くこと', (tester) async {
      setPhoneSize(tester);
      final pro = SubscriptionEntitlement(
        plan: SubscriptionPlanId.proMonthly,
        status: SubscriptionStatus.active,
        expiresAt: now.add(const Duration(days: 30)),
        autoRenewing: true,
      );
      when(() => mockUrlLauncher.openUrl(any())).thenAnswer((_) async => true);

      await tester.pumpWidget(
        buildApp(
          initialEntitlement: pro,
          isMockEngine: false,
          platform: TargetPlatform.android,
        ),
      );
      await tester.pumpAndSettle();
      final manageBtn = find.byKey(const Key('manage_subscription_button'));
      await tester.dragUntilVisible(
        manageBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(manageBtn);
      await tester.pumpAndSettle();
      verify(
        () => mockUrlLauncher.openUrl(
          'https://play.google.com/store/account/subscriptions',
        ),
      ).called(1);
    });

    testWidgets('読込エラー時にリトライボタンで再取得できること', (tester) async {
      setPhoneSize(tester);
      var callCount = 0;
      await tester.pumpWidget(
        buildApp(
          fetchProducts: () async {
            callCount++;
            if (callCount == 1) {
              throw Exception('load error');
            }
            return subscriptionProductCatalog;
          },
        ),
      );
      await tester.pumpAndSettle();
      check(find.text('サブスクリプション情報の読み込みに失敗しました')).findsOne();

      await tester.tap(find.text('再試行'));
      await tester.pumpAndSettle();
      final purchaseBtn = find.byKey(const Key('purchase_button'));
      await tester.dragUntilVisible(
        purchaseBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );
      check(purchaseBtn).findsOne();
    });

    testWidgets('購入処理中はローディングインジケーターを表示し二重タップを防ぐこと', (tester) async {
      setPhoneSize(tester);
      final completer = Completer<SubscriptionPurchaseResult>();
      when(
        () => mockGateway.purchase(
          userId: 'test-user',
          plan: SubscriptionPlanId.proYearly,
        ),
      ).thenAnswer((_) => completer.future);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      final purchaseBtn = find.byKey(const Key('purchase_button'));
      await tester.dragUntilVisible(
        purchaseBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(purchaseBtn);
      await tester.pump();
      check(find.byType(CircularProgressIndicator)).findsOne();
      check(tester.widget<FilledButton>(purchaseBtn).onPressed).isNull();
      final demoGateBtn = find.byKey(const Key('pro_gate_upgrade_button'));
      await tester.dragUntilVisible(
        demoGateBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );
      check(tester.widget<FilledButton>(demoGateBtn).onPressed).isNull();

      completer.complete(const SubscriptionPurchaseResult.cancelled());
      await tester.pumpAndSettle();
    });

    testWidgets('ProFeatureGate が単独利用時にカスタム文言とアップグレードコールバックを描画できること', (
      tester,
    ) async {
      var tapped = false;
      await tester.pumpWidget(
        buildApp(
          homeOverride: Scaffold(
            body: ProFeatureGate(
              title: 'カスタム見出し',
              description: 'カスタム説明',
              onUpgradeTap: () => tapped = true,
              child: const Text('UNLOCKED'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      check(find.text('カスタム見出し')).findsOne();
      check(find.text('カスタム説明')).findsOne();
      await tester.tap(find.byKey(const Key('pro_gate_upgrade_button')));
      check(tapped).isTrue();
    });

    testWidgets(
      'ProFeatureGate で onUpgradeTap 未指定時は /settings/subscription へ遷移すること',
      (tester) async {
        final router = GoRouter(
          initialLocation: '/gate-demo',
          routes: [
            GoRoute(
              path: '/gate-demo',
              builder: (_, _) =>
                  const Scaffold(body: ProFeatureGate(child: Text('UNLOCKED'))),
            ),
            GoRoute(
              path: '/settings/subscription',
              builder: (_, _) =>
                  const Scaffold(body: Text('Subscription Destination')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              currentUserIdProvider.overrideWithValue('test-user'),
              subscriptionGatewayProvider.overrideWithValue(mockGateway),
              loggerProvider.overrideWithValue(talker),
              clockProvider.overrideWithValue(() => now),
            ],
            child: MaterialApp.router(
              routerConfig: router,
              locale: const Locale('ja'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('pro_gate_upgrade_button')));
        await tester.pumpAndSettle();
        check(find.text('Subscription Destination')).findsOne();
      },
    );

    testWidgets('ネットワークエラー・未認証・不明エラーを正しく翻訳表示すること', (tester) async {
      setPhoneSize(tester);
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      final purchaseBtn = find.byKey(const Key('purchase_button'));
      await tester.dragUntilVisible(
        purchaseBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );

      for (final (reason, expectedMessage) in const [
        (SubscriptionFailureReason.networkError, 'インターネット接続を確認してください。'),
        (SubscriptionFailureReason.unauthenticated, 'ログインが必要です。再度ログインしてください。'),
        (
          SubscriptionFailureReason.unknown,
          'エラーが発生しました。アプリの再起動や、時間をおいての実行をお試しください。',
        ),
      ]) {
        when(
          () => mockGateway.purchase(
            userId: 'test-user',
            plan: SubscriptionPlanId.proYearly,
          ),
        ).thenAnswer((_) async => SubscriptionPurchaseResult.failed(reason));
        await tester.tap(purchaseBtn);
        await tester.pumpAndSettle();
        check(find.text(expectedMessage)).findsOne();
      }
    });
  });
}
