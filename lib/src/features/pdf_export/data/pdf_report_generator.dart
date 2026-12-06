import 'package:flutter/foundation.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_font_loader.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_labels.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pdf_report_generator.g.dart';

/// メモ一覧および売上集計データから日本語対応 PDF 帳票（A4）を動的生成するジェネレーター
class PdfReportGenerator {
  /// コンストラクタ
  const new({required this._fontLoader});

  /// PDF テーブルセル内のタイトル最大文字数
  static const int maxMemoTitleLength = 60;

  /// PDF テーブルセル内のタイトル最大行数
  static const int maxMemoTitleLines = 3;

  /// PDF テーブルセル内の本文最大文字数（1行が1ページを超える溢れ防止）
  static const int maxMemoContentLength = 250;

  /// PDF テーブルセル内の本文最大行数（改行過多による1ページ溢れ防止）
  static const int maxMemoContentLines = 12;

  static const PdfColor _primaryColor = PdfColor.fromInt(0xFF4F46E5);
  static const PdfColor _headerBgColor = PdfColor.fromInt(0xFFEEF2FF);
  static const PdfColor _summaryBgColor = PdfColor.fromInt(0xFFF8FAFC);
  static const PdfColor _borderColor = PdfColor.fromInt(0xFFE2E8F0);
  static const PdfColor _mutedTextColor = PdfColor.fromInt(0xFF64748B);
  static const PdfColor _oddRowColor = PdfColor.fromInt(0xFFF8FAFC);

  final PdfFontLoader _fontLoader;

  /// メモ一覧レポートの PDF バイナリ（[Uint8List]）を生成する
  Future<Uint8List> generateMemoReport({
    required List<MemoModel> memos,
    required DateTime generatedAt,
    required MemoReportLabels labels,
    required bool isFiltered,
    PdfPageFormat format = PdfPageFormat.a4,
  }) async {
    final font = await _fontLoader.loadJapaneseFont();
    final document = _createDocument(font);
    final dateTimeFormat = DateFormat('yyyy/MM/dd HH:mm');
    final localGeneratedAt = generatedAt.toLocal();

    final totalCount = memos.length;
    final unsyncedCount = memos.where((m) => !m.isSynced).length;
    final reminderCount = memos.where((m) => m.reminderAt != null).length;

    final categoryBreakdown = _buildCategoryBreakdown(memos, labels);

    document.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(32),
        maxPages: 100,
        header: (context) => _buildHeader(
          title: labels.reportTitle,
          generatedAtLabel: labels.generatedAtLabel,
          generatedAtText: dateTimeFormat.format(localGeneratedAt),
          badgeLabel:
              '${labels.scopeLabel}: '
              '${isFiltered ? labels.scopeFiltered : labels.scopeAll}',
        ),
        footer: (context) => _buildFooter(
          appName: labels.appName,
          pageLabel: labels.pageLabel,
          pageNumber: context.pageNumber,
          pagesCount: context.pagesCount,
        ),
        build: (context) => [
          pw.SizedBox(height: 12),
          pw.Row(
            children: [
              pw.Expanded(
                child: _buildSummaryBox(
                  label: labels.totalCountLabel,
                  value: labels.formatCount(totalCount),
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildSummaryBox(
                  label: labels.unsyncedCountLabel,
                  value: labels.formatCount(unsyncedCount),
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildSummaryBox(
                  label: labels.reminderCountLabel,
                  value: labels.formatCount(reminderCount),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Container(
            width: double.infinity,
            padding: const pw.EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: pw.BoxDecoration(
              color: _summaryBgColor,
              border: pw.Border.all(color: _borderColor, width: 0.5),
              borderRadius: pw.BorderRadius.circular(4),
            ),
            child: pw.Text(
              '${labels.categorySummaryLabel}: $categoryBreakdown',
              style: const pw.TextStyle(fontSize: 9, color: _mutedTextColor),
            ),
          ),
          pw.SizedBox(height: 16),
          if (memos.isEmpty)
            _buildEmptyBox(labels.emptyMessage)
          else
            pw.TableHelper.fromTextArray(
              context: context,
              headers: [
                labels.columnNo,
                labels.columnTitle,
                labels.columnCategory,
                labels.columnContent,
                labels.columnUpdatedAt,
                labels.columnReminder,
                labels.columnSyncStatus,
              ],
              data: [
                for (final (index, memo) in memos.indexed)
                  [
                    '${index + 1}',
                    sanitizeText(
                      memo.title,
                      maxLength: maxMemoTitleLength,
                      maxLines: maxMemoTitleLines,
                    ),
                    labels.categoryLabel(memo.category),
                    sanitizeText(
                      memo.content,
                      maxLength: maxMemoContentLength,
                      maxLines: maxMemoContentLines,
                    ),
                    dateTimeFormat.format(memo.updatedAt.toLocal()),
                    if (memo.reminderAt case final reminder?)
                      dateTimeFormat.format(reminder.toLocal())
                    else
                      labels.reminderNone,
                    if (memo.isSynced)
                      labels.syncedLabel
                    else
                      labels.unsyncedLabel,
                  ],
              ],
              headerStyle: const pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _primaryColor,
              ),
              cellStyle: const pw.TextStyle(fontSize: 8),
              headerDecoration: const pw.BoxDecoration(color: _headerBgColor),
              oddRowDecoration: const pw.BoxDecoration(color: _oddRowColor),
              border: pw.TableBorder.all(color: _borderColor, width: 0.5),
              cellAlignments: const {
                0: pw.Alignment.topCenter,
                4: pw.Alignment.topCenter,
                5: pw.Alignment.topCenter,
                6: pw.Alignment.topCenter,
              },
              columnWidths: const {
                0: pw.FixedColumnWidth(24),
                1: pw.FlexColumnWidth(2),
                2: pw.FlexColumnWidth(1.3),
                3: pw.FlexColumnWidth(3.2),
                4: pw.FixedColumnWidth(72),
                5: pw.FixedColumnWidth(72),
                6: pw.FixedColumnWidth(48),
              },
            ),
        ],
      ),
    );

    return await document.save();
  }

  /// 売上集計レポートの PDF バイナリ（[Uint8List]）を生成する
  Future<Uint8List> generateSalesReport({
    required List<({String date, int amount})> entries,
    required int totalSales,
    required int dailyAverage,
    required String periodDisplayLabel,
    required DateTime generatedAt,
    required SalesReportLabels labels,
    PdfPageFormat format = PdfPageFormat.a4,
  }) async {
    final font = await _fontLoader.loadJapaneseFont();
    final document = _createDocument(font);
    final dateTimeFormat = DateFormat('yyyy/MM/dd HH:mm');
    final currencyFormat = NumberFormat('#,##0');
    final localGeneratedAt = generatedAt.toLocal();

    final maxEntry = entries.isEmpty
        ? null
        : entries.reduce((a, b) => a.amount >= b.amount ? a : b);

    document.addPage(
      pw.MultiPage(
        pageFormat: format,
        margin: const pw.EdgeInsets.all(32),
        maxPages: 100,
        header: (context) => _buildHeader(
          title: labels.reportTitle,
          generatedAtLabel: labels.generatedAtLabel,
          generatedAtText: dateTimeFormat.format(localGeneratedAt),
          badgeLabel: '${labels.periodLabel}: $periodDisplayLabel',
        ),
        footer: (context) => _buildFooter(
          appName: labels.appName,
          pageLabel: labels.pageLabel,
          pageNumber: context.pageNumber,
          pagesCount: context.pagesCount,
        ),
        build: (context) => [
          pw.SizedBox(height: 12),
          pw.Row(
            children: [
              pw.Expanded(
                child: _buildSummaryBox(
                  label: labels.totalSalesLabel,
                  value: '¥${currencyFormat.format(totalSales)}',
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildSummaryBox(
                  label: labels.dailyAverageLabel,
                  value: '¥${currencyFormat.format(dailyAverage)}',
                ),
              ),
              pw.SizedBox(width: 8),
              pw.Expanded(
                child: _buildSummaryBox(
                  label: labels.maxSalesLabel,
                  value: maxEntry == null
                      ? '-'
                      : '${maxEntry.date} '
                            '(¥${currencyFormat.format(maxEntry.amount)})',
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 16),
          if (entries.isEmpty)
            _buildEmptyBox(labels.emptyMessage)
          else
            pw.TableHelper.fromTextArray(
              context: context,
              headers: [
                labels.columnNo,
                labels.columnDate,
                labels.columnAmount,
                labels.columnDiffFromAverage,
              ],
              data: [
                for (final (index, entry) in entries.indexed)
                  [
                    '${index + 1}',
                    entry.date,
                    '¥${currencyFormat.format(entry.amount)}',
                    _formatDiffFromAverage(
                      entry.amount - dailyAverage,
                      currencyFormat,
                    ),
                  ],
              ],
              headerStyle: const pw.TextStyle(
                fontSize: 9.5,
                fontWeight: pw.FontWeight.bold,
                color: _primaryColor,
              ),
              cellStyle: const pw.TextStyle(fontSize: 9.5),
              headerDecoration: const pw.BoxDecoration(color: _headerBgColor),
              oddRowDecoration: const pw.BoxDecoration(color: _oddRowColor),
              border: pw.TableBorder.all(color: _borderColor, width: 0.5),
              cellPadding: const pw.EdgeInsets.symmetric(
                horizontal: 8,
                vertical: 6,
              ),
              cellAlignments: const {
                0: pw.Alignment.center,
                2: pw.Alignment.centerRight,
                3: pw.Alignment.centerRight,
              },
              columnWidths: const {
                0: pw.FixedColumnWidth(36),
                1: pw.FlexColumnWidth(2),
                2: pw.FlexColumnWidth(2),
                3: pw.FlexColumnWidth(2),
              },
            ),
        ],
      ),
    );

    return await document.save();
  }

  pw.Document _createDocument(pw.Font font) {
    return pw.Document(
      theme: pw.ThemeData.withFont(
        base: font,
        bold: font,
        italic: font,
        boldItalic: font,
        fontFallback: [font],
      ),
    );
  }

  pw.Widget _buildHeader({
    required String title,
    required String generatedAtLabel,
    required String generatedAtText,
    required String badgeLabel,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(bottom: 10),
      decoration: const pw.BoxDecoration(
        border: pw.Border(
          bottom: pw.BorderSide(color: _primaryColor, width: 1.5),
        ),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.end,
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                title,
                style: const pw.TextStyle(
                  fontSize: 18,
                  fontWeight: pw.FontWeight.bold,
                  color: _primaryColor,
                ),
              ),
              pw.SizedBox(height: 4),
              pw.Text(
                '$generatedAtLabel: $generatedAtText',
                style: const pw.TextStyle(fontSize: 9, color: _mutedTextColor),
              ),
            ],
          ),
          pw.Container(
            padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: const pw.BoxDecoration(
              color: _headerBgColor,
              borderRadius: pw.BorderRadius.all(pw.Radius.circular(4)),
            ),
            child: pw.Text(
              badgeLabel,
              style: const pw.TextStyle(
                fontSize: 8.5,
                fontWeight: pw.FontWeight.bold,
                color: _primaryColor,
              ),
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildFooter({
    required String appName,
    required String pageLabel,
    required int pageNumber,
    required int pagesCount,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.only(top: 8),
      decoration: const pw.BoxDecoration(
        border: pw.Border(top: pw.BorderSide(color: _borderColor, width: 0.5)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          pw.Text(
            appName,
            style: const pw.TextStyle(fontSize: 8.5, color: _mutedTextColor),
          ),
          pw.Text(
            '$pageLabel $pageNumber / $pagesCount',
            style: const pw.TextStyle(fontSize: 8.5, color: _mutedTextColor),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildSummaryBox({required String label, required String value}) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: pw.BoxDecoration(
        color: _summaryBgColor,
        border: pw.Border.all(color: _borderColor, width: 0.8),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(
            label,
            style: const pw.TextStyle(fontSize: 8.5, color: _mutedTextColor),
          ),
          pw.SizedBox(height: 4),
          pw.Text(
            value,
            style: const pw.TextStyle(
              fontSize: 12,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _buildEmptyBox(String message) {
    return pw.Container(
      width: double.infinity,
      padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 32),
      decoration: pw.BoxDecoration(
        color: _summaryBgColor,
        border: pw.Border.all(color: _borderColor),
        borderRadius: pw.BorderRadius.circular(6),
      ),
      child: pw.Center(
        child: pw.Text(
          message,
          style: const pw.TextStyle(fontSize: 11, color: _mutedTextColor),
        ),
      ),
    );
  }

  String _buildCategoryBreakdown(
    List<MemoModel> memos,
    MemoReportLabels labels,
  ) {
    final workCount = memos
        .where((m) => m.category == MemoCategory.work)
        .length;
    final personalCount = memos
        .where((m) => m.category == MemoCategory.personal)
        .length;
    final ideaCount = memos
        .where((m) => m.category == MemoCategory.idea)
        .length;
    final noneCount = memos.where((m) => m.category == null).length;

    return '${labels.categoryWork}: ${labels.formatCount(workCount)} / '
        '${labels.categoryPersonal}: ${labels.formatCount(personalCount)} / '
        '${labels.categoryIdea}: ${labels.formatCount(ideaCount)} / '
        '${labels.categoryNone}: ${labels.formatCount(noneCount)}';
  }

  String _formatDiffFromAverage(int diff, NumberFormat formatter) {
    if (diff > 0) {
      return '+¥${formatter.format(diff)}';
    }
    if (diff < 0) {
      return '-¥${formatter.format(diff.abs())}';
    }
    return '¥0';
  }

  /// PDF テーブルセル表示用に文字列の改行数・文字数（サロゲートペア境界維持）を制限する
  @visibleForTesting
  static String sanitizeText(
    String text, {
    required int maxLength,
    required int maxLines,
  }) {
    final normalized = text
        .trim()
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n');
    final lines = normalized.split('\n');
    var truncated = false;
    var bounded = normalized;
    if (lines.length > maxLines) {
      bounded = lines.take(maxLines).join('\n');
      truncated = true;
    }
    if (bounded.length > maxLength) {
      final lastUnit = bounded.codeUnitAt(maxLength - 1);
      final end = lastUnit >= 0xD800 && lastUnit <= 0xDBFF
          ? maxLength - 1
          : maxLength;
      bounded = bounded.substring(0, end);
      truncated = true;
    }
    return truncated ? '$bounded...' : bounded;
  }
}

/// [PdfReportGenerator] を提供するプロバイダー
@riverpod
PdfReportGenerator pdfReportGenerator(Ref ref) {
  return PdfReportGenerator(fontLoader: ref.watch(pdfFontLoaderProvider));
}
