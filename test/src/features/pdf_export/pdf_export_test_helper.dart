import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../core/widgets/widgets_test_helper.dart';

/// PdfExportScreen 系 Widget テストで共有する固定ビューポートを設定する
void setFixedPdfExportViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

/// PdfExportScreen 用の [MockAppLocalizations] を生成して主要キーをスタブ化する
MockAppLocalizations createMockPdfExportL10n() {
  final mockL10n = MockAppLocalizations();

  when(() => mockL10n.pdfExportTitle).thenReturn('レポート出力・プレビュー');
  when(() => mockL10n.pdfExportSourceMemos).thenReturn('メモ一覧');
  when(() => mockL10n.pdfExportSourceSales).thenReturn('売上集計');
  when(() => mockL10n.pdfExportMemoAllScope).thenReturn('すべてのメモ');
  when(() => mockL10n.pdfExportMemoAllToggle).thenReturn('絞り込みを解除して全件出力');
  when(() => mockL10n.salesChartPeriod7Days).thenReturn('7日間');
  when(() => mockL10n.salesChartPeriod14Days).thenReturn('14日間');
  when(() => mockL10n.pdfExportCsvBomLabel)
      .thenReturn('UTF-8 (BOM付き / Excel向け)');
  when(() => mockL10n.pdfExportCsvBomDescription)
      .thenReturn('ONにするとExcelで開いた際の日本語文字化けを防げます');
  when(() => mockL10n.pdfExportGenerating).thenReturn('日本語PDFプレビューを生成中...');
  when(() => mockL10n.pdfExportPinchHint).thenReturn('ピンチ操作で拡大・スクロールできます');
  when(() => mockL10n.pdfExportEmptyPreview).thenReturn('プレビューできるページがありません');
  when(() => mockL10n.pdfExportGenerateFailed).thenReturn('PDFプレビューの生成に失敗しました');
  when(() => mockL10n.retry).thenReturn('再試行');
  when(() => mockL10n.close).thenReturn('閉じる');
  when(() => mockL10n.pdfExportPrintButton).thenReturn('印刷');
  when(() => mockL10n.pdfExportSharePdfButton).thenReturn('PDF共有');
  when(() => mockL10n.pdfExportShareCsvButton).thenReturn('CSV共有');
  when(() => mockL10n.pdfExportPrintCompleted).thenReturn('印刷処理が完了しました');
  when(() => mockL10n.pdfExportPrintCancelled).thenReturn('印刷がキャンセルされました');
  when(() => mockL10n.shareSuccess).thenReturn('共有が完了しました');
  when(() => mockL10n.shareDismissed).thenReturn('共有がキャンセルされました');
  when(() => mockL10n.shareUnavailable).thenReturn('共有機能を利用できません');
  when(() => mockL10n.errorUnknown)
      .thenReturn('エラーが発生しました。アプリの再起動や、時間をおいての実行をお試しください。');
  when(() => mockL10n.pdfExportPageCount(any()))
      .thenAnswer((inv) => '全 ${inv.positionalArguments[0]} ページ');
  when(() => mockL10n.pdfExportFormattedCount(any()))
      .thenAnswer((inv) => '${inv.positionalArguments[0]}件');

  return mockL10n;
}

/// [MockAppLocalizations] を含むテスト用ローカライズデリゲート一覧を返す
List<LocalizationsDelegate<dynamic>> buildPdfExportTestLocalizations(
  MockAppLocalizations mockL10n,
) {
  return [
    MockLocalizationsDelegate(mockL10n),
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];
}
