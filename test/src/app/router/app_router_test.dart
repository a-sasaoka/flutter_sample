// ignore_for_file: prefer_const_constructors, document_ignores
import 'dart:async';

import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/app/router/app_router.dart';
import 'package:flutter_sample/src/app/router/main_shell_screen.dart';
import 'package:flutter_sample/src/core/analytics/analytics_service.dart';
import 'package:flutter_sample/src/core/analytics/typed_route_analytics_observer.dart';
import 'package:flutter_sample/src/core/config/env_config.dart';
import 'package:flutter_sample/src/core/config/feature_flags.dart';
import 'package:flutter_sample/src/core/config/feature_flags_provider.dart';
import 'package:flutter_sample/src/core/config/flavor_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/core/widgets/not_found_screen.dart';
import 'package:flutter_sample/src/features/app_lock/application/app_lock_service.dart';
import 'package:flutter_sample/src/features/app_lock/domain/app_lock_state.dart';
import 'package:flutter_sample/src/features/auth/application/auth_state_notifier.dart';
import 'package:flutter_sample/src/features/auth/application/firebase_auth_state_notifier.dart';
import 'package:flutter_sample/src/features/auth/presentation/firebase_email_verification_screen.dart';
import 'package:flutter_sample/src/features/auth/presentation/firebase_login_screen.dart';
import 'package:flutter_sample/src/features/auth/presentation/firebase_reset_password_screen.dart';
import 'package:flutter_sample/src/features/auth/presentation/firebase_sign_up_screen.dart';
import 'package:flutter_sample/src/features/auth/presentation/login_screen.dart';
import 'package:flutter_sample/src/features/chart/presentation/chart_display_screen.dart';
import 'package:flutter_sample/src/features/chart/presentation/chart_input_screen.dart';
import 'package:flutter_sample/src/features/chart/presentation/sales_chart_screen.dart';
import 'package:flutter_sample/src/features/chat/data/chat_provider.dart';
import 'package:flutter_sample/src/features/chat/data/chat_repository.dart';
import 'package:flutter_sample/src/features/chat/presentation/chat_screen.dart';
import 'package:flutter_sample/src/features/dev_tools/presentation/developer_storage_screen.dart';
import 'package:flutter_sample/src/features/dev_tools/presentation/lottie_demo_screen.dart';
import 'package:flutter_sample/src/features/dev_tools/presentation/push_notification_demo_screen.dart';
import 'package:flutter_sample/src/features/dev_tools/presentation/rebuild_demo_screen.dart';
import 'package:flutter_sample/src/features/home/presentation/home_screen.dart';
import 'package:flutter_sample/src/features/home_widget/application/home_widget_service.dart';
import 'package:flutter_sample/src/features/legal/application/legal_document_provider.dart';
import 'package:flutter_sample/src/features/legal/domain/legal_document_type.dart';
import 'package:flutter_sample/src/features/legal/presentation/legal_document_screen.dart';
import 'package:flutter_sample/src/features/map/presentation/map_screen.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/memos/presentation/memo_screen.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_form_bottom_sheet.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';
import 'package:flutter_sample/src/features/onboarding/application/onboarding_notifier.dart';
import 'package:flutter_sample/src/features/onboarding/presentation/onboarding_screen.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:flutter_sample/src/features/pdf_export/presentation/pdf_export_screen.dart';
import 'package:flutter_sample/src/features/profile/presentation/profile_edit_screen.dart';
import 'package:flutter_sample/src/features/qr_scanner/presentation/qr_scanner_history_screen.dart';
import 'package:flutter_sample/src/features/qr_scanner/presentation/qr_scanner_screen.dart';
import 'package:flutter_sample/src/features/settings/presentation/settings_screen.dart';
import 'package:flutter_sample/src/features/share/presentation/share_demo_screen.dart';
import 'package:flutter_sample/src/features/splash/presentation/splash_screen.dart';
import 'package:flutter_sample/src/features/splash/presentation/splash_state_provider.dart';
import 'package:flutter_sample/src/features/subscription/data/subscription_gateway.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/presentation/paywall_screen.dart';
import 'package:flutter_sample/src/features/subscription/presentation/subscription_dev_tools_screen.dart';
import 'package:flutter_sample/src/features/user/presentation/user_list_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../core/widgets/widgets_test_helper.dart';

class MockFirebaseAnalytics extends Mock implements FirebaseAnalytics;

class MockTalker extends Mock implements Talker;

class MockGoRouterState extends Mock implements GoRouterState;

class MockBuildContext extends Mock implements BuildContext;

class MockUser extends Mock implements User;

class MockStatefulNavigationShell extends Mock
    implements StatefulNavigationShell {
  @override
  String toString({DiagnosticLevel minLevel = DiagnosticLevel.info}) =>
      super.toString();
}

class MockChatRepository extends Mock implements ChatRepository;

class MockMemoRepository extends Mock implements MemoRepository;

class MockHomeWidgetService extends Mock implements HomeWidgetService;

class MockSubscriptionGateway extends Mock implements SubscriptionGateway;

// --- SplashStateのフェイク定義 ---
class FakeSplashState extends SplashState {
  new({required this.initialValue});
  final bool initialValue;

  @override
  bool build() => initialValue;
}

class _FakeAuthStateNotifier extends AuthStateNotifier {
  new({required this.isLoggedIn});
  final bool isLoggedIn;
  @override
  Future<bool> build() async => isLoggedIn;

  void changeState({required bool value}) {
    state = AsyncData(value);
  }
}

class _FakeFirebaseAuthStateNotifier extends FirebaseAuthStateNotifier {
  new({required this.isLoggedIn, this.mockUser});
  final bool isLoggedIn;
  final User? mockUser;

  @override
  AsyncValue<User?> build() {
    return isLoggedIn ? AsyncData(mockUser) : const AsyncData(null);
  }

  // 外部からFirebaseのログイン状態を強制的に変更するメソッド
  void changeState(User? user) {
    state = AsyncData(user);
  }
}

class _FakeOnboardingNotifier extends OnboardingNotifier {
  new({required this.completed});
  final bool completed;

  @override
  FutureOr<bool> build() => completed;

  @override
  Future<void> complete() async {
    state = const AsyncData(true);
  }
}

class _FakeNotificationNotifier extends NotificationNotifier {
  new({this.initialState = const NotificationState.data()});
  final NotificationState initialState;

  @override
  NotificationState build() => initialState;

  NotificationState get notificationState => state;
  set notificationState(NotificationState newState) {
    state = newState;
  }

  @override
  NotificationPayload? consumeLatestPayload() {
    if (state case final NotificationStateData dataState) {
      final payload = dataState.latestPayload;
      if (payload != null) {
        state = dataState.copyWith(latestPayload: null);
        return payload;
      }
    }
    return null;
  }
}

class _FakeAppLockService extends AppLockService {
  new([this._initialState = const AppLockState.disabled()]);
  final AppLockState _initialState;

  @override
  Future<AppLockState> build() async => _initialState;
}

void main() {
  late MockFirebaseAnalytics mockAnalytics;
  late MockTalker mockTalker;
  late MockUser mockUser;
  late MockChatRepository mockChatRepository;
  late MockMemoRepository mockMemoRepository;
  late MockHomeWidgetService mockHomeWidgetService;
  late StreamController<Uri?> widgetClickedController;
  late MockAppLocalizations mockL10n;
  late List<LocalizationsDelegate<dynamic>> testLocalizations;

  setUp(() {
    mockAnalytics = MockFirebaseAnalytics();
    mockTalker = MockTalker();
    mockUser = MockUser();
    mockChatRepository = MockChatRepository();
    mockMemoRepository = MockMemoRepository();
    mockHomeWidgetService = MockHomeWidgetService();
    widgetClickedController = StreamController<Uri?>.broadcast();
    when(() => mockHomeWidgetService.getInitiallyLaunchedUri())
        .thenAnswer((_) async => null);
    when(() => mockHomeWidgetService.widgetClicked)
        .thenAnswer((_) => widgetClickedController.stream);
    addTearDown(widgetClickedController.close);
    mockL10n = MockAppLocalizations();

    testLocalizations = [
      MockLocalizationsDelegate(mockL10n),
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ];

    when(
      () => mockMemoRepository.getAllMemos(
        any(),
        syncUnsent: any(named: 'syncUnsent'),
      ),
    ).thenAnswer((_) async => <MemoModel>[]);
    when(() => mockMemoRepository.watchAllMemos(any()))
        .thenAnswer((_) => Stream.value(<MemoModel>[]));
    when(
      () => mockMemoRepository.fetchAndMergeRemoteMemos(
        any(),
        syncUnsent: any(named: 'syncUnsent'),
      ),
    ).thenAnswer((_) async {});

    when(() => mockUser.uid).thenReturn('dummy_uid_123');
    when(() => mockUser.emailVerified).thenReturn(true);
    when(() => mockUser.isAnonymous).thenReturn(false);
    when(() => mockUser.email).thenReturn('test@example.com');
    when(() => mockUser.displayName).thenReturn('Test User');
    when(() => mockUser.phoneNumber).thenReturn(null);
    when(() => mockUser.photoURL).thenReturn(null);
    when(() => mockUser.tenantId).thenReturn(null);
    when(() => mockUser.refreshToken).thenReturn('dummy_token');

    when(
      () => mockAnalytics.logScreenView(
        screenClass: any(named: 'screenClass'),
        screenName: any(named: 'screenName'),
      ),
    ).thenAnswer((_) async {});

    // Stub all l10n keys used in tests
    when(() => mockL10n.onboardingSkip).thenReturn('Skip');
    when(() => mockL10n.onboardingNext).thenReturn('Next');
    when(() => mockL10n.onboardingStart).thenReturn('Get Started');
    when(() => mockL10n.onboardingPage1Title).thenReturn('Page 1 Title');
    when(() => mockL10n.onboardingPage1Desc).thenReturn('Page 1 Desc');
    when(() => mockL10n.onboardingPage2Title).thenReturn('Page 2 Title');
    when(() => mockL10n.onboardingPage2Desc).thenReturn('Page 2 Desc');
    when(() => mockL10n.onboardingPage3Title).thenReturn('Page 3 Title');
    when(() => mockL10n.onboardingPage3Desc).thenReturn('Page 3 Desc');
    when(() => mockL10n.loginTitle).thenReturn('Login');
    when(() => mockL10n.loginEmailLabel).thenReturn('Email');
    when(() => mockL10n.loginPasswordLabel).thenReturn('Password');
    when(() => mockL10n.login).thenReturn('Login Button');
    when(() => mockL10n.loginButton).thenReturn('Login Button');
    // バリデーションメッセージのスタブ設定
    when(() => mockL10n.validationNotOnlyWhitespace)
        .thenReturn('Whitespace error');
    when(() => mockL10n.validationEmailRequired).thenReturn('Email required');
    when(() => mockL10n.validationEmailInvalid).thenReturn('Invalid email');
    when(() => mockL10n.validationPasswordRequired)
        .thenReturn('Password required');
    when(() => mockL10n.validationPasswordMinLength(any())).thenAnswer(
      (invocation) =>
          'Password min length ${invocation.positionalArguments[0]}',
    );
    when(() => mockL10n.signUp).thenReturn('Sign Up');
    when(() => mockL10n.googleSignUp).thenReturn('Google Sign Up');
    when(() => mockL10n.resetPassword).thenReturn('Forgot Password?');
    when(() => mockL10n.errorLoginFailed).thenReturn('Login Failed');
    when(() => mockL10n.errorUnknown).thenReturn('Unknown Error');
    when(() => mockL10n.ok).thenReturn('OK');
    when(() => mockL10n.close).thenReturn('Close');
    when(() => mockL10n.homeTitle).thenReturn('Home');
    when(() => mockL10n.mapTitle).thenReturn('Map');
    when(() => mockL10n.homeDescription).thenReturn('Home Desc');
    when(() => mockL10n.homeCurrentEnv).thenReturn('Current Env');
    when(() => mockL10n.homeToSettings).thenReturn('Settings');
    when(() => mockL10n.homeToUserList).thenReturn('User List');
    when(() => mockL10n.homeToResetPassword).thenReturn('Reset Password');
    when(() => mockL10n.homeToChat).thenReturn('AI Chat');
    when(() => mockL10n.homeToMemos).thenReturn('Memos');
    when(() => mockL10n.homeToGraph).thenReturn('Graph');
    when(() => mockL10n.homeToNotFound).thenReturn('404');
    when(() => mockL10n.homeQrScannerTitle).thenReturn('QR Scanner');
    when(() => mockL10n.homeGetAppInfo).thenReturn('App Info');
    when(() => mockL10n.homeAppName).thenReturn('App Name');
    when(() => mockL10n.homeBundleId).thenReturn('Bundle ID');
    when(() => mockL10n.homeCrashTest).thenReturn('Crash Test');
    when(() => mockL10n.homeAnalyticsTest).thenReturn('Analytics Test');
    when(() => mockL10n.developerLogTitle).thenReturn('Dev Log');
    when(() => mockL10n.versionUpTitle).thenReturn('Update');
    when(() => mockL10n.versionUpMessageOptional).thenReturn('Optional');
    when(() => mockL10n.versionUpMessageMandatory).thenReturn('Mandatory');
    when(() => mockL10n.versionUpUpdate).thenReturn('Update Button');
    when(() => mockL10n.versionUpCancel).thenReturn('Cancel Button');
    when(() => mockL10n.devStorageTitle).thenReturn('Storage');
    when(() => mockL10n.devLottieTitle).thenReturn('Lottie Demo');
    when(() => mockL10n.devNotificationTitle).thenReturn('Notification Demo');
    when(() => mockL10n.devImageCacheTitle).thenReturn('Image Cache Demo');
    when(() => mockL10n.devRebuildTitle).thenReturn('Rebuild Demo');
    when(() => mockL10n.homeShareTitle).thenReturn('SNS Share');
    when(() => mockL10n.shareTitle).thenReturn('SNS Share');
    when(() => mockL10n.notificationBannerTitle)
        .thenReturn('Notification Banner Title');
    when(() => mockL10n.notificationBannerBody)
        .thenReturn('Notification Banner Body');
    when(() => mockL10n.notificationBannerEnableButton).thenReturn('Enable');
    when(() => mockL10n.notificationBannerSettingsButton)
        .thenReturn('Settings');
    when(() => mockL10n.notificationBannerDismiss).thenReturn('Dismiss');
    when(() => mockL10n.chatTitle).thenReturn('Chat');
    when(() => mockL10n.memoTitle).thenReturn('Memo');
    when(() => mockL10n.navHome).thenReturn('Home');
    when(() => mockL10n.navChat).thenReturn('Chat');
    when(() => mockL10n.navMemos).thenReturn('Memo');
    when(() => mockL10n.navChart).thenReturn('Chart');
    when(() => mockL10n.navUsers).thenReturn('User');
    when(() => mockL10n.emailVerificationTitle)
        .thenReturn('Email Verification');
    when(() => mockL10n.emailVerificationDescription)
        .thenReturn('Verify Email');
    when(() => mockL10n.resendVerificationMail).thenReturn('Resend');
    when(() => mockL10n.emailVerificationWaiting).thenReturn('Waiting');
    when(() => mockL10n.checkVerificationStatus).thenReturn('Check Status');
    when(() => mockL10n.logout).thenReturn('Logout');
    when(() => mockL10n.chartClearAll).thenReturn('Clear All');
    when(() => mockL10n.chartClearConfirm).thenReturn('Confirm Clear');
    when(() => mockL10n.thinking).thenReturn('Thinking...');
    when(() => mockL10n.chatHint).thenReturn('Type a message');
    when(() => mockL10n.chatAttachImage).thenReturn('Attach Image');
    when(() => mockL10n.chatCamera).thenReturn('Camera');
    when(() => mockL10n.chatGallery).thenReturn('Gallery');
    when(() => mockL10n.chatRemoveImage).thenReturn('Remove Image');
    when(() => mockL10n.chatDefaultPromptWithImage)
        .thenReturn('Please describe this image in detail');
    when(() => mockL10n.memoSyncing).thenReturn('Syncing...');
    when(() => mockL10n.memoEmpty).thenReturn('No memos');
    when(() => mockL10n.memoSearchHint).thenReturn('Search memos');
    when(() => mockL10n.memoSynced).thenReturn('Synced');
    when(() => mockL10n.memoUnsynced).thenReturn('Unsynced');
    when(() => mockL10n.memoCategoryAll).thenReturn('All');
    when(() => mockL10n.memoCategoryWork).thenReturn('Work');
    when(() => mockL10n.memoCategoryPersonal).thenReturn('Personal');
    when(() => mockL10n.memoCategoryIdea).thenReturn('Idea');
    when(() => mockL10n.memoCategorySelect).thenReturn('Select Category');
    when(() => mockL10n.memoFilterUnsyncedOnly).thenReturn('Unsynced Only');
    when(() => mockL10n.memoSearchEmpty).thenReturn('No memos found');
    when(() => mockL10n.memoClearFilter).thenReturn('Clear Filter');
    when(() => mockL10n.userListTitle).thenReturn('User List');
    when(() => mockL10n.userListLastFetched(any()))
        .thenAnswer((inv) => 'Last Fetched: ${inv.positionalArguments[0]}');
    when(() => mockL10n.userListEmpty).thenReturn('No Users');
    when(() => mockL10n.userListFetchError).thenReturn('Fetch Error');
    when(() => mockL10n.userSearchHint).thenReturn('Search users...');
    when(() => mockL10n.userSearchEmpty).thenReturn('No matching users.');
    when(() => mockL10n.userClearFilter).thenReturn('Clear filter');
    when(() => mockL10n.chartLine).thenReturn('Line Chart');
    when(() => mockL10n.chartBar).thenReturn('Bar Chart');
    when(() => mockL10n.chartPie).thenReturn('Pie Chart');
    when(() => mockL10n.chartDisplayTitle(any()))
        .thenAnswer((inv) => 'Display: ${inv.positionalArguments[0]}');
    when(() => mockL10n.chartNoData).thenReturn('No Chart Data');
    when(() => mockL10n.chartDataList).thenReturn('Chart Data List');
    when(() => mockL10n.notFoundTitle).thenReturn('Page Not Found');
    when(() => mockL10n.notFoundMessage)
        .thenReturn('The page could not be found.');
    when(() => mockL10n.notFoundBackToHome).thenReturn('Back to Home');
    when(() => mockL10n.appTitle).thenReturn('Flutter Sample');
    when(() => mockL10n.memoAdd).thenReturn('Add Memo');
    when(() => mockL10n.memoEdit).thenReturn('Edit Memo');
    when(() => mockL10n.memoInputTitleHint).thenReturn('Title');
    when(() => mockL10n.memoInputContentHint).thenReturn('Content');
    when(() => mockL10n.memoSave).thenReturn('Save');
    when(() => mockL10n.memoViewList).thenReturn('List View');
    when(() => mockL10n.memoViewCalendar).thenReturn('Calendar View');
    when(() => mockL10n.memoCalendarFormatMonth).thenReturn('Month');
    when(() => mockL10n.memoCalendarFormatTwoWeeks).thenReturn('2 Weeks');
    when(() => mockL10n.memoCalendarFormatWeek).thenReturn('Week');
    when(() => mockL10n.memoCalendarSelectedDateCount(any()))
        .thenAnswer((inv) => '${inv.positionalArguments[0]} memo(s)');
    when(() => mockL10n.memoCalendarDayEmpty)
        .thenReturn('No memos for this date.');
    when(() => mockL10n.memoReminderSection).thenReturn('Reminder');
    when(() => mockL10n.memoReminderEnable)
        .thenReturn('Notify at scheduled time');
    when(() => mockL10n.memoReminderDateLabel).thenReturn('Date');
    when(() => mockL10n.memoReminderTimeLabel).thenReturn('Time');
    when(() => mockL10n.memoReminderClear).thenReturn('Clear');
    when(() => mockL10n.memoReminderPastError)
        .thenReturn('Please select a future date and time.');
    when(() => mockL10n.memoReminderExpired).thenReturn('Expired');
    when(() => mockL10n.memoReminderPermissionDenied)
        .thenReturn('Notification permission is required.');
    when(() => mockL10n.memoReminderOpenSettings).thenReturn('Open Settings');
    when(() => mockL10n.memoNotFound)
        .thenReturn('The specified memo could not be found.');
    when(() => mockL10n.semanticsEmailInput).thenReturn('メールアドレス入力欄');
    when(() => mockL10n.semanticsPasswordInput).thenReturn('パスワード入力欄');
    when(() => mockL10n.semanticsLoginButton).thenReturn('ログイン実行ボタン');
    when(() => mockL10n.termsOfServiceTitle).thenReturn('利用規約');
    when(() => mockL10n.privacyPolicyTitle).thenReturn('プライバシーポリシー');
    when(() => mockL10n.homePdfExportTitle).thenReturn('PDF Export');
    when(() => mockL10n.devSubscriptionTitle)
        .thenReturn('Subscription DevTools');
    when(() => mockL10n.memoExportReport).thenReturn('Export Report');
    when(() => mockL10n.memoAiScanButton)
        .thenReturn('Auto-fill from Photo with AI');
    when(() => mockL10n.memoAiScanOfflineHint)
        .thenReturn('AI scan is unavailable while offline.');
    when(() => mockL10n.salesChartExportReport).thenReturn('Export Report');
    when(() => mockL10n.pdfExportTitle).thenReturn('Report Export');
  });

  ProviderContainer createContainer({
    required bool isLoggedIn,
    required bool useFirebase,
    bool isSplashFinished = true,
    bool isOnboardingCompleted = true,
    bool disableAppLock = false,
    AppLockState? appLockState,
    _FakeNotificationNotifier? fakeNotificationNotifier,
    HomeWidgetService? customHomeWidgetService,
  }) {
    final fakeNotifier = _FakeFirebaseAuthStateNotifier(
      isLoggedIn: isLoggedIn,
      mockUser: mockUser,
    );

    final container = ProviderContainer(
      overrides: [
        chatRepositoryProvider.overrideWithValue(mockChatRepository),
        memoRepositoryProvider.overrideWithValue(mockMemoRepository),
        firebaseAnalyticsProvider.overrideWithValue(mockAnalytics),
        loggerProvider.overrideWithValue(mockTalker),
        homeWidgetServiceProvider.overrideWithValue(
          customHomeWidgetService ?? mockHomeWidgetService,
        ),
        flavorProvider.overrideWithValue(Flavor.dev),
        envConfigProvider.overrideWithValue(
          EnvConfigState(
            baseUrl: 'https://test.example.com',
            imageBaseUrl: defaultImageBaseUrl,
            aiModel: 'test-model',
            connectTimeout: 10,
            receiveTimeout: 15,
            sendTimeout: 10,
            useFirebaseAuth: useFirebase,
            useAgentPlatform: true,
          ),
        ),
        authStateProvider.overrideWith(
          () => _FakeAuthStateNotifier(isLoggedIn: isLoggedIn),
        ),
        firebaseAuthStateProvider.overrideWith(() => fakeNotifier),
        splashStateProvider.overrideWith(
          () => FakeSplashState(initialValue: isSplashFinished),
        ),
        onboardingProvider.overrideWith(
          () => _FakeOnboardingNotifier(completed: isOnboardingCompleted),
        ),
        notificationProvider.overrideWith(
          () => fakeNotificationNotifier ?? _FakeNotificationNotifier(),
        ),
        if (disableAppLock || appLockState != null)
          appLockServiceProvider.overrideWith(
            () => _FakeAppLockService(
              appLockState ?? const AppLockState.disabled(),
            ),
          ),
        legalDocumentProvider(LegalDocumentType.termsOfService)
            .overrideWith((ref) async => '# 利用規約'),
        legalDocumentProvider(LegalDocumentType.privacyPolicy)
            .overrideWith((ref) async => '# プライバシーポリシー'),
        featureFlagsProvider.overrideWithValue(const FeatureFlags()),
      ],
    )..listen(routerProvider, (_, _) {});
    return container;
  }

  Widget createTestWidget(WidgetTester tester, ProviderContainer container) {
    // 画面サイズを固定し、テスト終了時にリセットする
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        routerConfig: container.read(routerProvider),
        localizationsDelegates: testLocalizations,
        supportedLocales: const [Locale('ja')],
      ),
    );
  }

  Future<void> teardownWidget(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump();
    container.dispose();
    await tester.pump(const Duration(seconds: 5));
  }

  group('AppRouter リダイレクト・ルーティング統合テスト', () {
    testWidgets('ログイン済みの時、HomeScreen が表示されること', (tester) async {
      final container = createContainer(isLoggedIn: true, useFirebase: true);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(HomeScreen)).findsOne();
      await teardownWidget(tester, container);
    });

    testWidgets('未ログインかつ Firebase 未使用の時、通常 LoginScreen が表示されること', (
      tester,
    ) async {
      final container = createContainer(isLoggedIn: false, useFirebase: false);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(LoginScreen)).findsOne();
      await teardownWidget(tester, container);
    });

    testWidgets('未ログインかつ Firebase 使用の時、FirebaseLoginScreen が表示されること', (
      tester,
    ) async {
      final container = createContainer(isLoggedIn: false, useFirebase: true);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(FirebaseLoginScreen)).findsOne();
      await teardownWidget(tester, container);
    });

    testWidgets('存在しないパスにアクセスした時、NotFoundScreenが表示されること', (tester) async {
      final container = createContainer(isLoggedIn: true, useFirebase: false);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      container.read(routerProvider).go('/not-found-path-123');

      for (var i = 0; i < 5; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }

      check(find.byType(NotFoundScreen)).findsOne();
      await teardownWidget(tester, container);
    });

    testWidgets('認証状態の変更を検知してルーターが更新（Listen）されること', (tester) async {
      final container = createContainer(isLoggedIn: false, useFirebase: true);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pumpAndSettle();

      // 最初は未ログインなので FirebaseLoginScreen が表示されていること
      check(find.byType(FirebaseLoginScreen)).findsOne();

      // firebaseAuthStateProvider の状態を強制的に変更する
      (container.read(
        firebaseAuthStateProvider.notifier,
      ) as _FakeFirebaseAuthStateNotifier).changeState(mockUser);

      // 遷移が完了するまで待つ
      await tester.pumpAndSettle();

      // ログイン状態になったので HomeScreen に遷移することを確認
      check(find.byType(HomeScreen)).findsOne();

      await teardownWidget(tester, container);
    });

    testWidgets('スプラッシュ画面完了時にルーターが再評価されること', (tester) async {
      final container = createContainer(
        isLoggedIn: true,
        useFirebase: false,
        isSplashFinished: false,
      );

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();

      // 最初はスプラッシュ未完了なので SplashScreen が表示されていること
      check(find.byType(SplashScreen)).findsOne();

      // スプラッシュ完了状態にする
      container.read(splashStateProvider.notifier).finishSplash();
      await tester.pumpAndSettle();

      // スプラッシュが完了したので HomeScreen に遷移すること
      check(find.byType(HomeScreen)).findsOne();

      await teardownWidget(tester, container);
    });

    testWidgets('スプラッシュ中に初期通知の読み込み完了（loading -> data）した際、ディープリンク先へ遷移すること', (
      tester,
    ) async {
      final fakeNotifier = _FakeNotificationNotifier(
        initialState: const NotificationState.loading(),
      );
      final container = createContainer(
        isLoggedIn: true,
        useFirebase: false,
        isSplashFinished: false,
        fakeNotificationNotifier: fakeNotifier,
      );

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();

      // 最初は SplashScreen が表示されていること
      check(find.byType(SplashScreen)).findsOne();

      // 通知状態が initialPayload 付きで完了した状態に変更
      fakeNotifier.notificationState = const NotificationState.data(
        initialPayload: NotificationPayload(
          path: '/chat',
          title: 'Initial Chat',
        ),
      );

      // スプラッシュ完了状態にする
      container.read(splashStateProvider.notifier).finishSplash();
      await tester.pumpAndSettle();

      // ChatScreen に自動遷移することを確認
      check(find.byType(ChatScreen)).findsOne();

      await teardownWidget(tester, container);
    });

    testWidgets('スプラッシュ完了後も通知状態が loading の間は SplashScreen を維持し、 '
        'data 完了時に HomeScreen へ遷移すること', (tester) async {
      final fakeNotifier = _FakeNotificationNotifier(
        initialState: const NotificationState.loading(),
      );
      final container = createContainer(
        isLoggedIn: true,
        useFirebase: false,
        isSplashFinished: false,
        fakeNotificationNotifier: fakeNotifier,
      );

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();

      // 最初は SplashScreen が表示されていること
      check(find.byType(SplashScreen)).findsOne();

      // スプラッシュ完了状態にするが、通知状態は依然 loading
      container.read(splashStateProvider.notifier).finishSplash();
      await tester.pumpAndSettle();

      // 通知が loading 中のため、依然として SplashScreen を維持していること
      check(find.byType(SplashScreen)).findsOne();

      // 通知状態が通常の data（通知なし）で完了
      fakeNotifier.notificationState = const NotificationState.data();
      await tester.pumpAndSettle();

      // HomeScreen へ遷移することを確認
      check(find.byType(HomeScreen)).findsOne();

      await teardownWidget(tester, container);
    });

    testWidgets('アプリ表示中に通知タップ（latestPayload）が発生した際、指定された画面へ遷移すること', (
      tester,
    ) async {
      final fakeNotifier = _FakeNotificationNotifier();
      final container = createContainer(
        isLoggedIn: true,
        useFirebase: false,
        fakeNotificationNotifier: fakeNotifier,
      );

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 500));

      // 最初は HomeScreen が表示されていること
      check(find.byType(HomeScreen)).findsOne();

      // 通知タップが発生して latestPayload が更新された状態に変更
      fakeNotifier.notificationState = const NotificationState.data(
        latestPayload: NotificationPayload(path: '/memos', title: 'Memo Tap'),
      );

      // 画面遷移を処理
      await tester.pumpAndSettle();

      // MemoScreen に遷移していることを確認
      check(find.byType(MemoScreen)).findsOne();

      await teardownWidget(tester, container);
    });

    testWidgets(
      'アプリ表示中に memoId 付き通知タップ（/memos?memoId=...）が発生した際、MemoScreen で編集シートが開くこと',
      (tester) async {
        final targetMemo = MemoModel(
          id: 'memo-1',
          userId: 'dummy_uid_123',
          title: '通知対象メモ',
          content: '通知から開く本文',
          createdAt: DateTime(2026, 6, 15, 9),
          updatedAt: DateTime(2026, 6, 15, 9),
        );
        when(
          () => mockMemoRepository.watchFilteredMemos(
            any(),
            query: any(named: 'query'),
            category: any(named: 'category'),
            unsyncedOnly: any(named: 'unsyncedOnly'),
          ),
        ).thenAnswer((_) => Stream.value([targetMemo]));
        when(() => mockMemoRepository.getLocalMemos(any()))
            .thenAnswer((_) async => [targetMemo]);

        final fakeNotifier = _FakeNotificationNotifier();
        final container = createContainer(
          isLoggedIn: true,
          useFirebase: true,
          disableAppLock: true,
          fakeNotificationNotifier: fakeNotifier,
        );

        await tester.pumpWidget(createTestWidget(tester, container));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        check(find.byType(HomeScreen)).findsOne();

        fakeNotifier.notificationState = const NotificationState.data(
          latestPayload: NotificationPayload(
            path: '/memos?memoId=memo-1',
            title: 'Reminder',
          ),
        );
        await tester.pumpAndSettle();

        check(find.byType(MemoScreen)).findsOne();
        check(find.text('Edit Memo')).findsOne();
        final titleField = tester.widget<TextField>(
          find.descendant(
            of: find.byType(MemoFormBottomSheet),
            matching: find.widgetWithText(TextField, 'Title'),
          ),
        );
        final contentField = tester.widget<TextField>(
          find.descendant(
            of: find.byType(MemoFormBottomSheet),
            matching: find.widgetWithText(TextField, 'Content'),
          ),
        );
        check(titleField.controller?.text).equals('通知対象メモ');
        check(contentField.controller?.text).equals('通知から開く本文');

        await teardownWidget(tester, container);
      },
    );

    testWidgets('アプリ起動時にウィジェットタップ（コールドスタートURI）がある際、MemoScreenへ遷移すること', (
      tester,
    ) async {
      when(() => mockHomeWidgetService.getInitiallyLaunchedUri())
          .thenAnswer((_) async => Uri.parse('sampleapp://memos'));

      final container = createContainer(isLoggedIn: true, useFirebase: false);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pumpAndSettle();

      // MemoScreen に遷移していることを確認
      check(find.byType(MemoScreen)).findsOne();

      await teardownWidget(tester, container);
    });

    testWidgets('アプリ表示中にウィジェットタップ（バックグラウンド復帰）が発生した際、MemoScreenへ遷移すること', (
      tester,
    ) async {
      final container = createContainer(isLoggedIn: true, useFirebase: false);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pumpAndSettle();

      // 最初は HomeScreen が表示されていること
      check(find.byType(HomeScreen)).findsOne();

      // ウィジェットタップイベントを流す
      widgetClickedController.add(Uri.parse('sampleapp://memos'));
      await tester.pumpAndSettle();

      // MemoScreen に遷移していることを確認
      check(find.byType(MemoScreen)).findsOne();

      await teardownWidget(tester, container);
    });

    testWidgets('アプリ起動時にウィジェットタップ（コールドスタートURI：新規作成）がある際、MemoScreenへ遷移すること', (
      tester,
    ) async {
      when(
        () => mockHomeWidgetService.getInitiallyLaunchedUri(),
      ).thenAnswer((_) async => Uri.parse('sampleapp://widget/memos/create'));

      final container = createContainer(isLoggedIn: true, useFirebase: false);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pumpAndSettle();

      // MemoScreen に遷移していることを確認
      check(find.byType(MemoScreen)).findsOne();

      await teardownWidget(tester, container);
    });

    testWidgets(
      'アプリ表示中にウィジェットタップ（新規作成ディープリンク）が発生した際、MemoScreenへ遷移し新規作成シートが開くこと',
      (tester) async {
        final container = createContainer(
          isLoggedIn: true,
          useFirebase: false,
          disableAppLock: true,
        );

        await tester.pumpWidget(createTestWidget(tester, container));
        await tester.pumpAndSettle();

        // 最初は HomeScreen が表示されていること
        check(find.byType(HomeScreen)).findsOne();

        // ウィジェット新規追加タップイベントを流す
        widgetClickedController.add(
          Uri.parse('sampleapp://widget/memos/create?homeWidget'),
        );
        await tester.pumpAndSettle();

        // MemoScreen に遷移していることを確認
        check(find.byType(MemoScreen)).findsOne();

        // 新規作成ボトムシートの保存アクション（Saveボタン・アイコン）が表示されていることを確認
        check(find.text('Save')).findsOne();
        check(find.byIcon(Icons.save)).findsOne();

        await teardownWidget(tester, container);
      },
    );

    testWidgets(
      'アプリ起動時にスプラッシュ未完了かつウィジェットタップURIがある場合、スプラッシュ終了後にMemoScreenへ遷移すること',
      (tester) async {
        when(() => mockHomeWidgetService.getInitiallyLaunchedUri())
            .thenAnswer((_) async => Uri.parse('sampleapp://memos'));

        final container = createContainer(
          isLoggedIn: true,
          useFirebase: false,
          isSplashFinished: false,
        );

        await tester.pumpWidget(createTestWidget(tester, container));
        await tester.pump();

        // 最初はスプラッシュ未完了なので SplashScreen が表示されていること
        check(find.byType(SplashScreen)).findsOne();

        // スプラッシュ完了状態にする（保留されていた pendingWidgetUri が発火）
        container.read(splashStateProvider.notifier).finishSplash();
        await tester.pumpAndSettle();

        // スプラッシュが完了し、保留されていた MemoScreen に遷移すること
        check(find.byType(MemoScreen)).findsOne();

        await teardownWidget(tester, container);
      },
    );

    testWidgets(
      'カスタムスキームディープリンク（sampleapp://memos/create）への遷移時、リダイレクトされてMemoScreen（新規作成）が表示されること',
      (tester) async {
        final container = createContainer(isLoggedIn: true, useFirebase: false);

        await tester.pumpWidget(createTestWidget(tester, container));
        await tester.pumpAndSettle();

        container.read(routerProvider).go('sampleapp://memos/create');
        await tester.pumpAndSettle();

        check(find.byType(MemoScreen)).findsOne();

        await teardownWidget(tester, container);
      },
    );

    testWidgets(
      'カスタムスキームディープリンク（sampleapp://memos）への遷移時、リダイレクトされてMemoScreen（一覧）が表示されること',
      (tester) async {
        final container = createContainer(isLoggedIn: true, useFirebase: false);

        await tester.pumpWidget(createTestWidget(tester, container));
        await tester.pumpAndSettle();

        container.read(routerProvider).go('sampleapp://memos');
        await tester.pumpAndSettle();

        check(find.byType(MemoScreen)).findsOne();

        await teardownWidget(tester, container);
      },
    );

    testWidgets(
      'ログイン中かつメール未認証の時、FirebaseEmailVerificationScreen にリダイレクトされること',
      (tester) async {
        when(() => mockUser.emailVerified).thenReturn(false);

        final container = createContainer(isLoggedIn: true, useFirebase: true);

        await tester.pumpWidget(createTestWidget(tester, container));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));

        check(find.byType(FirebaseEmailVerificationScreen)).findsOne();
        await teardownWidget(tester, container);
      },
    );

    testWidgets('ログイン中かつメール未認証の時でも、利用規約画面（/terms）へアクセスできること', (tester) async {
      when(() => mockUser.emailVerified).thenReturn(false);

      final container = createContainer(isLoggedIn: true, useFirebase: true);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(FirebaseEmailVerificationScreen)).findsOne();

      container.read(routerProvider).go('/terms');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(LegalDocumentScreen)).findsOne();
      await teardownWidget(tester, container);
    });

    testWidgets('ログイン中かつメール未認証の時でも、プライバシーポリシー画面（/privacy）へアクセスできること', (
      tester,
    ) async {
      when(() => mockUser.emailVerified).thenReturn(false);

      final container = createContainer(isLoggedIn: true, useFirebase: true);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(FirebaseEmailVerificationScreen)).findsOne();

      container.read(routerProvider).go('/privacy');
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(LegalDocumentScreen)).findsOne();
      await teardownWidget(tester, container);
    });

    testWidgets('メール未認証画面からメール認証完了になった時、自動で HomeScreen に遷移すること', (
      tester,
    ) async {
      when(() => mockUser.emailVerified).thenReturn(false);

      final container = createContainer(isLoggedIn: true, useFirebase: true);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(FirebaseEmailVerificationScreen)).findsOne();

      final verifiedUser = MockUser();
      when(() => verifiedUser.uid).thenReturn('dummy_uid_123');
      when(() => verifiedUser.emailVerified).thenReturn(true);
      when(() => verifiedUser.isAnonymous).thenReturn(false);
      when(() => verifiedUser.email).thenReturn('test@example.com');
      when(() => verifiedUser.displayName).thenReturn('Test User');
      when(() => verifiedUser.phoneNumber).thenReturn(null);
      when(() => verifiedUser.photoURL).thenReturn(null);
      when(() => verifiedUser.tenantId).thenReturn(null);
      when(() => verifiedUser.refreshToken).thenReturn('dummy_token');

      (container.read(
        firebaseAuthStateProvider.notifier,
      ) as _FakeFirebaseAuthStateNotifier).changeState(verifiedUser);

      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(HomeScreen)).findsOne();
      await teardownWidget(tester, container);
    });

    testWidgets('ログイン状態からログアウトした時、自動で FirebaseLoginScreen に戻ること', (
      tester,
    ) async {
      final container = createContainer(isLoggedIn: true, useFirebase: true);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(HomeScreen)).findsOne();

      (container.read(
        firebaseAuthStateProvider.notifier,
      ) as _FakeFirebaseAuthStateNotifier).changeState(null);

      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(FirebaseLoginScreen)).findsOne();
      await teardownWidget(tester, container);
    });
  });

  group('RouteData ユニットテスト', () {
    testWidgets('LoginRoute.build: 直接 build メソッドを呼んだ時に正しいWidgetを返すこと', (
      tester,
    ) async {
      // 画面サイズを固定し、テスト終了時にリセットする
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final container = ProviderContainer(
        overrides: [
          envConfigProvider.overrideWithValue(
            const EnvConfigState(
              baseUrl: 'https://test.example.com',
              imageBaseUrl: defaultImageBaseUrl,
              aiModel: 'test-model',
              connectTimeout: 10,
              receiveTimeout: 15,
              sendTimeout: 10,
              useFirebaseAuth: true,
              useAgentPlatform: true,
            ),
          ),
        ],
      );

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: testLocalizations,
            supportedLocales: const [Locale('ja')],
            home: Scaffold(
              body: Builder(
                builder: (context) {
                  const route = LoginRoute();
                  return route.build(context, MockGoRouterState());
                },
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      check(find.byType(FirebaseLoginScreen)).findsOne();

      await teardownWidget(tester, container);
    });

    test('HomeRoute.build: HomeScreen を返すこと', () {
      final widget = const HomeRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<HomeScreen>();
    });

    test('SettingsRoute.build: SettingsScreen を返すこと', () {
      final widget = const SettingsRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<SettingsScreen>();
    });

    test('ProfileEditRoute.build: ProfileEditScreen を返すこと', () {
      final widget = const ProfileEditRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<ProfileEditScreen>();
    });

    test('MapRoute.build: MapScreen を返すこと', () {
      final widget = const MapRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<MapScreen>();
    });

    test('QrScannerRoute.build: QrScannerScreen を返すこと', () {
      final widget = const QrScannerRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<QrScannerScreen>();
    });

    test('QrScannerHistoryRoute.build: QrScannerHistoryScreen を返すこと', () {
      final widget = const QrScannerHistoryRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<QrScannerHistoryScreen>();
    });

    test('UserListRoute.build: UserListScreen を返すこと', () {
      final widget = const UserListRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<UserListScreen>();
    });

    test('ChatRoute.build: ChatScreen を返すこと', () {
      final widget = const ChatRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<ChatScreen>();
    });

    test('ChartInputRoute.build: ChartInputScreen を返すこと', () {
      final widget = const ChartInputRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<ChartInputScreen>();
    });

    test('ChartDisplayRoute.build: ChartDisplayScreen を返すこと', () {
      final widget = const ChartDisplayRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<ChartDisplayScreen>();
    });

    test('SalesChartRoute.build: SalesChartScreen を返すこと', () {
      final widget = const SalesChartRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<SalesChartScreen>();
    });

    test('MemosRoute.build: MemoScreen を返すこと', () {
      final mockState = MockGoRouterState();
      when(() => mockState.uri)
          .thenReturn(Uri.parse('/memos?action=create&memoId=memo-42'));
      final widget = const MemosRoute().build(MockBuildContext(), mockState);
      check(widget).isA<MemoScreen>();
      final memoScreen = widget as MemoScreen;
      check(memoScreen.action).equals('create');
      check(memoScreen.initialMemoId).equals('memo-42');

      final fallbackWidget = const MemosRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(fallbackWidget).isA<MemoScreen>();
      final fallbackScreen = fallbackWidget as MemoScreen;
      check(fallbackScreen.action).isNull();
      check(fallbackScreen.initialMemoId).isNull();
    });

    test('SplashRoute.build: SplashScreen を返すこと', () {
      final widget = const SplashRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<SplashScreen>();
    });

    test('TermsRoute.build: LegalDocumentScreen (termsOfService) を返すこと', () {
      final widget = const TermsRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<LegalDocumentScreen>();
      check((widget as LegalDocumentScreen).type)
          .equals(LegalDocumentType.termsOfService);
    });

    test(
      'PrivacyPolicyRoute.build: LegalDocumentScreen (privacyPolicy) を返すこと',
      () {
        final widget = const PrivacyPolicyRoute().build(
          MockBuildContext(),
          MockGoRouterState(),
        );
        check(widget).isA<LegalDocumentScreen>();
        check((widget as LegalDocumentScreen).type)
            .equals(LegalDocumentType.privacyPolicy);
      },
    );

    test('DeveloperStorageRoute.build: DeveloperStorageScreen を返すこと', () {
      final widget = const DeveloperStorageRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<DeveloperStorageScreen>();
    });

    test('DeveloperLottieRoute.build: LottieDemoScreen を返すこと', () {
      final widget = const DeveloperLottieRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<LottieDemoScreen>();
    });

    test(
      'PushNotificationDemoRoute.build: PushNotificationDemoScreen を返すこと',
      () {
        final widget = const PushNotificationDemoRoute().build(
          MockBuildContext(),
          MockGoRouterState(),
        );
        check(widget).isA<PushNotificationDemoScreen>();
      },
    );

    test('RebuildDemoRoute.build: RebuildDemoScreen を返すこと', () {
      final widget = const RebuildDemoRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<RebuildDemoScreen>();
    });

    test('ShareDemoRoute.build: ShareDemoScreen を返すこと', () {
      final widget = const ShareDemoRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<ShareDemoScreen>();
    });

    test('SubscriptionRoute.build: PaywallScreen を返すこと', () {
      final widget = const SubscriptionRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<PaywallScreen>();
    });

    test(
      'SubscriptionDevToolsRoute.build: SubscriptionDevToolsScreen を返すこと',
      () {
        final widget = const SubscriptionDevToolsRoute().build(
          MockBuildContext(),
          MockGoRouterState(),
        );
        check(widget).isA<SubscriptionDevToolsScreen>();
      },
    );

    test(
      'PdfExportRoute.build: queryに応じた initialSource の PdfExportScreen を返すこと',
      () {
        final defaultWidget = const PdfExportRoute().build(
          MockBuildContext(),
          MockGoRouterState(),
        );
        check(defaultWidget)
            .isA<PdfExportScreen>()
            .has((w) => w.initialSource, 'initialSource')
            .equals(ReportSource.memos);

        final salesWidget = const PdfExportRoute(source: 'sales')
            .build(MockBuildContext(), MockGoRouterState());
        check(salesWidget)
            .isA<PdfExportScreen>()
            .has((w) => w.initialSource, 'initialSource')
            .equals(ReportSource.sales);
      },
    );

    test('SignUpRoute.build: FirebaseSignUpScreen を返すこと', () {
      final widget = const SignUpRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<FirebaseSignUpScreen>();
    });

    test('ResetPasswordRoute.build: FirebaseResetPasswordScreen を返すこと', () {
      final widget = const ResetPasswordRoute().build(
        MockBuildContext(),
        MockGoRouterState(),
      );
      check(widget).isA<FirebaseResetPasswordScreen>();
    });

    test(
      'EmailVerificationRoute.build: FirebaseEmailVerificationScreen を返すこと',
      () {
        final widget = const EmailVerificationRoute().build(
          MockBuildContext(),
          MockGoRouterState(),
        );
        check(widget).isA<FirebaseEmailVerificationScreen>();
      },
    );

    test('AppShellRouteData.builder: MainShellScreen を返すこと', () {
      final mockShell = MockStatefulNavigationShell();
      final widget = const AppShellRouteData().builder(
        MockBuildContext(),
        MockGoRouterState(),
        mockShell,
      );
      check(widget).isA<MainShellScreen>();
    });

    test('HomeBranch: インスタンス化できること', () {
      check(HomeBranch()).isNotNull();
    });

    test('ChatBranch: インスタンス化できること', () {
      check(ChatBranch()).isNotNull();
    });

    test('MemosBranch: インスタンス化できること', () {
      check(MemosBranch()).isNotNull();
    });

    test('ChartBranch: インスタンス化できること', () {
      check(ChartBranch()).isNotNull();
    });

    test('UserBranch: インスタンス化できること', () {
      check(UserBranch()).isNotNull();
    });

    test('各タブのシェルブランチ定数が正しく初期化されていること', () {
      check(homeShellBranch).isA<TypedStatefulShellBranch<HomeBranch>>();
      check(chatShellBranch).isA<TypedStatefulShellBranch<ChatBranch>>();
      check(memosShellBranch).isA<TypedStatefulShellBranch<MemosBranch>>();
      check(chartShellBranch).isA<TypedStatefulShellBranch<ChartBranch>>();
      check(userShellBranch).isA<TypedStatefulShellBranch<UserBranch>>();
    });
  });

  group('TypedRouteAnalyticsObserver テスト', () {
    test('didPush: 画面遷移時に Analytics にログが送信されること', () async {
      final observer = TypedRouteAnalyticsObserver(
        analytics: mockAnalytics,
        talker: mockTalker,
      );
      final route = MaterialPageRoute<void>(
        builder: (_) => const SizedBox(),
        settings: const RouteSettings(name: 'TestScreen'),
      );
      observer.didPush(route, null);
      verify(
        () => mockAnalytics.logScreenView(
          screenClass: 'TestScreen',
          screenName: 'TestScreen',
        ),
      ).called(1);
    });

    test('didReplace: 画面置換時に Analytics にログが送信されること', () {
      final observer = TypedRouteAnalyticsObserver(
        analytics: mockAnalytics,
        talker: mockTalker,
      );
      final route = MaterialPageRoute<void>(
        builder: (_) => const SizedBox(),
        settings: const RouteSettings(name: 'TargetRoute'),
      );
      observer.didReplace(newRoute: route);
      verify(
        () => mockAnalytics.logScreenView(
          screenClass: 'TargetRoute',
          screenName: 'TargetRoute',
        ),
      ).called(1);
    });

    test('didPop: 画面を戻った時に Analytics に前の画面のログが送信されること', () {
      final observer = TypedRouteAnalyticsObserver(
        analytics: mockAnalytics,
        talker: mockTalker,
      );
      final previousRoute = MaterialPageRoute<void>(
        builder: (_) => const SizedBox(),
        settings: const RouteSettings(name: 'PreviousScreen'),
      );
      final currentRoute = MaterialPageRoute<void>(
        builder: (_) => const SizedBox(),
        settings: const RouteSettings(name: 'CurrentScreen'),
      );

      observer.didPop(currentRoute, previousRoute);
      verify(
        () => mockAnalytics.logScreenView(
          screenClass: 'PreviousScreen',
          screenName: 'PreviousScreen',
        ),
      ).called(1);
    });

    testWidgets('オンボーディング未完了の時、OnboardingScreenが表示されること', (tester) async {
      final container = createContainer(
        isLoggedIn: false,
        useFirebase: false,
        isOnboardingCompleted: false,
      );

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));

      check(find.byType(OnboardingScreen)).findsOne();
      await teardownWidget(tester, container);
    });

    testWidgets('オンボーディング画面で完了操作（はじめる）を行うと、ログイン画面へ自動で遷移すること', (tester) async {
      final container = createContainer(
        isLoggedIn: false,
        useFirebase: false,
        isOnboardingCompleted: false,
      );

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pumpAndSettle();

      check(find.byType(OnboardingScreen)).findsOne();

      // 「次へ」をタップして3ページ目へ進む
      await tester.tap(find.text(mockL10n.onboardingNext));
      await tester.pumpAndSettle();
      await tester.tap(find.text(mockL10n.onboardingNext));
      await tester.pumpAndSettle();

      // 「はじめる」をタップしてオンボーディングを完了させる
      await tester.tap(find.text(mockL10n.onboardingStart));
      await tester.pumpAndSettle();

      // onboardingProvider の変更によりルーターが再評価され、LoginScreenに遷移することを確認
      check(find.byType(LoginScreen)).findsOne();

      await teardownWidget(tester, container);
    });
  });

  group('MainShellScreen Widgetテスト', () {
    testWidgets('ボトムナビゲーションバーが正しく描画され、タブをタップすると各画面に遷移すること', (tester) async {
      final container = createContainer(isLoggedIn: true, useFirebase: true);

      await tester.pumpWidget(createTestWidget(tester, container));
      await tester.pumpAndSettle();

      // 初期表示は HomeScreen が表示されていること
      check(find.byType(MainShellScreen)).findsOne();
      check(find.byType(HomeScreen)).findsOne();

      // 各タブが表示されていることの確認（NavigationBar内のテキストを検索）
      check(find.byType(NavigationBar)).findsOne();
      final navBar = find.byType(NavigationBar);
      check(find.descendant(of: navBar, matching: find.text(mockL10n.navHome)))
          .findsOne();
      check(find.descendant(of: navBar, matching: find.text(mockL10n.navChat)))
          .findsOne();
      check(find.descendant(of: navBar, matching: find.text(mockL10n.navMemos)))
          .findsOne();
      check(find.descendant(of: navBar, matching: find.text(mockL10n.navChart)))
          .findsOne();
      check(find.descendant(of: navBar, matching: find.text(mockL10n.navUsers)))
          .findsOne();

      // チャットタブ（インデックス1）をタップする
      await tester.tap(
        find.descendant(of: navBar, matching: find.text(mockL10n.navChat)),
      );
      await tester.pumpAndSettle();

      // ChatScreen に切り替わっていることを確認
      check(find.byType(ChatScreen)).findsOne();

      // 同じチャットタブを再度タップする（initialLocation: true の分岐をテストするため）
      await tester.tap(
        find.descendant(of: navBar, matching: find.text(mockL10n.navChat)),
      );
      await tester.pumpAndSettle();

      // メモタブ（インデックス2）をタップする
      await tester.tap(
        find.descendant(of: navBar, matching: find.text(mockL10n.navMemos)),
      );
      await tester.pumpAndSettle();

      // MemoScreen に切り替わっていることを確認
      check(find.byType(MemoScreen)).findsOne();

      await teardownWidget(tester, container);
    });

    testWidgets(
      'DevTools（ルート直下）およびSettings（Shell内）から /settings/subscription を push しても '
      'ページキーが重複せず PaywallScreen が表示されること',
      (tester) async {
        final mockGateway = MockSubscriptionGateway();
        when(() => mockGateway.isMockEngine).thenReturn(false);
        when(mockGateway.fetchProducts)
            .thenAnswer((_) async => subscriptionProductCatalog);
        when(
          () => mockGateway.loadEntitlement(userId: any(named: 'userId')),
        ).thenAnswer((_) async => SubscriptionEntitlement.free(isMock: false));

        final container = ProviderContainer(
          overrides: [
            flavorProvider.overrideWithValue(Flavor.dev),
            firebaseAnalyticsProvider.overrideWithValue(mockAnalytics),
            loggerProvider.overrideWithValue(mockTalker),
            chatRepositoryProvider.overrideWithValue(mockChatRepository),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            homeWidgetServiceProvider.overrideWithValue(mockHomeWidgetService),
            subscriptionGatewayProvider.overrideWithValue(mockGateway),
            envConfigProvider.overrideWithValue(
              const EnvConfigState(
                baseUrl: 'https://test.example.com',
                imageBaseUrl: defaultImageBaseUrl,
                aiModel: 'test-model',
                connectTimeout: 10,
                receiveTimeout: 15,
                sendTimeout: 10,
                useFirebaseAuth: true,
                useAgentPlatform: true,
              ),
            ),
            authStateProvider.overrideWith(
              () => _FakeAuthStateNotifier(isLoggedIn: true),
            ),
            firebaseAuthStateProvider.overrideWith(
              () => _FakeFirebaseAuthStateNotifier(
                isLoggedIn: true,
                mockUser: mockUser,
              ),
            ),
            splashStateProvider.overrideWith(
              () => FakeSplashState(initialValue: true),
            ),
            onboardingProvider.overrideWith(
              () => _FakeOnboardingNotifier(completed: true),
            ),
            notificationProvider.overrideWith(_FakeNotificationNotifier.new),
            appLockServiceProvider.overrideWith(_FakeAppLockService.new),
            featureFlagsProvider.overrideWithValue(const FeatureFlags()),
          ],
        )..listen(routerProvider, (_, _) {});

        tester.view.physicalSize = const Size(1080, 1920);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final router = container.read(routerProvider);
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp.router(
              routerConfig: router,
              locale: const Locale('ja'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
            ),
          ),
        );
        await tester.pumpAndSettle();
        check(find.byType(HomeScreen)).findsOne();

        // 1. Home -> /dev-tools/subscription (ルート直下) -> /settings/subscription (push)
        unawaited(router.push('/dev-tools/subscription'));
        await tester.pumpAndSettle();
        check(find.byType(SubscriptionDevToolsScreen)).findsOne();

        unawaited(router.push('/settings/subscription'));
        await tester.pumpAndSettle();
        check(find.byType(PaywallScreen)).findsOne();
        check(tester.takeException()).isNull();

        // 2. 戻ってから /settings (Shell内) -> /settings/subscription (push)
        router.go('/settings');
        await tester.pumpAndSettle();
        check(find.byType(SettingsScreen)).findsOne();

        unawaited(router.push('/settings/subscription'));
        await tester.pumpAndSettle();
        check(find.byType(PaywallScreen)).findsOne();
        check(tester.takeException()).isNull();

        await teardownWidget(tester, container);
      },
    );
  });
}
