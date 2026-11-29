import 'dart:async';
import 'dart:convert';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:timezone/timezone.dart' as tz;

/// 🔔 Push通知およびローカル通知の統合管理サービス
class PushNotificationService {
  /// コンストラクタ（DI & 多言語化対応・必須引数化）
  new({
    required this._talker,
    required this._channelName,
    required this._channelDescription,
    required this._defaultTitle,
    required this._messaging,
    required this._localNotifications,
    this.onNotificationTap,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final FirebaseMessaging? _messaging;
  final FlutterLocalNotificationsPlugin _localNotifications;
  final Talker _talker;
  final DateTime Function() _clock;
  bool _isLocalNotificationsInitialized = false;
  String _channelName;
  String _channelDescription;
  String _defaultTitle;

  /// 通知チャンネル名（多言語対応）
  String get channelName => _channelName;

  /// 通知チャンネル説明（多言語対応）
  String get channelDescription => _channelDescription;

  /// デフォルトの通知タイトル（多言語対応）
  String get defaultTitle => _defaultTitle;

  /// ロケール変更時などに通知の多言語化テキストを更新する
  void updateLocalization({
    required String channelName,
    required String channelDescription,
    required String defaultTitle,
  }) {
    _channelName = channelName;
    _channelDescription = channelDescription;
    _defaultTitle = defaultTitle;
  }

  /// 通知タップ時に呼び出されるコールバック
  final void Function(NotificationPayload payload)? onNotificationTap;

  /// 高優先度通知チャンネルID
  static const String highImportanceChannelId = 'high_importance_channel';

  /// Android 用の通知チャンネル定義を作成
  AndroidNotificationChannel get highImportanceChannel =>
      AndroidNotificationChannel(
        highImportanceChannelId,
        channelName,
        description: channelDescription,
        importance: Importance.max,
      );

  /// 通知機能の初期化（チャンネル登録、リスナー設定）
  Future<void> initialize() async {
    // 1. Android 通知チャンネルの作成 & ローカル通知プラグインの初期化
    try {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      await androidPlugin?.createNotificationChannel(highImportanceChannel);

      const initializationSettingsAndroid = AndroidInitializationSettings(
        '@drawable/ic_notification',
      );
      const initializationSettingsDarwin = DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      );
      const initializationSettings = InitializationSettings(
        android: initializationSettingsAndroid,
        iOS: initializationSettingsDarwin,
        macOS: initializationSettingsDarwin,
      );

      final initialized = await _localNotifications.initialize(
        settings: initializationSettings,
        onDidReceiveNotificationResponse: (response) {
          _talker.info('🔔 通知がタップされました (id: ${response.id})');
          final rawPayload = response.payload;
          if (rawPayload != null && rawPayload.isNotEmpty) {
            try {
              if (rawPayload.startsWith('{')) {
                final map = jsonDecode(rawPayload) as Map<String, dynamic>;
                final payload = NotificationPayload.fromMap(map);
                onNotificationTap?.call(payload);
              } else {
                final payload = NotificationPayload(path: rawPayload);
                onNotificationTap?.call(payload);
              }
            } on Object catch (e, st) {
              _talker.handle(e, st, '通知ペイロードのパースに失敗しました');
            }
          }
        },
      );
      _isLocalNotificationsInitialized = initialized ?? true;
    } on Object catch (e, st) {
      _isLocalNotificationsInitialized = false;
      _talker.handle(e, st, 'ローカル通知プラグインの初期化に失敗しました');
    }

    // 2. Firebase Messaging リスナーの設定（インスタンスが存在する場合）
    final messaging = _messaging;
    if (messaging != null) {
      if (_isLocalNotificationsInitialized) {
        // フォアグラウンドでの通知バナー表示オプション（iOS）
        // 自前で showLocalNotification によるバナー表示を行うため、二重表示を防ぐよう無効化（デフォルト: false）
        await messaging.setForegroundNotificationPresentationOptions();

        // フォアグラウンド受信リスナー（ローカル通知が初期化されている場合のみ自前バナーを表示）
        FirebaseMessaging.onMessage.listen(handleForegroundMessage);
      }

      // バックグラウンド通知タップリスナー（ローカル通知の成否にかかわらず登録）
      FirebaseMessaging.onMessageOpenedApp.listen(handleMessageOpenedApp);
    }
  }

  /// アプリ起動時（終了状態からの通知タップ起動）の初期通知ペイロードを取得
  Future<NotificationPayload?> getInitialNotification() async {
    // 1. Firebase Messaging からの起動通知をチェック
    final messaging = _messaging;
    if (messaging != null) {
      try {
        final initialMessage = await messaging.getInitialMessage();
        if (initialMessage != null) {
          _talker.info(
            '🔔 Firebase通知タップからのアプリ起動を検知: ${initialMessage.messageId}',
          );
          return NotificationPayload.fromMap(
            initialMessage.data,
            title: initialMessage.notification?.title,
            body: initialMessage.notification?.body,
          );
        }
      } on Object catch (e, st) {
        _talker.handle(e, st, 'Firebase 初期通知の取得に失敗しました');
      }
    }

    // 2. ローカル通知プラグインからの起動通知をチェック
    try {
      final launchDetails = await _localNotifications
          .getNotificationAppLaunchDetails();
      if (launchDetails != null &&
          launchDetails.didNotificationLaunchApp &&
          launchDetails.notificationResponse != null) {
        final rawPayload = launchDetails.notificationResponse!.payload;
        if (rawPayload != null && rawPayload.isNotEmpty) {
          if (rawPayload.startsWith('{')) {
            final json = jsonDecode(rawPayload) as Map<String, dynamic>;
            _talker.info('🔔 ローカル通知タップからのアプリ起動を検知');
            return NotificationPayload.fromJson(json);
          } else {
            _talker.info('🔔 ローカル通知タップからのアプリ起動を検知 (パス文字列)');
            return NotificationPayload(path: rawPayload);
          }
        }
      }
    } on Object catch (e, st) {
      _talker.handle(e, st, 'ローカル初期通知の取得に失敗しました');
    }

    return null;
  }

  /// 通知パーミッションの要求（Firebase Messaging & ローカル通知）
  Future<NotificationSettings?> requestPermission() async {
    bool? localGranted;
    try {
      final iosPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin
          >();
      final iosGranted = await iosPlugin?.requestPermissions(
        alert: true,
        badge: true,
        sound: true,
      );

      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final androidGranted = await androidPlugin
          ?.requestNotificationsPermission();

      localGranted = iosGranted ?? androidGranted;
    } on Object catch (e, st) {
      _talker.handle(e, st, 'ローカル通知権限リクエストに失敗しました');
    }

    final messaging = _messaging;
    if (messaging == null) {
      if (localGranted != null) {
        return NotificationSettings(
          alert: localGranted
              ? AppleNotificationSetting.enabled
              : AppleNotificationSetting.disabled,
          announcement: AppleNotificationSetting.notSupported,
          authorizationStatus: localGranted
              ? AuthorizationStatus.authorized
              : AuthorizationStatus.denied,
          badge: localGranted
              ? AppleNotificationSetting.enabled
              : AppleNotificationSetting.disabled,
          carPlay: AppleNotificationSetting.notSupported,
          criticalAlert: AppleNotificationSetting.notSupported,
          lockScreen: localGranted
              ? AppleNotificationSetting.enabled
              : AppleNotificationSetting.disabled,
          notificationCenter: localGranted
              ? AppleNotificationSetting.enabled
              : AppleNotificationSetting.disabled,
          showPreviews: AppleShowPreviewSetting.always,
          timeSensitive: AppleNotificationSetting.notSupported,
          sound: localGranted
              ? AppleNotificationSetting.enabled
              : AppleNotificationSetting.disabled,
          providesAppNotificationSettings:
              AppleNotificationSetting.notSupported,
        );
      }
      return null;
    }
    final settings = await messaging.requestPermission();
    _talker.info('🔔 通知権限ステータス: ${settings.authorizationStatus}');
    return settings;
  }

  /// 現在の通知権限ステータスを取得
  Future<NotificationSettings?> getNotificationSettings() async {
    final messaging = _messaging;
    if (messaging == null) return null;
    try {
      final settings = await messaging.getNotificationSettings();
      _talker.info('🔔 現在の通知権限ステータス: ${settings.authorizationStatus}');
      return settings;
    } on Object catch (e, st) {
      _talker.handle(e, st, '通知権限ステータスの取得に失敗しました');
      return null;
    }
  }

  /// FCM トークンの取得
  Future<String?> getToken() async {
    final messaging = _messaging;
    if (messaging == null) return null;
    try {
      // NOTE: firebase_messaging 17系で FID (register) へ移行推奨となったが、
      // 本アップデートでは通知・サーバー送信方式の仕様変更を行わないため従来の FCM トークンを維持
      // ignore: deprecated_member_use
      final token = await messaging.getToken();
      _talker.info('🔔 FCM トークン取得成功');
      return token;
    } on Object catch (e, st) {
      _talker.handle(e, st, 'FCM トークンの取得に失敗しました');
      return null;
    }
  }

  /// FCM トークンの破棄（ログアウト時などにサーバーとの紐付けを解除）
  Future<void> deleteToken() async {
    final messaging = _messaging;
    if (messaging == null) return;
    try {
      // NOTE: 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
      // ignore: deprecated_member_use
      await messaging.deleteToken();
      _talker.info('🔔 FCM トークンを破棄しました');
    } on Object catch (e, st) {
      _talker.handle(e, st, 'FCM トークンの破棄に失敗しました');
    }
  }

  /// 全ての表示中ローカル通知・通知バナー・スケジュール済み通知を消去
  Future<bool> cancelAllNotifications() async {
    try {
      await _localNotifications.cancelAll();
      _talker.info('🔔 全てのローカル通知を消去しました');
      return true;
    } on Object catch (e, st) {
      _talker.handle(e, st, 'ローカル通知の消去に失敗しました');
      return false;
    }
  }

  /// 指定した ID の予約済みローカル通知をキャンセル
  Future<bool> cancelNotification(int id) async {
    try {
      await _localNotifications.cancel(id: id);
      _talker.info('🔔 予約通知をキャンセルしました (id: $id)');
      return true;
    } on Object catch (e, st) {
      _talker.handle(e, st, '予約通知のキャンセルに失敗しました (id: $id)');
      return false;
    }
  }

  /// 現在 OS に登録されている予約済みローカル通知の一覧を取得
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    try {
      return await _localNotifications.pendingNotificationRequests();
    } on Object catch (e, st) {
      _talker.handle(e, st, '予約済みローカル通知の一覧取得に失敗しました');
      rethrow;
    }
  }

  /// FCM トークン更新ストリーム
  Stream<String> get onTokenRefresh =>
      // NOTE: 従来の FCM トークン方式を維持するため一時的に非推奨警告を抑止
      // ignore: deprecated_member_use
      _messaging?.onTokenRefresh ?? const Stream.empty();

  int _notificationIdCounter = 0;

  int _generateNotificationId(RemoteMessage message) {
    if (message.messageId != null) {
      return message.messageId.hashCode.abs() % 2147483647;
    }
    return _notificationIdCounter = (_notificationIdCounter + 1) % 2147483647;
  }

  /// フォアグラウンド受信時のメッセージ処理
  Future<void> handleForegroundMessage(RemoteMessage message) async {
    _talker.info('🔔 フォアグラウンド通知を受信: ${message.messageId}');
    final payload = NotificationPayload.fromMap(
      message.data,
      title: message.notification?.title,
      body: message.notification?.body,
    );

    // 🔔 iOS かつ 表示可能な通知（notification != null）の場合:
    // AppDelegate の userNotificationCenter でネイティブバナーが表示されるため、
    // 重複表示を防ぐよう Dart側でのローカル通知表示をスキップします。
    // （※データのみの通知や Android 環境では今まで通りローカル通知を表示します）
    final isIOS = defaultTargetPlatform == TargetPlatform.iOS;
    final hasDisplayableNotification = message.notification != null;
    if (isIOS && hasDisplayableNotification) {
      _talker.info('🔔 iOSネイティブ側でバナー表示されるため、ローカル通知の表示をスキップします');
      return;
    }

    final notificationId = _generateNotificationId(message);
    await showLocalNotification(payload, id: notificationId);
  }

  /// バックグラウンド通知タップ時のメッセージ処理
  void handleMessageOpenedApp(RemoteMessage message) {
    _talker.info('🔔 バックグラウンド通知がタップされました: ${message.messageId}');
    final payload = NotificationPayload.fromMap(
      message.data,
      title: message.notification?.title,
      body: message.notification?.body,
    );
    onNotificationTap?.call(payload);
  }

  NotificationDetails _buildNotificationDetails() {
    final androidDetails = AndroidNotificationDetails(
      highImportanceChannel.id,
      highImportanceChannel.name,
      channelDescription: highImportanceChannel.description,
      importance: Importance.max,
      priority: Priority.high,
      icon: '@drawable/ic_notification',
    );
    const darwinDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
      presentBanner: true,
      presentList: true,
    );
    return NotificationDetails(
      android: androidDetails,
      iOS: darwinDetails,
      macOS: darwinDetails,
    );
  }

  /// 指定した日時にローカル通知を予約（スケジュール登録）する
  Future<bool> scheduleNotification({
    required int id,
    required NotificationPayload payload,
    required DateTime scheduledAt,
  }) async {
    final now = _clock();
    if (!scheduledAt.isAfter(now)) {
      _talker.warning(
        '🔔 過去または現在時刻のため通知予約をスキップしました (id: $id, scheduledAt: $scheduledAt)',
      );
      return false;
    }

    var androidScheduleMode = AndroidScheduleMode.inexactAllowWhileIdle;
    try {
      final androidPlugin = _localNotifications
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final canScheduleExact = await androidPlugin
          ?.canScheduleExactNotifications();
      if (canScheduleExact ?? false) {
        androidScheduleMode = AndroidScheduleMode.exactAllowWhileIdle;
      }
    } on Object catch (e, st) {
      _talker.handle(e, st, '正確なアラーム権限の確認に失敗したため省電力モードにフォールバックします');
    }

    try {
      final tzScheduledDate = tz.TZDateTime.from(scheduledAt, tz.local);
      final details = _buildNotificationDetails();
      final payloadString = jsonEncode(payload.toJson());
      await _localNotifications.zonedSchedule(
        id: id,
        title: payload.title ?? defaultTitle,
        body: payload.body ?? '',
        scheduledDate: tzScheduledDate,
        notificationDetails: details,
        androidScheduleMode: androidScheduleMode,
        payload: payloadString,
      );
      _talker.info(
        '🔔 ローカル通知を予約しました '
        '(id: $id, scheduledAt: $tzScheduledDate, mode: $androidScheduleMode)',
      );
      return true;
    } on Object catch (e, st) {
      _talker.handle(e, st, 'ローカル通知の予約に失敗しました (id: $id)');
      return false;
    }
  }

  /// ローカル通知（バナー）の表示（テスト発火にも使用）
  Future<void> showLocalNotification(
    NotificationPayload payload, {
    int id = 0,
  }) async {
    final details = _buildNotificationDetails();
    final payloadString = jsonEncode(payload.toJson());
    await _localNotifications.show(
      id: id,
      title: payload.title ?? defaultTitle,
      body: payload.body ?? '',
      notificationDetails: details,
      payload: payloadString,
    );
  }
}
