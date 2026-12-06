import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter/services.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_sample/src/app/router/app_router.dart';
import 'package:flutter_sample/src/core/utils/connectivity_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/memos/application/memo_filter_notifier.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_filter_state.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/pdf_export/application/pdf_export_controller.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_font_loader.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_printing_client.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_labels.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_preview_data.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:flutter_sample/src/features/pdf_export/presentation/pdf_export_screen.dart';
import 'package:flutter_sample/src/features/share/application/share_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pdf/pdf.dart';
import 'package:share_plus/share_plus.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../../core/widgets/widgets_test_helper.dart';
import '../pdf_export_test_helper.dart';

class MockPdfPrintingClient extends Mock implements PdfPrintingClient;

class MockShareService extends Mock implements ShareService;

class MockMemoRepository extends Mock implements MemoRepository;

class _TestMemoFilterNotifier extends MemoFilterNotifier {
  new(this._initialState);
  final MemoFilterState _initialState;

  @override
  MemoFilterState build() => _initialState;
}

class _StubPdfExportController extends PdfExportController {
  new(this._buildFn);
  final Future<ReportPreviewData> Function() _buildFn;

  @override
  Future<ReportPreviewData> build({
    required ReportSource initialSource,
    required String languageCode,
  }) => _buildFn();
}

const _samplePngBase64 =
    'iVBORw0KGgoAAAANSUhEUgAAAIwAAADGCAYAAAAAA2g0AAABqElEQVR42u3aoQ2AMBRF0U6H'
    'ZfBqBqjAVnSBVuJIKnmcm7wFyAkIfpnSRsUjEDACRsAIGAEjASNgBIyAETAC5qXzuC1owBgw'
    'BowBY8AAAwwwBowBY8AYMAYMMMD4+Sh/qwWMgBEwAkYCRsAIGAEjYJ76sKQBY8AYMAaMAQMM'
    'MMAYMAaMAWPAGDDAAAOMAWPAGDAGjAEDDDBONOWmV8AIGAEjASNgBIyAETACRgJGwAgY5YCp'
    'V7OgecPIJ0nACBgBIwEjYASMgBEwAkYCRsAIGAGjv4NxQ+IeRgJGwAgYASNgJGAEjIARMAJG'
    'wEjACBgBoyQwbkjcw0jACBgBI2AEjASMgBEwAkbACBgJGAEjYJQExg2JexgJGAEjYASMgJGA'
    'ETACRsAIGAEjASNgBIySwLghcQ8jASNgBIyAETASMAJGwAgYASNgJGAEjIARMAJGwEjACBgB'
    'I2AEjIDxCASMgBEwAkbASMAIGAEjYASMgJGAETACRsAIGAEjASNgBIyAETASMAJGwAgYASNg'
    'JGAEjIARMAJGwEjACBgBI2AEjICRgBEwAkafagE70kGcCfOGPwAAAABJRU5ErkJggg==';

void main() {
  late MockPdfPrintingClient mockPrintingClient;
  late MockShareService mockShareService;
  late MockMemoRepository mockMemoRepository;
  late MockAppLocalizations mockL10n;
  late Talker talker;
  late PdfFontLoader fontLoader;
  late Uint8List samplePngBytes;

  setUpAll(() {
    registerFallbackValue(PdfPageFormat.a4);
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(<XFile>[]);
    samplePngBytes = base64Decode(_samplePngBase64);
  });

  setUp(() {
    mockPrintingClient = MockPdfPrintingClient();
    mockShareService = MockShareService();
    mockMemoRepository = MockMemoRepository();
    mockL10n = createMockPdfExportL10n();
    talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
    final fontBytes = File('assets/fonts/NotoSansJP-Regular.ttf')
        .readAsBytesSync();
    fontLoader = PdfFontLoader(
      loadAsset: (_) async => ByteData.sublistView(fontBytes),
    );

    when(() => mockMemoRepository.watchAllMemos(any()))
        .thenAnswer((_) => Stream.value(_sampleMemos()));
    when(
      () => mockMemoRepository.watchFilteredMemos(
        any(),
        query: any(named: 'query'),
        category: any(named: 'category'),
        unsyncedOnly: any(named: 'unsyncedOnly'),
      ),
    ).thenAnswer((_) => Stream.value(_sampleMemos()));
    when(() => mockMemoRepository.fetchAndMergeRemoteMemos(any()))
        .thenAnswer((_) async {});
    when(() => mockPrintingClient.rasterPdf(any()))
        .thenAnswer((_) => Stream.value(samplePngBytes));
    when(
      () => mockPrintingClient.layoutPdf(
        onLayout: any(named: 'onLayout'),
        name: any(named: 'name'),
      ),
    ).thenAnswer((_) async => true);
    when(
      () => mockShareService.shareXFiles(
        files: any(named: 'files'),
        text: any(named: 'text'),
        subject: any(named: 'subject'),
        sharePositionOrigin: any(named: 'sharePositionOrigin'),
        fileNameOverrides: any(named: 'fileNameOverrides'),
      ),
    ).thenAnswer(
      (_) async => const ShareResult('ok', ShareResultStatus.success),
    );
  });

  Widget buildTestApp({
    Key? scopeKey,
    ReportSource initialSource = ReportSource.memos,
    MemoFilterState? initialFilter,
    List<dynamic> extraOverrides = const [],
  }) {
    return ProviderScope(
      key: scopeKey,
      overrides: [
        currentUserIdProvider.overrideWithValue('test_user'),
        memoRepositoryProvider.overrideWithValue(mockMemoRepository),
        isOnlineProvider.overrideWithValue(true),
        loggerProvider.overrideWithValue(talker),
        pdfFontLoaderProvider.overrideWithValue(fontLoader),
        pdfPrintingClientProvider.overrideWithValue(mockPrintingClient),
        shareServiceProvider.overrideWithValue(mockShareService),
        if (initialFilter != null)
          memoFilterProvider.overrideWith(
            () => _TestMemoFilterNotifier(initialFilter),
          ),
        ...extraOverrides,
      ].cast(),
      child: MaterialApp(
        localizationsDelegates: buildPdfExportTestLocalizations(mockL10n),
        supportedLocales: const [Locale('ja')],
        locale: const Locale('ja'),
        home: PdfExportScreen(initialSource: initialSource),
      ),
    );
  }

  group('PdfExportScreen & PdfExportRoute', () {
    test('PdfExportScreen と PdfExportRoute がインスタンス化・ルート生成できること', () {
      // カバレッジ計測のため非constでインスタンス化
      // ignore: prefer_const_constructors
      final screen = PdfExportScreen();
      check(screen).isA<PdfExportScreen>();

      // カバレッジ計測のため非constでインスタンス化
      // ignore: prefer_const_constructors
      final route = PdfExportRoute(source: 'sales');
      check(route.location).equals('/report-export?source=sales');
    });

    testWidgets('GoRouter で PdfExportRoute へ遷移して画面が描画されること', (tester) async {
      setFixedPdfExportViewport(tester);
      final router = GoRouter(
        initialLocation: '/report-export?source=sales',
        routes: $appRoutes,
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(talker),
            pdfFontLoaderProvider.overrideWithValue(fontLoader),
            pdfPrintingClientProvider.overrideWithValue(mockPrintingClient),
            shareServiceProvider.overrideWithValue(mockShareService),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: buildPdfExportTestLocalizations(mockL10n),
            supportedLocales: const [Locale('ja')],
            locale: const Locale('ja'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      check(find.text('レポート出力・プレビュー')).findsOne();
      check(find.text('7日間')).findsOne();
      check(find.byType(InteractiveViewer)).findsOne();
    });

    testWidgets('初期表示・ソース切替・全件トグル・期間切替・BOM切替が動作すること', (tester) async {
      setFixedPdfExportViewport(tester);
      await tester.pumpWidget(
        buildTestApp(initialFilter: const MemoFilterState(query: '検索')),
      );
      await tester.pumpAndSettle();

      check(find.byType(InteractiveViewer)).findsOne();
      check(find.text('全 1 ページ')).findsOne();
      check(find.text('1件')).findsOne();

      // 絞り込み解除チップのトグル
      await tester.tap(
        find.byKey(const Key('pdf_export_include_all_memos_chip')),
      );
      await tester.pumpAndSettle();

      // BOMスイッチの切り替え
      await tester.tap(find.byKey(const Key('pdf_export_csv_bom_switch')));
      await tester.pumpAndSettle();

      // 売上集計へ切り替え
      await tester.tap(find.text('売上集計'));
      await tester.pumpAndSettle();

      check(find.text('7日間')).findsOne();
      check(find.text('14日間')).findsOne();

      // 14日間へ切り替え
      await tester.tap(find.text('14日間'));
      await tester.pumpAndSettle();
      check(find.byType(InteractiveViewer)).findsOne();
    });

    testWidgets('印刷・PDF共有・CSV共有の各結果とエラー時に適切なSnackBarが出ること', (tester) async {
      setFixedPdfExportViewport(tester);
      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      // 1. 印刷成功
      await tester.tap(find.byKey(const Key('pdf_export_print_button')));
      await tester.pumpAndSettle();
      check(find.text('印刷処理が完了しました')).findsOne();

      // 2. 印刷キャンセル
      when(
        () => mockPrintingClient.layoutPdf(
          onLayout: any(named: 'onLayout'),
          name: any(named: 'name'),
        ),
      ).thenAnswer((_) async => false);
      await tester.tap(find.byKey(const Key('pdf_export_print_button')));
      await tester.pumpAndSettle();
      check(find.text('印刷がキャンセルされました')).findsOne();

      // 3. 印刷例外
      when(
        () => mockPrintingClient.layoutPdf(
          onLayout: any(named: 'onLayout'),
          name: any(named: 'name'),
        ),
      ).thenThrow(Exception('Print error'));
      await tester.tap(find.byKey(const Key('pdf_export_print_button')));
      await tester.pumpAndSettle();
      check(find.text('エラーが発生しました。アプリの再起動や、時間をおいての実行をお試しください。')).findsOne();

      // 4. PDF共有 成功 -> キャンセル -> 利用不可 -> 例外
      await tester.tap(find.byKey(const Key('pdf_export_share_pdf_button')));
      await tester.pumpAndSettle();
      check(find.text('共有が完了しました')).findsOne();

      when(
        () => mockShareService.shareXFiles(
          files: any(named: 'files'),
          text: any(named: 'text'),
          subject: any(named: 'subject'),
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
          fileNameOverrides: any(named: 'fileNameOverrides'),
        ),
      ).thenAnswer(
        (_) async => const ShareResult('', ShareResultStatus.dismissed),
      );
      await tester.tap(find.byKey(const Key('pdf_export_share_pdf_button')));
      await tester.pumpAndSettle();
      check(find.text('共有がキャンセルされました')).findsOne();

      when(
        () => mockShareService.shareXFiles(
          files: any(named: 'files'),
          text: any(named: 'text'),
          subject: any(named: 'subject'),
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
          fileNameOverrides: any(named: 'fileNameOverrides'),
        ),
      ).thenAnswer(
        (_) async => const ShareResult('', ShareResultStatus.unavailable),
      );
      await tester.tap(find.byKey(const Key('pdf_export_share_pdf_button')));
      await tester.pumpAndSettle();
      check(find.text('共有機能を利用できません')).findsOne();

      when(
        () => mockShareService.shareXFiles(
          files: any(named: 'files'),
          text: any(named: 'text'),
          subject: any(named: 'subject'),
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
          fileNameOverrides: any(named: 'fileNameOverrides'),
        ),
      ).thenThrow(Exception('Share PDF failed'));
      await tester.tap(find.byKey(const Key('pdf_export_share_pdf_button')));
      await tester.pumpAndSettle();
      check(find.text('エラーが発生しました。アプリの再起動や、時間をおいての実行をお試しください。')).findsOne();

      // 5. CSV共有 成功 & 例外
      when(
        () => mockShareService.shareXFiles(
          files: any(named: 'files'),
          text: any(named: 'text'),
          subject: any(named: 'subject'),
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
          fileNameOverrides: any(named: 'fileNameOverrides'),
        ),
      ).thenAnswer(
        (_) async => const ShareResult('ok', ShareResultStatus.success),
      );
      await tester.tap(find.byKey(const Key('pdf_export_share_csv_button')));
      await tester.pumpAndSettle();
      check(find.text('共有が完了しました')).findsOne();

      when(
        () => mockShareService.shareXFiles(
          files: any(named: 'files'),
          text: any(named: 'text'),
          subject: any(named: 'subject'),
          sharePositionOrigin: any(named: 'sharePositionOrigin'),
          fileNameOverrides: any(named: 'fileNameOverrides'),
        ),
      ).thenThrow(Exception('Share CSV failed'));
      await tester.tap(find.byKey(const Key('pdf_export_share_csv_button')));
      await tester.pumpAndSettle();
      check(find.text('エラーが発生しました。アプリの再起動や、時間をおいての実行をお試しください。')).findsOne();
    });

    testWidgets('実行中の二重タップガードが機能すること', (tester) async {
      setFixedPdfExportViewport(tester);
      final printCompleter = Completer<bool>();
      when(
        () => mockPrintingClient.layoutPdf(
          onLayout: any(named: 'onLayout'),
          name: any(named: 'name'),
        ),
      ).thenAnswer((_) => printCompleter.future);

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('pdf_export_print_button')));
      await tester.pump();
      // ボタン無効化中に2回目をタップしても layoutPdf は1回のみ呼ばれること
      await tester.tap(
        find.byKey(const Key('pdf_export_print_button')),
        warnIfMissed: false,
      );
      await tester.pump();

      verify(
        () => mockPrintingClient.layoutPdf(
          onLayout: any(named: 'onLayout'),
          name: any(named: 'name'),
        ),
      ).called(1);

      printCompleter.complete(true);
      await tester.pumpAndSettle();
    });

    testWidgets('ローディング中・空ページ・破損画像・エラー＆再試行状態が表示されること', (tester) async {
      setFixedPdfExportViewport(tester);
      var attempt = 0;
      await tester.pumpWidget(
        buildTestApp(
          scopeKey: const Key('retry_scope'),
          extraOverrides: [
            pdfExportControllerProvider(
              initialSource: ReportSource.memos,
              languageCode: 'ja',
            ).overrideWith(
              () => _StubPdfExportController(() async {
                attempt++;
                if (attempt == 1) {
                  throw StateError('Preview error');
                }
                return ReportPreviewData(
                  source: ReportSource.memos,
                  pdfBytes: Uint8List.fromList([1, 2, 3]),
                  pageImages: const [],
                  fileBaseName: 'empty',
                  recordCount: 0,
                  generatedAt: DateTime(2026, 12, 5),
                );
              }),
            ),
          ],
        ),
      );
      await tester.pumpAndSettle();

      // エラー状態とリトライボタンの確認
      check(find.text('PDFプレビューの生成に失敗しました')).findsOne();
      await tester.tap(find.byKey(const Key('pdf_export_retry_button')));
      await tester.pumpAndSettle();

      // 空ページメッセージ確認
      check(find.text('プレビューできるページがありません')).findsOne();

      // 破損画像フォールバックとローディング表示の確認
      final loadingCompleter = Completer<ReportPreviewData>();
      await tester.pumpWidget(
        buildTestApp(
          scopeKey: const Key('loading_scope'),
          extraOverrides: [
            pdfExportControllerProvider(
              initialSource: ReportSource.memos,
              languageCode: 'ja',
            ).overrideWith(
              () => _StubPdfExportController(() => loadingCompleter.future),
            ),
          ],
        ),
      );
      await tester.pump();
      check(find.text('日本語PDFプレビューを生成中...')).findsOne();

      loadingCompleter.complete(
        ReportPreviewData(
          source: ReportSource.memos,
          pdfBytes: Uint8List.fromList([1]),
          pageImages: [
            Uint8List.fromList([0, 1, 2, 3]),
          ],
          fileBaseName: 'broken',
          recordCount: 1,
          generatedAt: DateTime(2026, 12, 5),
        ),
      );
      await tester.pumpAndSettle();
      check(find.byIcon(Icons.broken_image_outlined)).findsOne();
    });

    testWidgets('再生成失敗時は古いプレビューを残さずエラーUIと再試行を表示しボタンを無効化すること', (tester) async {
      setFixedPdfExportViewport(tester);
      var shouldFail = false;

      when(() => mockPrintingClient.rasterPdf(any())).thenAnswer((_) {
        if (shouldFail) {
          return Stream<Uint8List>.error(StateError('Raster failed'));
        }
        return Stream.value(samplePngBytes);
      });

      await tester.pumpWidget(buildTestApp());
      await tester.pumpAndSettle();
      check(find.byType(InteractiveViewer)).findsOne();

      shouldFail = true;
      await tester.tap(find.text('売上集計'));
      await tester.pumpAndSettle();

      check(find.text('PDFプレビューの生成に失敗しました')).findsOne();
      check(find.byKey(const Key('pdf_export_retry_button'))).findsOne();
      check(find.byType(InteractiveViewer)).findsNothing();

      final printBtn = tester.widget<OutlinedButton>(
        find.byKey(const Key('pdf_export_print_button')),
      );
      final pdfBtn = tester.widget<FilledButton>(
        find.byKey(const Key('pdf_export_share_pdf_button')),
      );
      final csvBtn = tester.widget<FilledButton>(
        find.byKey(const Key('pdf_export_share_csv_button')),
      );
      check(printBtn.onPressed).isNull();
      check(pdfBtn.onPressed).isNull();
      check(csvBtn.onPressed).isNull();

      shouldFail = false;
      await tester.tap(find.byKey(const Key('pdf_export_retry_button')));
      await tester.pumpAndSettle();
      check(find.byType(InteractiveViewer)).findsOne();
    });

    test('ReportLabels のダミー参照確認', () {
      const dummy = MemoReportLabels(
        reportTitle: 't',
        appName: 'a',
        generatedAtLabel: 'g',
        scopeLabel: 's',
        scopeFiltered: 'f',
        scopeAll: 'al',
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
        formatCount: _dummyFormatCount,
      );
      check(dummy.reportTitle).equals('t');
    });
  });
}

List<MemoModel> _sampleMemos() => [
  MemoModel(
    id: '1',
    userId: 'test_user',
    title: 'テストメモ',
    content: 'PDFプレビュー用の日本語テストデータです。',
    createdAt: DateTime(2026, 12, 1, 9),
    updatedAt: DateTime(2026, 12, 5, 10),
    isSynced: true,
  ),
];

String _dummyFormatCount(int count) => '$count件';
