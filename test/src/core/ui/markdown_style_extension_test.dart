import 'package:checks/checks.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_sample/src/core/config/app_theme.dart';
import 'package:flutter_sample/src/core/ui/markdown_style_extension.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('MarkdownStyleExtension', () {
    testWidgets('デフォルト呼び出し時に Theme.of(context) のフォントや色が反映されること', (
      tester,
    ) async {
      late MarkdownStyleSheet styleSheet;
      final theme = AppTheme.dark().copyWith(
        textTheme: AppTheme.dark().textTheme.apply(fontFamily: 'NotoSansJP'),
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: theme,
          home: Builder(
            builder: (context) {
              styleSheet = context.markdownStyleSheet();
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      check(styleSheet.p?.fontFamily).equals('NotoSansJP');
      check(styleSheet.p?.color).equals(theme.textTheme.bodyMedium?.color);
      check(styleSheet.blockquoteDecoration).isA<BoxDecoration>();
      final blockquote = styleSheet.blockquoteDecoration! as BoxDecoration;
      check(blockquote.color).equals(theme.colorScheme.surfaceContainerHighest);
      final codeblock = styleSheet.codeblockDecoration! as BoxDecoration;
      check(codeblock.color).equals(theme.cardColor);
    });

    testWidgets(
      'textColor と codeBackgroundColor の指定および cardTheme.color が反映されること',
      (tester) async {
        late MarkdownStyleSheet styleSheet;
        const customTextColor = Colors.teal;
        const customCodeBgColor = Colors.amber;
        const customCardColor = Colors.brown;
        final theme = AppTheme.light().copyWith(
          cardTheme: const CardThemeData(color: customCardColor),
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: theme,
            home: Builder(
              builder: (context) {
                styleSheet = context.markdownStyleSheet(
                  textColor: customTextColor,
                  codeBackgroundColor: customCodeBgColor,
                );
                return const SizedBox.shrink();
              },
            ),
          ),
        );

        check(styleSheet.p?.color).equals(customTextColor);
        check(styleSheet.h1?.color).equals(customTextColor);
        check(styleSheet.code?.color).equals(customTextColor);
        check(styleSheet.code?.backgroundColor).equals(customCodeBgColor);
        check(styleSheet.code?.fontFamily).equals('monospace');
        final codeblock = styleSheet.codeblockDecoration! as BoxDecoration;
        check(codeblock.color).equals(customCardColor);
      },
    );
  });
}
