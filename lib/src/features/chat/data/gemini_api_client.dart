// coverage:ignore-file
import 'package:firebase_ai/firebase_ai.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_sample/src/features/chat/data/chat_api_client.dart';
import 'package:flutter_sample/src/features/chat/domain/chat_action_constants.dart';
import 'package:flutter_sample/src/features/chat/domain/chat_stream_event.dart';

/// Geminiに提供するアプリ操作用のツール定義（Function Declarations）
final chatFunctionDeclarations = [
  FunctionDeclaration(
    ChatActionNames.createMemo,
    'Create a new memo and save it to the local database.',
    parameters: {
      CreateMemoActionKeys.title: Schema.string(
        description: 'The title of the memo (required).',
      ),
      CreateMemoActionKeys.content: Schema.string(
        description: 'The content or body of the memo.',
      ),
    },
    optionalParameters: [CreateMemoActionKeys.content],
  ),
  FunctionDeclaration(
    ChatActionNames.listMemos,
    'List all memos or search memos by a keyword query.',
    parameters: {
      ListMemosActionKeys.query: Schema.string(
        description:
            'Optional search keyword to filter memos by title or content.',
      ),
    },
    optionalParameters: [ListMemosActionKeys.query],
  ),
  FunctionDeclaration(
    ChatActionNames.changeThemeMode,
    'Change the application theme mode (system, light, or dark).',
    parameters: {
      ChangeThemeActionKeys.theme: Schema.enumString(
        enumValues: [
          ChangeThemeActionKeys.system,
          ChangeThemeActionKeys.light,
          ChangeThemeActionKeys.dark,
        ],
        description: 'The desired theme mode.',
      ),
    },
  ),
  FunctionDeclaration(
    ChatActionNames.searchWeb,
    'Search the web (via Wikipedia) for up-to-date knowledge, explanations, '
    'definitions, or general facts.',
    parameters: {
      SearchWebActionKeys.query: Schema.string(
        description: 'The search keywords or query string to look up.',
      ),
    },
  ),
];

/// 画像データの先頭バイト（マジックナンバー）からMIMEタイプを判定する
/// サポート外または判定不能な場合は null を返す
@visibleForTesting
String? detectImageMimeType(Uint8List bytes) {
  // PNG: 89 50 4E 47 0D 0A 1A 0A
  if (bytes.length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0D &&
      bytes[5] == 0x0A &&
      bytes[6] == 0x1A &&
      bytes[7] == 0x0A) {
    return 'image/png';
  }
  // JPEG: FF D8 FF
  if (bytes.length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF) {
    return 'image/jpeg';
  }
  // WebP: RIFF .... WEBP
  if (bytes.length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50) {
    return 'image/webp';
  }
  return null;
}

/// Gemini APIによる画像書類抽出用の構造化出力スキーマ定義（Structured Outputs）
final Schema aiDocumentResponseSchema = Schema.object(
  description:
      'Structured data extracted from a receipt, business card, '
      'handwritten note, or document image.',
  properties: {
    'title': Schema.string(
      description: 'Concise title describing the document (required).',
    ),
    'summary': Schema.string(
      description:
          'Concise summary of the key information in the document (required).',
    ),
    'category': Schema.enumString(
      enumValues: ['work', 'personal', 'idea'],
      description:
          'Memo category matching the content: work, personal, or idea.',
    ),
    'amount': Schema.integer(
      nullable: true,
      minimum: 0,
      description:
          'Total monetary amount as a non-negative integer without currency '
          'symbols, or null if not present.',
    ),
    'date': Schema.string(
      nullable: true,
      description:
          'Document date in strict ISO YYYY-MM-DD format, or null if not '
          'present.',
    ),
    'tags': Schema.array(
      items: Schema.string(
        description: 'Short tag without leading hash symbol.',
      ),
      description:
          'Relevant keywords including document type '
          '(e.g., receipt, business card).',
    ),
  },
  optionalProperties: ['amount', 'date', 'tags'],
  propertyOrdering: ['title', 'summary', 'category', 'amount', 'date', 'tags'],
);

/// Gemini APIクライアントの実装
class GeminiApiClient implements ChatApiClient {
  /// コンストラクタ
  new(this._session, {this._structuredModel});

  final ChatSession _session;
  final GenerativeModel? _structuredModel;

  /// テスト用にコンテンツ生成メソッドを公開
  @visibleForTesting
  static Content buildContent(String prompt, Uint8List? imageBytes) {
    if (imageBytes != null && imageBytes.isNotEmpty) {
      final mimeType = detectImageMimeType(imageBytes);
      if (mimeType == null) {
        throw ChatUnsupportedImageFormatException();
      }
      return Content.multi([
        TextPart(prompt),
        InlineDataPart(mimeType, imageBytes),
      ]);
    }
    return Content.text(prompt);
  }

  @override
  Future<String?> sendMessage(String prompt, {Uint8List? imageBytes}) async {
    final response = await _session.sendMessage(
      buildContent(prompt, imageBytes),
    );
    return response.text;
  }

  @override
  Stream<ChatStreamEvent> sendMessageStream(
    String prompt, {
    Uint8List? imageBytes,
  }) async* {
    final responseStream = _session.sendMessageStream(
      buildContent(prompt, imageBytes),
    );
    await for (final chunk in responseStream) {
      for (final call in chunk.functionCalls) {
        yield ChatStreamEvent.functionCall(
          name: call.name,
          args: call.args,
          id: call.id,
        );
      }
      final text = chunk.text;
      if (text != null && text.isNotEmpty) {
        yield ChatStreamEvent.text(text);
      }
    }
  }

  /// テスト用にツール応答コンテンツ生成メソッドを公開
  @visibleForTesting
  static Content buildFunctionResponsesContent(
    List<ChatFunctionResponse> responses,
  ) {
    final parts = responses
        .map((r) => FunctionResponse(r.name, r.response, id: r.id))
        .toList();
    return Content.functionResponses(parts);
  }

  @override
  Stream<ChatStreamEvent> sendFunctionResponseStream(
    List<ChatFunctionResponse> responses,
  ) async* {
    final content = buildFunctionResponsesContent(responses);
    final responseStream = _session.sendMessageStream(content);
    await for (final chunk in responseStream) {
      for (final call in chunk.functionCalls) {
        yield ChatStreamEvent.functionCall(
          name: call.name,
          args: call.args,
          id: call.id,
        );
      }
      final text = chunk.text;
      if (text != null && text.isNotEmpty) {
        yield ChatStreamEvent.text(text);
      }
    }
  }

  /// 構造化抽出API呼び出しのタイムアウト時間
  static const Duration structuredRequestTimeout = Duration(seconds: 30);

  @override
  Future<String?> generateStructuredJson(
    String prompt, {
    required Uint8List imageBytes,
  }) async {
    final structuredModel = _structuredModel;
    if (structuredModel == null) {
      throw StateError(
        'structuredModel must be provided to call generateStructuredJson.',
      );
    }
    if (imageBytes.isEmpty) {
      throw ChatUnsupportedImageFormatException();
    }
    final response = await structuredModel
        .generateContent([buildContent(prompt, imageBytes)])
        .timeout(structuredRequestTimeout);
    return response.text;
  }
}
