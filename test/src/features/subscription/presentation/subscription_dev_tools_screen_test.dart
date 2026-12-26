import 'dart:async';

import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/config/flavor_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/core/widgets/not_found_screen.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/subscription/application/subscription_notifier.dart';
import 'package:flutter_sample/src/features/subscription/data/mock_subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_local_store.dart';
import 'package:flutter_sample/src/features/subscription/data/unconfigured_subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/domain/mock_billing_config.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/presentation/subscription_dev_tools_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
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

  void setPhoneViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });
  }

  Widget buildApp({
    Flavor flavor = Flavor.local,
    SubscriptionGateway? gateway,
    String? userId = 'dev-user',
    bool useRouter = true,
    Talker? logger,
  }) {
    final effectiveGateway = gateway ?? mockGateway;
    final overrides = [
      flavorProvider.overrideWithValue(flavor),
      currentUserIdProvider.overrideWithValue(userId),
      subscriptionGatewayProvider.overrideWithValue(effectiveGateway),
      clockProvider.overrideWithValue(() => now),
      loggerProvider.overrideWithValue(logger ?? talker),
    ];

    if (!useRouter) {
      return ProviderScope(
        overrides: overrides,
        child: const MaterialApp(
          locale: Locale('ja'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: SubscriptionDevToolsScreen(),
        ),
      );
    }

    final router = GoRouter(
      initialLocation: '/dev-tools/subscription',
      routes: [
        GoRoute(
          path: '/dev-tools/subscription',
          builder: (_, _) => const SubscriptionDevToolsScreen(),
        ),
        GoRoute(
          path: '/settings/subscription',
          builder: (_, _) => const Scaffold(body: Text('Paywall Destination')),
        ),
      ],
    );

    return ProviderScope(
      overrides: overrides,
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
    );
  }

  group('SubscriptionDevToolsScreen', () {
    testWidgets('prod 環境では NotFoundScreen を表示すること（GoRouter外でも動作）', (
      tester,
    ) async {
      await tester.pumpWidget(buildApp(flavor: Flavor.prod, useRouter: false));
      await tester.pumpAndSettle();
      check(find.byType(NotFoundScreen)).findsOne();

      await tester.pumpWidget(buildApp(flavor: Flavor.prod));
      await tester.pumpAndSettle();
      check(find.byType(NotFoundScreen)).findsOne();
    });

    testWidgets('非モック環境（stg）では利用不可メッセージを表示すること', (tester) async {
      await tester.pumpWidget(
        buildApp(
          flavor: Flavor.stg,
          gateway: UnconfiguredSubscriptionGateway(talker: talker),
        ),
      );
      await tester.pumpAndSettle();
      check(find.text('この環境（または未ログイン状態）ではモック課金設定を利用できません。')).findsOne();
    });

    testWidgets('シナリオ切替・クイック操作・リフレッシュ・ペイウォール遷移が動作すること', (tester) async {
      setPhoneViewport(tester);

      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      // 購入シナリオ切替
      await tester.tap(find.byKey(const Key('purchase_scenario_paymentError')));
      await tester.pumpAndSettle();
      check(
        (await mockGateway.loadMockConfig(userId: 'dev-user')).purchaseScenario,
      ).equals(MockBillingScenario.paymentError);

      // 復元シナリオ切替
      final restoreChip = find.byKey(
        const Key('restore_scenario_expiredReceipt'),
      );
      await tester.dragUntilVisible(
        restoreChip,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(restoreChip);
      await tester.pumpAndSettle();
      check(
        (await mockGateway.loadMockConfig(userId: 'dev-user')).restoreScenario,
      ).equals(MockRestoreScenario.expiredReceipt);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(SubscriptionDevToolsScreen)),
      );

      // クイック状態切替と各操作後の状態検証
      for (final (key, expectedPlan, expectedStatus, expectedIsPro) in const [
        (
          'dev_grant_monthly_pro',
          SubscriptionPlanId.proMonthly,
          SubscriptionStatus.active,
          true,
        ),
        (
          'dev_grant_yearly_pro',
          SubscriptionPlanId.proYearly,
          SubscriptionStatus.active,
          true,
        ),
        (
          'dev_expire_now',
          SubscriptionPlanId.proYearly,
          SubscriptionStatus.expired,
          false,
        ),
        (
          'dev_reset_free',
          SubscriptionPlanId.free,
          SubscriptionStatus.free,
          false,
        ),
      ]) {
        final btn = find.byKey(Key(key));
        await tester.dragUntilVisible(
          btn,
          find.byType(ListView),
          const Offset(0, -300),
        );
        await tester.tap(btn);
        await tester.pumpAndSettle();
        final entitlement = container
            .read(subscriptionProvider)
            .value
            ?.entitlement;
        check(entitlement?.plan).equals(expectedPlan);
        check(entitlement?.status).equals(expectedStatus);
        check(container.read(isProProvider)).equals(expectedIsPro);
      }

      // リフレッシュアイコン押下
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pumpAndSettle();

      // SnackBarを消してからペイウォール画面へ遷移
      ScaffoldMessenger.of(tester.element(find.byType(Scaffold)))
          .clearSnackBars();
      await tester.pumpAndSettle();
      final openPaywall = find.byKey(const Key('open_paywall_button'));
      await tester.dragUntilVisible(
        openPaywall,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      await tester.tap(openPaywall);
      await tester.pumpAndSettle();
      check(find.text('Paywall Destination')).findsOne();
    });

    testWidgets('読み込みエラー時はエラー文言を表示すること', (tester) async {
      when(() => mockPrefs.getString(any())).thenThrow(Exception('prefs fail'));
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();
      check(find.text('サブスクリプション情報の読み込みに失敗しました')).findsOne();
    });

    testWidgets('保存操作が失敗した場合はエラーSnackBarを表示すること', (tester) async {
      setPhoneViewport(tester);
      when(() => mockPrefs.setString(any(), any()))
          .thenThrow(Exception('write failed'));
      await tester.pumpWidget(buildApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('purchase_scenario_paymentError')));
      await tester.pumpAndSettle();
      check(find.byType(SnackBar)).findsOne();
      check(find.text('エラーが発生しました。アプリの再起動や、時間をおいての実行をお試しください。')).findsOne();
    });

    testWidgets('操作・リフレッシュ待機中に画面破棄されても WidgetRef 例外を起こさずログ記録すること', (
      tester,
    ) async {
      setPhoneViewport(tester);
      final recordingTalker = Talker(
        settings: TalkerSettings(useConsoleLogs: false),
      );
      await tester.pumpWidget(buildApp(logger: recordingTalker));
      await tester.pumpAndSettle();

      // 1. 保存失敗前に別画面へ遷移しても事前取得した logger で記録すること
      final writeCompleter = Completer<void>();
      when(() => mockPrefs.setString(any(), any()))
          .thenAnswer((_) => writeCompleter.future);
      final router = GoRouter.of(
        tester.element(find.byType(SubscriptionDevToolsScreen)),
      );
      await tester.tap(find.byKey(const Key('purchase_scenario_paymentError')));
      await tester.pump();
      router.go('/settings/subscription');
      await tester.pumpAndSettle();

      writeCompleter.completeError(Exception('write after unmount'));
      await tester.pumpAndSettle();
      check(tester.takeException()).isNull();
      check(
        recordingTalker.history.any(
          (entry) =>
              entry.message ==
              '[SubscriptionDevToolsScreen] DevTools action failed',
        ),
      ).isTrue();

      // 2. リフレッシュ待機中に別画面へ遷移しても ref.invalidate を呼ばず正常終了すること
      when(() => mockPrefs.setString(any(), any())).thenAnswer((inv) async {
        storage[inv.positionalArguments[0] as String] =
            inv.positionalArguments[1] as String;
      });
      await tester.pumpWidget(buildApp(logger: recordingTalker));
      await tester.pumpAndSettle();
      final failureLogsBefore = recordingTalker.history
          .where(
            (entry) =>
                entry.message ==
                '[SubscriptionDevToolsScreen] DevTools action failed',
          )
          .length;
      final refreshCompleter = Completer<String?>();
      when(() => mockPrefs.getString(any()))
          .thenAnswer((_) => refreshCompleter.future);
      final router2 = GoRouter.of(
        tester.element(find.byType(SubscriptionDevToolsScreen)),
      );
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pump();
      router2.go('/settings/subscription');
      await tester.pumpAndSettle();

      refreshCompleter.complete(null);
      await tester.pumpAndSettle();
      check(tester.takeException()).isNull();
      check(
        recordingTalker.history
            .where(
              (entry) =>
                  entry.message ==
                  '[SubscriptionDevToolsScreen] DevTools action failed',
            )
            .length,
      ).equals(failureLogsBefore);
    });
  });
}
