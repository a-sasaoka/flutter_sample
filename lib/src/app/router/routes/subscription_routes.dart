part of '../app_router.dart';

/// 💎 サブスクリプション＆ペイウォール画面ルート
///
/// どのタブや開発者ツール画面（ルート直下）から `push` しても
/// `StatefulShellRoute` のページキー衝突が起きないようトップレベルに配置しています。
@TypedGoRoute<SubscriptionRoute>(path: '/settings/subscription')
class SubscriptionRoute extends GoRouteData with $SubscriptionRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const PaywallScreen();
  }
}
