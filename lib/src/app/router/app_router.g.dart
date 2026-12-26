// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_router.dart';

// **************************************************************************
// GoRouterGenerator
// **************************************************************************

List<RouteBase> get $appRoutes => [
  $loginRoute,
  $emailVerificationRoute,
  $developerStorageRoute,
  $developerLottieRoute,
  $pushNotificationDemoRoute,
  $imageCacheDemoRoute,
  $rebuildDemoRoute,
  $shareDemoRoute,
  $subscriptionDevToolsRoute,
  $termsRoute,
  $privacyPolicyRoute,
  $onboardingRoute,
  $pdfExportRoute,
  $appShellRouteData,
  $splashRoute,
  $subscriptionRoute,
];

RouteBase get $loginRoute => GoRouteData.$route(
  path: '/login',
  hasOverriddenOnExit: false,
  factory: $LoginRoute._fromState,
  routes: [
    GoRouteData.$route(
      path: 'signup',
      hasOverriddenOnExit: false,
      factory: $SignUpRoute._fromState,
    ),
  ],
);

mixin $LoginRoute on GoRouteData {
  static LoginRoute _fromState(GoRouterState state) =>
      LoginRoute(from: state.uri.queryParameters['from']);

  LoginRoute get _self => this as LoginRoute;

  @override
  String get location => GoRouteData.$location(
    '/login',
    queryParams: {if (_self.from != null) 'from': _self.from},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SignUpRoute on GoRouteData {
  static SignUpRoute _fromState(GoRouterState state) => const SignUpRoute();

  @override
  String get location => GoRouteData.$location('/login/signup');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $emailVerificationRoute => GoRouteData.$route(
  path: '/email-verification',
  hasOverriddenOnExit: false,
  factory: $EmailVerificationRoute._fromState,
);

mixin $EmailVerificationRoute on GoRouteData {
  static EmailVerificationRoute _fromState(GoRouterState state) =>
      const EmailVerificationRoute();

  @override
  String get location => GoRouteData.$location('/email-verification');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $developerStorageRoute => GoRouteData.$route(
  path: '/dev-tools/storage',
  hasOverriddenOnExit: false,
  factory: $DeveloperStorageRoute._fromState,
);

mixin $DeveloperStorageRoute on GoRouteData {
  static DeveloperStorageRoute _fromState(GoRouterState state) =>
      const DeveloperStorageRoute();

  @override
  String get location => GoRouteData.$location('/dev-tools/storage');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $developerLottieRoute => GoRouteData.$route(
  path: '/dev-tools/lottie',
  hasOverriddenOnExit: false,
  factory: $DeveloperLottieRoute._fromState,
);

mixin $DeveloperLottieRoute on GoRouteData {
  static DeveloperLottieRoute _fromState(GoRouterState state) =>
      const DeveloperLottieRoute();

  @override
  String get location => GoRouteData.$location('/dev-tools/lottie');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $pushNotificationDemoRoute => GoRouteData.$route(
  path: '/dev-tools/notification',
  hasOverriddenOnExit: false,
  factory: $PushNotificationDemoRoute._fromState,
);

mixin $PushNotificationDemoRoute on GoRouteData {
  static PushNotificationDemoRoute _fromState(GoRouterState state) =>
      const PushNotificationDemoRoute();

  @override
  String get location => GoRouteData.$location('/dev-tools/notification');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $imageCacheDemoRoute => GoRouteData.$route(
  path: '/dev-tools/image-cache',
  hasOverriddenOnExit: false,
  factory: $ImageCacheDemoRoute._fromState,
);

mixin $ImageCacheDemoRoute on GoRouteData {
  static ImageCacheDemoRoute _fromState(GoRouterState state) =>
      const ImageCacheDemoRoute();

  @override
  String get location => GoRouteData.$location('/dev-tools/image-cache');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $rebuildDemoRoute => GoRouteData.$route(
  path: '/dev-tools/rebuild',
  hasOverriddenOnExit: false,
  factory: $RebuildDemoRoute._fromState,
);

mixin $RebuildDemoRoute on GoRouteData {
  static RebuildDemoRoute _fromState(GoRouterState state) =>
      const RebuildDemoRoute();

  @override
  String get location => GoRouteData.$location('/dev-tools/rebuild');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $shareDemoRoute => GoRouteData.$route(
  path: '/dev-tools/share',
  hasOverriddenOnExit: false,
  factory: $ShareDemoRoute._fromState,
);

mixin $ShareDemoRoute on GoRouteData {
  static ShareDemoRoute _fromState(GoRouterState state) =>
      const ShareDemoRoute();

  @override
  String get location => GoRouteData.$location('/dev-tools/share');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $subscriptionDevToolsRoute => GoRouteData.$route(
  path: '/dev-tools/subscription',
  hasOverriddenOnExit: false,
  factory: $SubscriptionDevToolsRoute._fromState,
);

mixin $SubscriptionDevToolsRoute on GoRouteData {
  static SubscriptionDevToolsRoute _fromState(GoRouterState state) =>
      const SubscriptionDevToolsRoute();

  @override
  String get location => GoRouteData.$location('/dev-tools/subscription');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $termsRoute => GoRouteData.$route(
  path: '/terms',
  hasOverriddenOnExit: false,
  factory: $TermsRoute._fromState,
);

mixin $TermsRoute on GoRouteData {
  static TermsRoute _fromState(GoRouterState state) => const TermsRoute();

  @override
  String get location => GoRouteData.$location('/terms');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $privacyPolicyRoute => GoRouteData.$route(
  path: '/privacy',
  hasOverriddenOnExit: false,
  factory: $PrivacyPolicyRoute._fromState,
);

mixin $PrivacyPolicyRoute on GoRouteData {
  static PrivacyPolicyRoute _fromState(GoRouterState state) =>
      const PrivacyPolicyRoute();

  @override
  String get location => GoRouteData.$location('/privacy');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $onboardingRoute => GoRouteData.$route(
  path: '/onboarding',
  hasOverriddenOnExit: false,
  factory: $OnboardingRoute._fromState,
);

mixin $OnboardingRoute on GoRouteData {
  static OnboardingRoute _fromState(GoRouterState state) =>
      const OnboardingRoute();

  @override
  String get location => GoRouteData.$location('/onboarding');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $pdfExportRoute => GoRouteData.$route(
  path: '/report-export',
  hasOverriddenOnExit: false,
  factory: $PdfExportRoute._fromState,
);

mixin $PdfExportRoute on GoRouteData {
  static PdfExportRoute _fromState(GoRouterState state) =>
      PdfExportRoute(source: state.uri.queryParameters['source']);

  PdfExportRoute get _self => this as PdfExportRoute;

  @override
  String get location => GoRouteData.$location(
    '/report-export',
    queryParams: {if (_self.source != null) 'source': _self.source},
  );

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $appShellRouteData => StatefulShellRouteData.$route(
  factory: $AppShellRouteDataExtension._fromState,
  branches: [
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/',
          hasOverriddenOnExit: false,
          factory: $HomeRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'map',
              hasOverriddenOnExit: false,
              factory: $MapRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'qr-scanner',
              hasOverriddenOnExit: false,
              factory: $QrScannerRoute._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'history',
                  hasOverriddenOnExit: false,
                  factory: $QrScannerHistoryRoute._fromState,
                ),
              ],
            ),
            GoRouteData.$route(
              path: 'settings',
              hasOverriddenOnExit: false,
              factory: $SettingsRoute._fromState,
              routes: [
                GoRouteData.$route(
                  path: 'profile',
                  hasOverriddenOnExit: false,
                  factory: $ProfileEditRoute._fromState,
                ),
              ],
            ),
            GoRouteData.$route(
              path: 'reset-password',
              hasOverriddenOnExit: false,
              factory: $ResetPasswordRoute._fromState,
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/chat',
          hasOverriddenOnExit: false,
          factory: $ChatRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/memos',
          hasOverriddenOnExit: false,
          factory: $MemosRoute._fromState,
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/chart-input',
          hasOverriddenOnExit: false,
          factory: $ChartInputRoute._fromState,
          routes: [
            GoRouteData.$route(
              path: 'display',
              hasOverriddenOnExit: false,
              factory: $ChartDisplayRoute._fromState,
            ),
            GoRouteData.$route(
              path: 'sales',
              hasOverriddenOnExit: false,
              factory: $SalesChartRoute._fromState,
            ),
          ],
        ),
      ],
    ),
    StatefulShellBranchData.$branch(
      routes: [
        GoRouteData.$route(
          path: '/users',
          hasOverriddenOnExit: false,
          factory: $UserListRoute._fromState,
        ),
      ],
    ),
  ],
);

extension $AppShellRouteDataExtension on AppShellRouteData {
  static AppShellRouteData _fromState(GoRouterState state) =>
      const AppShellRouteData();
}

mixin $HomeRoute on GoRouteData {
  static HomeRoute _fromState(GoRouterState state) => const HomeRoute();

  @override
  String get location => GoRouteData.$location('/');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $MapRoute on GoRouteData {
  static MapRoute _fromState(GoRouterState state) => const MapRoute();

  @override
  String get location => GoRouteData.$location('/map');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $QrScannerRoute on GoRouteData {
  static QrScannerRoute _fromState(GoRouterState state) =>
      const QrScannerRoute();

  @override
  String get location => GoRouteData.$location('/qr-scanner');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $QrScannerHistoryRoute on GoRouteData {
  static QrScannerHistoryRoute _fromState(GoRouterState state) =>
      const QrScannerHistoryRoute();

  @override
  String get location => GoRouteData.$location('/qr-scanner/history');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SettingsRoute on GoRouteData {
  static SettingsRoute _fromState(GoRouterState state) => const SettingsRoute();

  @override
  String get location => GoRouteData.$location('/settings');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ProfileEditRoute on GoRouteData {
  static ProfileEditRoute _fromState(GoRouterState state) =>
      const ProfileEditRoute();

  @override
  String get location => GoRouteData.$location('/settings/profile');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ResetPasswordRoute on GoRouteData {
  static ResetPasswordRoute _fromState(GoRouterState state) =>
      const ResetPasswordRoute();

  @override
  String get location => GoRouteData.$location('/reset-password');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ChatRoute on GoRouteData {
  static ChatRoute _fromState(GoRouterState state) => const ChatRoute();

  @override
  String get location => GoRouteData.$location('/chat');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $MemosRoute on GoRouteData {
  static MemosRoute _fromState(GoRouterState state) => const MemosRoute();

  @override
  String get location => GoRouteData.$location('/memos');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ChartInputRoute on GoRouteData {
  static ChartInputRoute _fromState(GoRouterState state) =>
      const ChartInputRoute();

  @override
  String get location => GoRouteData.$location('/chart-input');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $ChartDisplayRoute on GoRouteData {
  static ChartDisplayRoute _fromState(GoRouterState state) =>
      const ChartDisplayRoute();

  @override
  String get location => GoRouteData.$location('/chart-input/display');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $SalesChartRoute on GoRouteData {
  static SalesChartRoute _fromState(GoRouterState state) =>
      const SalesChartRoute();

  @override
  String get location => GoRouteData.$location('/chart-input/sales');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

mixin $UserListRoute on GoRouteData {
  static UserListRoute _fromState(GoRouterState state) => const UserListRoute();

  @override
  String get location => GoRouteData.$location('/users');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $splashRoute => GoRouteData.$route(
  path: '/splash',
  hasOverriddenOnExit: false,
  factory: $SplashRoute._fromState,
);

mixin $SplashRoute on GoRouteData {
  static SplashRoute _fromState(GoRouterState state) => const SplashRoute();

  @override
  String get location => GoRouteData.$location('/splash');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

RouteBase get $subscriptionRoute => GoRouteData.$route(
  path: '/settings/subscription',
  hasOverriddenOnExit: false,
  factory: $SubscriptionRoute._fromState,
);

mixin $SubscriptionRoute on GoRouteData {
  static SubscriptionRoute _fromState(GoRouterState state) =>
      const SubscriptionRoute();

  @override
  String get location => GoRouteData.$location('/settings/subscription');

  @override
  void go(BuildContext context) => context.go(location);

  @override
  Future<T?> push<T>(BuildContext context) => context.push<T>(location);

  @override
  void pushReplacement(BuildContext context) =>
      context.pushReplacement(location);

  @override
  void replace(BuildContext context) => context.replace(location);
}

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 🌐 GoRouterのインスタンスをRiverpodで提供

@ProviderFor(router)
final routerProvider = RouterProvider._();

/// 🌐 GoRouterのインスタンスをRiverpodで提供

final class RouterProvider
    extends $FunctionalProvider<GoRouter, GoRouter, GoRouter>
    with $Provider<GoRouter> {
  /// 🌐 GoRouterのインスタンスをRiverpodで提供
  RouterProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'routerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$routerHash();

  @$internal
  @override
  $ProviderElement<GoRouter> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GoRouter create(Ref ref) {
    return router(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GoRouter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GoRouter>(value),
    );
  }
}

String _$routerHash() => r'05b482dd521309c7af68ca849db1b9a18a6148e5';
