import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:checks/checks.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/pdf_export/application/pdf_export_service.dart';
import 'package:flutter_sample/src/features/pdf_export/data/csv_report_generator.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_printing_client.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_report_generator.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_labels.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:flutter_sample/src/features/share/application/share_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pdf/pdf.dart';
import 'package:share_plus/share_plus.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MockPdfReportGenerator extends Mock implements PdfReportGenerator;

class MockCsvReportGenerator extends Mock implements CsvReportGenerator;

class MockPdfPrintingClient extends Mock implements PdfPrintingClient;

class MockShareService extends Mock implements ShareService;

String _formatCount(int count) => '$count件';

void main() {
  const memoLabels = MemoReportLabels(
    reportTitle: 'メモ一覧レポート',
    appName: 'Sample',
    generatedAtLabel: '出力日時',
    scopeLabel: '対象範囲',
    scopeFiltered: '絞り込み',
    scopeAll: '全件',
    totalCountLabel: '総件数',
    unsyncedCountLabel: '未同期',
    reminderCountLabel: 'リマインダー',
    categorySummaryLabel: 'カテゴリ別',
    emptyMessage: '空です',
    pageLabel: 'ページ',
    columnNo: 'No.',
    columnTitle: 'タイトル',
    columnCategory: 'カテゴリ',
    columnContent: '内容',
    columnUpdatedAt: '更新日時',
    columnReminder: 'リマインダー',
    columnSyncStatus: '同期状態',
    categoryNone: '未設定',
    categoryWork: '仕事',
    categoryPersonal: 'プライベート',
    categoryIdea: 'アイデア',
    syncedLabel: '同期済み',
    unsyncedLabel: '未同期',
    reminderNone: '-',
    formatCount: _formatCount,
  );

  const salesLabels = SalesReportLabels(
    reportTitle: '売上集計レポート',
    appName: 'Sample',
    generatedAtLabel: '出力日時',
    periodLabel: '集計期間',
    period7Days: '7日間',
    period14Days: '14日間',
    totalSalesLabel: '合計売上',
    dailyAverageLabel: '日別平均',
    maxSalesLabel: '最高売上',
    emptyMessage: '空です',
    pageLabel: 'ページ',
    columnNo: 'No.',
    columnDate: '日付',
    columnAmount: '売上金額',
    columnDiffFromAverage: '平均との差額',
  );

  late MockPdfReportGenerator mockPdfGenerator;
  late MockCsvReportGenerator mockCsvGenerator;
  late MockPdfPrintingClient mockPrintingClient;
  late MockShareService mockShareService;
  late Talker talker;
  late PdfExportService service;
  late int suppressionCalls;
  final fixedClockTime = DateTime(2026, 12, 5, 14, 30);

  Future<T> testRunner<T>(
    Future<T> Function() action, {
    bool Function(T result)? isSuccess,
  }) {
    suppressionCalls++;
    return action();
  }

  setUpAll(() {
    registerFallbackValue(memoLabels);
    registerFallbackValue(salesLabels);
    registerFallbackValue(PdfPageFormat.a4);
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    mockPdfGenerator = MockPdfReportGenerator();
    mockCsvGenerator = MockCsvReportGenerator();
    mockPrintingClient = MockPdfPrintingClient();
    mockShareService = MockShareService();
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    suppressionCalls = 0;

    service = PdfExportService(
      pdfGenerator: mockPdfGenerator,
      csvGenerator: mockCsvGenerator,
      printingClient: mockPrintingClient,
      shareService: mockShareService,
      lockSuppressionRunner: testRunner,
      clock: () => fixedClockTime,
      logger: talker,
    );
  });

  group('PdfExportService', () {
    test('buildMemoPreview がPDF生成とラスタライズを実行してプレビューデータを返すこと', () async {
      final pdfBytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D]);
      final pagePng = Uint8List.fromList([1, 2, 3]);
      final memos = [
        MemoModel(
          id: '1',
          userId: 'u1',
          title: 'メモ',
          content: '内容',
          createdAt: fixedClockTime,
          updatedAt: fixedClockTime,
        ),
      ];

      when(
        () => mockPdfGenerator.generateMemoReport(
          memos: any(named: 'memos'),
          generatedAt: any(named: 'generatedAt'),
          labels: any(named: 'labels'),
          isFiltered: any(named: 'isFiltered'),
        ),
      ).thenAnswer((_) async => pdfBytes);
      when(() => mockPrintingClient.rasterPdf(pdfBytes))
          .thenAnswer((_) => Stream.value(pagePng));

      final result = await service.buildMemoPreview(
        memos: memos,
        labels: memoLabels,
        isFiltered: true,
      );

      check(result.source).equals(ReportSource.memos);
      check(result.pdfBytes).deepEquals(pdfBytes);
      check(result.pageImages.length).equals(1);
      check(result.fileBaseName).equals('memos_report_20261205_1430');
      check(result.recordCount).equals(1);
      check(result.generatedAt).equals(fixedClockTime);
    });

    test('buildSalesPreview が売上PDF生成とラスタライズを実行すること', () async {
      final pdfBytes = Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D]);
      final pagePng = Uint8List.fromList([4, 5, 6]);

      when(
        () => mockPdfGenerator.generateSalesReport(
          entries: any(named: 'entries'),
          totalSales: any(named: 'totalSales'),
          dailyAverage: any(named: 'dailyAverage'),
          periodDisplayLabel: any(named: 'periodDisplayLabel'),
          generatedAt: any(named: 'generatedAt'),
          labels: any(named: 'labels'),
        ),
      ).thenAnswer((_) async => pdfBytes);
      when(() => mockPrintingClient.rasterPdf(pdfBytes))
          .thenAnswer((_) => Stream.value(pagePng));

      final result = await service.buildSalesPreview(
        entries: const [(date: '9/12', amount: 12500)],
        totalSales: 12500,
        dailyAverage: 12500,
        periodKey: '7days',
        periodDisplayLabel: '7日間',
        labels: salesLabels,
      );

      check(result.source).equals(ReportSource.sales);
      check(result.fileBaseName).equals('sales_report_7days_20261205_1430');
      check(result.recordCount).equals(1);
    });

    test('printPdf が誤ロック抑止ランナー経由で印刷ダイアログを起動し完了・キャンセルを返すこと', () async {
      final pdfBytes = Uint8List.fromList([1, 2, 3]);
      when(
        () => mockPrintingClient.layoutPdf(
          onLayout: any(named: 'onLayout'),
          name: any(named: 'name'),
        ),
      ).thenAnswer((invocation) async {
        final onLayout =
            invocation.namedArguments[#onLayout]
                as FutureOr<Uint8List> Function(PdfPageFormat);
        final bytes = await onLayout(PdfPageFormat.a4);
        check(bytes).deepEquals(pdfBytes);
        return true;
      });

      final printed = await service.printPdf(
        pdfBytes: pdfBytes,
        fileBaseName: 'memos_report',
      );
      check(printed).isTrue();
      check(suppressionCalls).equals(1);

      when(
        () => mockPrintingClient.layoutPdf(
          onLayout: any(named: 'onLayout'),
          name: any(named: 'name'),
        ),
      ).thenAnswer((_) async => false);

      final cancelled = await service.printPdf(
        pdfBytes: pdfBytes,
        fileBaseName: 'memos_report',
      );
      check(cancelled).isFalse();
      check(suppressionCalls).equals(2);
    });

    test(
      'sharePdf が application/pdf と sharePositionOrigin を渡して共有すること',
      () async {
        final pdfBytes = Uint8List.fromList([1, 2, 3]);
        const origin = Rect.fromLTWH(10, 20, 30, 40);
        when(
          () => mockShareService.shareXFiles(
            files: any(named: 'files'),
            subject: any(named: 'subject'),
            sharePositionOrigin: any(named: 'sharePositionOrigin'),
            fileNameOverrides: any(named: 'fileNameOverrides'),
          ),
        ).thenAnswer(
          (_) async => const ShareResult('ok', ShareResultStatus.success),
        );

        final result = await service.sharePdf(
          pdfBytes: pdfBytes,
          fileBaseName: 'report_test',
          sharePositionOrigin: origin,
        );

        check(result.status).equals(ShareResultStatus.success);
        final captured = verify(
          () => mockShareService.shareXFiles(
            files: captureAny(named: 'files'),
            subject: captureAny(named: 'subject'),
            sharePositionOrigin: captureAny(named: 'sharePositionOrigin'),
            fileNameOverrides: captureAny(named: 'fileNameOverrides'),
          ),
        ).captured;
        final files = captured[0] as List<XFile>;
        check(files.single.mimeType).equals('application/pdf');
        check(await files.single.readAsBytes()).deepEquals(pdfBytes);
        check(captured[1]).equals('report_test.pdf');
        check(captured[2]).equals(origin);
        check(captured[3] as List<String>?)
            .isNotNull()
            .deepEquals(['report_test.pdf']);
      },
    );

    test(
      'shareMemoCsv と shareSalesCsv が BOM 設定を反映して text/csv で共有すること',
      () async {
        when(
          () => mockCsvGenerator.generateMemoCsvString(
            memos: any(named: 'memos'),
            labels: any(named: 'labels'),
          ),
        ).thenReturn('No.,タイトル\r\n1,メモ');
        when(
          () => mockCsvGenerator.generateSalesCsvString(
            entries: any(named: 'entries'),
            dailyAverage: any(named: 'dailyAverage'),
            labels: any(named: 'labels'),
          ),
        ).thenReturn('No.,日付\r\n1,9/12');
        when(
          () => mockCsvGenerator.encodeCsvBytes(
            any(),
            includeBom: any(named: 'includeBom'),
          ),
        ).thenReturn(Uint8List.fromList([0xEF, 0xBB, 0xBF, 65]));
        when(
          () => mockShareService.shareXFiles(
            files: any(named: 'files'),
            subject: any(named: 'subject'),
            sharePositionOrigin: any(named: 'sharePositionOrigin'),
            fileNameOverrides: any(named: 'fileNameOverrides'),
          ),
        ).thenAnswer(
          (_) async => const ShareResult('ok', ShareResultStatus.success),
        );

        final memoRes = await service.shareMemoCsv(
          memos: const [],
          labels: memoLabels,
          fileBaseName: 'memo_csv',
          includeBom: true,
        );
        check(memoRes.status).equals(ShareResultStatus.success);

        final salesRes = await service.shareSalesCsv(
          entries: const [],
          dailyAverage: 0,
          labels: salesLabels,
          fileBaseName: 'sales_csv',
          includeBom: false,
        );
        check(salesRes.status).equals(ShareResultStatus.success);

        verify(() => mockCsvGenerator.encodeCsvBytes(any(), includeBom: true))
            .called(1);
        verify(() => mockCsvGenerator.encodeCsvBytes(any(), includeBom: false))
            .called(1);
      },
    );

    test('pdfExportServiceProvider からインスタンスを取得できること', () {
      final container = ProviderContainer(
        overrides: [
          loggerProvider.overrideWithValue(talker),
          clockProvider.overrideWithValue(() => fixedClockTime),
        ],
      );
      addTearDown(container.dispose);

      check(container.read(pdfExportServiceProvider)).isA<PdfExportService>();
    });
  });
}
