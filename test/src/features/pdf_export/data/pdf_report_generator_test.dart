import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter/services.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_font_loader.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_report_generator.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_labels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

String _formatJaCount(int count) => '$count件';

String _formatEnCount(int count) => count == 1 ? '1 item' : '$count items';

void main() {
  const memoLabels = MemoReportLabels(
    reportTitle: 'メモ一覧レポート',
    appName: 'Flutter Sample',
    generatedAtLabel: '出力日時',
    scopeLabel: '対象範囲',
    scopeFiltered: '絞り込み適用中',
    scopeAll: 'すべてのメモ',
    totalCountLabel: '総件数',
    unsyncedCountLabel: '未同期',
    reminderCountLabel: 'リマインダー',
    categorySummaryLabel: 'カテゴリ別内訳',
    emptyMessage: '出力対象のメモがありません。',
    pageLabel: 'ページ',
    columnNo: 'No.',
    columnTitle: 'タイトル',
    columnCategory: 'カテゴリ',
    columnContent: '内容',
    columnUpdatedAt: '更新日時',
    columnReminder: 'リマインダー',
    columnSyncStatus: '同期状態',
    categoryNone: '未設定',
    categoryWork: '仕事',
    categoryPersonal: 'プライベート',
    categoryIdea: 'アイデア',
    syncedLabel: '同期済み',
    unsyncedLabel: '未同期',
    reminderNone: '-',
    formatCount: _formatJaCount,
  );

  const salesLabels = SalesReportLabels(
    reportTitle: '売上集計レポート',
    appName: 'Flutter Sample',
    generatedAtLabel: '出力日時',
    periodLabel: '集計期間',
    period7Days: '7日間',
    period14Days: '14日間',
    totalSalesLabel: '合計売上',
    dailyAverageLabel: '日別平均',
    maxSalesLabel: '最高売上',
    emptyMessage: '出力対象の売上データがありません。',
    pageLabel: 'ページ',
    columnNo: 'No.',
    columnDate: '日付',
    columnAmount: '売上金額',
    columnDiffFromAverage: '平均との差額',
  );

  late PdfFontLoader fontLoader;
  late PdfReportGenerator generator;

  setUp(() {
    final fontBytes = File('assets/fonts/NotoSansJP-Regular.ttf')
        .readAsBytesSync();
    fontLoader = PdfFontLoader(
      loadAsset: (_) async => ByteData.sublistView(fontBytes),
    );
    generator = PdfReportGenerator(fontLoader: fontLoader);
  });

  group('PdfReportGenerator', () {
    test('メモ一覧（複数ページ・長文・各種カテゴリ含む）から有効な %PDF- バイナリを生成すること', () async {
      final longContent = List.filled(40, '日本語の長いメモ本文です。').join();
      final memos = [
        for (var i = 0; i < 30; i++)
          MemoModel(
            id: 'memo-$i',
            userId: 'user-1',
            title: '日本語タイトル $i',
            content: i == 0 ? longContent : 'メモの内容 $i',
            createdAt: DateTime.utc(2026, 12, 1, 9),
            updatedAt: DateTime.utc(2026, 12, 5, 10, i % 60),
            category: switch (i % 4) {
              0 => MemoCategory.work,
              1 => MemoCategory.personal,
              2 => MemoCategory.idea,
              _ => null,
            },
            isSynced: i.isEven,
            reminderAt: i % 3 == 0 ? DateTime.utc(2026, 12, 10, 12) : null,
          ),
      ];

      final pdfBytes = await generator.generateMemoReport(
        memos: memos,
        generatedAt: DateTime.utc(2026, 12, 5, 15, 30),
        labels: memoLabels,
        isFiltered: true,
      );

      check(pdfBytes.length).isGreaterThan(1000);
      // PDFヘッダー "%PDF-" (0x25, 0x50, 0x44, 0x46, 0x2D) を検証
      check(pdfBytes.sublist(0, 5)).deepEquals([0x25, 0x50, 0x44, 0x46, 0x2D]);
    });

    test('改行の多いメモ本文・タイトルや英語表記でも停止せず有効な %PDF- を生成すること', () async {
      final manyLinebreaksContent = List.filled(125, 'あ').join('\n');
      final crlfTitle = List.filled(8, '改行タイトル').join('\r\n');
      final enLabels = memoLabels.copyWith(
        categoryWork: 'Work',
        formatCount: _formatEnCount,
      );

      final pdfBytes = await generator.generateMemoReport(
        memos: [
          MemoModel(
            id: 'multiline',
            userId: 'user-1',
            title: crlfTitle,
            content: manyLinebreaksContent,
            createdAt: DateTime.utc(2026, 12, 1, 9),
            updatedAt: DateTime.utc(2026, 12, 5, 10),
            category: MemoCategory.work,
          ),
        ],
        generatedAt: DateTime.utc(2026, 12, 5, 15, 30),
        labels: enLabels,
        isFiltered: false,
      );

      check(pdfBytes.length).isGreaterThan(1000);
      check(pdfBytes.sublist(0, 5)).deepEquals([0x25, 0x50, 0x44, 0x46, 0x2D]);
    });

    test('sanitizeText がサロゲートペア境界で絵文字を分断せず切り詰めること', () {
      // 'あ' * 59 + '😀' は UTF-16 長 61（上限 60 の境界に上位サロゲートが位置する）
      final emojiTitle = '${'あ' * 59}😀';
      final sanitizedTitle = PdfReportGenerator.sanitizeText(
        emojiTitle,
        maxLength: PdfReportGenerator.maxMemoTitleLength,
        maxLines: PdfReportGenerator.maxMemoTitleLines,
      );
      check(sanitizedTitle).equals('${'あ' * 59}...');
      check(sanitizedTitle.codeUnits.any((u) => u >= 0xD800 && u <= 0xDFFF))
          .isFalse();

      // サロゲートペアが境界にない通常文字列はそのまま maxLength で切る
      final plainTitle = 'あ' * 61;
      check(
        PdfReportGenerator.sanitizeText(
          plainTitle,
          maxLength: PdfReportGenerator.maxMemoTitleLength,
          maxLines: PdfReportGenerator.maxMemoTitleLines,
        ),
      ).equals('${'あ' * 60}...');

      // 本文境界 (249文字 + 絵文字 = 長さ 251) も分断しないこと
      final emojiContent = '${'あ' * 249}😀';
      final sanitizedContent = PdfReportGenerator.sanitizeText(
        emojiContent,
        maxLength: PdfReportGenerator.maxMemoContentLength,
        maxLines: PdfReportGenerator.maxMemoContentLines,
      );
      check(sanitizedContent).equals('${'あ' * 249}...');
    });

    test('絵文字境界タイトル・本文を含むメモでも有効な %PDF- を生成すること', () async {
      final pdfBytes = await generator.generateMemoReport(
        memos: [
          MemoModel(
            id: 'emoji-boundary',
            userId: 'user-1',
            title: '${'あ' * 59}😀',
            content: '${'あ' * 249}😀',
            createdAt: DateTime.utc(2026, 12, 1, 9),
            updatedAt: DateTime.utc(2026, 12, 5, 10),
          ),
        ],
        generatedAt: DateTime.utc(2026, 12, 5, 15, 30),
        labels: memoLabels,
        isFiltered: false,
      );

      check(pdfBytes.sublist(0, 5)).deepEquals([0x25, 0x50, 0x44, 0x46, 0x2D]);
    });

    test('メモが0件の場合でも有効な %PDF- バイナリを生成すること', () async {
      final pdfBytes = await generator.generateMemoReport(
        memos: const [],
        generatedAt: DateTime.utc(2026, 12, 5, 15, 30),
        labels: memoLabels,
        isFiltered: false,
      );

      check(pdfBytes.sublist(0, 5)).deepEquals([0x25, 0x50, 0x44, 0x46, 0x2D]);
    });

    test('売上集計レポートから有効な %PDF- バイナリを生成すること', () async {
      final pdfBytes = await generator.generateSalesReport(
        entries: const [
          (date: '9/12', amount: 12500),
          (date: '9/13', amount: 15000),
          (date: '9/14', amount: 17500),
        ],
        totalSales: 45000,
        dailyAverage: 15000,
        periodDisplayLabel: '7日間',
        generatedAt: DateTime.utc(2026, 12, 5, 15, 30),
        labels: salesLabels,
      );

      check(pdfBytes.length).isGreaterThan(1000);
      check(pdfBytes.sublist(0, 5)).deepEquals([0x25, 0x50, 0x44, 0x46, 0x2D]);
    });

    test('売上データが0件の場合でも有効な %PDF- バイナリを生成すること', () async {
      final pdfBytes = await generator.generateSalesReport(
        entries: const [],
        totalSales: 0,
        dailyAverage: 0,
        periodDisplayLabel: '7日間',
        generatedAt: DateTime.utc(2026, 12, 5, 15, 30),
        labels: salesLabels,
      );

      check(pdfBytes.sublist(0, 5)).deepEquals([0x25, 0x50, 0x44, 0x46, 0x2D]);
    });

    test('pdfReportGeneratorProvider からインスタンスを取得できること', () {
      final container = ProviderContainer(
        overrides: [pdfFontLoaderProvider.overrideWithValue(fontLoader)],
      );
      addTearDown(container.dispose);

      final instance = container.read(pdfReportGeneratorProvider);
      check(instance).isA<PdfReportGenerator>();
    });
  });
}
