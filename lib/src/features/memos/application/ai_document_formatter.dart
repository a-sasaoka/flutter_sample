import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/services/document_scanner_service.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:intl/intl.dart';

/// AI抽出結果をメモフォームへ反映する際の適用モード
enum AiApplyMode {
  /// 既存のタイトル・本文・カテゴリを上書きする
  overwrite,

  /// 既存の入力を保持したまま本文末尾へ追記する
  append,
}

/// フォームへのマージ結果
typedef MergedMemoInput = ({
  String title,
  String content,
  MemoCategory? category,
});

/// [ScannedDocumentCategory] を [MemoCategory] に変換する
MemoCategory mapScannedCategory(ScannedDocumentCategory category) =>
    switch (category) {
      ScannedDocumentCategory.work => MemoCategory.work,
      ScannedDocumentCategory.personal => MemoCategory.personal,
      ScannedDocumentCategory.idea => MemoCategory.idea,
    };

/// 整数金額を通貨記号なしの3桁区切り文字列に整形する（例: `1,280`）
String formatScannedAmount(int amount, String localeName) {
  return NumberFormat.decimalPattern(localeName).format(amount);
}

/// 日付を `YYYY-MM-DD` 形式の文字列に整形する
String formatScannedDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// タグ配列を `#タグ` 形式のスペース区切り文字列に整形する
String formatScannedTags(List<String> tags) {
  return tags.map((tag) => tag.startsWith('#') ? tag : '#$tag').join(' ');
}

/// 構造化抽出結果をメモ本文（`content`）用のテキストに整形する
String formatScannedDocumentContent(
  ScannedDocumentData data,
  AppLocalizations l10n,
) {
  final metaLines = <String>[
    if (data.amount case final int amount)
      l10n.memoAiScanFieldAmount(formatScannedAmount(amount, l10n.localeName)),
    if (data.date case final DateTime date)
      l10n.memoAiScanFieldDate(formatScannedDate(date)),
    if (data.tags.isNotEmpty)
      l10n.memoAiScanFieldTags(formatScannedTags(data.tags)),
  ];

  if (metaLines.isEmpty) {
    return data.summary;
  }

  return '${data.summary}\n\n${metaLines.join('\n')}';
}

/// 既存のフォーム入力値とAI抽出結果を [mode] に応じてマージする
MergedMemoInput mergeScannedDocument({
  required String existingTitle,
  required String existingContent,
  required MemoCategory? existingCategory,
  required ScannedDocumentData scanned,
  required AiApplyMode mode,
  required AppLocalizations l10n,
}) {
  final formattedContent = formatScannedDocumentContent(scanned, l10n);
  final mappedCategory = mapScannedCategory(scanned.category);

  return switch (mode) {
    AiApplyMode.overwrite => (
      title: scanned.title,
      content: formattedContent,
      category: mappedCategory,
    ),
    AiApplyMode.append => (
      title: existingTitle.trim().isEmpty ? scanned.title : existingTitle,
      content: existingContent.trim().isEmpty
          ? formattedContent
          : '$existingContent\n\n$formattedContent',
      category: existingCategory ?? mappedCategory,
    ),
  };
}
