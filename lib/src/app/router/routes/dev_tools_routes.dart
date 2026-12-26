// coverage:ignore-file
part of '../app_router.dart';

/// 開発者向けストレージ確認・編集画面のルート
@TypedGoRoute<DeveloperStorageRoute>(path: '/dev-tools/storage')
class DeveloperStorageRoute extends GoRouteData with $DeveloperStorageRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const DeveloperStorageScreen();
  }
}

/// 開発者向けLottieアニメーションデモ画面のルート
@TypedGoRoute<DeveloperLottieRoute>(path: '/dev-tools/lottie')
class DeveloperLottieRoute extends GoRouteData with $DeveloperLottieRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const LottieDemoScreen();
  }
}

/// 開発者向けPush通知・ディープリンク検証デモ画面のルート
@TypedGoRoute<PushNotificationDemoRoute>(path: '/dev-tools/notification')
class PushNotificationDemoRoute extends GoRouteData
    with $PushNotificationDemoRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const PushNotificationDemoScreen();
  }
}

/// 開発者向け画像キャッシュデモ画面のルート
@TypedGoRoute<ImageCacheDemoRoute>(path: '/dev-tools/image-cache')
class ImageCacheDemoRoute extends GoRouteData with $ImageCacheDemoRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ImageCacheDemoScreen();
  }
}

/// 開発者向けパフォーマンス・再ビルド最適化デモ画面のルート
@TypedGoRoute<RebuildDemoRoute>(path: '/dev-tools/rebuild')
class RebuildDemoRoute extends GoRouteData with $RebuildDemoRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const RebuildDemoScreen();
  }
}

/// SNSシェア機能デモ画面のルート
@TypedGoRoute<ShareDemoRoute>(path: '/dev-tools/share')
class ShareDemoRoute extends GoRouteData with $ShareDemoRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ShareDemoScreen();
  }
}

/// 開発者向けサブスクリプション（モック課金）検証画面のルート
@TypedGoRoute<SubscriptionDevToolsRoute>(path: '/dev-tools/subscription')
class SubscriptionDevToolsRoute extends GoRouteData
    with $SubscriptionDevToolsRoute {
  /// コンストラクタ
  const new();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const SubscriptionDevToolsScreen();
  }
}
