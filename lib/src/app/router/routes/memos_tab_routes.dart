part of '../app_router.dart';

/// 📝 メモ一覧画面ルート
class MemosRoute extends GoRouteData with $MemosRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    String? action;
    try {
      action = state.uri.queryParameters['action'];
    } on Object catch (_) {
      action = null;
    }
    return MemoScreen(action: action);
  }
}

/// 📝 メモタブのブランチデータ
class MemosBranch extends StatefulShellBranchData {
  /// コンストラクタ
  const new();
}

/// 📝 メモタブのシェルブランチ定義
const memosShellBranch = TypedStatefulShellBranch<MemosBranch>(
  routes: <TypedRoute<RouteData>>[TypedGoRoute<MemosRoute>(path: '/memos')],
);
