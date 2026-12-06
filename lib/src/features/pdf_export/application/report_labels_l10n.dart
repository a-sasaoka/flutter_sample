import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_labels.dart';

/// ロケール文字列から対応する [AppLocalizations] を安全に解決する
AppLocalizations resolveReportAppLocalizations(String languageCode) {
  final matchedLocale = AppLocalizations.supportedLocales.firstWhere(
    (supported) => supported.languageCode == languageCode,
    orElse: () => AppLocalizations.supportedLocales.first,
  );
  return lookupAppLocalizations(matchedLocale);
}

/// [AppLocalizations] から [MemoReportLabels] を生成する
MemoReportLabels buildMemoReportLabels(AppLocalizations l10n) {
  return MemoReportLabels(
    reportTitle: l10n.pdfExportMemoReportTitle,
    appName: l10n.appTitle,
    generatedAtLabel: l10n.pdfExportGeneratedAtLabel,
    scopeLabel: l10n.pdfExportScopeLabel,
    scopeFiltered: l10n.pdfExportMemoFilterApplied,
    scopeAll: l10n.pdfExportMemoAllScope,
    totalCountLabel: l10n.pdfExportTotalCountLabel,
    unsyncedCountLabel: l10n.pdfExportUnsyncedCountLabel,
    reminderCountLabel: l10n.pdfExportReminderCountLabel,
    categorySummaryLabel: l10n.pdfExportCategorySummaryLabel,
    emptyMessage: l10n.pdfExportEmptyMemoReport,
    pageLabel: l10n.pdfExportPageLabel,
    columnNo: l10n.pdfExportColumnNo,
    columnTitle: l10n.pdfExportColumnTitle,
    columnCategory: l10n.pdfExportColumnCategory,
    columnContent: l10n.pdfExportColumnContent,
    columnUpdatedAt: l10n.pdfExportColumnUpdatedAt,
    columnReminder: l10n.pdfExportColumnReminder,
    columnSyncStatus: l10n.pdfExportColumnSyncStatus,
    categoryNone: l10n.pdfExportCategoryNone,
    categoryWork: l10n.memoCategoryWork,
    categoryPersonal: l10n.memoCategoryPersonal,
    categoryIdea: l10n.memoCategoryIdea,
    syncedLabel: l10n.memoSynced,
    unsyncedLabel: l10n.memoUnsynced,
    reminderNone: l10n.pdfExportReminderNone,
    formatCount: l10n.pdfExportFormattedCount,
  );
}

/// [AppLocalizations] から [SalesReportLabels] を生成する
SalesReportLabels buildSalesReportLabels(AppLocalizations l10n) {
  return SalesReportLabels(
    reportTitle: l10n.pdfExportSalesReportTitle,
    appName: l10n.appTitle,
    generatedAtLabel: l10n.pdfExportGeneratedAtLabel,
    periodLabel: l10n.pdfExportPeriodLabel,
    period7Days: l10n.salesChartPeriod7Days,
    period14Days: l10n.salesChartPeriod14Days,
    totalSalesLabel: l10n.salesChartTotalSales,
    dailyAverageLabel: l10n.salesChartDailyAverage,
    maxSalesLabel: l10n.pdfExportMaxSalesLabel,
    emptyMessage: l10n.pdfExportEmptySalesReport,
    pageLabel: l10n.pdfExportPageLabel,
    columnNo: l10n.pdfExportColumnNo,
    columnDate: l10n.pdfExportColumnDate,
    columnAmount: l10n.pdfExportColumnAmount,
    columnDiffFromAverage: l10n.pdfExportColumnDiffFromAverage,
  );
}
