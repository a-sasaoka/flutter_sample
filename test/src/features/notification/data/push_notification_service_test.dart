import 'dart:async';

import 'package:checks/checks.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class MockFirebaseMessaging extends Mock implements FirebaseMessaging;

class MockAndroidFlutterLocalNotificationsPlugin extends Mock
    implements AndroidFlutterLocalNotificationsPlugin;

class MockIOSFlutterLocalNotificationsPlugin extends Mock
    implements IOSFlutterLocalNotificationsPlugin;

class MockTalker extends Mock implements Talker;

class MockNotificationSettings extends Mock implements NotificationSettings;

class FakeFlutterLocalNotificationsPlugin extends Fake
    implements FlutterLocalNotificationsPlugin {
  bool initializeCalled = false;
  DidReceiveNotificationResponseCallback? onNotificationResponseCallback;
  AndroidFlutterLocalNotificationsPlugin? androidImplementation;
  IOSFlutterLocalNotificationsPlugin? iosImplementation;
  int showCallCount = 0;
  int? lastShowId;
  String? lastShowTitle;
  String? lastShowBody;
  String? lastShowPayload;

  @override
  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >() {
    if (T == AndroidFlutterLocalNotificationsPlugin) {
      return androidImplementation as T?;
    }
    if (T == IOSFlutterLocalNotificationsPlugin) {
      return iosImplementation as T?;
    }
    return null;
  }

  bool throwOnInitialize = false;

  @override
  Future<bool?> initialize({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async {
    if (throwOnInitialize) {
      throw Exception('Local notification init failed');
    }
    initializeCalled = true;
    onNotificationResponseCallback = onDidReceiveNotificationResponse;
    return true;
  }

  NotificationAppLaunchDetails? launchDetails;
  bool throwOnGetLaunchDetails = false;

  @override
  Future<NotificationAppLaunchDetails?>
  getNotificationAppLaunchDetails() async {
    if (throwOnGetLaunchDetails) {
      throw Exception('Launch details error');
    }
    return launchDetails;
  }

  final shownNotificationIds = <int>[];

  @override
  Future<void> show({
    required int id,
    String? title,
    String? body,
    NotificationDetails? notificationDetails,
    String? payload,
  }) async {
    showCallCount++;
    lastShowId = id;
    lastShowTitle = title;
    lastShowBody = body;
    lastShowPayload = payload;
    shownNotificationIds.add(id);
  }

  int cancelAllCallCount = 0;
  bool throwOnCancelAll = false;

  @override
  Future<void> cancelAll() async {
    if (throwOnCancelAll) {
      throw Exception('Cancel all error');
    }
    cancelAllCallCount++;
  }

  int zonedScheduleCallCount = 0;
  int? lastScheduledId;
  String? lastScheduledTitle;
  String? lastScheduledBody;
  tz.TZDateTime? lastScheduledDate;
  AndroidScheduleMode? lastAndroidScheduleMode;
  String? lastScheduledPayload;
  bool throwOnZonedSchedule = false;

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    if (throwOnZonedSchedule) {
      throw Exception('Schedule error');
    }
    zonedScheduleCallCount++;
    lastScheduledId = id;
    lastScheduledTitle = title;
    lastScheduledBody = body;
    lastScheduledDate = scheduledDate;
    lastAndroidScheduleMode = androidScheduleMode;
    lastScheduledPayload = payload;
  }

  final cancelledIds = <int>[];
  bool throwOnCancel = false;

  @override
  Future<void> cancel({required int id, String? tag}) async {
    if (throwOnCancel) {
      throw Exception('Cancel error');
    }
    cancelledIds.add(id);
  }

  List<PendingNotificationRequest> pendingRequests = [];
  bool throwOnPendingRequests = false;

  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async {
    if (throwOnPendingRequests) {
      throw Exception('Pending requests error');
    }
    return pendingRequests;
  }
}

class FakeAndroidNotificationChannel extends Fake
    implements AndroidNotificationChannel;

void main() {
  late MockFirebaseMessaging mockMessaging;
  late FakeFlutterLocalNotificationsPlugin fakeLocalNotifications;
  late MockAndroidFlutterLocalNotificationsPlugin mockAndroidPlugin;
  late MockIOSFlutterLocalNotificationsPlugin mockIOSPlugin;
  late MockTalker mockTalker;
  late PushNotificationService service;
  final fixedNow = DateTime(2026, 11, 29, 10);

  const dummySettings = NotificationSettings(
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
    providesAppNotificationSettings: AppleNotificationSetting.notSupported,
  );

  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Tokyo'));
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel('plugins.flutter.io/firebase_messaging'),
          (call) async => null,
        );
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel(
            'plugins.flutter.io/firebase_messaging_background',
          ),
          (call) async => null,
        );
    registerFallbackValue(FakeAndroidNotificationChannel());
    registerFallbackValue(StackTrace.current);
    registerFallbackValue(Exception('fallback'));
  });

  setUp(() {
    mockMessaging = MockFirebaseMessaging();
    mockAndroidPlugin = MockAndroidFlutterLocalNotificationsPlugin();
    mockIOSPlugin = MockIOSFlutterLocalNotificationsPlugin();
    mockTalker = MockTalker();
    fakeLocalNotifications = FakeFlutterLocalNotificationsPlugin()
      ..androidImplementation = mockAndroidPlugin
      ..iosImplementation = mockIOSPlugin;

    when(() => mockAndroidPlugin.createNotificationChannel(any()))
        .thenAnswer((_) async {});

    when(
      () => mockIOSPlugin.requestPermissions(
        alert: any(named: 'alert'),
        badge: any(named: 'badge'),
        sound: any(named: 'sound'),
      ),
    ).thenAnswer((_) async => true);

    when(() => mockAndroidPlugin.requestNotificationsPermission())
        .thenAnswer((_) async => true);
    when(() => mockAndroidPlugin.canScheduleExactNotifications())
        .thenAnswer((_) async => false);

    when(() => mockMessaging.requestPermission())
        .thenAnswer((_) async => dummySettings);

    when(
      () => mockMessaging.setForegroundNotificationPresentationOptions(
        alert: any(named: 'alert'),
        badge: any(named: 'badge'),
        sound: any(named: 'sound'),
      ),
    ).thenAnswer((_) async {});
    when(() => mockMessaging.getInitialMessage()).thenAnswer((_) async => null);
    when(
      // NOTE: 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
      // ignore: deprecated_member_use
      () => mockMessaging.getToken(),
    ).thenAnswer((_) async => 'sample_fcm_token');
    when(
      // NOTE: 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
      // ignore: deprecated_member_use
      () => mockMessaging.onTokenRefresh,
    ).thenAnswer((_) => const Stream.empty());

    service = PushNotificationService(
      messaging: mockMessaging,
      localNotifications: fakeLocalNotifications,
      talker: mockTalker,
      channelName: 'Test Channel',
      channelDescription: 'Test Description',
      defaultTitle: 'Test Title',
      clock: () => fixedNow,
    );
  });

  group('PushNotificationService', () {
    test('初期化時にAndroidチャンネル登録とプラグイン初期化が実行されること', () async {
      await service.initialize();

      verify(() => mockAndroidPlugin.createNotificationChannel(any()))
          .called(1);

      verify(() => mockMessaging.setForegroundNotificationPresentationOptions())
          .called(1);

      check(fakeLocalNotifications.initializeCalled).isTrue();
    });

    test(
      '初期化時にローカル通知の初期化が例外で失敗した場合、エラーログをhandleしフォアグラウンド表示設定をスキップすること',
      () async {
        fakeLocalNotifications.throwOnInitialize = true;

        await service.initialize();

        verify(
          () => mockTalker.handle(
            any<Object>(),
            any<StackTrace>(),
            any<String>(),
          ),
        ).called(1);

        // フォアグラウンド表示オプションが無効化（スキップ）されていること
        verifyNever(
          () => mockMessaging.setForegroundNotificationPresentationOptions(),
        );
      },
    );

    test('getInitialNotification でFirebaseの初期通知が取得できること', () async {
      const message = RemoteMessage(
        messageId: 'initial_123',
        data: {'path': '/memos'},
        notification: RemoteNotification(
          title: 'Initial Title',
          body: 'Initial Body',
        ),
      );

      when(() => mockMessaging.getInitialMessage())
          .thenAnswer((_) async => message);

      final payload = await service.getInitialNotification();

      check(payload).isNotNull();
      check(payload?.path).equals('/memos');
      check(payload?.title).equals('Initial Title');
      check(payload?.body).equals('Initial Body');
    });

    test('getInitialNotification でローカル通知の起動情報が取得できること', () async {
      fakeLocalNotifications.launchDetails = const NotificationAppLaunchDetails(
        true,
        notificationResponse: NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotificationAction,
          payload: '{"path":"/chat","title":"Chat","body":"Hello"}',
        ),
      );

      final payload = await service.getInitialNotification();

      check(payload).isNotNull();
      check(payload?.path).equals('/chat');
      check(payload?.title).equals('Chat');
      check(payload?.body).equals('Hello');
    });

    test('getInitialNotification でローカル通知の起動情報がプレーンパス文字列でも取得できること', () async {
      fakeLocalNotifications.launchDetails = const NotificationAppLaunchDetails(
        true,
        notificationResponse: NotificationResponse(
          notificationResponseType:
              NotificationResponseType.selectedNotificationAction,
          payload: '/settings/profile',
        ),
      );

      final payload = await service.getInitialNotification();

      check(payload).isNotNull();
      check(payload?.path).equals('/settings/profile');
    });

    test('getInitialNotification で初期通知がない場合 null を返すこと', () async {
      final payload = await service.getInitialNotification();
      check(payload).isNull();
    });

    test('getInitialNotification で例外発生時に安全に null を返すこと', () async {
      when(() => mockMessaging.getInitialMessage())
          .thenThrow(Exception('Firebase error'));
      fakeLocalNotifications.throwOnGetLaunchDetails = true;

      final payload = await service.getInitialNotification();
      check(payload).isNull();
    });

    test('ローカル通知タップ時に onNotificationTap が呼ばれること', () async {
      NotificationPayload? tappedPayload;
      final serviceWithCallback = PushNotificationService(
        messaging: mockMessaging,
        localNotifications: fakeLocalNotifications,
        talker: mockTalker,
        channelName: 'Test Channel',
        channelDescription: 'Test Description',
        defaultTitle: 'Test Title',
        onNotificationTap: (payload) {
          tappedPayload = payload;
        },
      );

      await serviceWithCallback.initialize();

      // コールバックを発火
      const response = NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotification,
        payload: '{"path":"/chat","title":"Hello"}',
      );
      fakeLocalNotifications.onNotificationResponseCallback?.call(response);

      check(tappedPayload).isNotNull();
      check(tappedPayload?.path).equals('/chat');
      check(tappedPayload?.title).equals('Hello');
    });

    test('ローカル通知タップ時にプレーンなパス文字列でも onNotificationTap が呼ばれること', () async {
      NotificationPayload? tappedPayload;
      final serviceWithCallback = PushNotificationService(
        messaging: mockMessaging,
        localNotifications: fakeLocalNotifications,
        talker: mockTalker,
        channelName: 'Test Channel',
        channelDescription: 'Test Description',
        defaultTitle: 'Test Title',
        onNotificationTap: (payload) {
          tappedPayload = payload;
        },
      );

      await serviceWithCallback.initialize();

      const response = NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotification,
        payload: '/memos',
      );
      fakeLocalNotifications.onNotificationResponseCallback?.call(response);

      check(tappedPayload).isNotNull();
      check(tappedPayload?.path).equals('/memos');
    });

    test('ローカル通知タップ時のJSONが不正な場合エラーログがhandleされること', () async {
      await service.initialize();

      const invalidResponse = NotificationResponse(
        notificationResponseType: NotificationResponseType.selectedNotification,
        payload: '{invalid-json',
      );
      fakeLocalNotifications.onNotificationResponseCallback?.call(
        invalidResponse,
      );

      verify(
        () =>
            mockTalker.handle(any<Object>(), any<StackTrace>(), any<String>()),
      ).called(1);
    });

    test('requestPermission でAndroidおよびiOSプラグインの権限要求が実行されステータスを返すこと', () async {
      final mockSettings = MockNotificationSettings();
      when(() => mockSettings.authorizationStatus)
          .thenReturn(AuthorizationStatus.authorized);
      when(() => mockMessaging.requestPermission())
          .thenAnswer((_) async => mockSettings);

      final result = await service.requestPermission();
      check(result).isNotNull();
      check(result?.authorizationStatus).equals(AuthorizationStatus.authorized);

      verify(
        () => mockIOSPlugin.requestPermissions(
          alert: true,
          badge: true,
          sound: true,
        ),
      ).called(1);
      verify(() => mockAndroidPlugin.requestNotificationsPermission())
          .called(1);
    });

    test(
      'messaging が null かつローカル権限が許可された場合 authorized な settings を返すこと',
      () async {
        final serviceWithoutMessaging = PushNotificationService(
          localNotifications: fakeLocalNotifications,
          messaging: null,
          talker: mockTalker,
          channelName: 'Test Channel',
          channelDescription: 'Test Description',
          defaultTitle: 'Test Title',
        );

        final result = await serviceWithoutMessaging.requestPermission();
        check(result).isNotNull();
        check(result?.authorizationStatus)
            .equals(AuthorizationStatus.authorized);
      },
    );

    test('messaging が null かつローカル権限が拒否された場合 denied な settings を返すこと', () async {
      when(
        () => mockIOSPlugin.requestPermissions(
          alert: any(named: 'alert'),
          badge: any(named: 'badge'),
          sound: any(named: 'sound'),
        ),
      ).thenAnswer((_) async => false);
      when(() => mockAndroidPlugin.requestNotificationsPermission())
          .thenAnswer((_) async => false);

      final serviceWithoutMessaging = PushNotificationService(
        localNotifications: fakeLocalNotifications,
        messaging: null,
        talker: mockTalker,
        channelName: 'Test Channel',
        channelDescription: 'Test Description',
        defaultTitle: 'Test Title',
      );

      final result = await serviceWithoutMessaging.requestPermission();
      check(result).isNotNull();
      check(result?.authorizationStatus).equals(AuthorizationStatus.denied);
    });

    test('messaging が null かつローカル権限結果が null の場合 null を返すこと', () async {
      when(
        () => mockIOSPlugin.requestPermissions(
          alert: any(named: 'alert'),
          badge: any(named: 'badge'),
          sound: any(named: 'sound'),
        ),
      ).thenAnswer((_) async => null);
      when(() => mockAndroidPlugin.requestNotificationsPermission())
          .thenAnswer((_) async => null);

      final serviceWithoutMessaging = PushNotificationService(
        localNotifications: fakeLocalNotifications,
        messaging: null,
        talker: mockTalker,
        channelName: 'Test Channel',
        channelDescription: 'Test Description',
        defaultTitle: 'Test Title',
      );

      final result = await serviceWithoutMessaging.requestPermission();
      check(result).isNull();
    });

    test('ローカル権限リクエスト時に例外が発生した場合エラーログをhandleすること', () async {
      when(
        () => mockIOSPlugin.requestPermissions(
          alert: any(named: 'alert'),
          badge: any(named: 'badge'),
          sound: any(named: 'sound'),
        ),
      ).thenThrow(Exception('Permission error'));

      final serviceWithoutMessaging = PushNotificationService(
        localNotifications: fakeLocalNotifications,
        messaging: null,
        talker: mockTalker,
        channelName: 'Test Channel',
        channelDescription: 'Test Description',
        defaultTitle: 'Test Title',
      );

      final result = await serviceWithoutMessaging.requestPermission();
      check(result).isNull();

      verify(
        () =>
            mockTalker.handle(any<Object>(), any<StackTrace>(), any<String>()),
      ).called(1);
    });

    test('getNotificationSettings が正常にステータスを返すこと', () async {
      const dummySettings = NotificationSettings(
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
        providesAppNotificationSettings: AppleNotificationSetting.notSupported,
      );
      when(() => mockMessaging.getNotificationSettings())
          .thenAnswer((_) async => dummySettings);

      final settings = await service.getNotificationSettings();
      check(settings).isNotNull();
      check(settings?.authorizationStatus)
          .equals(AuthorizationStatus.authorized);
    });

    test('getNotificationSettings で例外発生時に null を返しエラーログをhandleすること', () async {
      when(() => mockMessaging.getNotificationSettings())
          .thenThrow(Exception('Settings error'));

      final settings = await service.getNotificationSettings();
      check(settings).isNull();
      verify(
        () =>
            mockTalker.handle(any<Object>(), any<StackTrace>(), any<String>()),
      ).called(1);
    });

    test('messaging が null の場合 getNotificationSettings は null を返すこと', () async {
      final serviceWithoutMessaging = PushNotificationService(
        messaging: null,
        localNotifications: fakeLocalNotifications,
        talker: mockTalker,
        channelName: 'Test Channel',
        channelDescription: 'Test Description',
        defaultTitle: 'Test Title',
      );

      final settings = await serviceWithoutMessaging.getNotificationSettings();
      check(settings).isNull();
    });

    test('getToken が正常に FCM トークンを返すこと', () async {
      when(
        // 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
        // ignore: deprecated_member_use
        () => mockMessaging.getToken(),
      ).thenAnswer((_) async => 'sample_fcm_token');

      final token = await service.getToken();
      check(token).equals('sample_fcm_token');
    });

    test('getToken で例外発生時に null を返しエラーログをhandleすること', () async {
      // 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
      // ignore: deprecated_member_use
      when(() => mockMessaging.getToken()).thenThrow(Exception('FCM error'));

      final token = await service.getToken();
      check(token).isNull();
      verify(
        () =>
            mockTalker.handle(any<Object>(), any<StackTrace>(), any<String>()),
      ).called(1);
    });

    test('messaging が null の場合 getToken は null を返すこと', () async {
      final serviceWithoutMessaging = PushNotificationService(
        messaging: null,
        localNotifications: fakeLocalNotifications,
        talker: mockTalker,
        channelName: 'Test Channel',
        channelDescription: 'Test Description',
        defaultTitle: 'Test Title',
      );

      final token = await serviceWithoutMessaging.getToken();
      check(token).isNull();
    });

    test('onTokenRefresh ストリームが購読できること', () async {
      final controller = StreamController<String>();
      when(
        // 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
        // ignore: deprecated_member_use
        () => mockMessaging.onTokenRefresh,
      ).thenAnswer((_) => controller.stream);

      final stream = service.onTokenRefresh;
      final tokens = <String>[];
      final subscription = stream.listen(tokens.add);

      controller.add('token_1');
      await Future<void>.delayed(Duration.zero);

      check(tokens).deepEquals(['token_1']);
      await subscription.cancel();
      await controller.close();
    });

    test('messaging が null の場合 onTokenRefresh は空ストリームを返すこと', () {
      final serviceWithoutMessaging = PushNotificationService(
        messaging: null,
        localNotifications: fakeLocalNotifications,
        talker: mockTalker,
        channelName: 'Test Channel',
        channelDescription: 'Test Description',
        defaultTitle: 'Test Title',
      );

      check(serviceWithoutMessaging.onTokenRefresh).isA<Stream<String>>();
    });

    test('showLocalNotification でローカル通知が表示されること', () async {
      const payload = NotificationPayload(
        path: '/chat',
        title: 'Chat Message',
        body: 'You got a new message',
      );

      await service.showLocalNotification(payload);

      check(fakeLocalNotifications.showCallCount).equals(1);
      check(fakeLocalNotifications.lastShowId).equals(0);
      check(fakeLocalNotifications.lastShowTitle).equals('Chat Message');
      check(fakeLocalNotifications.lastShowBody)
          .equals('You got a new message');
      check(fakeLocalNotifications.lastShowPayload)
          .isNotNull()
          .contains('"/chat"');
    });

    test(
      'handleForegroundMessage で一意な通知IDが生成され showLocalNotification が呼ばれること',
      () async {
        const message = RemoteMessage(
          messageId: 'fg_123',
          data: {'path': '/profile'},
          notification: RemoteNotification(
            title: 'Foreground Title',
            body: 'Foreground Body',
          ),
        );

        await service.handleForegroundMessage(message);

        final expectedId = 'fg_123'.hashCode.abs() % 2147483647;
        check(fakeLocalNotifications.showCallCount).equals(1);
        check(fakeLocalNotifications.lastShowId).equals(expectedId);
        check(fakeLocalNotifications.lastShowTitle).equals('Foreground Title');
        check(fakeLocalNotifications.lastShowBody).equals('Foreground Body');
      },
    );

    test('messageId が null の場合でも通知IDが生成されて表示されること', () async {
      const message = RemoteMessage(
        data: {'path': '/profile'},
        notification: RemoteNotification(
          title: 'No MessageId Title',
          body: 'No MessageId Body',
        ),
      );

      await service.handleForegroundMessage(message);

      check(fakeLocalNotifications.showCallCount).equals(1);
      check(fakeLocalNotifications.lastShowId).isNotNull();
      check(fakeLocalNotifications.lastShowTitle).equals('No MessageId Title');
    });

    test('連続して複数のフォアグラウンド通知を受信した際に異なる通知IDで表示されること', () async {
      const message1 = RemoteMessage(
        messageId: 'msg_1',
        data: {'path': '/chat/1'},
        notification: RemoteNotification(title: 'Msg 1'),
      );
      const message2 = RemoteMessage(
        messageId: 'msg_2',
        data: {'path': '/chat/2'},
        notification: RemoteNotification(title: 'Msg 2'),
      );

      await service.handleForegroundMessage(message1);
      await service.handleForegroundMessage(message2);

      check(fakeLocalNotifications.showCallCount).equals(2);
      check(fakeLocalNotifications.shownNotificationIds.length).equals(2);
      final id1 = fakeLocalNotifications.shownNotificationIds[0];
      final id2 = fakeLocalNotifications.shownNotificationIds[1];
      check(id1 != id2).isTrue();
    });

    test('messageId が null の通知を連続受信した際に異なる通知IDで表示されること', () async {
      const nullMsg1 = RemoteMessage(
        data: {'path': '/item/1'},
        notification: RemoteNotification(title: 'Null Msg 1'),
      );
      const nullMsg2 = RemoteMessage(
        data: {'path': '/item/2'},
        notification: RemoteNotification(title: 'Null Msg 2'),
      );

      await service.handleForegroundMessage(nullMsg1);
      await service.handleForegroundMessage(nullMsg2);

      check(fakeLocalNotifications.showCallCount).equals(2);
      check(fakeLocalNotifications.shownNotificationIds.length).equals(2);
      final id1 = fakeLocalNotifications.shownNotificationIds[0];
      final id2 = fakeLocalNotifications.shownNotificationIds[1];
      check(id1 != id2).isTrue();
    });

    test(
      'iOS 環境で表示可能 (notification != null) なリモート通知を受信した場合はローカル通知の表示をスキップすること',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        const message = RemoteMessage(
          messageId: 'ios_msg_1',
          data: {'path': '/chat'},
          notification: RemoteNotification(
            title: 'iOS Title',
            body: 'iOS Body',
          ),
        );

        await service.handleForegroundMessage(message);

        // ネイティブ側でバナー表示されるため、ローカル通知は呼ばれない
        check(fakeLocalNotifications.showCallCount).equals(0);
      },
    );

    test(
      'iOS 環境でもデータのみ (notification == null) のリモート通知を受信した場合はローカル通知を表示すること',
      () async {
        debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
        addTearDown(() => debugDefaultTargetPlatformOverride = null);

        const message = RemoteMessage(
          messageId: 'ios_data_msg',
          data: {'path': '/data', 'title': 'Data Title', 'body': 'Data Body'},
        );

        await service.handleForegroundMessage(message);

        // データのみの通知はネイティブバナーが出ないためローカル通知が表示される
        check(fakeLocalNotifications.showCallCount).equals(1);
        check(fakeLocalNotifications.lastShowTitle).equals('Data Title');
      },
    );

    test('handleMessageOpenedApp で onNotificationTap が呼ばれること', () {
      NotificationPayload? tappedPayload;
      final serviceWithCallback = PushNotificationService(
        messaging: mockMessaging,
        localNotifications: fakeLocalNotifications,
        talker: mockTalker,
        channelName: 'Test Channel',
        channelDescription: 'Test Description',
        defaultTitle: 'Test Title',
        onNotificationTap: (payload) {
          tappedPayload = payload;
        },
      );

      const message = RemoteMessage(
        messageId: 'bg_123',
        data: {'path': '/chat'},
        notification: RemoteNotification(title: 'BG Title', body: 'BG Body'),
      );

      serviceWithCallback.handleMessageOpenedApp(message);

      check(tappedPayload).isNotNull();
      check(tappedPayload?.path).equals('/chat');
      check(tappedPayload?.title).equals('BG Title');
      check(tappedPayload?.body).equals('BG Body');
    });

    group('deleteToken', () {
      test('FirebaseMessaging が null の場合は何もしないこと', () async {
        final noMessagingService = PushNotificationService(
          talker: mockTalker,
          channelName: 'Test Channel',
          channelDescription: 'Test Desc',
          defaultTitle: 'Test Title',
          messaging: null,
          localNotifications: fakeLocalNotifications,
        );

        await noMessagingService.deleteToken();
        // 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
        // ignore: deprecated_member_use
        verifyNever(() => mockMessaging.deleteToken());
      });

      test('正常系: messaging.deleteToken が呼ばれログが出力されること', () async {
        // 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
        // ignore: deprecated_member_use
        when(() => mockMessaging.deleteToken()).thenAnswer((_) async {});

        await service.deleteToken();

        // 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
        // ignore: deprecated_member_use
        verify(() => mockMessaging.deleteToken()).called(1);
        verify(() => mockTalker.info('🔔 FCM トークンを破棄しました')).called(1);
      });

      test('異常系: 例外発生時に talker.handle が呼ばれクラッシュしないこと', () async {
        final exception = Exception('Delete token failed');
        // 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
        // ignore: deprecated_member_use
        when(() => mockMessaging.deleteToken()).thenThrow(exception);

        await service.deleteToken();

        // 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
        // ignore: deprecated_member_use
        verify(() => mockMessaging.deleteToken()).called(1);
        verify(
          () => mockTalker.handle(
            exception,
            any<StackTrace>(),
            'FCM トークンの破棄に失敗しました',
          ),
        ).called(1);
      });
    });

    group('cancelAllNotifications', () {
      test(
        '正常系: localNotifications.cancelAll が呼ばれログが出力され true を返すこと',
        () async {
          final result = await service.cancelAllNotifications();

          check(result).isTrue();
          check(fakeLocalNotifications.cancelAllCallCount).equals(1);
          verify(() => mockTalker.info('🔔 全てのローカル通知を消去しました')).called(1);
        },
      );

      test('異常系: 例外発生時に talker.handle が呼ばれ false を返すこと', () async {
        fakeLocalNotifications.throwOnCancelAll = true;

        final result = await service.cancelAllNotifications();

        check(result).isFalse();
        verify(
          () => mockTalker.handle(
            any<Object>(),
            any<StackTrace>(),
            'ローカル通知の消去に失敗しました',
          ),
        ).called(1);
      });
    });

    group('scheduleNotification', () {
      test(
        '正常系: Exact Alarm が許可されている場合は exactAllowWhileIdle で予約されること',
        () async {
          when(() => mockAndroidPlugin.canScheduleExactNotifications())
              .thenAnswer((_) async => true);
          final scheduledAt = fixedNow.add(const Duration(minutes: 30));

          final result = await service.scheduleNotification(
            id: 1001,
            payload: const NotificationPayload(
              path: '/memos?memoId=m1',
              title: 'リマインダー',
              body: '買い物に行く',
              data: {'type': 'memo_reminder', 'memoId': 'm1'},
            ),
            scheduledAt: scheduledAt,
          );

          check(result).isTrue();
          check(fakeLocalNotifications.zonedScheduleCallCount).equals(1);
          check(fakeLocalNotifications.lastScheduledId).equals(1001);
          check(fakeLocalNotifications.lastScheduledTitle).equals('リマインダー');
          check(fakeLocalNotifications.lastScheduledBody).equals('買い物に行く');
          check(fakeLocalNotifications.lastAndroidScheduleMode)
              .equals(AndroidScheduleMode.exactAllowWhileIdle);
          check(fakeLocalNotifications.lastScheduledDate)
              .equals(tz.TZDateTime.from(scheduledAt, tz.local));
        },
      );

      test(
        'フォールバック: Exact Alarm 未許可時および権限確認失敗時は inexactAllowWhileIdle で予約されること',
        () async {
          when(
            () => mockAndroidPlugin.canScheduleExactNotifications(),
          ).thenAnswer((_) async => throw Exception('Permission check failed'));
          final scheduledAt = fixedNow.add(const Duration(hours: 1));

          final result = await service.scheduleNotification(
            id: 1002,
            payload: const NotificationPayload(path: '/memos'),
            scheduledAt: scheduledAt,
          );

          check(result).isTrue();
          check(fakeLocalNotifications.lastAndroidScheduleMode)
              .equals(AndroidScheduleMode.inexactAllowWhileIdle);
          check(fakeLocalNotifications.lastScheduledTitle).equals('Test Title');
          verify(
            () => mockTalker.handle(
              any<Object>(),
              any<StackTrace>(),
              '正確なアラーム権限の確認に失敗したため省電力モードにフォールバックします',
            ),
          ).called(1);
        },
      );

      test('過去または現在時刻が指定された場合はスキップし false を返すこと', () async {
        final pastResult = await service.scheduleNotification(
          id: 1003,
          payload: const NotificationPayload(path: '/memos'),
          scheduledAt: fixedNow.subtract(const Duration(minutes: 1)),
        );
        final equalResult = await service.scheduleNotification(
          id: 1004,
          payload: const NotificationPayload(path: '/memos'),
          scheduledAt: fixedNow,
        );

        check(pastResult).isFalse();
        check(equalResult).isFalse();
        check(fakeLocalNotifications.zonedScheduleCallCount).equals(0);
        verify(() => mockTalker.warning(any<dynamic>())).called(2);
      });

      test(
        '異常系: zonedSchedule で例外発生時に talker.handle が呼ばれ false を返すこと',
        () async {
          fakeLocalNotifications.throwOnZonedSchedule = true;

          final result = await service.scheduleNotification(
            id: 1005,
            payload: const NotificationPayload(path: '/memos'),
            scheduledAt: fixedNow.add(const Duration(minutes: 10)),
          );

          check(result).isFalse();
          verify(
            () => mockTalker.handle(
              any<Object>(),
              any<StackTrace>(),
              'ローカル通知の予約に失敗しました (id: 1005)',
            ),
          ).called(1);
        },
      );
    });

    group('cancelNotification', () {
      test('正常系: 指定IDで cancel が呼ばれ true を返すこと', () async {
        final result = await service.cancelNotification(1001);

        check(result).isTrue();
        check(fakeLocalNotifications.cancelledIds).deepEquals([1001]);
      });

      test('異常系: 例外発生時に talker.handle が呼ばれ false を返すこと', () async {
        fakeLocalNotifications.throwOnCancel = true;

        final result = await service.cancelNotification(1001);

        check(result).isFalse();
        verify(
          () => mockTalker.handle(
            any<Object>(),
            any<StackTrace>(),
            '予約通知のキャンセルに失敗しました (id: 1001)',
          ),
        ).called(1);
      });
    });

    group('getPendingNotifications', () {
      test('正常系: pendingNotificationRequests の結果を返すこと', () async {
        const expected = [
          PendingNotificationRequest(1001, 'タイトル', '本文', '{"memoId":"m1"}'),
        ];
        fakeLocalNotifications.pendingRequests = expected;

        final result = await service.getPendingNotifications();

        check(result).deepEquals(expected);
      });

      test('異常系: 例外発生時に talker.handle が呼ばれ例外が伝播されること', () async {
        fakeLocalNotifications.throwOnPendingRequests = true;

        await check(service.getPendingNotifications()).throws<Exception>();
        verify(
          () => mockTalker.handle(
            any<Object>(),
            any<StackTrace>(),
            '予約済みローカル通知の一覧取得に失敗しました',
          ),
        ).called(1);
      });
    });
  });
}
