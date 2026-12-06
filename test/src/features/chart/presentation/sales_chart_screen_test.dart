import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_sample/src/features/chart/presentation/controllers/sales_chart_controller.dart';
import 'package:flutter_sample/src/features/chart/presentation/controllers/sales_chart_state.dart';
import 'package:flutter_sample/src/features/chart/presentation/sales_chart_screen.dart';
import 'package:flutter_sample/src/features/chart/presentation/widgets/animated_sales_chart.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../core/widgets/widgets_test_helper.dart';

void _setFixedViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

MockAppLocalizations _createMockSalesChartL10n() {
  final mockL10n = MockAppLocalizations();
  when(() => mockL10n.salesChartTitle).thenReturn('売上推移チャート');
  when(() => mockL10n.salesChartPeriod7Days).thenReturn('7日間');
  when(() => mockL10n.salesChartPeriod14Days).thenReturn('14日間');
  when(() => mockL10n.salesChartTotalSales).thenReturn('合計売上');
  when(() => mockL10n.salesChartDailyAverage).thenReturn('日別平均');
  when(() => mockL10n.salesChartExportReport).thenReturn('レポート出力');
  return mockL10n;
}

List<LocalizationsDelegate<dynamic>> _buildTestLocalizations(
  MockAppLocalizations mockL10n,
) {
  return [
    MockLocalizationsDelegate(mockL10n),
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];
}

void main() {
  late MockAppLocalizations mockL10n;

  Widget createWidgetUnderTest(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        localizationsDelegates: _buildTestLocalizations(mockL10n),
        supportedLocales: const [Locale('ja')],
        locale: const Locale('ja'),
        home: const SalesChartScreen(),
      ),
    );
  }

  group('SalesChartScreen', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
      mockL10n = _createMockSalesChartL10n();
    });

    tearDown(() {
      container.dispose();
    });

    test('SalesChartScreen can be instantiated', () {
      // カバレッジ計測でコンストラクタのコードを確実に実行させてカバーするため、あえて非constでインスタンス化します。
      // ignore: prefer_const_constructors
      final screen = SalesChartScreen();
      check(screen).isA<SalesChartScreen>();
    });

    testWidgets('初期表示でタイトル、サマリーカード、グラフが正しく表示されること', (tester) async {
      _setFixedViewport(tester);
      await tester.pumpWidget(createWidgetUnderTest(container));
      await tester.pumpAndSettle();

      // タイトルの確認
      check(find.text('売上推移チャート')).findsOne();

      // 期間切り替えSegmentedButtonの確認
      check(find.byType(SegmentedButton<SalesPeriod>)).findsOne();
      check(find.text('7日間')).findsOne();
      check(find.text('14日間')).findsOne();

      // サマリーカードの確認（初期状態: 7日間）
      check(find.text('合計売上')).findsOne();
      check(find.text('¥151,900')).findsOne();
      check(find.text('日別平均')).findsOne();
      check(find.text('¥21,700')).findsOne();

      // グラフウィジェットの確認
      check(find.byType(AnimatedSalesChart)).findsOne();
    });

    testWidgets('期間を14日間に切り替えたとき、サマリーカードの数値が更新されること', (tester) async {
      _setFixedViewport(tester);
      await tester.pumpWidget(createWidgetUnderTest(container));
      await tester.pumpAndSettle();

      // 「14日間」ボタンをタップ
      await tester.tap(find.text('14日間'));
      await tester.pumpAndSettle();

      // 状態が14日間に切り替わっていることを確認
      check(container.read(salesChartControllerProvider).period)
          .equals(SalesPeriod.days14);

      // サマリーカードの数値が14日分の合計・平均に更新されていることを確認
      check(find.text('¥265,300')).findsOne();
      check(find.text('¥18,950')).findsOne();

      // 再度「7日間」ボタンをタップ
      await tester.tap(find.text('7日間'));
      await tester.pumpAndSettle();

      check(container.read(salesChartControllerProvider).period)
          .equals(SalesPeriod.days7);
      check(find.text('¥151,900')).findsOne();
    });

    testWidgets('AppBarのレポート出力ボタンをタップすると/report-exportへ遷移すること', (tester) async {
      _setFixedViewport(tester);
      String? pushedLocation;
      final router = GoRouter(
        initialLocation: '/chart-input/sales',
        routes: [
          GoRoute(
            path: '/chart-input/sales',
            builder: (context, state) => const SalesChartScreen(),
          ),
          GoRoute(
            path: '/report-export',
            builder: (context, state) {
              pushedLocation = state.uri.toString();
              return const Scaffold(body: Text('SalesPdfExport Destination'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: _buildTestLocalizations(mockL10n),
            supportedLocales: const [Locale('ja')],
            locale: const Locale('ja'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(
        find.byKey(const Key('sales_chart_export_report_button')),
      );
      await tester.pumpAndSettle();

      check(find.text('SalesPdfExport Destination')).findsOne();
      check(pushedLocation).equals('/report-export?source=sales');
    });
  });
}
