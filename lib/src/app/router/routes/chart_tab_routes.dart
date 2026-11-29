part of '../app_router.dart';

/// 📊 グラフ入力画面ルート
class ChartInputRoute extends GoRouteData with $ChartInputRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ChartInputScreen();
  }
}

/// 📈 グラフ表示画面ルート
class ChartDisplayRoute extends GoRouteData with $ChartDisplayRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ChartDisplayScreen();
  }
}

/// 📉 売上推移チャート画面ルート
class SalesChartRoute extends GoRouteData with $SalesChartRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const SalesChartScreen();
  }
}

/// 📊 グラフタブのブランチデータ
class ChartBranch extends StatefulShellBranchData {
  /// コンストラクタ
  const new();
}

/// 📊 グラフタブのシェルブランチ定義
const chartShellBranch = TypedStatefulShellBranch<ChartBranch>(
  routes: <TypedRoute<RouteData>>[
    TypedGoRoute<ChartInputRoute>(
      path: '/chart-input',
      routes: [
        TypedGoRoute<ChartDisplayRoute>(path: 'display'),
        TypedGoRoute<SalesChartRoute>(path: 'sales'),
      ],
    ),
  ],
);
