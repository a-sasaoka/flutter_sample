import 'dart:convert';
import 'dart:typed_data';

import 'package:checks/checks.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/pdf_export/data/csv_report_generator.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_labels.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';

String _formatCount(int count) => '$count件';

void main() {
  const memoLabels = MemoReportLabels(
    reportTitle: 'メモ一覧レポート',
    appName: 'Sample',
    generatedAtLabel: '出力日時',
    scopeLabel: '対象範囲',
    scopeFiltered: '絞り込み',
    scopeAll: '全件',
    totalCountLabel: '総件数',
    unsyncedCountLabel: '未同期',
    reminderCountLabel: 'リマインダー',
    categorySummaryLabel: 'カテゴリ別',
    emptyMessage: '空です',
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
    formatCount: _formatCount,
  );

  const salesLabels = SalesReportLabels(
    reportTitle: '売上集計レポート',
    appName: 'Sample',
    generatedAtLabel: '出力日時',
    periodLabel: '集計期間',
    period7Days: '7日間',
    period14Days: '14日間',
    totalSalesLabel: '合計売上',
    dailyAverageLabel: '日別平均',
    maxSalesLabel: '最高売上',
    emptyMessage: '空です',
    pageLabel: 'ページ',
    columnNo: 'No.',
    columnDate: '日付',
    columnAmount: '売上金額',
    columnDiffFromAverage: '平均との差額',
  );

  group('CsvReportGenerator', () {
    const generator = CsvReportGenerator();

    test('escapeField がカンマ・ダブルクォート・改行を含む値をRFC 4180準拠でエスケープすること', () {
      check(generator.escapeField('通常テキスト')).equals('通常テキスト');
      check(generator.escapeField('りんご,みかん')).equals('"りんご,みかん"');
      check(generator.escapeField('He said "Hi"')).equals('"He said ""Hi"""');
      check(generator.escapeField('1行目\n2行目')).equals('"1行目\n2行目"');
      check(generator.escapeField('CRLF\r\nテスト')).equals('"CRLF\r\nテスト"');
    });

    test('generateMemoCsvString が日本語メモ・特殊文字・リマインダー有無を正しくCSV化すること', () {
      final memos = [
        MemoModel(
          id: '1',
          userId: 'u1',
          title: '定例, "重要"',
          content: '1行目\n2行目',
          createdAt: DateTime.utc(2026, 12, 1, 9),
          updatedAt: DateTime.utc(2026, 12, 5, 10, 30),
          category: MemoCategory.work,
          isSynced: true,
          reminderAt: DateTime.utc(2026, 12, 6, 8, 15),
        ),
        MemoModel(
          id: '2',
          userId: 'u1',
          title: 'シンプルメモ',
          content: 'メモ本文',
          createdAt: DateTime.utc(2026, 12, 2, 9),
          updatedAt: DateTime.utc(2026, 12, 5, 11),
        ),
      ];

      final csv = generator.generateMemoCsvString(
        memos: memos,
        labels: memoLabels,
      );
      final lines = csv.split('\r\n');

      check(lines[0]).equals('No.,タイトル,カテゴリ,内容,更新日時,リマインダー,同期状態');
      check(lines[1]).contains('1,"定例, ""重要""",仕事,"1行目\n2行目",');
      check(lines[1]).endsWith(',同期済み');
      check(lines[2]).contains('2,シンプルメモ,未設定,メモ本文,');
      check(lines[2]).endsWith(',,未同期');
    });

    test('generateMemoCsvString が空リストでもヘッダー行を出力すること', () {
      final csv = generator.generateMemoCsvString(
        memos: const [],
        labels: memoLabels,
      );
      check(csv).equals('No.,タイトル,カテゴリ,内容,更新日時,リマインダー,同期状態');
    });

    test('generateMemoCsvString が数式開始文字を含むタイトル・本文を中和してCSV化すること', () {
      final memos = [
        MemoModel(
          id: 'eq',
          userId: 'u1',
          title: '=1+1',
          content: '+SUM(A1:A2)',
          createdAt: DateTime.utc(2026, 12, 1, 9),
          updatedAt: DateTime.utc(2026, 12, 5, 10, 30),
        ),
        MemoModel(
          id: 'minus_at',
          userId: 'u1',
          title: '-100',
          content: '@NOW()',
          createdAt: DateTime.utc(2026, 12, 1, 9),
          updatedAt: DateTime.utc(2026, 12, 5, 10, 31),
        ),
        MemoModel(
          id: 'ctrl',
          userId: 'u1',
          title: '\tcmd',
          content: '\ncmd',
          createdAt: DateTime.utc(2026, 12, 1, 9),
          updatedAt: DateTime.utc(2026, 12, 5, 10, 32),
        ),
      ];

      final csv = generator.generateMemoCsvString(
        memos: memos,
        labels: memoLabels,
      );
      final lines = csv.split('\r\n');

      check(lines[1]).contains("1,'=1+1,未設定,'+SUM(A1:A2),");
      check(lines[2]).contains("2,'-100,未設定,'@NOW(),");
      check(lines[3]).contains("3,'\tcmd,未設定,\"'\ncmd\",");
    });

    test('generateSalesCsvString が売上データと平均との差額を正しくCSV化し負数を中和しないこと', () {
      final csv = generator.generateSalesCsvString(
        entries: const [
          (date: '9/12', amount: 12500),
          (date: '9/13', amount: 15000),
          (date: '9/14', amount: 17500),
        ],
        dailyAverage: 15000,
        labels: salesLabels,
      );

      check(csv).equals(
        'No.,日付,売上金額,平均との差額\r\n'
        '1,9/12,12500,-2500\r\n'
        '2,9/13,15000,0\r\n'
        '3,9/14,17500,2500',
      );
    });

    test('encodeCsvBytes が BOM ON/OFF に応じた UTF-8 バイト列を返すこと', () {
      const sample = 'タイトル,内容\r\n1,日本語';

      final withBom = generator.encodeCsvBytes(sample, includeBom: true);
      check(withBom.sublist(0, 3)).deepEquals([0xEF, 0xBB, 0xBF]);
      check(utf8.decode(withBom.sublist(3))).equals(sample);

      final withoutBom = generator.encodeCsvBytes(sample, includeBom: false);
      check(withoutBom).isA<Uint8List>();
      check(utf8.decode(withoutBom)).equals(sample);
    });

    test('csvReportGeneratorProvider からインスタンスを取得できること', () {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      final instance = container.read(csvReportGeneratorProvider);
      check(instance).isA<CsvReportGenerator>();
    });
  });
}
