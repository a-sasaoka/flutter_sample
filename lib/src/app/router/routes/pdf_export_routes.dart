part of '../app_router.dart';

/// 📄 日本語PDFレポート＆CSVエクスポート画面ルート
@TypedGoRoute<PdfExportRoute>(path: '/report-export')
class PdfExportRoute extends GoRouteData with $PdfExportRoute {
  /// コンストラクタ
  const new({this.source});

  /// 初期選択するレポート種別クエリ（'memos' または 'sales'）
  final String? source;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return PdfExportScreen(initialSource: ReportSource.fromQueryValue(source));
  }
}
