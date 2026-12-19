import 'package:checks/checks.dart';
import 'package:flutter_sample/src/core/exceptions/app_exception.dart';
import 'package:flutter_sample/src/features/chat/domain/ai_extracted_document.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('AiExtractedDocument.parseFromRawJson', () {
    test('正常系: 全6項目を含むJSONを正しくパースでき、tagsの空白・重複が除去されること', () {
      const rawJson = '''
      {
        "title": "  スターバックス領収書  ",
        "summary": "  打ち合わせ時のコーヒー購入  ",
        "category": "work",
        "amount": 1280,
        "date": "2026-12-19",
        "tags": [" レシート ", "経費", "", "レシート", "カフェ"]
      }
      ''';

      final result = AiExtractedDocument.parseFromRawJson(rawJson);

      check(result.title).equals('スターバックス領収書');
      check(result.summary).equals('打ち合わせ時のコーヒー購入');
      check(result.category).equals(AiDocumentCategory.work);
      check(result.amount).equals(1280);
      check(result.date).equals('2026-12-19');
      check(result.parsedDate).equals(DateTime(2026, 12, 19));
      check(result.tags).deepEquals(['レシート', '経費', 'カフェ']);
    });

    test('正常系: 任意項目（amount, date, tags）が null または省略された場合もパースできること', () {
      const rawJson = '''
      {
        "title": "ホワイトボードのメモ",
        "summary": "新機能のアイデア箇条書き",
        "category": "idea",
        "amount": null,
        "date": null
      }
      ''';

      final result = AiExtractedDocument.parseFromRawJson(rawJson);

      check(result.title).equals('ホワイトボードのメモ');
      check(result.summary).equals('新機能のアイデア箇条書き');
      check(result.category).equals(AiDocumentCategory.idea);
      check(result.amount).isNull();
      check(result.date).isNull();
      check(result.parsedDate).isNull();
      check(result.tags).isEmpty();
    });

    test('正常系: amount が 0 の場合も許容され、toJson/fromJson 往復で一致すること', () {
      const rawJson = '''
      {
        "title": "無料サンプル受領書",
        "summary": "試供品の受け取り記録",
        "category": "personal",
        "amount": 0,
        "date": "2026-01-05",
        "tags": ["サンプル"]
      }
      ''';

      final parsed = AiExtractedDocument.parseFromRawJson(rawJson);
      final roundTrip = AiExtractedDocument.fromJson(parsed.toJson());

      check(parsed.amount).equals(0);
      check(roundTrip).equals(parsed);
    });

    test('正常系: tryParseIsoLocalDate は不正形式や存在しない暦日で null を返すこと', () {
      check(AiExtractedDocument.tryParseIsoLocalDate('2026-12-19'))
          .equals(DateTime(2026, 12, 19));
      check(AiExtractedDocument.tryParseIsoLocalDate('2026/12/19')).isNull();
      check(AiExtractedDocument.tryParseIsoLocalDate('2026-02-30')).isNull();
      check(AiExtractedDocument.tryParseIsoLocalDate('invalid')).isNull();
    });

    test('異常系: JSON構文エラーや空文字の場合 DataParseException がスローされること', () {
      check(() => AiExtractedDocument.parseFromRawJson(''))
          .throws<DataParseException>();
      check(() => AiExtractedDocument.parseFromRawJson('{not valid json'))
          .throws<DataParseException>();
      check(() => AiExtractedDocument.parseFromRawJson('```json {} ```'))
          .throws<DataParseException>();
    });

    test('異常系: ルートがJSONオブジェクトでない場合 DataParseException がスローされること', () {
      check(() => AiExtractedDocument.parseFromRawJson('[]'))
          .throws<DataParseException>();
      check(() => AiExtractedDocument.parseFromRawJson('"text"'))
          .throws<DataParseException>();
      check(() => AiExtractedDocument.parseFromRawJson('123'))
          .throws<DataParseException>();
    });

    test('異常系: title / summary が欠落・非String・空白のみの場合 DataParseException', () {
      check(
        () => AiExtractedDocument.parseFromRawJson(
          '{"summary":"ok","category":"work"}',
        ),
      ).throws<DataParseException>();
      check(
        () => AiExtractedDocument.parseFromRawJson(
          '{"title":"   ","summary":"ok","category":"work"}',
        ),
      ).throws<DataParseException>();
      check(
        () => AiExtractedDocument.parseFromRawJson(
          '{"title":123,"summary":"ok","category":"work"}',
        ),
      ).throws<DataParseException>();
      check(
        () => AiExtractedDocument.parseFromRawJson(
          '{"title":"ok","summary":"","category":"work"}',
        ),
      ).throws<DataParseException>();
    });

    test('異常系: category が欠落・非String・未定義値の場合 DataParseException', () {
      check(
        () => AiExtractedDocument.parseFromRawJson(
          '{"title":"ok","summary":"sum"}',
        ),
      ).throws<DataParseException>();
      check(
        () => AiExtractedDocument.parseFromRawJson(
          '{"title":"ok","summary":"sum","category":1}',
        ),
      ).throws<DataParseException>();
      check(
            () => AiExtractedDocument.parseFromRawJson(
              '{"title":"ok","summary":"sum","category":"receipt"}',
            ),
          )
          .throws<DataParseException>()
          .has((err) => err.message, 'message')
          .equals('Field "category" has unsupported value.');
    });

    test('異常系: amount が文字列・小数・bool・負数の場合 DataParseException', () {
      for (final invalidAmount in [
        '"1000"',
        '1000.5',
        '1000.0',
        'true',
        '-1',
      ]) {
        check(
          () => AiExtractedDocument.parseFromRawJson(
            '{"title":"ok","summary":"sum","category":"work",'
            '"amount":$invalidAmount}',
          ),
        ).throws<DataParseException>();
      }
    });

    test('異常系: date が非String・形式不正・実在しない日付の場合 DataParseException', () {
      for (final invalidDate in [
        '20261219',
        '"2026/12/19"',
        '"2026-02-30"',
        '"2026-13-01"',
        '"not-a-date"',
      ]) {
        check(
          () => AiExtractedDocument.parseFromRawJson(
            '{"title":"ok","summary":"sum","category":"work",'
            '"date":$invalidDate}',
          ),
        ).throws<DataParseException>();
      }
      check(
            () => AiExtractedDocument.parseFromRawJson(
              '{"title":"ok","summary":"sum","category":"work",'
              '"date":"secret-name-or-bad-date"}',
            ),
          )
          .throws<DataParseException>()
          .has((err) => err.message, 'message')
          .equals('Field "date" must be a valid YYYY-MM-DD date.');
    });

    test('異常系: tags が非Listまたは非String要素を含む場合 DataParseException', () {
      check(
        () => AiExtractedDocument.parseFromRawJson(
          '{"title":"ok","summary":"sum","category":"work","tags":"receipt"}',
        ),
      ).throws<DataParseException>();
      check(
        () => AiExtractedDocument.parseFromRawJson(
          '{"title":"ok","summary":"sum","category":"work","tags":["ok", 42]}',
        ),
      ).throws<DataParseException>();
    });
  });
}
