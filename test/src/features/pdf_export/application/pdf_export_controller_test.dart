import 'dart:async';
import 'dart:typed_data';
import 'dart:ui';

import 'package:checks/checks.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/chart/presentation/controllers/sales_chart_controller.dart';
import 'package:flutter_sample/src/features/chart/presentation/controllers/sales_chart_state.dart';
import 'package:flutter_sample/src/features/memos/application/memo_notifier.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/pdf_export/application/pdf_export_controller.dart';
import 'package:flutter_sample/src/features/pdf_export/application/pdf_export_service.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_labels.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_preview_data.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:share_plus/share_plus.dart';

class MockMemoRepository extends Mock implements MemoRepository;

class MockPdfExportService extends Mock implements PdfExportService;

class _FakeMemoNotifier extends MemoNotifier {
  new(this._stream);
  final Stream<List<MemoModel>> _stream;

  @override
  Stream<List<MemoModel>> build() => _stream;
}

String _formatCount(int count) => '$count件';

void main() {
  late MockMemoRepository mockMemoRepository;
  late MockPdfExportService mockExportService;

  const sampleLabels = MemoReportLabels(
    reportTitle: 't',
    appName: 'a',
    generatedAtLabel: 'g',
    scopeLabel: 's',
    scopeFiltered: 'f',
    scopeAll: 'all',
    totalCountLabel: 'tc',
    unsyncedCountLabel: 'uc',
    reminderCountLabel: 'rc',
    categorySummaryLabel: 'cs',
    emptyMessage: 'e',
    pageLabel: 'p',
    columnNo: 'n',
    columnTitle: 't',
    columnCategory: 'c',
    columnContent: 'ct',
    columnUpdatedAt: 'u',
    columnReminder: 'r',
    columnSyncStatus: 'ss',
    categoryNone: 'cn',
    categoryWork: 'cw',
    categoryPersonal: 'cp',
    categoryIdea: 'ci',
    syncedLabel: 'sy',
    unsyncedLabel: 'un',
    reminderNone: 'rn',
    formatCount: _formatCount,
  );

  const sampleSalesLabels = SalesReportLabels(
    reportTitle: 't',
    appName: 'a',
    generatedAtLabel: 'g',
    periodLabel: 'p',
    period7Days: '7',
    period14Days: '14',
    totalSalesLabel: 'ts',
    dailyAverageLabel: 'da',
    maxSalesLabel: 'ms',
    emptyMessage: 'e',
    pageLabel: 'p',
    columnNo: 'n',
    columnDate: 'd',
    columnAmount: 'am',
    columnDiffFromAverage: 'df',
  );

  setUpAll(() {
    registerFallbackValue(sampleLabels);
    registerFallbackValue(sampleSalesLabels);
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    mockMemoRepository = MockMemoRepository();
    mockExportService = MockPdfExportService();
  });

  ReportPreviewData makePreview(ReportSource source, int count) {
    return ReportPreviewData(
      source: source,
      pdfBytes: Uint8List.fromList([0x25, 0x50, 0x44, 0x46, 0x2D]),
      pageImages: [
        Uint8List.fromList([1, 2, 3]),
      ],
      fileBaseName: '${source.name}_report',
      recordCount: count,
      generatedAt: DateTime(2026, 12, 5),
    );
  }

  Future<AsyncValue<ReportPreviewData>> waitForCompletion(
    ProviderContainer container,
    ReportSource initialSource,
  ) async {
    final provider = pdfExportControllerProvider(
      initialSource: initialSource,
      languageCode: 'ja',
    );
    final current = container.read(provider);
    if (current is AsyncData<ReportPreviewData> ||
        current is AsyncError<ReportPreviewData>) {
      return current;
    }
    final completer = Completer<AsyncValue<ReportPreviewData>>();
    final sub = container.listen(provider, (_, next) {
      if ((next is AsyncData<ReportPreviewData> ||
              next is AsyncError<ReportPreviewData>) &&
          !completer.isCompleted) {
        completer.complete(next);
      }
    });
    try {
      return await completer.future;
    } finally {
      sub.close();
    }
  }

  group('allExportMemosProvider', () {
    test('未ログイン（userId == null）時は空リストを返すこと', () async {
      final container = ProviderContainer(
        overrides: [currentUserIdProvider.overrideWithValue(null)],
      );
      addTearDown(container.dispose);

      final completer = Completer<List<MemoModel>>();
      final sub = container.listen(allExportMemosProvider, (_, next) {
        if (next case AsyncData(:final value) when !completer.isCompleted) {
          completer.complete(value);
        }
      }, fireImmediately: true);
      addTearDown(sub.close);

      check(await completer.future).isEmpty();
    });

    test('ログイン中は watchAllMemos を現在のソート順で並び替えて返すこと', () async {
      final memos = [
        MemoModel(
          id: '1',
          userId: 'u1',
          title: 'A',
          content: 'a',
          createdAt: DateTime(2026, 12),
          updatedAt: DateTime(2026, 12),
        ),
        MemoModel(
          id: '2',
          userId: 'u1',
          title: 'B',
          content: 'b',
          createdAt: DateTime(2026, 12, 2),
          updatedAt: DateTime(2026, 12, 2),
        ),
      ];
      when(() => mockMemoRepository.watchAllMemos('u1'))
          .thenAnswer((_) => Stream.value(memos));

      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          memoRepositoryProvider.overrideWithValue(mockMemoRepository),
        ],
      );
      addTearDown(container.dispose);

      final completer = Completer<List<MemoModel>>();
      final sub = container.listen(allExportMemosProvider, (_, next) {
        if (next case AsyncData(:final value) when !completer.isCompleted) {
          completer.complete(value);
        }
      }, fireImmediately: true);
      addTearDown(sub.close);

      final result = await completer.future;
      check(result.map((m) => m.id).toList()).deepEquals(['2', '1']);
    });
  });

  group('PdfExportController', () {
    test('メモ/売上の切替、全件トグル、BOM切替、印刷・PDF共有・CSV共有が動作すること', () async {
      final filteredMemos = [
        MemoModel(
          id: 'm1',
          userId: 'u1',
          title: 'メモ1',
          content: '本文1',
          createdAt: DateTime(2026, 12),
          updatedAt: DateTime(2026, 12),
        ),
      ];
      final allMemos = [
        ...filteredMemos,
        MemoModel(
          id: 'm2',
          userId: 'u1',
          title: 'メモ2',
          content: '本文2',
          createdAt: DateTime(2026, 12, 2),
          updatedAt: DateTime(2026, 12, 2),
        ),
      ];
      when(() => mockMemoRepository.watchAllMemos('u1'))
          .thenAnswer((_) => Stream.value(allMemos));
      when(
        () => mockExportService.buildMemoPreview(
          memos: any(named: 'memos'),
          labels: any(named: 'labels'),
          isFiltered: any(named: 'isFiltered'),
        ),
      ).thenAnswer((inv) async {
        final targetMemos = inv.namedArguments[#memos] as List<MemoModel>;
        return makePreview(ReportSource.memos, targetMemos.length);
      });
      when(
        () => mockExportService.buildSalesPreview(
          entries: any(named: 'entries'),
          totalSales: any(named: 'totalSales'),
          dailyAverage: any(named: 'dailyAverage'),
          periodKey: any(named: 'periodKey'),
          periodDisplayLabel: any(named: 'periodDisplayLabel'),
          labels: any(named: 'labels'),
        ),
      ).thenAnswer((_) async => makePreview(ReportSource.sales, 14));
      when(
        () => mockExportService.printPdf(
          pdfBytes: any(named: 'pdfBytes'),
          fileBaseName: any(named: 'fileBaseName'),
        ),
      ).thenAnswer((_) async => true);
      when(
        () => mockExportService.sharePdf(
          pdfBytes: any(named: 'pdfBytes'),
          fileBaseName: any(named: 'fileBaseName'),
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
        ),
      ).thenAnswer(
        (_) async => const ShareResult('ok', ShareResultStatus.success),
      );
      when(
        () => mockExportService.shareMemoCsv(
          memos: any(named: 'memos'),
          labels: any(named: 'labels'),
          fileBaseName: any(named: 'fileBaseName'),
          includeBom: any(named: 'includeBom'),
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
        ),
      ).thenAnswer(
        (_) async => const ShareResult('ok', ShareResultStatus.success),
      );
      when(
        () => mockExportService.shareSalesCsv(
          entries: any(named: 'entries'),
          dailyAverage: any(named: 'dailyAverage'),
          labels: any(named: 'labels'),
          fileBaseName: any(named: 'fileBaseName'),
          includeBom: any(named: 'includeBom'),
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
        ),
      ).thenAnswer(
        (_) async => const ShareResult('ok', ShareResultStatus.success),
      );

      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          memoRepositoryProvider.overrideWithValue(mockMemoRepository),
          memoProvider.overrideWith(
            () => _FakeMemoNotifier(Stream.value(filteredMemos)),
          ),
          pdfExportServiceProvider.overrideWithValue(mockExportService),
        ],
      );
      addTearDown(container.dispose);

      final provider = pdfExportControllerProvider(
        initialSource: ReportSource.memos,
        languageCode: 'ja',
      );
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);

      final memoPreviewState = await waitForCompletion(
        container,
        ReportSource.memos,
      );
      check(memoPreviewState.value?.source).equals(ReportSource.memos);
      check(memoPreviewState.value?.recordCount).equals(1);

      // メモの印刷・PDF共有・CSV共有
      final notifier = container.read(provider.notifier);
      check(await notifier.printReport()).isTrue();
      check((await notifier.sharePdf()).status)
          .equals(ShareResultStatus.success);
      check(
        (await notifier.shareCsv(
          sharePositionOrigin: const Rect.fromLTWH(0, 0, 10, 10),
        )).status,
      ).equals(ShareResultStatus.success);

      // 全件トグルを検証（絞り込み 1件 -> 全件 2件）
      clearInteractions(mockExportService);
      container
          .read(pdfExportConfigProvider(ReportSource.memos).notifier)
          .setIncludeAllMemos(includeAllMemos: true);
      final allMemosState = await waitForCompletion(
        container,
        ReportSource.memos,
      );
      check(allMemosState.value?.source).equals(ReportSource.memos);
      check(allMemosState.value?.recordCount).equals(2);
      final allMemosVerify = verify(
        () => mockExportService.buildMemoPreview(
          memos: captureAny(named: 'memos'),
          labels: any(named: 'labels'),
          isFiltered: false,
        ),
      )..called(1);
      check(allMemosVerify.captured.single as List<MemoModel>).length.equals(2);

      // BOM OFF だけでは PDF が再生成されず、CSV 共有にだけ反映されることを検証
      clearInteractions(mockExportService);
      container
          .read(pdfExportConfigProvider(ReportSource.memos).notifier)
          .setIncludeCsvBom(includeCsvBom: false);
      await pumpEventQueue();
      verifyNever(
        () => mockExportService.buildMemoPreview(
          memos: any(named: 'memos'),
          labels: any(named: 'labels'),
          isFiltered: any(named: 'isFiltered'),
        ),
      );
      check((await notifier.shareCsv()).status)
          .equals(ShareResultStatus.success);
      final shareMemoVerify = verify(
        () => mockExportService.shareMemoCsv(
          memos: captureAny(named: 'memos'),
          labels: any(named: 'labels'),
          fileBaseName: any(named: 'fileBaseName'),
          includeBom: false,
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
        ),
      )..called(1);
      check(shareMemoVerify.captured.single as List<MemoModel>).length
          .equals(2);

      // 売上ソース（14日間）へ切り替え
      container
          .read(salesChartControllerProvider.notifier)
          .switchPeriod(SalesPeriod.days14);
      container
          .read(pdfExportConfigProvider(ReportSource.memos).notifier)
          .setSource(ReportSource.sales);

      final salesState = await waitForCompletion(container, ReportSource.memos);
      check(salesState.value?.source).equals(ReportSource.sales);
      check((await notifier.shareCsv()).status)
          .equals(ShareResultStatus.success);

      verify(
        () => mockExportService.shareSalesCsv(
          entries: any(named: 'entries'),
          dailyAverage: any(named: 'dailyAverage'),
          labels: any(named: 'labels'),
          fileBaseName: any(named: 'fileBaseName'),
          includeBom: false,
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
        ),
      ).called(1);
    });

    test('切替前の遅いビルド完了で _latestMemos が古いメモ一覧に上書きされないこと', () async {
      final staleMemos = [
        MemoModel(
          id: 'stale',
          userId: 'u1',
          title: '古いメモ',
          content: '古い本文',
          createdAt: DateTime(2026, 12),
          updatedAt: DateTime(2026, 12),
        ),
      ];
      final latestMemos = [
        ...staleMemos,
        MemoModel(
          id: 'latest',
          userId: 'u1',
          title: '最新全件メモ',
          content: '最新本文',
          createdAt: DateTime(2026, 12, 2),
          updatedAt: DateTime(2026, 12, 2),
        ),
      ];
      final staleCompleter = Completer<ReportPreviewData>();
      var callCount = 0;

      when(() => mockMemoRepository.watchAllMemos('u1'))
          .thenAnswer((_) => Stream.value(latestMemos));
      when(
        () => mockExportService.buildMemoPreview(
          memos: any(named: 'memos'),
          labels: any(named: 'labels'),
          isFiltered: any(named: 'isFiltered'),
        ),
      ).thenAnswer((_) {
        callCount++;
        if (callCount == 1) {
          return staleCompleter.future;
        }
        return Future.value(makePreview(ReportSource.memos, 2));
      });
      when(
        () => mockExportService.shareMemoCsv(
          memos: any(named: 'memos'),
          labels: any(named: 'labels'),
          fileBaseName: any(named: 'fileBaseName'),
          includeBom: any(named: 'includeBom'),
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
        ),
      ).thenAnswer(
        (_) async => const ShareResult('ok', ShareResultStatus.success),
      );

      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('u1'),
          memoRepositoryProvider.overrideWithValue(mockMemoRepository),
          memoProvider.overrideWith(
            () => _FakeMemoNotifier(Stream.value(staleMemos)),
          ),
          pdfExportServiceProvider.overrideWithValue(mockExportService),
        ],
      );
      addTearDown(container.dispose);

      final provider = pdfExportControllerProvider(
        initialSource: ReportSource.memos,
        languageCode: 'ja',
      );
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);

      await pumpEventQueue();

      // 1回目のプレビュー生成待機中に全件モードへ切り替え
      container
          .read(pdfExportConfigProvider(ReportSource.memos).notifier)
          .setIncludeAllMemos(includeAllMemos: true);
      final currentState = await waitForCompletion(
        container,
        ReportSource.memos,
      );
      check(currentState.value?.recordCount).equals(2);

      // 先発（古い世代）が遅れて完了しても _latestMemos を上書きしないこと
      staleCompleter.complete(makePreview(ReportSource.memos, 1));
      await pumpEventQueue();

      final result = await container.read(provider.notifier).shareCsv();
      check(result.status).equals(ShareResultStatus.success);
      final latestShareVerify = verify(
        () => mockExportService.shareMemoCsv(
          memos: captureAny(named: 'memos'),
          labels: any(named: 'labels'),
          fileBaseName: any(named: 'fileBaseName'),
          includeBom: any(named: 'includeBom'),
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
        ),
      )..called(1);
      check(latestShareVerify.captured.single as List<MemoModel>).length
          .equals(2);
    });

    test('プレビュー未完了時やエラー時に安全にフォールバックしデッドロックしないこと', () async {
      final controller = StreamController<List<MemoModel>>();
      addTearDown(controller.close);

      final container = ProviderContainer(
        overrides: [
          memoProvider.overrideWith(() => _FakeMemoNotifier(controller.stream)),
          pdfExportServiceProvider.overrideWithValue(mockExportService),
        ],
      );
      addTearDown(container.dispose);

      final provider = pdfExportControllerProvider(
        initialSource: ReportSource.memos,
        languageCode: 'ja',
      );
      final sub = container.listen(provider, (_, _) {});
      addTearDown(sub.close);

      // ローディング中はアクションが安全にスキップされること
      final notifier = container.read(provider.notifier);
      check(await notifier.printReport()).isFalse();
      check((await notifier.sharePdf()).status)
          .equals(ShareResultStatus.unavailable);
      check((await notifier.shareCsv()).status)
          .equals(ShareResultStatus.unavailable);

      // エラーを流した際に .future を使わず AsyncError 到達を確認
      controller.addError(StateError('DB stream failed'));
      final errorState = await waitForCompletion(container, ReportSource.memos);
      check(errorState).isA<AsyncError<ReportPreviewData>>();
    });
  });
}
