import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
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

/// 🔔 通知の状態とアクションを管理する Notifier
@Riverpod(keepAlive: true)
class NotificationNotifier extends _$NotificationNotifier {
  NotificationPayload? _pendingPayload;
  Future<void> _cleanupQueue = Future<void>.value();
  int _pendingCleanupCount = 0;
  bool _hasPendingSignOutCleanup = false;
  Future<void>? _serviceInitFuture;
  StreamSubscription<String>? _tokenRefreshSubscription;
  String? _latestRefreshedToken;

  @override
  NotificationState build() {
    ref.onDispose(() {
      unawaited(_tokenRefreshSubscription?.cancel());
    });

    // 認証状態の変化（ログアウトや別アカウントへの切り替え）を監視し、
    // FCMトークンの破棄、通知バナーの消去、および再ログイン時のトークン再取得を行う
    ref
      ..listen<String?>(currentUserIdProvider, (previous, next) {
        if (previous != next) {
          unawaited(_handleUserChanged(previous, next));
        }
      })
      ..listen<bool>(isAuthenticatedProvider, (previous, next) {
        if (previous != next) {
          if (!next) {
            unawaited(_handleSignOut());
          } else if (ref.read(currentUserIdProvider) == null) {
            // 自前認証ログイン（currentUserIdProvider は null だが
            // isAuthenticated が true に遷移）
            _hasPendingSignOutCleanup = false;
            unawaited(_initIfActiveUser(null));
          }
        }
      });

    unawaited(_init());
    return const NotificationState.loading();
  }

  Future<void> _init() async {
    final talker = ref.read(loggerProvider);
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

      final token = await service.getToken();
      final settings = await service.getNotificationSettings();
      final initialPayload = await service.getInitialNotification();

      if (!ref.mounted) return;

      final pending = _pendingPayload;
      _pendingPayload = null;

      final refreshedToken = _latestRefreshedToken;
      _latestRefreshedToken = null;

      state = NotificationState.data(
        fcmToken: refreshedToken ?? token,
        authorizationStatus: settings?.authorizationStatus,
        initialPayload: initialPayload,
        latestPayload: pending,
        lastReceivedPayload: pending ?? initialPayload,
      );
    } on Object catch (e, st) {
      if (!ref.mounted) return;
      talker.handle(e, st, '通知の初期化処理中にエラーが発生しました');
      state = NotificationState.error(message: e.toString());
    }
  }

  /// クリーンアップ処理を直列実行し、連続切替やサインアウトの全消去がすべて完了した時点で通知する
  Future<void> _enqueueCleanup({required bool isSignOut}) {
    if (isSignOut && _hasPendingSignOutCleanup) {
      return _cleanupQueue;
    }
    _hasPendingSignOutCleanup = isSignOut;
    _pendingCleanupCount++;
    final previousQueue = _cleanupQueue;
    final nextTask = () async {
      await previousQueue;
      try {
        if (!ref.mounted) return;
        final service = ref.read(pushNotificationServiceProvider);
        await service.deleteToken();
        if (!ref.mounted) return;
        await service.cancelAllNotifications();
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
          if (ref.mounted) {
            ref.read(notificationCleanupEpochProvider.notifier).markCompleted();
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
        ref.read(currentUserIdProvider) != expectedUserId ||
        !ref.read(isAuthenticatedProvider)) {
      return;
    }
    await _init();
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
      // ログイン時: 進行中クリーンアップ完了後にトークン再取得・初期化
      _hasPendingSignOutCleanup = false;
      await _initIfActiveUser(next);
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

  /// 通知パーミッションを要求
  Future<void> requestPermission() async {
    final service = ref.read(pushNotificationServiceProvider);
    final settings = await service.requestPermission();
    if (settings != null) {
      if (state case final NotificationStateData dataState) {
        state = dataState.copyWith(
          authorizationStatus: settings.authorizationStatus,
        );
      }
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

  /// 指定した予約通知をキャンセル
  Future<void> cancelNotification(int id) async {
    final service = ref.read(pushNotificationServiceProvider);
    await service.cancelNotification(id);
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
