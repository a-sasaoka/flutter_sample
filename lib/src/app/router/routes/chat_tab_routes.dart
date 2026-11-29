part of '../app_router.dart';

/// 🤖 AIチャット画面ルート
class ChatRoute extends GoRouteData with $ChatRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ChatScreen();
  }
}

/// 🤖 チャットタブのブランチデータ
class ChatBranch extends StatefulShellBranchData {
  /// コンストラクタ
  const new();
}

/// 🤖 チャットタブのシェルブランチ定義
const chatShellBranch = TypedStatefulShellBranch<ChatBranch>(
  routes: <TypedRoute<RouteData>>[TypedGoRoute<ChatRoute>(path: '/chat')],
);
