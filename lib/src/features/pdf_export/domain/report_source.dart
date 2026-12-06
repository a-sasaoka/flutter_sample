import 'package:flutter_sample/l10n/app_localizations.dart';

/// レポート出力の対象データ種別
enum ReportSource {
  /// メモ一覧データ
  memos,

  /// 売上集計データ
  sales;

  /// クエリパラメータ文字列から [ReportSource] を安全に解決する
  static ReportSource fromQueryValue(String? value) {
    return switch (value) {
      'sales' => ReportSource.sales,
      'memos' || _ => ReportSource.memos,
    };
  }

  /// 多言語対応された表示ラベルを返す
  String label(AppLocalizations l10n) => switch (this) {
    ReportSource.memos => l10n.pdfExportSourceMemos,
    ReportSource.sales => l10n.pdfExportSourceSales,
  };
}
