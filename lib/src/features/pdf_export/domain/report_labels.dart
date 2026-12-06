import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'report_labels.freezed.dart';

/// メモ一覧レポート（PDF/CSV）で使用するローカライズ文言セット
@freezed
sealed class MemoReportLabels with _$MemoReportLabels {
  /// コンストラクタ
  const factory({
    required String reportTitle,
    required String appName,
    required String generatedAtLabel,
    required String scopeLabel,
    required String scopeFiltered,
    required String scopeAll,
    required String totalCountLabel,
    required String unsyncedCountLabel,
    required String reminderCountLabel,
    required String categorySummaryLabel,
    required String emptyMessage,
    required String pageLabel,
    required String columnNo,
    required String columnTitle,
    required String columnCategory,
    required String columnContent,
    required String columnUpdatedAt,
    required String columnReminder,
    required String columnSyncStatus,
    required String categoryNone,
    required String categoryWork,
    required String categoryPersonal,
    required String categoryIdea,
    required String syncedLabel,
    required String unsyncedLabel,
    required String reminderNone,
    required String Function(int count) formatCount,
  }) = _MemoReportLabels;

  const new _();

  /// [MemoCategory] に対応するラベル文字列を返す
  String categoryLabel(MemoCategory? category) => switch (category) {
    MemoCategory.work => categoryWork,
    MemoCategory.personal => categoryPersonal,
    MemoCategory.idea => categoryIdea,
    null => categoryNone,
  };
}

/// 売上集計レポート（PDF/CSV）で使用するローカライズ文言セット
@freezed
sealed class SalesReportLabels with _$SalesReportLabels {
  /// コンストラクタ
  const factory({
    required String reportTitle,
    required String appName,
    required String generatedAtLabel,
    required String periodLabel,
    required String period7Days,
    required String period14Days,
    required String totalSalesLabel,
    required String dailyAverageLabel,
    required String maxSalesLabel,
    required String emptyMessage,
    required String pageLabel,
    required String columnNo,
    required String columnDate,
    required String columnAmount,
    required String columnDiffFromAverage,
  }) = _SalesReportLabels;
}
