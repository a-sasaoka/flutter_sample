import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_labels.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'csv_report_generator.g.dart';

/// RFC 4180 準拠の CSV 文字列およびバイト列（UTF-8 BOM 選択可）を生成するジェネレーター
class CsvReportGenerator {
  /// コンストラクタ
  const new();

  /// UTF-8 BOM の先頭3バイト
  static const List<int> utf8Bom = [0xEF, 0xBB, 0xBF];

  static final RegExp _formulaPrefixPattern = RegExp(r'^[=+\-@\t\r\n]');

  /// Excel 等の表計算ソフトで数式として解釈される先頭文字を中和する
  static String neutralizeFormulaValue(String value) {
    if (_formulaPrefixPattern.hasMatch(value)) {
      return "'$value";
    }
    return value;
  }

  /// 1フィールドを RFC 4180 規則に従って安全にエスケープする
  String escapeField(String value) {
    final needsQuotes =
        value.contains(',') ||
        value.contains('"') ||
        value.contains('\n') ||
        value.contains('\r');
    if (!needsQuotes) {
      return value;
    }
    final escaped = value.replaceAll('"', '""');
    return '"$escaped"';
  }

  /// メモ一覧データから CSV 文字列を生成する
  String generateMemoCsvString({
    required List<MemoModel> memos,
    required MemoReportLabels labels,
  }) {
    final dateTimeFormat = DateFormat('yyyy-MM-dd HH:mm:ss');
    final rows = <List<String>>[
      [
        labels.columnNo,
        labels.columnTitle,
        labels.columnCategory,
        labels.columnContent,
        labels.columnUpdatedAt,
        labels.columnReminder,
        labels.columnSyncStatus,
      ],
      for (final (index, memo) in memos.indexed)
        [
          '${index + 1}',
          neutralizeFormulaValue(memo.title),
          labels.categoryLabel(memo.category),
          neutralizeFormulaValue(memo.content),
          dateTimeFormat.format(memo.updatedAt.toLocal()),
          if (memo.reminderAt case final reminder?)
            dateTimeFormat.format(reminder.toLocal())
          else
            '',
          if (memo.isSynced) labels.syncedLabel else labels.unsyncedLabel,
        ],
    ];

    return _encodeRows(rows);
  }

  /// 売上集計データから CSV 文字列を生成する
  String generateSalesCsvString({
    required List<({String date, int amount})> entries,
    required int dailyAverage,
    required SalesReportLabels labels,
  }) {
    final rows = <List<String>>[
      [
        labels.columnNo,
        labels.columnDate,
        labels.columnAmount,
        labels.columnDiffFromAverage,
      ],
      for (final (index, entry) in entries.indexed)
        [
          '${index + 1}',
          entry.date,
          '${entry.amount}',
          '${entry.amount - dailyAverage}',
        ],
    ];

    return _encodeRows(rows);
  }

  /// CSV 文字列を UTF-8 バイト列へ変換する（[includeBom] が true の場合は BOM を付与）
  Uint8List encodeCsvBytes(String csvContent, {required bool includeBom}) {
    final contentBytes = utf8.encode(csvContent);
    if (!includeBom) {
      return Uint8List.fromList(contentBytes);
    }
    return Uint8List.fromList([...utf8Bom, ...contentBytes]);
  }

  String _encodeRows(List<List<String>> rows) {
    return rows.map((row) => row.map(escapeField).join(',')).join('\r\n');
  }
}

/// [CsvReportGenerator] を提供するプロバイダー
@riverpod
CsvReportGenerator csvReportGenerator(Ref ref) => const CsvReportGenerator();
