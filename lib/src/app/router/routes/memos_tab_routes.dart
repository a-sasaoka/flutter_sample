part of '../app_router.dart';

/// 📝 メモ一覧画面ルート
class MemosRoute extends GoRouteData with $MemosRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    String? action;
    String? memoId;
    try {
      action = state.uri.queryParameters['action'];
      memoId = state.uri.queryParameters['memoId'];
    } on Object catch (_) {
      action = null;
      memoId = null;
    }
    return MemoScreen(action: action, initialMemoId: memoId);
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
