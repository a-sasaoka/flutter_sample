import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service_provider.dart';
import 'package:flutter_sample/src/features/notification/data/timezone_initializer.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'notification_notifier.g.dart';

/// 🔔 サインアウト・アカウント切替時の通知一括消去完了を通知するエポック管理
@Riverpod(keepAlive: true)
class NotificationCleanupEpoch extends _$NotificationCleanupEpoch {
  @override
  int build() => 0;

  /// 一括消去の完了を通知して世代を進める
  void markCompleted() {
    state++;
  }
}

/// 🔔 通知クリーンアップ・リマインダー再同期失敗時のリトライ待機時間
@Riverpod(keepAlive: true)
Duration notificationRetryDelay(Ref ref) {
  return const Duration(seconds: 2);
}

/// 🔔 通知の状態とアクションを管理する Notifier
@Riverpod(keepAlive: true)
class NotificationNotifier extends _$NotificationNotifier {
  static const int _maxCleanupRetries = 3;

  NotificationPayload? _pendingPayload;
  NotificationPayload? _pendingInitialPayload;
  Future<NotificationPayload?>? _initialNotificationFuture;
  int _initialPayloadEpoch = 0;
  int _permissionRevision = 0;
  AuthorizationStatus? _latestPermissionStatus;
  Future<void> _cleanupQueue = Future<void>.value();
  int _pendingCleanupCount = 0;
  bool _hasPendingSignOutCleanup = false;
  bool _hasUnfinishedCleanup = false;
  Timer? _cleanupRetryTimer;
  int _initGeneration = 0;
  Future<void>? _serviceInitFuture;
  StreamSubscription<String>? _tokenRefreshSubscription;
  String? _latestRefreshedToken;

  void _cancelCleanupRetryTimer() {
    _cleanupRetryTimer?.cancel();
    _cleanupRetryTimer = null;
  }

  @override
  NotificationState build() {
    ref.onDispose(() {
      _cancelCleanupRetryTimer();
      unawaited(_tokenRefreshSubscription?.cancel());
    });
    // テスト環境でのオーバーライドを反映できるよう初期化時に遅延設定を参照する
    ref.read(notificationRetryDelayProvider);
    _initGeneration = 0;

    // 認証状態の変化（ログアウトや別アカウントへの切り替え）を監視し、
    // FCMトークンの破棄、通知バナーの消去、および再ログイン時のトークン再取得を行う
    ref
      ..listen<String?>(currentUserIdProvider, (previous, next) {
        if (previous != next) {
          _initGeneration++;
          unawaited(_handleUserChanged(previous, next));
        }
      })
      ..listen<bool>(isAuthenticatedProvider, (previous, next) {
        if (previous != next) {
          _initGeneration++;
          if (!next) {
            unawaited(_handleSignOut());
          } else if (ref.read(currentUserIdProvider) == null) {
            // 自前認証ログイン（currentUserIdProvider は null だが
            // isAuthenticated が true に遷移）
            unawaited(_resumeCleanupOrInit(null));
          }
        }
      });

    unawaited(_init());
    return const NotificationState.loading();
  }

  Future<NotificationPayload?> _fetchInitialNotificationOnce(
    PushNotificationService service,
  ) async {
    final captureEpoch = _initialPayloadEpoch;
    final payload = await service.getInitialNotification();
    if (ref.mounted && captureEpoch == _initialPayloadEpoch) {
      _pendingInitialPayload ??= payload;
    }
    return _pendingInitialPayload;
  }

  bool _canApplyAuthResult(
    int expectedGen,
    String? expectedUserId,
    bool expectedAuth,
  ) {
    return ref.mounted &&
        expectedGen == _initGeneration &&
        ref.read(currentUserIdProvider) == expectedUserId &&
        ref.read(isAuthenticatedProvider) == expectedAuth;
  }

  Future<void> _init() async {
    final talker = ref.read(loggerProvider);
    final expectedGen = _initGeneration;
    final expectedUserId = ref.read(currentUserIdProvider);
    final expectedAuth = ref.read(isAuthenticatedProvider);
    try {
      final service = ref.read(pushNotificationServiceProvider);
      final timezoneInitializer = ref.read(timezoneInitializerProvider);

      // 通知サービスとタイムゾーンの初期化は初回のみ実行し、
      // 並行して _init() が呼ばれた場合も同一の Future を共有して二重実行を防止する
      _serviceInitFuture ??= () async {
        await timezoneInitializer.initialize();
        await service.initialize();
      }();
      await _serviceInitFuture;

      // トークン更新ストリームの購読（初回のみ登録して再利用）
      _tokenRefreshSubscription ??= service.onTokenRefresh.listen((newToken) {
        _latestRefreshedToken = newToken;
        if (!ref.mounted) return;
        if (state case final NotificationStateData dataState) {
          state = dataState.copyWith(fcmToken: newToken);
        }
      });

      final startPermissionRevision = _permissionRevision;
      final token = await service.getToken();
      await (_initialNotificationFuture ??= _fetchInitialNotificationOnce(
        service,
      ));
      final settings = await service.getNotificationSettings();

      if (!_canApplyAuthResult(expectedGen, expectedUserId, expectedAuth)) {
        return;
      }

      final pending = _pendingPayload;
      _pendingPayload = null;

      NotificationPayload? initialPayload;
      if (expectedAuth) {
        initialPayload = _pendingInitialPayload;
        _pendingInitialPayload = null;
      }

      final refreshedToken = _latestRefreshedToken;
      _latestRefreshedToken = null;

      final resolvedAuthorizationStatus =
          _permissionRevision != startPermissionRevision
          ? _latestPermissionStatus
          : settings?.authorizationStatus;

      state = NotificationState.data(
        fcmToken: refreshedToken ?? token,
        authorizationStatus: resolvedAuthorizationStatus,
        initialPayload: initialPayload,
        latestPayload: pending,
        lastReceivedPayload: pending ?? initialPayload,
      );
    } on Object catch (e, st) {
      if (!_canApplyAuthResult(expectedGen, expectedUserId, expectedAuth)) {
        return;
      }
      talker.handle(e, st, '通知の初期化処理中にエラーが発生しました');
      state = NotificationState.error(message: e.toString());
    }
  }

  /// クリーンアップ処理を直列実行し、連続切替やサインアウトの全消去がすべて成功した時点で通知する
  Future<void> _enqueueCleanup({
    required bool isSignOut,
    int retryAttempt = 0,
  }) {
    if (isSignOut && _hasPendingSignOutCleanup && retryAttempt == 0) {
      return _cleanupQueue;
    }
    if (retryAttempt == 0) {
      _cancelCleanupRetryTimer();
      _initialPayloadEpoch++;
      _pendingInitialPayload = null;
      _latestPermissionStatus = null;
    }
    _hasPendingSignOutCleanup = isSignOut;
    _pendingCleanupCount++;
    final previousQueue = _cleanupQueue;
    final nextTask = () async {
      await previousQueue;
      var cleanupSucceeded = false;
      try {
        if (!ref.mounted) return;
        final service = ref.read(pushNotificationServiceProvider);
        await service.deleteToken();
        if (!ref.mounted) return;
        cleanupSucceeded = await service.cancelAllNotifications();
        if (!ref.mounted) return;

        _pendingPayload = null;
        if (state case final NotificationStateData dataState) {
          state = dataState.copyWith(
            fcmToken: null,
            initialPayload: null,
            latestPayload: null,
            lastReceivedPayload: null,
          );
        }
      } finally {
        _pendingCleanupCount--;
        if (_pendingCleanupCount == 0) {
          _hasPendingSignOutCleanup = false;
          if (cleanupSucceeded) {
            _hasUnfinishedCleanup = false;
            if (ref.mounted) {
              ref
                  .read(notificationCleanupEpochProvider.notifier)
                  .markCompleted();
              if (retryAttempt > 0) {
                unawaited(_initIfActiveUser(ref.read(currentUserIdProvider)));
              }
            }
          } else {
            _hasUnfinishedCleanup = true;
            if (ref.mounted) {
              if (retryAttempt < _maxCleanupRetries) {
                final delay = ref.read(notificationRetryDelayProvider);
                _cleanupRetryTimer = Timer(delay, () {
                  _cleanupRetryTimer = null;
                  if (ref.mounted) {
                    unawaited(
                      _enqueueCleanup(
                        isSignOut: isSignOut,
                        retryAttempt: retryAttempt + 1,
                      ),
                    );
                  }
                });
              } else {
                ref.read(loggerProvider).warning('ローカル通知の一括消去リトライ上限に達しました');
              }
            }
          }
        }
      }
    }();
    _cleanupQueue = nextTask;
    return nextTask;
  }

  /// 進行中クリーンアップの完了後も同一ユーザーで認証中であれば通知初期化を実行する
  Future<void> _initIfActiveUser(String? expectedUserId) async {
    await _cleanupQueue;
    if (!ref.mounted ||
        _pendingCleanupCount > 0 ||
        _hasUnfinishedCleanup ||
        ref.read(currentUserIdProvider) != expectedUserId ||
        !ref.read(isAuthenticatedProvider)) {
      return;
    }
    await _init();
  }

  /// ログイン時に未完了クリーンアップが残っていれば再開し、完了後に通知初期化する
  Future<void> _resumeCleanupOrInit(String? expectedUserId) async {
    _hasPendingSignOutCleanup = false;
    if (_hasUnfinishedCleanup &&
        _pendingCleanupCount == 0 &&
        !(_cleanupRetryTimer?.isActive ?? false)) {
      await _enqueueCleanup(isSignOut: false);
    }
    await _initIfActiveUser(expectedUserId);
  }

  /// サインアウト時のクリーンアップ処理（トークン破棄・通知バナー消去・状態リセット）
  Future<void> _handleSignOut() => _enqueueCleanup(isSignOut: true);

  /// ユーザーID変更時の処理（アカウント切り替え時は破棄後に新トークン再取得）
  Future<void> _handleUserChanged(String? previous, String? next) async {
    if (next == null) {
      await _handleSignOut();
      return;
    }

    if (previous != null && previous != next) {
      // 別アカウントへの切り替え
      await _enqueueCleanup(isSignOut: false);
      await _initIfActiveUser(next);
    } else if (previous == null) {
      // ログイン時: 未完了・進行中クリーンアップ完了後にトークン再取得・初期化
      await _resumeCleanupOrInit(next);
    }
  }

  /// 初期起動時の通知ペイロードを取り出し、二重遷移を防ぐために消費（クリア）する
  NotificationPayload? consumeInitialPayload() {
    if (state case final NotificationStateData dataState) {
      final payload = dataState.initialPayload;
      if (payload != null) {
        state = dataState.copyWith(initialPayload: null);
        return payload;
      }
    }
    return null;
  }

  /// 最新のタップ通知ペイロードを取り出し、二重遷移を防ぐために消費（クリア）する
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

  void _applyPermissionSettings(
    NotificationSettings? settings,
    int expectedGen,
    String? expectedUserId,
    bool expectedAuth,
  ) {
    if (settings != null &&
        _canApplyAuthResult(expectedGen, expectedUserId, expectedAuth)) {
      _permissionRevision++;
      _latestPermissionStatus = settings.authorizationStatus;
      if (state case final NotificationStateData dataState) {
        state = dataState.copyWith(
          authorizationStatus: settings.authorizationStatus,
        );
      }
    }
  }

  /// 通知パーミッションを要求
  Future<void> requestPermission() async {
    final expectedGen = _initGeneration;
    final expectedUserId = ref.read(currentUserIdProvider);
    final expectedAuth = ref.read(isAuthenticatedProvider);
    final service = ref.read(pushNotificationServiceProvider);
    final settings = await service.requestPermission();
    _applyPermissionSettings(
      settings,
      expectedGen,
      expectedUserId,
      expectedAuth,
    );
  }

  /// OS 側の現在の通知権限状態を再取得して状態へ反映する
  Future<void> refreshPermissionStatus() async {
    final expectedGen = _initGeneration;
    final expectedUserId = ref.read(currentUserIdProvider);
    final expectedAuth = ref.read(isAuthenticatedProvider);
    if (expectedAuth && _pendingCleanupCount == 0) {
      final service = ref.read(pushNotificationServiceProvider);
      final settings = await service.getNotificationSettings();
      _applyPermissionSettings(
        settings,
        expectedGen,
        expectedUserId,
        expectedAuth,
      );
    }
  }

  /// テスト通知をローカル発火
  Future<void> sendTestNotification(NotificationPayload payload) async {
    final service = ref.read(pushNotificationServiceProvider);
    await service.showLocalNotification(payload);
  }

  /// 指定日時にテスト通知をスケジュール予約
  Future<bool> scheduleTestNotification(
    NotificationPayload payload, {
    required DateTime scheduledAt,
    int id = 1,
  }) async {
    final timezoneInitializer = ref.read(timezoneInitializerProvider);
    final service = ref.read(pushNotificationServiceProvider);
    await timezoneInitializer.initialize();
    return await service.scheduleNotification(
      id: id,
      payload: payload,
      scheduledAt: scheduledAt,
    );
  }

  /// 指定した予約通知をキャンセル（成否を返す）
  Future<bool> cancelNotification(int id) async {
    final service = ref.read(pushNotificationServiceProvider);
    return await service.cancelNotification(id);
  }

  /// 予約済み通知の一覧を取得
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    final service = ref.read(pushNotificationServiceProvider);
    return await service.getPendingNotifications();
  }

  /// 通知タップ時のディープリンク画面遷移ハンドラ
  void handleNotificationTap(NotificationPayload payload) {
    if (state case final NotificationStateData dataState) {
      state = dataState.copyWith(
        latestPayload: payload,
        lastReceivedPayload: payload,
      );
    } else {
      _pendingPayload = payload;
    }
  }
}
