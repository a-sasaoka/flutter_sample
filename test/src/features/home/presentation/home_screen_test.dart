import 'dart:async';

import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/analytics/analytics_event.dart';
import 'package:flutter_sample/src/core/analytics/analytics_service.dart';
import 'package:flutter_sample/src/core/config/env_config.dart';
import 'package:flutter_sample/src/core/config/feature_flags.dart';
import 'package:flutter_sample/src/core/config/feature_flags_provider.dart';
import 'package:flutter_sample/src/core/config/flavor_provider.dart';
import 'package:flutter_sample/src/core/config/update_request_provider.dart';
import 'package:flutter_sample/src/core/network/firebase_crashlytics_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/core/utils/package_info_provider.dart';
import 'package:flutter_sample/src/features/home/presentation/home_screen.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:talker_flutter/talker_flutter.dart';

// --- モッククラスの定義 ---

class MockNotificationNotifier extends NotificationNotifier {
  @override
  NotificationState build() => const NotificationState.data(
    authorizationStatus: AuthorizationStatus.authorized,
  );
}

class _SpyNotificationNotifier extends NotificationNotifier {
  new(this.initialState);
  final NotificationState initialState;

  @override
  NotificationState build() => initialState;
}

class MockAppLocalizations extends Mock implements AppLocalizations;

class MockLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const new(this.mock);
  final MockAppLocalizations mock;
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<AppLocalizations> load(Locale locale) async => mock;
  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

class MockAnalyticsService extends Mock implements AnalyticsService;

class MockCrashlytics extends Mock implements FirebaseCrashlytics;

class MockTalker extends Mock implements Talker;

class MockTalkerFilter extends Mock implements TalkerFilter;

class FakeUpdateRequestController extends UpdateRequestController {
  new({this._startLoading = false});
  final bool _startLoading;
  final _completer = Completer<UpdateRequestType>();

  @override
  Future<UpdateRequestType> build() async {
    if (_startLoading) {
      return await _completer.future;
    }
    return UpdateRequestType.not;
  }

  void emit(UpdateRequestType type) {
    state = AsyncData(type);
  }

  void complete(UpdateRequestType type) {
    _completer.complete(type);
  }
}

class FakeCancelController extends CancelController {
  new({required this._initialValue});
  final bool _initialValue;
  @override
  bool build() => _initialValue;

  @override
  void clickCancel() {
    state = true;
  }
}

void main() {
  late MockAppLocalizations mockL10n;
  late MockAnalyticsService mockAnalyticsService;
  late MockCrashlytics mockCrashlytics;
  late MockTalker mockTalker;

  String? attemptedPath;

  setUpAll(() {
    registerFallbackValue(AnalyticsEvent.homeButtonTapped);
  });

  setUp(() {
    mockL10n = MockAppLocalizations();
    mockAnalyticsService = MockAnalyticsService();
    mockCrashlytics = MockCrashlytics();
    mockTalker = MockTalker();

    when(() => mockL10n.homeTitle).thenReturn('ホーム');
    when(() => mockL10n.homeDescription).thenReturn('ホーム画面の説明');
    when(() => mockL10n.homeCurrentEnv).thenReturn('現在の環境');
    when(() => mockL10n.homeToSettings).thenReturn('設定');

    when(() => mockL10n.homeToNotFound).thenReturn('404テスト');
    when(() => mockL10n.homeGetAppInfo).thenReturn('アプリ情報取得');
    when(() => mockL10n.homeAppName).thenReturn('アプリ名');
    when(() => mockL10n.homeBundleId).thenReturn('Bundle ID');
    when(() => mockL10n.homeCrashTest).thenReturn('クラッシュテスト');
    when(() => mockL10n.homeAnalyticsTest).thenReturn('分析テスト');
    when(() => mockL10n.developerLogTitle).thenReturn('開発者ログ');
    when(() => mockL10n.versionUpTitle).thenReturn('アップデート');
    when(() => mockL10n.versionUpMessageOptional).thenReturn('オプション');
    when(() => mockL10n.versionUpMessageMandatory).thenReturn('必須');
    when(() => mockL10n.versionUpUpdate).thenReturn('更新');
    when(() => mockL10n.versionUpCancel).thenReturn('後で');
    when(() => mockL10n.close).thenReturn('閉じる');
    when(() => mockL10n.ok).thenReturn('OK');
    when(() => mockL10n.devStorageTitle).thenReturn('ストレージ確認・編集');
    when(() => mockL10n.devLottieTitle).thenReturn('Lottie アニメーションデモ');
    when(() => mockL10n.devNotificationTitle).thenReturn('Push通知・ディープリンク検証');
    when(() => mockL10n.devImageCacheTitle).thenReturn('画像キャッシュデモ');
    when(() => mockL10n.devRebuildTitle).thenReturn('再ビルド最適化検証');
    when(() => mockL10n.mapTitle).thenReturn('地図');
    when(() => mockL10n.homeQrScannerTitle).thenReturn('QRコードリーダー');
    when(() => mockL10n.homeShareTitle).thenReturn('SNSシェアデモ');
    when(() => mockL10n.homePdfExportTitle).thenReturn('PDF・CSVレポート出力');
    when(() => mockL10n.devSubscriptionTitle).thenReturn('サブスクリプション検証');
    when(() => mockL10n.notificationBannerTitle)
        .thenReturn('通知をオンにして最新情報を受け取ろう');
    when(() => mockL10n.notificationBannerBody)
        .thenReturn('メッセージの返信や重要なお知らせをリアルタイムでお届けします。');
    when(() => mockL10n.notificationBannerEnableButton).thenReturn('通知をオンにする');
    when(() => mockL10n.notificationBannerSettingsButton).thenReturn('設定を開く');
    when(() => mockL10n.notificationBannerDismiss).thenReturn('閉じる');
  });

  Future<void> setupWidget(
    WidgetTester tester, {
    FakeUpdateRequestController? controller,
    Flavor flavor = Flavor.local,
    bool cancelAlreadyPressed = false,
    List<RouteBase> additionalRoutes = const [],
    FeatureFlags featureFlags = const FeatureFlags(),
  }) async {
    attemptedPath = null;

    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final dummyPackageInfo = PackageInfo(
      appName: 'テストアプリ',
      packageName: 'com.example.testapp',
      version: '1.0.0',
      buildNumber: '1',
      buildSignature: 'test_sig',
    );

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(path: '/', builder: (context, state) => const HomeScreen()),
        ...additionalRoutes,
      ],
      errorBuilder: (context, state) {
        attemptedPath = state.uri.toString();
        return const Scaffold(body: Text('Dummy Error Screen'));
      },
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          flavorProvider.overrideWithValue(flavor),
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
          updateRequestControllerProvider.overrideWith(
            () => controller ?? FakeUpdateRequestController(),
          ),
          cancelControllerProvider.overrideWith(
            () => FakeCancelController(initialValue: cancelAlreadyPressed),
          ),
          firebaseCrashlyticsProvider.overrideWithValue(mockCrashlytics),
          loggerProvider.overrideWithValue(mockTalker),
          analyticsServiceProvider.overrideWithValue(mockAnalyticsService),
          packageInfoProvider.overrideWithValue(dummyPackageInfo),
          notificationProvider.overrideWith(MockNotificationNotifier.new),
          featureFlagsProvider.overrideWithValue(featureFlags),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates: [
            MockLocalizationsDelegate(mockL10n),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
        ),
      ),
    );
    await tester.pump();
  }

  group('HomeScreen', () {
    testWidgets('初期表示: タイトルや環境情報、メニューが正しく表示されていること', (tester) async {
      await setupWidget(tester);
      await tester.pumpAndSettle();

      check(find.text('ホーム')).findsOne();
      check(find.text('現在の環境')).findsOne();
      check(find.text('LOCAL')).findsOne();
    });

    testWidgets('アップデート通知: 新しいバージョンがある場合にダイアログが表示されること', (tester) async {
      final controller = FakeUpdateRequestController();
      await setupWidget(tester, controller: controller);
      await tester.pumpAndSettle();

      controller.emit(UpdateRequestType.cancelable);
      await tester.pumpAndSettle();

      check(find.byType(AlertDialog)).findsOne();
      check(find.text('アップデート')).findsOne();

      await tester.tap(find.text('後で'));
      await tester.pumpAndSettle();
      check(find.byType(AlertDialog)).findsNothing();
    });

    testWidgets('アップデート通知: 強制アップデートの場合に「後で」ボタンがないこと', (tester) async {
      final controller = FakeUpdateRequestController();
      await setupWidget(tester, controller: controller);
      await tester.pumpAndSettle();

      controller.emit(UpdateRequestType.forcibly);
      await tester.pumpAndSettle();

      check(find.byType(AlertDialog)).findsOne();
      check(find.text('後で')).findsNothing();

      when(() => mockTalker.info(any<dynamic>())).thenReturn(null);
      await tester.tap(find.text('更新'));
      await tester.pumpAndSettle();
      verify(() => mockTalker.info('Update button tapped')).called(1);
    });

    testWidgets('アップデート通知: すでにキャンセル済みの場合はダイアログが表示されないこと', (tester) async {
      final controller = FakeUpdateRequestController();
      await setupWidget(
        tester,
        controller: controller,
        cancelAlreadyPressed: true,
      );
      await tester.pumpAndSettle();

      controller.emit(UpdateRequestType.cancelable);
      await tester.pumpAndSettle();

      check(find.byType(AlertDialog)).findsNothing();
    });

    testWidgets('エラー表示: アップデート情報の取得に失敗した場合でもアプリ情報取得が動作すること', (tester) async {
      final controller = FakeUpdateRequestController();
      await setupWidget(tester, controller: controller);
      await tester.pumpAndSettle();

      controller.state = const AsyncError('Fetch Error', StackTrace.empty);
      await tester.pumpAndSettle();

      final buttonFinder = find.widgetWithText(FilledButton, 'アプリ情報取得');
      await tester.dragUntilVisible(
        buttonFinder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();

      check(find.text('テストアプリ')).findsOne();
    });

    testWidgets('ローディング状態: インジケータが表示されること', (tester) async {
      final controller = FakeUpdateRequestController(startLoading: true);
      await setupWidget(tester, controller: controller);

      check(find.byType(CircularProgressIndicator)).findsOne();

      controller.complete(UpdateRequestType.not);
      await tester.pumpAndSettle();
      check(find.byType(CircularProgressIndicator)).findsNothing();
    });

    testWidgets('PackageInfo: アプリ情報取得ボタンを押すと、情報が読み込まれてUIが更新されること', (
      tester,
    ) async {
      await setupWidget(tester);
      await tester.pumpAndSettle();

      final buttonFinder = find.widgetWithText(FilledButton, 'アプリ情報取得');
      await tester.dragUntilVisible(
        buttonFinder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(buttonFinder);
      await tester.pumpAndSettle();

      check(find.text('テストアプリ')).findsOne();
      check(find.text('com.example.testapp')).findsOne();
    });

    testWidgets('開発者ログ: ボタンを押すとTalkerScreenへ遷移すること', (tester) async {
      final mockFilter = MockTalkerFilter();
      when(() => mockFilter.enabledKeys).thenReturn([]);
      when(() => mockTalker.filter).thenReturn(mockFilter);
      when(() => mockTalker.history).thenReturn([]);
      when(() => mockTalker.stream).thenAnswer((_) => const Stream.empty());

      await setupWidget(tester);
      await tester.pumpAndSettle();

      final menuBtn = find.widgetWithText(ListTile, '開発者ログ');
      await tester.dragUntilVisible(
        menuBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );

      await tester.tap(menuBtn);
      await tester.pumpAndSettle();

      check(find.byType(TalkerScreen)).findsOne();
    });

    testWidgets('Crashlytics: クラッシュテストボタンを押すと、crash メソッドが呼ばれること', (
      tester,
    ) async {
      await setupWidget(tester);
      await tester.pumpAndSettle();

      final menuBtn = find.widgetWithText(ListTile, 'クラッシュテスト');
      await tester.dragUntilVisible(
        menuBtn,
        find.byType(ListView),
        const Offset(0, -300),
      );

      await tester.tap(menuBtn);
      await tester.pump();

      verify(() => mockCrashlytics.crash()).called(1);
    });

    group('Analytics', () {
      testWidgets('正常系: ボタンを押すとイベントが送信されること', (tester) async {
        when(
          () => mockAnalyticsService.logEvent(
            event: any<AnalyticsEvent>(named: 'event'),
          ),
        ).thenAnswer((_) async {});
        when(() => mockTalker.debug(any<dynamic>())).thenReturn(null);

        await setupWidget(tester);
        await tester.pumpAndSettle();

        final button = find.widgetWithText(ListTile, '分析テスト');
        await tester.dragUntilVisible(
          button,
          find.byType(ListView),
          const Offset(0, -500),
        );

        await tester.tap(button);
        await tester.pump();

        verify(
          () => mockAnalyticsService.logEvent(
            event: AnalyticsEvent.homeButtonTapped,
          ),
        ).called(1);
        verify(() => mockTalker.debug(any<dynamic>())).called(1);
      });

      testWidgets('異常系: 送信エラー時にログが出力されること', (tester) async {
        when(
          () => mockAnalyticsService.logEvent(
            event: any<AnalyticsEvent>(named: 'event'),
          ),
        ).thenThrow(Exception('Analytics error'));
        when(
          () => mockTalker.handle(
            any<Object>(),
            any<StackTrace?>(),
            any<dynamic>(),
          ),
        ).thenReturn(null);

        await setupWidget(tester);
        await tester.pumpAndSettle();

        final button = find.widgetWithText(ListTile, '分析テスト');
        await tester.dragUntilVisible(
          button,
          find.byType(ListView),
          const Offset(0, -500),
        );

        await tester.tap(button);
        await tester.pump();

        verify(
          () => mockTalker.handle(
            any<Object>(),
            any<StackTrace?>(),
            '❌ AnalyticsService error',
          ),
        ).called(1);
      });
    });

    testWidgets('PROD環境では開発者ログのメニューが表示されないこと', (tester) async {
      await setupWidget(tester, flavor: Flavor.prod);
      await tester.pumpAndSettle();

      check(find.widgetWithText(ListTile, '開発者ログ')).findsNothing();
    });
  });

  group('画面遷移 (Routing)', () {
    testWidgets('404テスト画面への遷移アクションが動作すること', (tester) async {
      await setupWidget(tester);
      await tester.pumpAndSettle();
      final finder = find.widgetWithText(ListTile, '404テスト');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -500),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();
      check(attemptedPath).isNotNull().contains('undefined');
    });

    testWidgets('AppBarの設定アイコンから設定画面へ遷移すること', (tester) async {
      await setupWidget(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.settings_outlined));
      await tester.pumpAndSettle();

      check(attemptedPath).isNotNull().contains('settings');
    });

    testWidgets('ストレージ確認・編集メニューをタップすると該当ルートへ遷移すること', (tester) async {
      await setupWidget(tester);
      await tester.pumpAndSettle();

      final finder = find.widgetWithText(ListTile, 'ストレージ確認・編集');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();

      check(attemptedPath).isNotNull().contains('dev-tools/storage');
    });

    testWidgets('再ビルド最適化検証メニューをタップすると該当ルートへ遷移すること', (tester) async {
      await setupWidget(tester);
      await tester.pumpAndSettle();

      final finder = find.widgetWithText(ListTile, '再ビルド最適化検証');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();

      check(attemptedPath).isNotNull().contains('dev-tools/rebuild');
    });

    testWidgets('地図メニューをタップすると該当ルートへ遷移すること', (tester) async {
      await setupWidget(
        tester,
        additionalRoutes: [
          GoRoute(
            path: '/map',
            builder: (context, state) =>
                const Scaffold(body: Text('MapScreen Destination')),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final finder = find.widgetWithText(ListTile, '地図');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();

      check(find.text('MapScreen Destination')).findsOne();
    });

    testWidgets('QRコードリーダーメニューをタップすると該当ルートへ遷移すること', (tester) async {
      await setupWidget(
        tester,
        additionalRoutes: [
          GoRoute(
            path: '/qr-scanner',
            builder: (context, state) =>
                const Scaffold(body: Text('QrScanner Destination')),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final finder = find.widgetWithText(ListTile, 'QRコードリーダー');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();

      check(find.text('QrScanner Destination')).findsOne();
    });

    testWidgets('Lottieデモメニューをタップすると該当ルートへ遷移すること', (tester) async {
      await setupWidget(
        tester,
        additionalRoutes: [
          GoRoute(
            path: '/dev-tools/lottie',
            builder: (context, state) =>
                const Scaffold(body: Text('LottieDemo Destination')),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final finder = find.widgetWithText(ListTile, 'Lottie アニメーションデモ');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();

      check(find.text('LottieDemo Destination')).findsOne();
    });

    testWidgets('Push通知デモメニューをタップすると該当ルートへ遷移すること', (tester) async {
      await setupWidget(
        tester,
        additionalRoutes: [
          GoRoute(
            path: '/dev-tools/notification',
            builder: (context, state) =>
                const Scaffold(body: Text('NotificationDemo Destination')),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final finder = find.widgetWithText(ListTile, 'Push通知・ディープリンク検証');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();

      check(find.text('NotificationDemo Destination')).findsOne();
    });

    testWidgets('画像キャッシュデモメニューをタップすると該当ルートへ遷移すること', (tester) async {
      await setupWidget(
        tester,
        additionalRoutes: [
          GoRoute(
            path: '/dev-tools/image-cache',
            builder: (context, state) =>
                const Scaffold(body: Text('ImageCacheDemo Destination')),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final finder = find.widgetWithText(ListTile, '画像キャッシュデモ');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();

      check(find.text('ImageCacheDemo Destination')).findsOne();
    });

    testWidgets('SNSシェアデモメニューをタップすると該当ルートへ遷移すること', (tester) async {
      await setupWidget(
        tester,
        additionalRoutes: [
          GoRoute(
            path: '/dev-tools/share',
            builder: (context, state) =>
                const Scaffold(body: Text('ShareDemo Destination')),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final finder = find.widgetWithText(ListTile, 'SNSシェアデモ');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();

      check(find.text('ShareDemo Destination')).findsOne();
    });

    testWidgets('PDF・CSVレポート出力メニューをタップすると該当ルートへ遷移すること', (tester) async {
      await setupWidget(
        tester,
        additionalRoutes: [
          GoRoute(
            path: '/report-export',
            builder: (context, state) =>
                const Scaffold(body: Text('PdfExport Destination')),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final finder = find.widgetWithText(ListTile, 'PDF・CSVレポート出力');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();

      check(find.text('PdfExport Destination')).findsOne();
    });

    testWidgets('サブスクリプション検証メニューをタップすると該当ルートへ遷移すること', (tester) async {
      await setupWidget(
        tester,
        additionalRoutes: [
          GoRoute(
            path: '/dev-tools/subscription',
            builder: (context, state) =>
                const Scaffold(body: Text('SubscriptionDevTools Destination')),
          ),
        ],
      );
      await tester.pumpAndSettle();

      final finder = find.widgetWithText(ListTile, 'サブスクリプション検証');
      await tester.dragUntilVisible(
        finder,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.tap(finder);
      await tester.pumpAndSettle();

      check(find.text('SubscriptionDevTools Destination')).findsOne();
    });

    testWidgets('通知権限が未設定(notDetermined)の場合、HomeScreen上部に通知プロンプトバナーが表示されること', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            flavorProvider.overrideWithValue(Flavor.local),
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
            updateRequestControllerProvider.overrideWith(
              FakeUpdateRequestController.new,
            ),
            cancelControllerProvider.overrideWith(
              () => FakeCancelController(initialValue: false),
            ),
            firebaseCrashlyticsProvider.overrideWithValue(mockCrashlytics),
            loggerProvider.overrideWithValue(mockTalker),
            analyticsServiceProvider.overrideWithValue(mockAnalyticsService),
            packageInfoProvider.overrideWithValue(
              PackageInfo(
                appName: 'テストアプリ',
                packageName: 'com.example.testapp',
                version: '1.0.0',
                buildNumber: '1',
                buildSignature: 'test_sig',
              ),
            ),
            notificationProvider.overrideWith(
              () => _SpyNotificationNotifier(
                const NotificationState.data(
                  authorizationStatus: AuthorizationStatus.notDetermined,
                ),
              ),
            ),
            featureFlagsProvider.overrideWithValue(const FeatureFlags()),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: const HomeScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      check(find.text('通知をオンにして最新情報を受け取ろう')).findsOne();
      check(find.text('通知をオンにする')).findsOne();
    });

    testWidgets(
      'フィーチャーフラグ: isQrScannerEnabled が false の場合、QRコードリーダーのメニュータイルが表示されないこと',
      (tester) async {
        await setupWidget(
          tester,
          featureFlags: const FeatureFlags(isQrScannerEnabled: false),
        );
        await tester.pumpAndSettle();

        // 地図タイルは表示されるが、QRコードリーダータイルは表示されないこと
        check(find.text('地図')).findsOne();
        check(find.text('QRコードリーダー')).findsNothing();
      },
    );

    testWidgets(
      '動的バナー: announcementMessage が設定されている場合、AnnouncementBannerが表示されること',
      (tester) async {
        const testMessage = '緊急メンテナンスのお知らせ';
        await setupWidget(
          tester,
          featureFlags: const FeatureFlags(announcementMessage: testMessage),
        );
        await tester.pumpAndSettle();

        check(find.text(testMessage)).findsOne();
      },
    );
  });
}
