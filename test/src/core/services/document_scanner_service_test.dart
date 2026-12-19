import 'package:checks/checks.dart';
import 'package:flutter_sample/src/core/services/document_scanner_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:legacy_checks/legacy_checks.dart';

void main() {
  group('documentScannerServiceProvider テスト', () {
    test('オーバーライド未設定時は ProviderException(UnimplementedError) がスローされること', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      check(() => container.read(documentScannerServiceProvider)).legacyMatcher(
        throwsA(predicate((e) => e.toString().contains('UnimplementedError'))),
      );
    });
  });

  group('ScannedDocumentData / DocumentScanException テスト', () {
    test('必須項目のみでインスタンス化でき、tags は空リストがデフォルトになること', () {
      const data = ScannedDocumentData(
        title: 'ランチ領収書',
        summary: 'カフェでの昼食代',
        category: ScannedDocumentCategory.work,
      );

      check(data.title).equals('ランチ領収書');
      check(data.summary).equals('カフェでの昼食代');
      check(data.category).equals(ScannedDocumentCategory.work);
      check(data.amount).isNull();
      check(data.date).isNull();
      check(data.tags).isEmpty();
    });

    test('各種 DocumentScanException が生成できること', () {
      // ignore: prefer_const_constructors, testing non-const constructor for coverage
      final unsupported = DocumentScanUnsupportedImageException();
      // ignore: prefer_const_constructors, testing non-const constructor for coverage
      final empty = DocumentScanEmptyResponseException();
      // ignore: prefer_const_constructors, testing non-const constructor for coverage
      final parse = DocumentScanParseException(message: 'broken json');

      check(unsupported).isA<DocumentScanException>();
      check(empty).isA<DocumentScanException>();
      check(parse).isA<DocumentScanException>();
      check(parse.message).equals('broken json');
    });
  });
}
