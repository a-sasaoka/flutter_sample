import 'package:checks/checks.dart';
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/services/document_scanner_service.dart';
import 'package:flutter_sample/src/features/memos/application/ai_document_formatter.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class _MockAppLocalizations extends Mock implements AppLocalizations;

void main() {
  late _MockAppLocalizations mockL10n;

  setUp(() {
    mockL10n = _MockAppLocalizations();
    when(() => mockL10n.localeName).thenReturn('ja');
    when(() => mockL10n.memoAiScanFieldAmount(any()))
        .thenAnswer((inv) => '金額: ${inv.positionalArguments[0]}');
    when(() => mockL10n.memoAiScanFieldDate(any()))
        .thenAnswer((inv) => '日付: ${inv.positionalArguments[0]}');
    when(() => mockL10n.memoAiScanFieldTags(any()))
        .thenAnswer((inv) => 'タグ: ${inv.positionalArguments[0]}');
  });

  group('ai_document_formatter', () {
    test('mapScannedCategory が全3種を MemoCategory へ変換すること', () {
      check(mapScannedCategory(ScannedDocumentCategory.work))
          .equals(MemoCategory.work);
      check(mapScannedCategory(ScannedDocumentCategory.personal))
          .equals(MemoCategory.personal);
      check(mapScannedCategory(ScannedDocumentCategory.idea))
          .equals(MemoCategory.idea);
    });

    test('formatScannedAmount が3桁区切りに整形されること', () {
      check(formatScannedAmount(1280, 'ja')).equals('1,280');
      check(formatScannedAmount(0, 'en')).equals('0');
      check(formatScannedAmount(1234567, 'en')).equals('1,234,567');
    });

    test('formatScannedDate が YYYY-MM-DD 形式になること', () {
      check(formatScannedDate(DateTime(2026, 3, 5))).equals('2026-03-05');
    });

    test('formatScannedTags が # の二重付与を防いで連結すること', () {
      check(formatScannedTags(['レシート', '#経費', 'カフェ'])).equals('#レシート #経費 #カフェ');
    });

    test('formatScannedDocumentContent: 全項目ありの場合の整形', () {
      final data = ScannedDocumentData(
        title: 'ランチ領収書',
        summary: 'カフェでの昼食代',
        category: ScannedDocumentCategory.work,
        amount: 1280,
        date: DateTime(2026, 12, 19),
        tags: const ['レシート', '経費'],
      );

      final result = formatScannedDocumentContent(data, mockL10n);

      check(result)
          .equals('カフェでの昼食代\n\n金額: 1,280\n日付: 2026-12-19\nタグ: #レシート #経費');
    });

    test('formatScannedDocumentContent: 任意項目なしの場合は summary のみ返ること', () {
      const data = ScannedDocumentData(
        title: 'メモ',
        summary: '要約テキストのみ',
        category: ScannedDocumentCategory.idea,
      );

      final result = formatScannedDocumentContent(data, mockL10n);

      check(result).equals('要約テキストのみ');
    });

    test('mergeScannedDocument: overwrite モードは全項目を置換すること', () {
      final scanned = ScannedDocumentData(
        title: '新タイトル',
        summary: '新要約',
        category: ScannedDocumentCategory.work,
        amount: 500,
        date: DateTime(2026, 12, 19),
        tags: const ['レシート'],
      );

      final merged = mergeScannedDocument(
        existingTitle: '旧タイトル',
        existingContent: '旧本文',
        existingCategory: MemoCategory.personal,
        scanned: scanned,
        mode: AiApplyMode.overwrite,
        l10n: mockL10n,
      );

      final (:title, :content, :category) = merged;
      check(title).equals('新タイトル');
      check(content).equals('新要約\n\n金額: 500\n日付: 2026-12-19\nタグ: #レシート');
      check(category).equals(MemoCategory.work);
    });

    test('mergeScannedDocument: append モード（既存値あり）は既存を保持して末尾追記すること', () {
      const scanned = ScannedDocumentData(
        title: 'AIタイトル',
        summary: 'AI要約',
        category: ScannedDocumentCategory.idea,
      );

      final merged = mergeScannedDocument(
        existingTitle: '既存タイトル',
        existingContent: '既存本文',
        existingCategory: MemoCategory.personal,
        scanned: scanned,
        mode: AiApplyMode.append,
        l10n: mockL10n,
      );

      final (:title, :content, :category) = merged;
      check(title).equals('既存タイトル');
      check(content).equals('既存本文\n\nAI要約');
      check(category).equals(MemoCategory.personal);
    });

    test('mergeScannedDocument: append モード（既存が空/null）はAI抽出値で補完すること', () {
      const scanned = ScannedDocumentData(
        title: 'AIタイトル',
        summary: 'AI要約',
        category: ScannedDocumentCategory.idea,
      );

      final merged = mergeScannedDocument(
        existingTitle: '   ',
        existingContent: '',
        existingCategory: null,
        scanned: scanned,
        mode: AiApplyMode.append,
        l10n: mockL10n,
      );

      final (:title, :content, :category) = merged;
      check(title).equals('AIタイトル');
      check(content).equals('AI要約');
      check(category).equals(MemoCategory.idea);
    });
  });
}
