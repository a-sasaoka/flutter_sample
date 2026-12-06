import 'dart:convert';
import 'dart:io';

import 'package:alchemist/alchemist.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sample/src/core/utils/connectivity_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_font_loader.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_printing_client.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:flutter_sample/src/features/pdf_export/presentation/pdf_export_screen.dart';
import 'package:flutter_sample/src/features/share/application/share_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:pdf/pdf.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../../../golden_test_helper.dart';
import '../../../core/widgets/widgets_test_helper.dart';
import '../pdf_export_test_helper.dart';

class MockPdfPrintingClient extends Mock implements PdfPrintingClient;

class MockShareService extends Mock implements ShareService;

class MockMemoRepository extends Mock implements MemoRepository;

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
  group('PdfExportScreen Golden Tests', () {
    late Uint8List samplePagePng;
    late Uint8List fontBytes;

    setUpAll(() {
      registerFallbackValue(PdfPageFormat.a4);
      registerFallbackValue(Uint8List(0));
      samplePagePng = base64Decode(_samplePngBase64);
      fontBytes = File('assets/fonts/NotoSansJP-Regular.ttf').readAsBytesSync();
    });

    Widget buildScreenForGolden({
      required ThemeMode themeMode,
      required ReportSource initialSource,
    }) {
      final mockPrintingClient = MockPdfPrintingClient();
      final mockShareService = MockShareService();
      final mockMemoRepository = MockMemoRepository();
      final mockL10n = createMockPdfExportL10n();
      final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
      final fontLoader = PdfFontLoader(
        loadAsset: (_) async => ByteData.sublistView(fontBytes),
      );

      final sampleMemos = [
        MemoModel(
          id: 'g-1',
          userId: 'golden_user',
          title: '週次進捗レポート',
          content: 'PDF帳票出力機能の実装とテスト完了。',
          category: MemoCategory.work,
          createdAt: DateTime(2026, 12, 1, 9),
          updatedAt: DateTime(2026, 12, 5, 10),
          isSynced: true,
        ),
        MemoModel(
          id: 'g-2',
          userId: 'golden_user',
          title: '買い物メモ',
          content: 'コーヒー豆・ノート',
          category: MemoCategory.personal,
          createdAt: DateTime(2026, 12, 2, 14),
          updatedAt: DateTime(2026, 12, 5, 11),
        ),
      ];

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value(sampleMemos));
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value(sampleMemos));
      when(() => mockMemoRepository.fetchAndMergeRemoteMemos(any()))
          .thenAnswer((_) async {});
      when(
        () => mockPrintingClient.rasterPdf(any()),
      ).thenAnswer((_) => Stream.fromIterable([samplePagePng, samplePagePng]));

      return ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('golden_user'),
          memoRepositoryProvider.overrideWithValue(mockMemoRepository),
          isOnlineProvider.overrideWithValue(true),
          loggerProvider.overrideWithValue(talker),
          pdfFontLoaderProvider.overrideWithValue(fontLoader),
          pdfPrintingClientProvider.overrideWithValue(mockPrintingClient),
          shareServiceProvider.overrideWithValue(mockShareService),
        ],
        child: buildGoldenTestApp(
          home: PdfExportScreen(initialSource: initialSource),
          themeMode: themeMode,
          additionalDelegates: [MockLocalizationsDelegate(mockL10n)],
        ),
      );
    }

    // ignore: discarded_futures, testing framework registers tests synchronously
    goldenTest(
      'PdfExportScreen の描画 (メモ/売上・Light/Dark)',
      fileName: 'pdf_export_screen',
      pumpBeforeTest: (tester) async {
        await tester.pumpAndSettle();
        await tester.runAsync(() async {
          for (final element in find.byType(Image).evaluate()) {
            final imageWidget = element.widget as Image;
            await precacheImage(imageWidget.image, element);
          }
        });
        await tester.pumpAndSettle();
      },
      builder: () => GoldenTestGroup(
        children: [
          GoldenTestScenario(
            name: 'Memos Report - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildScreenForGolden(
                themeMode: ThemeMode.light,
                initialSource: ReportSource.memos,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Memos Report - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildScreenForGolden(
                themeMode: ThemeMode.dark,
                initialSource: ReportSource.memos,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Sales Report - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildScreenForGolden(
                themeMode: ThemeMode.light,
                initialSource: ReportSource.sales,
              ),
            ),
          ),
        ],
      ),
    );
  });
}
