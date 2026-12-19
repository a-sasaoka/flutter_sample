import 'dart:async';
import 'dart:typed_data';

import 'package:checks/checks.dart';
import 'package:flutter_sample/src/core/exceptions/app_exception.dart';
import 'package:flutter_sample/src/features/chat/data/chat_api_client.dart';
import 'package:flutter_sample/src/features/chat/data/chat_repository.dart';
import 'package:flutter_sample/src/features/chat/domain/ai_extracted_document.dart';
import 'package:flutter_sample/src/features/chat/domain/chat_stream_event.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:legacy_checks/legacy_checks.dart';
import 'package:mocktail/mocktail.dart';

// --- モッククラスの定義 ---
class MockChatApiClient extends Mock implements ChatApiClient;

void main() {
  late MockChatApiClient mockApiClient;
  late ChatRepository repository;

  setUpAll(() {
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    mockApiClient = MockChatApiClient();

    repository = ChatRepository(apiClient: mockApiClient);
  });

  group('ChatRepository', () {
    group('sendMessage (単発メッセージ)', () {
      test('正常系: AIからの返答がそのまま返されること', () async {
        // Arrange: モックが返す値を設定
        when(() => mockApiClient.sendMessage('テストプロンプト'))
            .thenAnswer((_) async => 'こんにちは！AIです。');

        // Act: テスト対象のメソッドを実行
        final result = await repository.sendMessage('テストプロンプト');

        // Assert: 結果を検証
        check(result).equals('こんにちは！AIです。');
        verify(() => mockApiClient.sendMessage('テストプロンプト')).called(1);
      });

      test('正常系: 画像データ付きで送信した場合、APIクライアントに画像データが渡されること', () async {
        final dummyBytes = Uint8List.fromList([1, 2, 3]);
        when(() => mockApiClient.sendMessage('テスト', imageBytes: dummyBytes))
            .thenAnswer((_) async => '画像認識結果');

        final result = await repository.sendMessage(
          'テスト',
          imageBytes: dummyBytes,
        );

        check(result).equals('画像認識結果');
        verify(() => mockApiClient.sendMessage('テスト', imageBytes: dummyBytes))
            .called(1);
      });

      test(
        '異常系: AIからの返答が空文字("")の場合、ChatEmptyResponseExceptionを投げること',
        () async {
          when(() => mockApiClient.sendMessage(any()))
              .thenAnswer((_) async => '');

          // 例外が投げられることを検証
          await check(repository.sendMessage('テスト'))
              .throws<ChatEmptyResponseException>();
        },
      );

      test('異常系: AIからの返答がnullの場合、ChatEmptyResponseExceptionを投げること', () async {
        when(() => mockApiClient.sendMessage(any()))
            .thenAnswer((_) async => null);

        // nullの場合も同様に例外になることを検証
        await check(repository.sendMessage('テスト'))
            .throws<ChatEmptyResponseException>();
      });
    });

    group('sendMessageStream (ストリーム)', () {
      test('正常系: Streamの各ChatStreamEventが順番に返されること', () async {
        final expectedEvents = [
          const ChatStreamEvent.text('AI'),
          const ChatStreamEvent.functionCall(
            name: 'createMemo',
            args: {'title': '買い物'},
            id: 'call_1',
          ),
          const ChatStreamEvent.text('完了'),
        ];

        when(() => mockApiClient.sendMessageStream('ストリームテスト'))
            .thenAnswer((_) => Stream.fromIterable(expectedEvents));

        final stream = repository.sendMessageStream('ストリームテスト');

        check(stream)
            .legacyMatcher(emitsInOrder([...expectedEvents, emitsDone]));
      });

      test('正常系: 画像データ付きでStream送信した場合、APIクライアントに画像データが渡されること', () async {
        final dummyBytes = Uint8List.fromList([4, 5, 6]);
        const expectedEvent = ChatStreamEvent.text('結果');

        when(
          () => mockApiClient.sendMessageStream(
            'ストリームテスト',
            imageBytes: dummyBytes,
          ),
        ).thenAnswer((_) => Stream.fromIterable([expectedEvent]));

        final stream = repository.sendMessageStream(
          'ストリームテスト',
          imageBytes: dummyBytes,
        );

        check(stream).legacyMatcher(emitsInOrder([expectedEvent, emitsDone]));
        verify(
          () => mockApiClient.sendMessageStream(
            'ストリームテスト',
            imageBytes: dummyBytes,
          ),
        ).called(1);
      });
    });

    group('sendFunctionResponseStream (ツール結果返送ストリーム)', () {
      test('正常系: ツール実行結果リストを渡して後続イベントが取得できること', () async {
        const expectedEvent = ChatStreamEvent.text('メモを作成しました。');
        final responses = <ChatFunctionResponse>[
          (name: 'createMemo', response: {'status': 'success'}, id: 'call_1'),
        ];

        when(() => mockApiClient.sendFunctionResponseStream(responses))
            .thenAnswer((_) => Stream.fromIterable([expectedEvent]));

        final stream = repository.sendFunctionResponseStream(responses);

        check(stream).legacyMatcher(emitsInOrder([expectedEvent, emitsDone]));
        verify(() => mockApiClient.sendFunctionResponseStream(responses))
            .called(1);
      });
    });

    group('extractDocument (構造化出力)', () {
      final dummyBytes = Uint8List.fromList([0x89, 0x50, 0x4E, 0x47]);

      test('正常系: 構造化JSONが AiExtractedDocument へパースされること', () async {
        when(
          () => mockApiClient.generateStructuredJson(
            '抽出して',
            imageBytes: dummyBytes,
          ),
        ).thenAnswer(
          (_) async =>
              '{"title":"レシート","summary":"昼食代",'
              '"category":"work","amount":980,'
              '"date":"2026-12-19","tags":["レシート"]}',
        );

        final result = await repository.extractDocument(
          '抽出して',
          imageBytes: dummyBytes,
        );

        check(result.title).equals('レシート');
        check(result.summary).equals('昼食代');
        check(result.category).equals(AiDocumentCategory.work);
        check(result.amount).equals(980);
        check(result.date).equals('2026-12-19');
        check(result.tags).deepEquals(['レシート']);
      });

      test('異常系: 応答が null または空文字の場合 ChatEmptyResponseException', () async {
        when(
          () => mockApiClient.generateStructuredJson(
            any(),
            imageBytes: any(named: 'imageBytes'),
          ),
        ).thenAnswer((_) async => null);
        await check(repository.extractDocument('抽出して', imageBytes: dummyBytes))
            .throws<ChatEmptyResponseException>();

        when(
          () => mockApiClient.generateStructuredJson(
            any(),
            imageBytes: any(named: 'imageBytes'),
          ),
        ).thenAnswer((_) async => '   ');
        await check(repository.extractDocument('抽出して', imageBytes: dummyBytes))
            .throws<ChatEmptyResponseException>();
      });

      test('異常系: 不正JSONの場合 DataParseException がスローされること', () async {
        when(
          () => mockApiClient.generateStructuredJson(
            any(),
            imageBytes: any(named: 'imageBytes'),
          ),
        ).thenAnswer((_) async => '{broken');

        await check(repository.extractDocument('抽出して', imageBytes: dummyBytes))
            .throws<DataParseException>();
      });
    });
  });
}
