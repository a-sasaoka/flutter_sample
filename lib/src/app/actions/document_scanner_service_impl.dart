import 'dart:typed_data';

import 'package:flutter_sample/src/core/exceptions/app_exception.dart';
import 'package:flutter_sample/src/core/services/document_scanner_service.dart';
import 'package:flutter_sample/src/features/chat/data/chat_api_client.dart';
import 'package:flutter_sample/src/features/chat/data/chat_provider.dart';
import 'package:flutter_sample/src/features/chat/domain/ai_extracted_document.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

/// [DocumentScannerService] の具象実装（ChatRepository 経由で Gemini を呼び出す）
class DocumentScannerServiceImpl implements DocumentScannerService {
  /// コンストラクタ
  const new(this._ref);

  final Ref _ref;

  @override
  Future<ScannedDocumentData> scanDocument({
    required Uint8List imageBytes,
    required String prompt,
  }) async {
    final repository = _ref.read(chatRepositoryProvider);
    final AiExtractedDocument extracted;
    try {
      extracted = await repository.extractDocument(
        prompt,
        imageBytes: imageBytes,
      );
    } on ChatUnsupportedImageFormatException {
      throw const DocumentScanUnsupportedImageException();
    } on ChatEmptyResponseException {
      throw const DocumentScanEmptyResponseException();
    } on DataParseException catch (e) {
      throw DocumentScanParseException(message: e.message);
    }

    return ScannedDocumentData(
      title: extracted.title,
      summary: extracted.summary,
      category: switch (extracted.category) {
        AiDocumentCategory.work => ScannedDocumentCategory.work,
        AiDocumentCategory.personal => ScannedDocumentCategory.personal,
        AiDocumentCategory.idea => ScannedDocumentCategory.idea,
      },
      amount: extracted.amount,
      date: extracted.parsedDate,
      tags: extracted.tags,
    );
  }
}
