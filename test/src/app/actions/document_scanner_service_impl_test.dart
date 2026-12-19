import 'dart:typed_data';

import 'package:checks/checks.dart';
import 'package:flutter_sample/src/app/actions/document_scanner_overrides.dart';
import 'package:flutter_sample/src/app/actions/document_scanner_service_impl.dart';
import 'package:flutter_sample/src/core/exceptions/app_exception.dart';
import 'package:flutter_sample/src/core/services/document_scanner_service.dart';
import 'package:flutter_sample/src/features/chat/data/chat_api_client.dart';
import 'package:flutter_sample/src/features/chat/data/chat_provider.dart';
import 'package:flutter_sample/src/features/chat/data/chat_repository.dart';
import 'package:flutter_sample/src/features/chat/domain/ai_extracted_document.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';

class _MockChatRepository extends Mock implements ChatRepository;

void main() {
  late _MockChatRepository mockRepository;
  late ProviderContainer container;
  final sampleBytes = Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xE0]);

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    mockRepository = _MockChatRepository();
    container = ProviderContainer(
      overrides: [
        chatRepositoryProvider.overrideWithValue(mockRepository),
        ...getDocumentScannerOverrides().cast(),
      ],
    );
    addTearDown(container.dispose);
  });

  group('DocumentScannerServiceImpl', () {
    test('getDocumentScannerOverrides で実装インスタンスが注入されること', () {
      final service = container.read(documentScannerServiceProvider);
      check(service).isA<DocumentScannerServiceImpl>();
    });

    test('全カテゴリ（work / personal / idea）と全フィールドを疎結合DTOへ変換すること', () async {
      final cases = [
        (AiDocumentCategory.work, ScannedDocumentCategory.work),
        (AiDocumentCategory.personal, ScannedDocumentCategory.personal),
        (AiDocumentCategory.idea, ScannedDocumentCategory.idea),
      ];

      for (final (aiCat, expectedCat) in cases) {
        when(
          () =>
              mockRepository.extractDocument('プロンプト', imageBytes: sampleBytes),
        ).thenAnswer(
          (_) async => AiExtractedDocument(
            title: 'テストタイトル',
            summary: 'テスト要約',
            category: aiCat,
            amount: 2500,
            date: '2026-12-19',
            tags: const ['レシート', '経費'],
          ),
        );

        final service = container.read(documentScannerServiceProvider);
        final result = await service.scanDocument(
          imageBytes: sampleBytes,
          prompt: 'プロンプト',
        );

        check(result.title).equals('テストタイトル');
        check(result.summary).equals('テスト要約');
        check(result.category).equals(expectedCat);
        check(result.amount).equals(2500);
        check(result.date).equals(DateTime(2026, 12, 19));
        check(result.tags).deepEquals(['レシート', '経費']);
      }
    });

    test('ChatUnsupportedImageFormatException を変換すること', () async {
      when(
        () => mockRepository.extractDocument(
          any(),
          imageBytes: any(named: 'imageBytes'),
        ),
      ).thenThrow(ChatUnsupportedImageFormatException());

      final service = container.read(documentScannerServiceProvider);
      await check(service.scanDocument(imageBytes: sampleBytes, prompt: 'p'))
          .throws<DocumentScanUnsupportedImageException>();
    });

    test('ChatEmptyResponseException を変換すること', () async {
      when(
        () => mockRepository.extractDocument(
          any(),
          imageBytes: any(named: 'imageBytes'),
        ),
      ).thenThrow(ChatEmptyResponseException());

      final service = container.read(documentScannerServiceProvider);
      await check(service.scanDocument(imageBytes: sampleBytes, prompt: 'p'))
          .throws<DocumentScanEmptyResponseException>();
    });

    test('DataParseException を詳細メッセージ付きで変換すること', () async {
      when(
        () => mockRepository.extractDocument(
          any(),
          imageBytes: any(named: 'imageBytes'),
        ),
      ).thenThrow(const DataParseException(message: 'bad schema'));

      final service = container.read(documentScannerServiceProvider);
      await check(service.scanDocument(imageBytes: sampleBytes, prompt: 'p'))
          .throws<DocumentScanParseException>(
            (e) => e.has((err) => err.message, 'message').equals('bad schema'),
          );
    });

    test('予期せぬ例外はそのまま再スローすること', () async {
      when(
        () => mockRepository.extractDocument(
          any(),
          imageBytes: any(named: 'imageBytes'),
        ),
      ).thenThrow(StateError('network error'));

      final service = container.read(documentScannerServiceProvider);
      await check(service.scanDocument(imageBytes: sampleBytes, prompt: 'p'))
          .throws<StateError>();
    });
  });
}
