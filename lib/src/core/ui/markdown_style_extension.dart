import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:material_ui/material_ui.dart';

/// Material UI の ThemeData に合わせた MarkdownStyleSheet を生成する拡張
extension MarkdownStyleExtension on BuildContext {
  /// 現在のテーマ（material_ui）に基づいた MarkdownStyleSheet を返す
  ///
  /// flutter_markdown_plus が内部で参照する旧 flutter/material.dart の Theme ではなく、
  /// アプリの material_ui テーマ・フォント設定を反映するために使用します。
  MarkdownStyleSheet markdownStyleSheet({
    Color? textColor,
    Color? codeBackgroundColor,
  }) {
    final theme = Theme.of(this);
    final bodyMedium = theme.textTheme.bodyMedium!;
    final baseBody = bodyMedium.copyWith(color: textColor);

    return MarkdownStyleSheet(
      a: const TextStyle(color: Colors.blue),
      p: baseBody,
      pPadding: EdgeInsets.zero,
      code: baseBody.copyWith(
        backgroundColor: codeBackgroundColor ?? theme.cardTheme.color,
        fontFamily: 'monospace',
        fontSize: bodyMedium.fontSize! * 0.85,
      ),
      h1: theme.textTheme.headlineSmall?.copyWith(color: textColor),
      h1Padding: EdgeInsets.zero,
      h2: theme.textTheme.titleLarge?.copyWith(color: textColor),
      h2Padding: EdgeInsets.zero,
      h3: theme.textTheme.titleMedium?.copyWith(color: textColor),
      h3Padding: EdgeInsets.zero,
      h4: theme.textTheme.bodyLarge?.copyWith(color: textColor),
      h4Padding: EdgeInsets.zero,
      h5: theme.textTheme.bodyLarge?.copyWith(color: textColor),
      h5Padding: EdgeInsets.zero,
      h6: theme.textTheme.bodyLarge?.copyWith(color: textColor),
      h6Padding: EdgeInsets.zero,
      em: const TextStyle(fontStyle: FontStyle.italic),
      strong: const TextStyle(fontWeight: FontWeight.bold),
      del: const TextStyle(decoration: TextDecoration.lineThrough),
      blockquote: baseBody,
      img: baseBody,
      checkbox: bodyMedium.copyWith(color: theme.primaryColor),
      blockSpacing: 8,
      listIndent: 24,
      listBullet: baseBody,
      listBulletPadding: const EdgeInsets.only(right: 4),
      tableHead: const TextStyle(fontWeight: FontWeight.w600),
      tableBody: baseBody,
      tableHeadAlign: TextAlign.center,
      tablePadding: const EdgeInsets.only(bottom: 4),
      tableBorder: TableBorder.all(color: theme.dividerColor),
      tableColumnWidth: const FlexColumnWidth(),
      tableCellsPadding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      tableCellsDecoration: const BoxDecoration(),
      blockquotePadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 4,
      ),
      blockquoteDecoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(3),
        border: Border(
          left: BorderSide(color: theme.colorScheme.primary, width: 3),
        ),
      ),
      codeblockPadding: const EdgeInsets.all(8),
      codeblockDecoration: BoxDecoration(
        color: theme.cardTheme.color ?? theme.cardColor,
        borderRadius: BorderRadius.circular(2),
      ),
      horizontalRuleDecoration: BoxDecoration(
        border: Border(top: BorderSide(width: 5, color: theme.dividerColor)),
      ),
    );
  }
}
