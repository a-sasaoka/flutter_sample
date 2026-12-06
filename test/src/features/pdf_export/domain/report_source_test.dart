import 'dart:typed_data';
import 'dart:ui';

import 'package:checks/checks.dart';
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/pdf_export/application/report_labels_l10n.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_preview_data.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('ReportSource', () {
    test('fromQueryValue で正常値と不正値を安全に解決できること', () {
      check(ReportSource.fromQueryValue('memos')).equals(ReportSource.memos);
      check(ReportSource.fromQueryValue('sales')).equals(ReportSource.sales);
      check(ReportSource.fromQueryValue('unknown')).equals(ReportSource.memos);
      check(ReportSource.fromQueryValue(null)).equals(ReportSource.memos);
    });

    test('label がロケールに応じた表示名を返すこと', () {
      final jaL10n = lookupAppLocalizations(const Locale('ja'));
      final enL10n = lookupAppLocalizations(const Locale('en'));

      check(ReportSource.memos.label(jaL10n)).equals('メモ一覧');
      check(ReportSource.sales.label(jaL10n)).equals('売上集計');
      check(ReportSource.memos.label(enL10n)).equals('Memos');
      check(ReportSource.sales.label(enL10n)).equals('Sales');
    });
  });

  group('ReportLabels & L10n Mapper & ReportPreviewData', () {
    test('resolveReportAppLocalizations が対応言語とフォールバックを解決すること', () {
      final jaL10n = resolveReportAppLocalizations('ja');
      final enL10n = resolveReportAppLocalizations('en');
      final fallbackL10n = resolveReportAppLocalizations('fr');

      check(jaL10n.pdfExportTitle).equals('レポート出力・プレビュー');
      check(enL10n.pdfExportTitle).equals('PDF & CSV Export');
      check(fallbackL10n.localeName)
          .equals(AppLocalizations.supportedLocales.first.languageCode);
    });

    test(
      'buildMemoReportLabels と categoryLabel・formatCount がロケール別に正しく動作すること',
      () {
        final jaL10n = resolveReportAppLocalizations('ja');
        final enL10n = resolveReportAppLocalizations('en');
        final jaLabels = buildMemoReportLabels(jaL10n);
        final enLabels = buildMemoReportLabels(enL10n);

        check(jaLabels.reportTitle).equals('メモ一覧レポート');
        check(jaLabels.categoryLabel(MemoCategory.work)).equals('仕事');
        check(jaLabels.categoryLabel(MemoCategory.personal)).equals('個人');
        check(jaLabels.categoryLabel(MemoCategory.idea)).equals('アイデア');
        check(jaLabels.categoryLabel(null)).equals('未設定');
        check(jaLabels.formatCount(0)).equals('0件');
        check(jaLabels.formatCount(3)).equals('3件');

        check(enLabels.formatCount(0)).equals('0 items');
        check(enLabels.formatCount(1)).equals('1 item');
        check(enLabels.formatCount(3)).equals('3 items');
      },
    );

    test('buildSalesReportLabels が正しく文言をマッピングすること', () {
      final jaL10n = resolveReportAppLocalizations('ja');
      final labels = buildSalesReportLabels(jaL10n);

      check(labels.reportTitle).equals('売上集計レポート');
      check(labels.period7Days).equals('7日間');
      check(labels.period14Days).equals('14日間');
      check(labels.columnDiffFromAverage).equals('平均との差額');
    });

    test('ReportPreviewData.toString がバイナリ配列を展開せずサイズと枚数だけを出力すること', () {
      final preview = ReportPreviewData(
        source: ReportSource.memos,
        pdfBytes: Uint8List.fromList([0x25, 0x50, 0x44]),
        pageImages: [
          Uint8List.fromList([1, 2]),
          Uint8List.fromList([3, 4]),
        ],
        fileBaseName: 'memos_report',
        recordCount: 5,
        generatedAt: DateTime.utc(2026, 12, 5),
      );

      final text = preview.toString();
      check(text).contains('pdfBytes: 3 bytes');
      check(text).contains('pageImages: 2 pages');
      check(text).not((it) => it.contains('[37, 80, 68]'));
    });
  });
}
