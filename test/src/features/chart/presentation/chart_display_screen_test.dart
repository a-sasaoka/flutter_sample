import 'package:checks/checks.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/chart/application/chart_notifier.dart';
import 'package:flutter_sample/src/features/chart/domain/chart_type.dart';
import 'package:flutter_sample/src/features/chart/presentation/chart_display_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

class MockTitleMeta extends Mock implements TitleMeta;

void main() {
  Widget createWidgetUnderTest(ProviderContainer container) {
    return UncontrolledProviderScope(
      container: container,
      child: const MaterialApp(
        localizationsDelegates: appLocalizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('ja'),
        home: ChartDisplayScreen(),
      ),
    );
  }

  group('ChartDisplayScreen', () {
    late ProviderContainer container;

    setUp(() {
      // 認証プロバイダーを未ログイン状態（固定値）で上書きし、
      // 未初期化のFirebaseへのアクセスやリトライタイマーの発生を防ぎます
      container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue(null),
          isAuthenticatedProvider.overrideWithValue(false),
        ],
      );
    });

    tearDown(() {
      container.dispose();
    });

    testWidgets('初期表示で折れ線グラフが正しく表示されること', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(container));
      await tester.pumpAndSettle();

      check(find.byType(LineChart)).findsOne();
      check(find.text('Item1')).findsAny();

      // 数値テキストをスクロールして見つける
      final valueText = find.text('10.0');
      await tester.dragUntilVisible(
        valueText,
        find.byType(CustomScrollView),
        const Offset(0, -300),
      );
      check(valueText).findsOne();

      // 新しいデザイン要素の確認
      check(find.text('データ一覧')).findsOne();
    });

    testWidgets('棒グラフが正しく表示されること', (tester) async {
      container.read(chartProvider.notifier).updateChartType(ChartType.bar);

      await tester.pumpWidget(createWidgetUnderTest(container));
      await tester.pumpAndSettle();

      check(find.byType(BarChart)).findsOne();
      check(find.text('Item2')).findsAny();

      final valueText = find.text('20.0');
      await tester.dragUntilVisible(
        valueText,
        find.byType(CustomScrollView),
        const Offset(0, -300),
      );
      check(valueText).findsOne();
    });

    testWidgets('円グラフが正しく表示され、カラーのループが動作すること', (tester) async {
      container.read(chartProvider.notifier).updateChartType(ChartType.pie);
      // カラー数(6)を超える項目を追加してループを発生させる
      for (var i = 0; i < 5; i++) {
        container.read(chartProvider.notifier).addItem();
      }

      await tester.pumpWidget(createWidgetUnderTest(container));
      await tester.pumpAndSettle();

      check(find.byType(PieChart)).findsOne();
      final pieChart = tester.widget<PieChart>(find.byType(PieChart));
      // 0番目と6番目の色が同じであることを確認 (moduloの検証)
      check(pieChart.data.sections[0].color)
          .equals(pieChart.data.sections[6].color);
    });

    testWidgets('データが空の場合にメッセージが表示されること', (tester) async {
      // 項目をすべて削除
      container.read(chartProvider.notifier).reset();

      await tester.pumpWidget(createWidgetUnderTest(container));
      await tester.pumpAndSettle();

      check(find.text('データがありません。まず項目を追加してください。')).findsOne();
      check(find.byType(LineChart)).findsNothing();
    });

    testWidgets('LineChartのX軸タイトル: 整数以外、間引き、範囲外の検証', (tester) async {
      container.read(chartProvider.notifier).updateChartType(ChartType.line);
      await tester.pumpWidget(createWidgetUnderTest(container));
      await tester.pumpAndSettle();

      final lineChart = tester.widget<LineChart>(find.byType(LineChart));
      final titlesData = lineChart.data.titlesData.bottomTitles.sideTitles;
      final mockMeta = MockTitleMeta();

      // 1. 整数以外は SizedBox.shrink
      check(titlesData.getTitlesWidget(0.5, mockMeta)).isA<SizedBox>();

      // 2. 正常なインデックス
      final valid = titlesData.getTitlesWidget(0, mockMeta);
      check(valid).isA<SideTitleWidget>();
      check(((valid as SideTitleWidget).child as Text).data).equals('Item1');

      // 3. 範囲外
      check(titlesData.getTitlesWidget(-1, mockMeta)).isA<SizedBox>();
      check(titlesData.getTitlesWidget(100, mockMeta)).isA<SizedBox>();

      // 4. 間引きの検証 (項目を11個にして interval=2 にする)
      for (var i = 0; i < 9; i++) {
        container.read(chartProvider.notifier).addItem();
      }
      await tester.pumpAndSettle();

      final lineChart2 = tester.widget<LineChart>(find.byType(LineChart));
      final titlesData2 = lineChart2.data.titlesData.bottomTitles.sideTitles;

      // index 1 は間引かれる (1 % 2 != 0)
      check(titlesData2.getTitlesWidget(1, mockMeta)).isA<SizedBox>();
    });

    testWidgets('BarChartのX軸タイトル: 整数以外、間引き、範囲外の検証', (tester) async {
      container.read(chartProvider.notifier).updateChartType(ChartType.bar);
      await tester.pumpWidget(createWidgetUnderTest(container));
      await tester.pumpAndSettle();

      final barChart = tester.widget<BarChart>(find.byType(BarChart));
      final titlesData = barChart.data.titlesData.bottomTitles.sideTitles;
      final mockMeta = MockTitleMeta();

      // 1. 整数以外
      check(titlesData.getTitlesWidget(0.1, mockMeta)).isA<SizedBox>();

      // 2. 正常
      final valid = titlesData.getTitlesWidget(0, mockMeta);
      check(valid).isA<SideTitleWidget>();

      // 3. 範囲外
      check(titlesData.getTitlesWidget(99, mockMeta)).isA<SizedBox>();

      // 4. 間引き (21個にして interval=5 にする)
      for (var i = 0; i < 19; i++) {
        container.read(chartProvider.notifier).addItem();
      }
      await tester.pumpAndSettle();

      final barChart2 = tester.widget<BarChart>(find.byType(BarChart));
      final titlesData2 = barChart2.data.titlesData.bottomTitles.sideTitles;

      // index 1 は間引かれる (1 % 5 != 0)
      check(titlesData2.getTitlesWidget(1, mockMeta)).isA<SizedBox>();
    });

    testWidgets('左軸(Y軸)のラベルが正しくレンダリングされること', (tester) async {
      await tester.pumpWidget(createWidgetUnderTest(container));
      await tester.pumpAndSettle();

      final lineChart = tester.widget<LineChart>(find.byType(LineChart));
      final leftTitles = lineChart.data.titlesData.leftTitles.sideTitles;

      final widget = leftTitles.getTitlesWidget(10, MockTitleMeta());
      check(widget).isA<Text>();
      check((widget as Text).data).equals('10');
    });
  });
}
