import 'dart:async';

import 'package:checks/checks.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_sample/src/app/router/app_router.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service_provider.dart';
import 'package:flutter_sample/src/features/notification/data/timezone_initializer.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MockPushNotificationService extends Mock
    implements PushNotificationService;

class MockGoRouter extends Mock implements GoRouter;

class MockNotificationSettings extends Mock implements NotificationSettings;

class MockTalker extends Mock implements Talker;

class MockTimezoneInitializer extends Mock implements TimezoneInitializer;

class TestUserIdNotifier extends Notifier<String?> {
  @override
  String? build() => 'initial-user';
  String? get userId => state;
  set userId(String? id) => state = id;
}

final testUserIdProvider = NotifierProvider<TestUserIdNotifier, String?>(
  TestUserIdNotifier.new,
);

class TestAuthNotifier extends Notifier<bool> {
  @override
  bool build() => true;
  bool get isAuthenticated => state;
  set isAuthenticated(bool value) => state = value;
}

final testAuthNotifierProvider = NotifierProvider<TestAuthNotifier, bool>(
  TestAuthNotifier.new,
);

void main() {
  late MockPushNotificationService mockService;
  late MockTimezoneInitializer mockTimezoneInitializer;
  late MockGoRouter mockRouter;
  late MockTalker mockTalker;
  late StreamController<String> tokenRefreshController;

  setUpAll(() {
    registerFallbackValue(const NotificationPayload());
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(StackTrace.current);
  });

  setUp(() {
    mockService = MockPushNotificationService();
    mockTimezoneInitializer = MockTimezoneInitializer();
    mockRouter = MockGoRouter();
    mockTalker = MockTalker();
    tokenRefreshController = StreamController<String>.broadcast();

    when(
      () =>
          mockTalker.handle(any<Object>(), any<StackTrace?>(), any<dynamic>()),
    ).thenReturn(null);
    when(() => mockTimezoneInitializer.initialize()).thenAnswer((_) async {});
    when(() => mockService.initialize()).thenAnswer((_) async {});
    when(() => mockService.getToken())
        .thenAnswer((_) async => 'initial_test_token');
    when(() => mockService.getNotificationSettings())
        .thenAnswer((_) async => null);
    when(() => mockService.getInitialNotification())
        .thenAnswer((_) async => null);
    when(() => mockService.onTokenRefresh)
        .thenAnswer((_) => tokenRefreshController.stream);
    when(() => mockService.deleteToken()).thenAnswer((_) async {});
    when(() => mockService.cancelAllNotifications())
        .thenAnswer((_) async => true);
    when(
      () => mockService.scheduleNotification(
        id: any(named: 'id'),
        payload: any(named: 'payload'),
        scheduledAt: any(named: 'scheduledAt'),
      ),
    ).thenAnswer((_) async => true);
    when(() => mockService.cancelNotification(any()))
        .thenAnswer((_) async => true);
    when(() => mockService.getPendingNotifications())
        .thenAnswer((_) async => const []);
  });

  tearDown(() async {
    await tokenRefreshController.close();
  });

  ProviderContainer createContainer({Duration? retryDelay}) {
    final container = ProviderContainer(
      overrides: [
        pushNotificationServiceProvider.overrideWithValue(mockService),
        timezoneInitializerProvider.overrideWithValue(mockTimezoneInitializer),
        routerProvider.overrideWithValue(mockRouter),
        loggerProvider.overrideWithValue(mockTalker),
        if (retryDelay != null)
          notificationRetryDelayProvider.overrideWithValue(retryDelay),
        currentUserIdProvider.overrideWith(
          (ref) => ref.watch(testUserIdProvider),
        ),
        isAuthenticatedProvider.overrideWith(
          (ref) => ref.watch(testAuthNotifierProvider),
        ),
      ],
    )..listen(notificationProvider, (previous, next) {});
    addTearDown(container.dispose);
    return container;
  }

  group('NotificationNotifier', () {
    test('初期化時にFCMトークンおよび権限ステータスを取得しNotificationState.dataに遷移すること', () async {
      when(() => mockService.getNotificationSettings()).thenAnswer(
        (_) async => const NotificationSettings(
          alert: AppleNotificationSetting.enabled,
          announcement: AppleNotificationSetting.notSupported,
          authorizationStatus: AuthorizationStatus.authorized,
          badge: AppleNotificationSetting.enabled,
          carPlay: AppleNotificationSetting.notSupported,
          criticalAlert: AppleNotificationSetting.notSupported,
          lockScreen: AppleNotificationSetting.enabled,
          notificationCenter: AppleNotificationSetting.enabled,
          showPreviews: AppleShowPreviewSetting.always,
          timeSensitive: AppleNotificationSetting.notSupported,
          sound: AppleNotificationSetting.enabled,
          providesAppNotificationSettings:
              AppleNotificationSetting.notSupported,
        ),
      );

      final container = createContainer();

      // 初期状態は loading
      final initialState = container.read(notificationProvider);
      check(initialState).isA<NotificationStateLoading>();

      // 非同期初期化の完了を待機
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(notificationProvider);
      check(state).isA<NotificationStateData>();
      if (state case final NotificationStateData dataState) {
        check(dataState.fcmToken).equals('initial_test_token');
        check(dataState.authorizationStatus)
            .equals(AuthorizationStatus.authorized);
      }
    });

    test('初期化時に例外が発生した場合 NotificationState.error に遷移すること', () async {
      when(() => mockService.initialize())
          .thenAnswer((_) async => throw Exception('Init failed'));

      final container = createContainer()..read(notificationProvider);
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(notificationProvider);
      check(state).isA<NotificationStateError>();
      if (state case final NotificationStateError errorState) {
        check(errorState.message).contains('Init failed');
      }

      verify(
        () => mockTalker.handle(
          any<Object>(),
          any<StackTrace>(),
          '通知の初期化処理中にエラーが発生しました',
        ),
      ).called(1);
    });

    test('初期化中にコンテナが破棄された場合、状態更新が行われないこと', () async {
      final completer = Completer<void>();
      when(() => mockService.initialize()).thenAnswer((_) => completer.future);

      ProviderContainer(
          overrides: [
            pushNotificationServiceProvider.overrideWithValue(mockService),
            routerProvider.overrideWithValue(mockRouter),
            loggerProvider.overrideWithValue(mockTalker),
          ],
        )
        ..listen(notificationProvider, (_, _) {})
        // 初期化処理の途中でコンテナを破棄
        ..dispose();

      completer.complete();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });

    test(
      '初期通知が存在する場合 initialPayload に保持され consumeInitialPayload で消費できること',
      () async {
        const initialPayload = NotificationPayload(
          path: '/chat',
          title: 'Initial Chat',
          body: 'Hello',
        );
        when(() => mockService.getInitialNotification())
            .thenAnswer((_) async => initialPayload);

        final container = createContainer();
        await Future<void>.delayed(const Duration(milliseconds: 50));

        final state = container.read(notificationProvider);
        check(state).isA<NotificationStateData>();
        final dataState = state as NotificationStateData;
        check(dataState.initialPayload).equals(initialPayload);

        final notifier = container.read(notificationProvider.notifier);
        final consumed = notifier.consumeInitialPayload();
        check(consumed).equals(initialPayload);

        final nextState = container.read(notificationProvider);
        check(nextState).isA<NotificationStateData>();
        final nextDataState = nextState as NotificationStateData;
        check(nextDataState.initialPayload).isNull();

        // 2回目の消費は null
        check(notifier.consumeInitialPayload()).isNull();
      },
    );

    test('onTokenRefresh で新しいトークンが反映されること', () async {
      final container = createContainer();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      tokenRefreshController.add('updated_token_123');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(notificationProvider);
      check(state).isA<NotificationStateData>();
      final dataState = state as NotificationStateData;
      check(dataState.fcmToken).equals('updated_token_123');
    });

    test('初期化中（getToken等の処理中）に onTokenRefresh が発生した場合、 '
        '更新されたトークンが反映されること', () async {
      final tokenCompleter = Completer<String?>();
      when(() => mockService.getToken())
          .thenAnswer((_) => tokenCompleter.future);

      final container = createContainer();

      // 初期化が開始され getToken 待ち状態になるまで少し待機
      await Future<void>.delayed(const Duration(milliseconds: 10));

      // getToken 完了前に onTokenRefresh で新しいトークンを発行
      tokenRefreshController.add('refreshed_during_init_token');

      // getToken を完了させる（古いトークンを返す）
      tokenCompleter.complete('old_token');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(notificationProvider);
      check(state).isA<NotificationStateData>();
      final dataState = state as NotificationStateData;
      // refreshedToken が優先されていること
      check(dataState.fcmToken).equals('refreshed_during_init_token');
    });

    test('container が dispose された後の onTokenRefresh は無視され購読が解除されること', () async {
      var notificationCount = 0;
      final container =
          ProviderContainer(
            overrides: [
              pushNotificationServiceProvider.overrideWithValue(mockService),
              routerProvider.overrideWithValue(mockRouter),
              loggerProvider.overrideWithValue(mockTalker),
            ],
          )..listen(notificationProvider, (previous, next) {
            notificationCount++;
          });
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final countBeforeDispose = notificationCount;
      check(countBeforeDispose).isGreaterThan(0);
      check(tokenRefreshController.hasListener).isTrue();

      container.dispose();
      await Future<void>.delayed(const Duration(milliseconds: 20));

      check(tokenRefreshController.hasListener).isFalse();

      tokenRefreshController.add('ignore_token');
      await Future<void>.delayed(const Duration(milliseconds: 20));

      check(notificationCount).equals(countBeforeDispose);
    });

    test('requestPermission でステータスが更新されること', () async {
      final container = createContainer();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final mockSettings = MockNotificationSettings();
      when(() => mockSettings.authorizationStatus)
          .thenReturn(AuthorizationStatus.authorized);
      when(() => mockService.requestPermission())
          .thenAnswer((_) async => mockSettings);

      final notifier = container.read(notificationProvider.notifier);
      await notifier.requestPermission();

      final state = container.read(notificationProvider);
      check(state).isA<NotificationStateData>();
      final dataState = state as NotificationStateData;
      check(dataState.authorizationStatus)
          .equals(AuthorizationStatus.authorized);
    });

    test('requestPermission で settings が null の場合ステータスは変化しないこと', () async {
      final container = createContainer();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      when(() => mockService.requestPermission()).thenAnswer((_) async => null);

      await container.read(notificationProvider.notifier).requestPermission();

      final state = container.read(notificationProvider);
      check(state).isA<NotificationStateData>();
      final dataState = state as NotificationStateData;
      check(dataState.authorizationStatus).isNull();
    });

    test('sendTestNotification でサービスの showLocalNotification が呼ばれること', () async {
      final container = createContainer();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      when(() => mockService.showLocalNotification(any()))
          .thenAnswer((_) async {});

      const payload = NotificationPayload(
        path: '/chat',
        title: 'Test',
        body: 'Body',
      );

      final notifier = container.read(notificationProvider.notifier);
      await notifier.sendTestNotification(payload);

      verify(() => mockService.showLocalNotification(payload)).called(1);
    });

    test('handleNotificationTap で latestPayload と lastReceivedPayload が更新され '
        'consumeLatestPayload で latestPayload が消費されても '
        'lastReceivedPayload は維持されること', () async {
      final container = createContainer();
      await Future<void>.delayed(const Duration(milliseconds: 50));

      const payload = NotificationPayload(path: '/memos', title: 'Memo');

      final notifier = container.read(notificationProvider.notifier)
        ..handleNotificationTap(payload);

      final state = container.read(notificationProvider);
      check(state).isA<NotificationStateData>();
      final dataState = state as NotificationStateData;
      check(dataState.latestPayload).equals(payload);
      check(dataState.lastReceivedPayload).equals(payload);

      // consumeLatestPayload で latestPayload が取り出され、null に更新されるが
      // lastReceivedPayload は維持されること
      final consumed = notifier.consumeLatestPayload();
      check(consumed).equals(payload);

      final afterState = container.read(notificationProvider);
      check(afterState).isA<NotificationStateData>();
      final afterDataState = afterState as NotificationStateData;
      check(afterDataState.latestPayload).isNull();
      check(afterDataState.lastReceivedPayload).equals(payload);

      // 2回目の消費は null
      check(notifier.consumeLatestPayload()).isNull();
    });

    test('初期化処理中（loading中）に handleNotificationTap が呼ばれた場合、 '
        '初期化完了時に latestPayload および lastReceivedPayload へ反映されること', () async {
      final initCompleter = Completer<String?>();
      when(() => mockService.getToken())
          .thenAnswer((_) => initCompleter.future);

      final container = createContainer();

      // 初期化中（loading中）であることを確認
      check(container.read(notificationProvider))
          .isA<NotificationStateLoading>();

      const pendingPayload = NotificationPayload(
        path: '/chat',
        title: 'Pending Chat',
      );

      // loading 中にタップハンドラが呼ばれる
      container
          .read(notificationProvider.notifier)
          .handleNotificationTap(pendingPayload);

      // 初期化処理を完了させる
      initCompleter.complete('fcm_token_123');
      await Future<void>.delayed(const Duration(milliseconds: 50));

      final state = container.read(notificationProvider);
      check(state).isA<NotificationStateData>();
      final dataState = state as NotificationStateData;
      check(dataState.latestPayload).equals(pendingPayload);
      check(dataState.lastReceivedPayload).equals(pendingPayload);
    });

    group('認証連動テスト', () {
      test(
        'currentUserIdProvider の変化（アカウント切り替え）時にトークン破棄・通知消去・新トークン再取得が行われること',
        () async {
          final container = createContainer();
          await pumpEventQueue();

          // 初期状態でトークンがセットされていることを確認
          final initialState = container.read(notificationProvider);
          check(initialState).isA<NotificationStateData>();
          check((initialState as NotificationStateData).fcmToken)
              .equals('initial_test_token');

          // 新しいトークンを返すようにモックを設定
          when(() => mockService.getToken())
              .thenAnswer((_) async => 'new_account_token');

          // ユーザーIDを変更（アカウント切り替え）
          container.read(testUserIdProvider.notifier).userId = 'another_user';
          container.read(currentUserIdProvider);

          await pumpEventQueue();

          verify(() => mockService.deleteToken()).called(1);
          verify(() => mockService.cancelAllNotifications()).called(1);

          final updatedState = container.read(notificationProvider);
          check(updatedState).isA<NotificationStateData>();
          check((updatedState as NotificationStateData).fcmToken)
              .equals('new_account_token');
        },
      );

      test(
        'currentUserIdProvider の変化（ログアウト）時にトークン破棄・通知消去・状態リセットが行われること',
        () async {
          final container = createContainer();
          await pumpEventQueue();

          // ユーザーIDを null に変更（ログアウト）
          container.read(testUserIdProvider.notifier).userId = null;
          container.read(currentUserIdProvider);

          await pumpEventQueue();

          verify(() => mockService.deleteToken()).called(1);
          verify(() => mockService.cancelAllNotifications()).called(1);

          final state = container.read(notificationProvider);
          check(state).isA<NotificationStateData>();
          final dataState = state as NotificationStateData;
          check(dataState.fcmToken).isNull();
          check(dataState.latestPayload).isNull();
          check(dataState.lastReceivedPayload).isNull();
        },
      );

      test(
        'isAuthenticatedProvider の変化（ログアウト）時にトークン破棄・通知消去・状態リセットが行われること',
        () async {
          final container = createContainer();
          await pumpEventQueue();

          // isAuthenticated を false に変更（ログアウト）
          container.read(testAuthNotifierProvider.notifier).isAuthenticated =
              false;
          container.read(isAuthenticatedProvider);

          await pumpEventQueue();

          verify(() => mockService.deleteToken()).called(1);
          verify(() => mockService.cancelAllNotifications()).called(1);

          final state = container.read(notificationProvider);
          check(state).isA<NotificationStateData>();
          final dataState = state as NotificationStateData;
          check(dataState.fcmToken).isNull();
        },
      );

      test('自前認証ログイン時（currentUserId は null だが '
          'isAuthenticated が true へ遷移）にトークンが再取得されること', () async {
        // 初期状態は未ログイン
        final container = ProviderContainer(
          overrides: [
            pushNotificationServiceProvider.overrideWithValue(mockService),
            routerProvider.overrideWithValue(mockRouter),
            loggerProvider.overrideWithValue(mockTalker),
            currentUserIdProvider.overrideWith((ref) => null),
            isAuthenticatedProvider.overrideWith(
              (ref) => ref.watch(testAuthNotifierProvider),
            ),
          ],
        )..listen(notificationProvider, (previous, next) {});
        addTearDown(container.dispose);

        // 未ログイン状態で初期化
        container.read(testAuthNotifierProvider.notifier).isAuthenticated =
            false;
        await pumpEventQueue();

        // ログイン状態へ遷移
        when(() => mockService.getToken())
            .thenAnswer((_) async => 'custom_auth_token');
        container.read(testAuthNotifierProvider.notifier).isAuthenticated =
            true;
        container.read(isAuthenticatedProvider);

        await pumpEventQueue();

        final state = container.read(notificationProvider);
        check(state).isA<NotificationStateData>();
        final dataState = state as NotificationStateData;
        check(dataState.fcmToken).equals('custom_auth_token');
      });

      test('未ログインから Firebase Auth ログイン（currentUserId が '
          'null から ID へ遷移）時にトークンが再取得されること', () async {
        final container = ProviderContainer(
          overrides: [
            pushNotificationServiceProvider.overrideWithValue(mockService),
            routerProvider.overrideWithValue(mockRouter),
            loggerProvider.overrideWithValue(mockTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(testUserIdProvider),
            ),
            isAuthenticatedProvider.overrideWith(
              (ref) => ref.watch(testAuthNotifierProvider),
            ),
          ],
        )..listen(notificationProvider, (previous, next) {});
        addTearDown(container.dispose);

        container.read(testUserIdProvider.notifier).userId = null;
        await pumpEventQueue();

        // ログイン
        when(() => mockService.getToken())
            .thenAnswer((_) async => 'firebase_login_token');
        container.read(testUserIdProvider.notifier).userId = 'logged_in_user';
        container.read(currentUserIdProvider);

        await pumpEventQueue();

        final state = container.read(notificationProvider);
        check(state).isA<NotificationStateData>();
        check((state as NotificationStateData).fcmToken)
            .equals('firebase_login_token');
      });

      test('アカウント切り替えや再ログインを経ても service.initialize は重複して呼び出されないこと', () async {
        final container = createContainer();
        await pumpEventQueue();

        // 初回初期化により 1 回呼ばれている
        verify(() => mockService.initialize()).called(1);

        // アカウント切り替え
        when(() => mockService.getToken())
            .thenAnswer((_) async => 'switched_token');
        container.read(testUserIdProvider.notifier).userId = 'user_2';
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        // ログアウト
        container.read(testUserIdProvider.notifier).userId = null;
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        // 再ログイン
        when(() => mockService.getToken())
            .thenAnswer((_) async => 'relogin_token');
        container.read(testUserIdProvider.notifier).userId = 'user_3';
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        // 初回以降は initialize() が一度も追加呼び出しされていないこと
        verifyNever(() => mockService.initialize());
      });

      test('service.initialize() の待機中にユーザーIDが変更されても、 '
          '同じ初期化 Future が共有され initialize() の呼び出しが1回のみであること（並行実行の防止）', () async {
        final initCompleter = Completer<void>();
        when(() => mockService.initialize())
            .thenAnswer((_) => initCompleter.future);

        final container = createContainer();

        // 1. 初回の _init() が開始され、initialize() 待ち状態になる
        await Future<void>.delayed(const Duration(milliseconds: 10));

        // 2. initialize() が未完了の状態で、ユーザーIDを変更して並行して _init() を誘発
        container.read(testUserIdProvider.notifier).userId = 'concurrent_user';
        container.read(currentUserIdProvider);
        await Future<void>.delayed(const Duration(milliseconds: 10));

        // 初期化 Future が共有されているため、initialize() は重複せず 1 回のみ呼ばれていること
        verify(() => mockService.initialize()).called(1);

        // 3. initialize() を完了させる
        initCompleter.complete();
        await pumpEventQueue();

        // 完了後も追加呼び出しされていないこと
        verifyNever(() => mockService.initialize());
      });

      test(
        'ログアウトおよびアカウント切り替え時に notificationCleanupEpochProvider が更新されること',
        () async {
          final container = createContainer();
          await pumpEventQueue();
          check(container.read(notificationCleanupEpochProvider)).equals(0);

          // アカウント切り替え
          container.read(testUserIdProvider.notifier).userId = 'user_2';
          container.read(currentUserIdProvider);
          await pumpEventQueue();
          check(container.read(notificationCleanupEpochProvider)).equals(1);

          // ログアウト
          container.read(testUserIdProvider.notifier).userId = null;
          container.read(currentUserIdProvider);
          await pumpEventQueue();
          check(container.read(notificationCleanupEpochProvider)).equals(2);
        },
      );

      test('A→B→C 連続アカウント切替時、全消去が直列実行され最後の消去完了時にのみエポック更新・再初期化されること', () async {
        final container = createContainer();
        await pumpEventQueue();
        clearInteractions(mockService);

        final cleanupCompleter1 = Completer<bool>();
        final cleanupCompleter2 = Completer<bool>();
        var cleanupCallCount = 0;
        when(() => mockService.cancelAllNotifications()).thenAnswer((_) {
          cleanupCallCount++;
          return cleanupCallCount == 1
              ? cleanupCompleter1.future
              : cleanupCompleter2.future;
        });
        when(() => mockService.getToken()).thenAnswer((_) async => 'token_c');

        // 1. A -> B へ切り替え（1件目の cancelAllNotifications が待機状態）
        container.read(testUserIdProvider.notifier).userId = 'user_b';
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        verify(() => mockService.cancelAllNotifications()).called(1);
        check(container.read(notificationCleanupEpochProvider)).equals(0);

        // 2. 1件目の完了前に B -> C へ切り替え（並行実行せずキューに積まれること）
        container.read(testUserIdProvider.notifier).userId = 'user_c';
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        verifyNever(() => mockService.cancelAllNotifications());
        check(container.read(notificationCleanupEpochProvider)).equals(0);

        // 3. 1件目完了だけではエポック更新・getToken は走らず、2件目の消去が開始される
        cleanupCompleter1.complete(true);
        await pumpEventQueue();

        verify(() => mockService.cancelAllNotifications()).called(1);
        verifyNever(() => mockService.getToken());
        check(container.read(notificationCleanupEpochProvider)).equals(0);

        // 4. 2件目完了後にエポックが更新され、最新ユーザー C の初期化のみ 1 回実行される
        cleanupCompleter2.complete(true);
        await pumpEventQueue();

        check(container.read(notificationCleanupEpochProvider)).equals(1);
        verify(() => mockService.getToken()).called(1);
      });

      test('サインアウトの重複発火抑止およびクリーンアップ待機中のログインでも完了後に初期化されること', () async {
        final container = createContainer();
        await pumpEventQueue();
        clearInteractions(mockService);

        final cleanupCompleter = Completer<bool>();
        when(() => mockService.cancelAllNotifications())
            .thenAnswer((_) => cleanupCompleter.future);
        when(() => mockService.getToken())
            .thenAnswer((_) async => 'relogin_token');

        // 1. currentUserId -> null と isAuthenticated -> false の二重発火でも
        // クリーンアップは 1 回のみ実行されること
        container.read(testUserIdProvider.notifier).userId = null;
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        container.read(testAuthNotifierProvider.notifier).isAuthenticated =
            false;
        container.read(isAuthenticatedProvider);
        await pumpEventQueue();

        verify(() => mockService.cancelAllNotifications()).called(1);
        check(container.read(notificationCleanupEpochProvider)).equals(0);

        // 2. 消去完了前に別ユーザーでログインした場合は、完了を待ってから初期化される
        container.read(testAuthNotifierProvider.notifier).isAuthenticated =
            true;
        container.read(testUserIdProvider.notifier).userId = 'user_relogin';
        container
          ..read(isAuthenticatedProvider)
          ..read(currentUserIdProvider);
        await pumpEventQueue();

        verifyNever(() => mockService.getToken());

        cleanupCompleter.complete(true);
        await pumpEventQueue();

        check(container.read(notificationCleanupEpochProvider)).equals(1);
        verify(() => mockService.getToken()).called(1);
      });

      test(
        'cancelAllNotifications が失敗したときは完了扱いとせず再試行し、成功時のみエポック更新・初期化されること',
        () async {
          final container = createContainer(
            retryDelay: const Duration(milliseconds: 10),
          );
          await pumpEventQueue();
          clearInteractions(mockService);

          var cancelAttempts = 0;
          when(() => mockService.cancelAllNotifications())
              .thenAnswer((_) async {
                cancelAttempts++;
                return cancelAttempts >= 2;
              });
          when(() => mockService.getToken())
              .thenAnswer((_) async => 'recovered_token');

          container.read(testUserIdProvider.notifier).userId = 'user_retry';
          container.read(currentUserIdProvider);
          await pumpEventQueue();

          // 1回目は失敗したため完了エポックも _init も進まない
          check(cancelAttempts).equals(1);
          check(container.read(notificationCleanupEpochProvider)).equals(0);
          verifyNever(() => mockService.getToken());

          // リトライ待機後に成功し、完了エポック更新と初期化が行われる
          await Future<void>.delayed(const Duration(milliseconds: 30));
          await pumpEventQueue();

          check(cancelAttempts).equals(2);
          check(container.read(notificationCleanupEpochProvider)).equals(1);
          verify(() => mockService.getToken()).called(1);
        },
      );

      test(
        'cancelAllNotifications の失敗がリトライ上限を超えた場合は警告ログを出し未完了を維持すること',
        () async {
          final container = createContainer(
            retryDelay: const Duration(milliseconds: 5),
          );
          await pumpEventQueue();
          clearInteractions(mockService);

          final limitStage1 = Completer<void>();
          final limitStage2 = Completer<void>();
          var currentStage = 1;
          when(() => mockService.cancelAllNotifications())
              .thenAnswer((_) async => false);
          when(() => mockTalker.warning('ローカル通知の一括消去リトライ上限に達しました'))
              .thenAnswer((_) {
                if (currentStage == 1 && !limitStage1.isCompleted) {
                  limitStage1.complete();
                } else if (currentStage == 2 && !limitStage2.isCompleted) {
                  limitStage2.complete();
                }
              });

          container.read(testUserIdProvider.notifier).userId = 'user_fail';
          container.read(currentUserIdProvider);
          await limitStage1.future.timeout(const Duration(seconds: 2));
          await pumpEventQueue();

          verify(() => mockService.cancelAllNotifications()).called(4);
          check(container.read(notificationCleanupEpochProvider)).equals(0);
          verify(() => mockTalker.warning('ローカル通知の一括消去リトライ上限に達しました')).called(1);

          // リトライ上限後にサインアウト -> 再ログインしたときは未完了クリーンアップを再開すること
          currentStage = 2;
          clearInteractions(mockService);
          container.read(testAuthNotifierProvider.notifier).isAuthenticated =
              false;
          container.read(testUserIdProvider.notifier).userId = null;
          container
            ..read(isAuthenticatedProvider)
            ..read(currentUserIdProvider);
          await limitStage2.future.timeout(const Duration(seconds: 2));
          await pumpEventQueue();
          verify(() => mockService.cancelAllNotifications()).called(4);

          clearInteractions(mockService);
          when(() => mockService.cancelAllNotifications())
              .thenAnswer((_) async => true);
          when(() => mockService.getToken())
              .thenAnswer((_) async => 'recovered_after_relogin');

          container.read(testAuthNotifierProvider.notifier).isAuthenticated =
              true;
          container.read(testUserIdProvider.notifier).userId = 'user_relogin';
          container
            ..read(isAuthenticatedProvider)
            ..read(currentUserIdProvider);
          await pumpEventQueue();

          verify(() => mockService.cancelAllNotifications()).called(1);
          check(container.read(notificationCleanupEpochProvider)).equals(1);
          verify(() => mockService.getToken()).called(1);
        },
      );

      test('自前認証で未完了クリーンアップ停止後に再ログインした際もクリーンアップと初期化を再開すること', () async {
        final container = ProviderContainer(
          overrides: [
            pushNotificationServiceProvider.overrideWithValue(mockService),
            timezoneInitializerProvider.overrideWithValue(
              mockTimezoneInitializer,
            ),
            routerProvider.overrideWithValue(mockRouter),
            loggerProvider.overrideWithValue(mockTalker),
            notificationRetryDelayProvider.overrideWithValue(
              const Duration(milliseconds: 5),
            ),
            currentUserIdProvider.overrideWithValue(null),
            isAuthenticatedProvider.overrideWith(
              (ref) => ref.watch(testAuthNotifierProvider),
            ),
          ],
        )..listen(notificationProvider, (_, _) {});
        addTearDown(container.dispose);
        await pumpEventQueue();
        clearInteractions(mockService);

        final customLimitReached = Completer<void>();
        when(() => mockTalker.warning('ローカル通知の一括消去リトライ上限に達しました'))
            .thenAnswer((_) {
              if (!customLimitReached.isCompleted) {
                customLimitReached.complete();
              }
            });
        when(() => mockService.cancelAllNotifications())
            .thenAnswer((_) async => false);
        container.read(testAuthNotifierProvider.notifier).isAuthenticated =
            false;
        container.read(isAuthenticatedProvider);
        await customLimitReached.future.timeout(const Duration(seconds: 2));
        await pumpEventQueue();
        verify(() => mockService.cancelAllNotifications()).called(4);

        clearInteractions(mockService);
        when(() => mockService.cancelAllNotifications())
            .thenAnswer((_) async => true);
        when(() => mockService.getToken())
            .thenAnswer((_) async => 'custom_auth_relogin');

        container.read(testAuthNotifierProvider.notifier).isAuthenticated =
            true;
        container.read(isAuthenticatedProvider);
        await pumpEventQueue();

        verify(() => mockService.cancelAllNotifications()).called(1);
        check(container.read(notificationCleanupEpochProvider)).equals(1);
        verify(() => mockService.getToken()).called(1);
      });

      test('初期化中にユーザー切替が起きた場合は旧ユーザーの成功結果・エラー結果で上書きせず、権限再取得が反映されること', () async {
        const deniedSettings = NotificationSettings(
          alert: AppleNotificationSetting.disabled,
          announcement: AppleNotificationSetting.notSupported,
          authorizationStatus: AuthorizationStatus.denied,
          badge: AppleNotificationSetting.disabled,
          carPlay: AppleNotificationSetting.notSupported,
          criticalAlert: AppleNotificationSetting.notSupported,
          lockScreen: AppleNotificationSetting.disabled,
          notificationCenter: AppleNotificationSetting.disabled,
          showPreviews: AppleShowPreviewSetting.always,
          timeSensitive: AppleNotificationSetting.notSupported,
          sound: AppleNotificationSetting.disabled,
          providesAppNotificationSettings:
              AppleNotificationSetting.notSupported,
        );
        const authorizedSettings = NotificationSettings(
          alert: AppleNotificationSetting.enabled,
          announcement: AppleNotificationSetting.notSupported,
          authorizationStatus: AuthorizationStatus.authorized,
          badge: AppleNotificationSetting.enabled,
          carPlay: AppleNotificationSetting.notSupported,
          criticalAlert: AppleNotificationSetting.notSupported,
          lockScreen: AppleNotificationSetting.enabled,
          notificationCenter: AppleNotificationSetting.enabled,
          showPreviews: AppleShowPreviewSetting.always,
          timeSensitive: AppleNotificationSetting.notSupported,
          sound: AppleNotificationSetting.enabled,
          providesAppNotificationSettings:
              AppleNotificationSetting.notSupported,
        );

        final firstTokenCompleter = Completer<String?>();
        when(() => mockService.getToken())
            .thenAnswer((_) => firstTokenCompleter.future);
        final container = createContainer();
        await pumpEventQueue();

        when(() => mockService.getToken())
            .thenAnswer((_) async => 'user_b_token');
        when(() => mockService.getNotificationSettings())
            .thenAnswer((_) async => deniedSettings);
        container.read(testUserIdProvider.notifier).userId = 'user_b';
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        // 先行していた初期ユーザーの getToken が後から返っても user_b の状態を上書きしないこと
        firstTokenCompleter.complete('stale_user_a_token');
        await pumpEventQueue();
        var state = container.read(notificationProvider);
        check(state).isA<NotificationStateData>();
        if (state case final NotificationStateData dataState) {
          check(dataState.fcmToken).equals('user_b_token');
          check(dataState.authorizationStatus)
              .equals(AuthorizationStatus.denied);
        }

        // refreshPermissionStatus で OS の最新権限（authorized）が反映されること
        when(() => mockService.getNotificationSettings())
            .thenAnswer((_) async => authorizedSettings);
        await container
            .read(notificationProvider.notifier)
            .refreshPermissionStatus();
        state = container.read(notificationProvider);
        check(state).isA<NotificationStateData>();
        if (state case final NotificationStateData dataState) {
          check(dataState.authorizationStatus)
              .equals(AuthorizationStatus.authorized);
        }

        // エラーが世代変更後に返った場合も state.error で上書きしないこと
        final errorTokenCompleter = Completer<String?>();
        when(() => mockService.getToken())
            .thenAnswer((_) => errorTokenCompleter.future);
        container.read(testUserIdProvider.notifier).userId = 'user_c';
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        when(() => mockService.getToken())
            .thenAnswer((_) async => 'user_d_token');
        container.read(testUserIdProvider.notifier).userId = 'user_d';
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        errorTokenCompleter.completeError(StateError('stale init error'));
        await pumpEventQueue();
        state = container.read(notificationProvider);
        check(state).isA<NotificationStateData>();
        if (state case final NotificationStateData dataState) {
          check(dataState.fcmToken).equals('user_d_token');
        }
      });

      test('認証復元で起動時初期通知を保持し、明示切替時は破棄して初期化中の新しい権限更新も維持すること', () async {
        const launchPayload1 = NotificationPayload(
          path: '/memos?memoId=cold-1',
          title: 'Cold Launch 1',
        );
        const launchPayload2 = NotificationPayload(
          path: '/chat',
          title: 'Cold Launch 2',
        );
        const leakedPayload = NotificationPayload(
          path: '/memos?memoId=leaked',
          title: 'Leaked',
        );
        final deniedSettings = MockNotificationSettings();
        when(() => deniedSettings.authorizationStatus)
            .thenReturn(AuthorizationStatus.denied);
        final authorizedSettings = MockNotificationSettings();
        when(() => authorizedSettings.authorizationStatus)
            .thenReturn(AuthorizationStatus.authorized);

        ProviderContainer createUnauthenticatedContainer() {
          final container = ProviderContainer(
            overrides: [
              pushNotificationServiceProvider.overrideWithValue(mockService),
              timezoneInitializerProvider.overrideWithValue(
                mockTimezoneInitializer,
              ),
              routerProvider.overrideWithValue(mockRouter),
              loggerProvider.overrideWithValue(mockTalker),
              currentUserIdProvider.overrideWith(
                (ref) => ref.watch(testUserIdProvider),
              ),
              isAuthenticatedProvider.overrideWith(
                (ref) => ref.watch(testAuthNotifierProvider),
              ),
            ],
          );
          addTearDown(container.dispose);
          container.read(testUserIdProvider.notifier).userId = null;
          container.read(testAuthNotifierProvider.notifier).isAuthenticated =
              false;
          container.listen(notificationProvider, (_, _) {});
          return container;
        }

        void restoreSession(ProviderContainer container, String userId) {
          container.read(testUserIdProvider.notifier).userId = userId;
          container.read(testAuthNotifierProvider.notifier).isAuthenticated =
              true;
          container
            ..read(currentUserIdProvider)
            ..read(isAuthenticatedProvider);
        }

        // 1. 未ログイン初期化が完了した後に認証復元しても起動時通知が引き継がれること
        when(() => mockService.getInitialNotification())
            .thenAnswer((_) async => launchPayload1);
        final container1 = createUnauthenticatedContainer();
        await pumpEventQueue();

        final unauthState = container1.read(notificationProvider);
        check(unauthState).isA<NotificationStateData>();
        if (unauthState case final NotificationStateData dataState) {
          check(dataState.initialPayload).isNull();
        }

        restoreSession(container1, 'restored-user');
        await pumpEventQueue();

        final restoredState = container1.read(notificationProvider);
        check(restoredState).isA<NotificationStateData>();
        if (restoredState case final NotificationStateData dataState) {
          check(dataState.initialPayload).equals(launchPayload1);
        }
        verify(() => mockService.getInitialNotification()).called(1);

        // 2. 起動時通知の待機中に認証復元した場合も保留を維持して復元後に反映すること
        clearInteractions(mockService);
        final launchCompleter2 = Completer<NotificationPayload?>();
        when(() => mockService.getInitialNotification())
            .thenAnswer((_) => launchCompleter2.future);
        final container2 = createUnauthenticatedContainer();
        await pumpEventQueue();

        restoreSession(container2, 'restored-user-2');
        await pumpEventQueue();

        launchCompleter2.complete(launchPayload2);
        await pumpEventQueue();
        final restoredState2 = container2.read(notificationProvider);
        check(restoredState2).isA<NotificationStateData>();
        if (restoredState2 case final NotificationStateData dataState) {
          check(dataState.initialPayload).equals(launchPayload2);
        }
        verify(() => mockService.getInitialNotification()).called(1);

        // 3. 起動時通知待機中のユーザー切替（クリーンアップ発生）は旧保留を破棄し、
        // 再初期化中の refreshPermissionStatus 結果が古い設定値で上書きされないこと
        clearInteractions(mockService);
        final leakedCompleter = Completer<NotificationPayload?>();
        when(() => mockService.getInitialNotification())
            .thenAnswer((_) => leakedCompleter.future);
        when(() => mockService.getNotificationSettings())
            .thenAnswer((_) async => deniedSettings);
        final container3 = createContainer();
        await pumpEventQueue();

        final userBTokenCompleter = Completer<String?>();
        when(() => mockService.getToken())
            .thenAnswer((_) => userBTokenCompleter.future);
        container3.read(testUserIdProvider.notifier).userId = 'user-switch-b';
        container3.read(currentUserIdProvider);
        await pumpEventQueue();

        leakedCompleter.complete(leakedPayload);
        await pumpEventQueue();

        // user-switch-b の _init() が getToken 待機中に権限再取得で authorized に更新される
        when(() => mockService.getNotificationSettings())
            .thenAnswer((_) async => authorizedSettings);
        await container3
            .read(notificationProvider.notifier)
            .refreshPermissionStatus();

        // その後 _init() 側の権限取得が古い denied を返しても authorized を維持すること
        when(() => mockService.getNotificationSettings())
            .thenAnswer((_) async => deniedSettings);
        userBTokenCompleter.complete('token-switch-b');
        await pumpEventQueue();

        final switchBState = container3.read(notificationProvider);
        check(switchBState).isA<NotificationStateData>();
        if (switchBState case final NotificationStateData dataState) {
          check(dataState.initialPayload).isNull();
          check(dataState.fcmToken).equals('token-switch-b');
          check(dataState.authorizationStatus)
              .equals(AuthorizationStatus.authorized);
        }

        // 4. getToken() 待機中（getInitialNotification 開始前）にユーザーを切り替えた場合も
        // 旧ユーザー向けの起動時通知が新ユーザーの initialPayload へ渡らないこと
        clearInteractions(mockService);
        final tokenHoldCompleter = Completer<String?>();
        var getTokenCallCount = 0;
        when(() => mockService.getToken()).thenAnswer((_) {
          getTokenCallCount++;
          return getTokenCallCount == 1
              ? tokenHoldCompleter.future
              : Future.value('token-user-4b');
        });
        when(() => mockService.getInitialNotification())
            .thenAnswer((_) async => leakedPayload);
        final container4 = createContainer();
        await pumpEventQueue();
        verifyNever(() => mockService.getInitialNotification());

        container4.read(testUserIdProvider.notifier).userId = 'user-4b';
        container4.read(currentUserIdProvider);
        await pumpEventQueue();

        tokenHoldCompleter.complete('stale-token-4a');
        await pumpEventQueue();

        final switch4BState = container4.read(notificationProvider);
        check(switch4BState).isA<NotificationStateData>();
        if (switch4BState case final NotificationStateData dataState) {
          check(dataState.initialPayload).isNull();
          check(dataState.fcmToken).equals('token-user-4b');
        }
      });
    });

    group('スケジュール通知メソッド', () {
      test('scheduleTestNotification / cancelNotification / getPendingNotifications がサービスに委譲されること', () async {
        const pendingList = [
          PendingNotificationRequest(1, '予約タイトル', '予約本文', '{"path":"/memos"}'),
        ];
        when(() => mockService.getPendingNotifications())
            .thenAnswer((_) async => pendingList);

        final container = createContainer();
        await pumpEventQueue();

        final notifier = container.read(notificationProvider.notifier);
        final scheduledAt = DateTime(2026, 12, 1, 9);
        const payload = NotificationPayload(
          path: '/memos',
          title: 'テスト予約',
          body: '10秒後通知',
        );

        final scheduled = await notifier.scheduleTestNotification(
          payload,
          scheduledAt: scheduledAt,
          id: 42,
        );
        check(scheduled).isTrue();
        verify(
          () => mockService.scheduleNotification(
            id: 42,
            payload: payload,
            scheduledAt: scheduledAt,
          ),
        ).called(1);

        final pending = await notifier.getPendingNotifications();
        check(pending).deepEquals(pendingList);

        final cancelled = await notifier.cancelNotification(42);
        check(cancelled).isTrue();
        verify(() => mockService.cancelNotification(42)).called(1);

        when(() => mockService.cancelNotification(99))
            .thenAnswer((_) async => false);
        check(await notifier.cancelNotification(99)).isFalse();
      });
    });
  });
}
