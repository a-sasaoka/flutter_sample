import 'package:alchemist/alchemist.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/presentation/paywall_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../../../golden_test_helper.dart';

class MockSubscriptionGateway extends Mock implements SubscriptionGateway;

void main() {
  group('PaywallScreen Golden Tests', () {
    final fixedNow = DateTime.utc(2026, 12, 26, 12);

    Widget buildScreenForGolden({
      required ThemeMode themeMode,
      required SubscriptionEntitlement entitlement,
      bool isMockEngine = true,
    }) {
      final mockGateway = MockSubscriptionGateway();
      final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));

      when(() => mockGateway.isMockEngine).thenReturn(isMockEngine);
      when(mockGateway.fetchProducts)
          .thenAnswer((_) async => subscriptionProductCatalog);
      when(() => mockGateway.loadEntitlement(userId: any(named: 'userId')))
          .thenAnswer((_) async => entitlement);

      return ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('golden_user'),
          subscriptionGatewayProvider.overrideWithValue(mockGateway),
          clockProvider.overrideWithValue(() => fixedNow),
          loggerProvider.overrideWithValue(talker),
        ],
        child: buildGoldenTestApp(
          home: const PaywallScreen(),
          themeMode: themeMode,
        ),
      );
    }

    final proYearlyEntitlement = SubscriptionEntitlement(
      plan: SubscriptionPlanId.proYearly,
      status: SubscriptionStatus.active,
      purchasedAt: fixedNow,
      expiresAt: DateTime.utc(2027, 12, 26, 12),
      autoRenewing: true,
    );

    final expiredEntitlement = SubscriptionEntitlement(
      plan: SubscriptionPlanId.proMonthly,
      status: SubscriptionStatus.expired,
      purchasedAt: DateTime.utc(2026, 11, 20, 12),
      expiresAt: DateTime.utc(2026, 12, 20, 12),
    );

    // ignore: discarded_futures, testing framework registers tests synchronously
    goldenTest(
      'PaywallScreen の描画 (Free/Pro/Expired/Unconfigured・Light/Dark)',
      fileName: 'paywall_screen',
      builder: () => GoldenTestGroup(
        children: [
          GoldenTestScenario(
            name: 'Free - Light Mode',
            child: SizedBox(
              width: 390,
              height: 1440,
              child: buildScreenForGolden(
                themeMode: ThemeMode.light,
                entitlement: SubscriptionEntitlement.free(),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Free - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 1440,
              child: buildScreenForGolden(
                themeMode: ThemeMode.dark,
                entitlement: SubscriptionEntitlement.free(),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Pro Active (Yearly) - Light Mode',
            child: SizedBox(
              width: 390,
              height: 1080,
              child: buildScreenForGolden(
                themeMode: ThemeMode.light,
                entitlement: proYearlyEntitlement,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Pro Active (Yearly) - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 1080,
              child: buildScreenForGolden(
                themeMode: ThemeMode.dark,
                entitlement: proYearlyEntitlement,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Expired - Light Mode',
            child: SizedBox(
              width: 390,
              height: 1440,
              child: buildScreenForGolden(
                themeMode: ThemeMode.light,
                entitlement: expiredEntitlement,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Unconfigured (Prod) - Light Mode',
            child: SizedBox(
              width: 390,
              height: 1440,
              child: buildScreenForGolden(
                themeMode: ThemeMode.light,
                entitlement: SubscriptionEntitlement.free(isMock: false),
                isMockEngine: false,
              ),
            ),
          ),
        ],
      ),
    );
  });
}
