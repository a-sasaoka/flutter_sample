import 'dart:async';

import 'package:flutter_local_notifications/flutter_local_notifications.dart'
    show PendingNotificationRequest;
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service_provider.dart';
import 'package:flutter_sample/src/features/notification/data/timezone_initializer.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_id_helper.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'memo_reminder_coordinator.g.dart';

typedef _DesiredReminder = ({
  int id,
  MemoModel memo,
  DateTime reminderAt,
  String title,
  String body,
  String path,
  String scheduledAtIso,
});

typedef _PendingCancel = ({
  int id,
  String userId,
  int generation,
  String memoId,
  DateTime reminderAt,
});

/// 🔔 ログイン中ユーザーのメモ（未来の reminderAt）と OS 側の予約ローカル通知を同期するコーディネーター
@Riverpod(keepAlive: true)
class MemoReminderCoordinator extends _$MemoReminderCoordinator {
  static const int _maxSyncRetries = 3;

  int _syncGeneration = 0;
  int _memoListRevision = 0;
  String? _lastUserId;
  bool _lastIsAuthenticated = false;
  bool _awaitingCleanup = false;
  String? _subscribedUserId;
  List<MemoModel>? _latestMemos;
  StreamSubscription<List<MemoModel>>? _memoSubscription;
  Future<void> _syncQueue = Future<void>.value();
  Timer? _retryTimer;
  int _retryAttempt = 0;
  final Map<int, _PendingCancel> _pendingLeakedCancels =
      <int, _PendingCancel>{};
  Timer? _leakedCancelTimer;
  int _leakedCancelAttempt = 0;

  void _cancelRetryTimer() {
    _retryTimer?.cancel();
    _retryTimer = null;
  }

  void _cancelLeakedCancelTimer() {
    _leakedCancelTimer?.cancel();
    _leakedCancelTimer = null;
  }

  void _resetSyncRetryState() {
    _cancelRetryTimer();
    _retryAttempt = 0;
  }

  void _scheduleSyncRetry(
    String userId,
    int expectedGeneration,
    int expectedRevision,
    List<MemoModel> memos,
  ) {
    if (!_canRunForUser(
      userId,
      expectedGeneration,
      expectedRevision: expectedRevision,
    )) {
      return;
    }
    if (_retryAttempt >= _maxSyncRetries) {
      ref.read(loggerProvider).warning('メモリマインダー同期のリトライ上限に達しました');
      return;
    }
    _retryAttempt++;
    _cancelRetryTimer();
    final delay = ref.read(notificationRetryDelayProvider);
    _retryTimer = Timer(delay, () {
      if (!_canRunForUser(
        userId,
        expectedGeneration,
        expectedRevision: expectedRevision,
      )) {
        return;
      }
      _enqueueUserSync(userId, expectedGeneration, expectedRevision, memos);
    });
  }

  void _enqueueUserSync(
    String userId,
    int expectedGeneration,
    int expectedRevision,
    List<MemoModel> memos,
  ) {
    unawaited(
      _enqueueSync(() async {
        if (!_canRunForUser(
          userId,
          expectedGeneration,
          expectedRevision: expectedRevision,
        )) {
          return;
        }
        await _syncReminders(
          userId,
          expectedGeneration,
          expectedRevision,
          memos,
        );
      }),
    );
  }

  bool _isReminderStillRequired(
    List<MemoModel> memos,
    String memoId,
    DateTime reminderAt,
  ) {
    return memos.any(
      (memo) =>
          memo.id == memoId &&
          !memo.isDeleted &&
          memo.reminderAt?.isAtSameMomentAs(reminderAt) == true,
    );
  }

  Future<void> _cancelLeakedNotification(
    PushNotificationService service,
    _PendingCancel pending,
  ) async {
    final cancelled = await service.cancelNotification(pending.id);
    if (cancelled || !ref.mounted) {
      return;
    }
    _pendingLeakedCancels[pending.id] = pending;
    _scheduleLeakedCancelRetry();
  }

  void _scheduleLeakedCancelRetry() {
    if (_leakedCancelAttempt >= _maxSyncRetries) {
      ref.read(loggerProvider).warning('前ユーザー通知の取り消しリトライ上限に達しました');
      _pendingLeakedCancels.clear();
      _leakedCancelAttempt = 0;
      _triggerResyncIfSubscribed();
      return;
    }
    _leakedCancelAttempt++;
    _cancelLeakedCancelTimer();
    final delay = ref.read(notificationRetryDelayProvider);
    _leakedCancelTimer = Timer(delay, () {
      _leakedCancelTimer = null;
      if (ref.mounted) {
        unawaited(_enqueueSync(_retryLeakedCancellations));
      }
    });
  }

  Future<void> _retryLeakedCancellations() async {
    if (ref.mounted && _pendingLeakedCancels.isNotEmpty) {
      final service = ref.read(pushNotificationServiceProvider);
      final targets = _pendingLeakedCancels.values.toList();
      for (final pending in targets) {
        if (ref.mounted) {
          final latestMemos = _latestMemos;
          if (_canRunForUser(pending.userId, pending.generation) &&
              latestMemos != null &&
              _isReminderStillRequired(
                latestMemos,
                pending.memoId,
                pending.reminderAt,
              )) {
            _pendingLeakedCancels.remove(pending.id);
            continue;
          }
          final cancelled = await service.cancelNotification(pending.id);
          if (cancelled) {
            _pendingLeakedCancels.remove(pending.id);
          }
        }
      }
      if (ref.mounted) {
        if (_pendingLeakedCancels.isEmpty) {
          _leakedCancelAttempt = 0;
          _triggerResyncIfSubscribed();
        } else {
          _scheduleLeakedCancelRetry();
        }
      }
    }
  }

  void _triggerResyncIfSubscribed() {
    final userId = _subscribedUserId;
    final memos = _latestMemos;
    if (userId != null &&
        memos != null &&
        _canRunForUser(userId, _syncGeneration)) {
      _enqueueUserSync(userId, _syncGeneration, _memoListRevision, memos);
    }
  }

  Future<void> _enqueueSync(Future<void> Function() action) {
    final nextTask = _syncQueue
        .then((_) async {
          await action();
        })
        .catchError((Object e, StackTrace st) {
          if (ref.mounted) {
            ref
                .read(loggerProvider)
                .handle(e, st, 'メモリマインダー同期中に予期せぬエラーが発生しました');
          }
        });
    _syncQueue = nextTask;
    return nextTask;
  }

  @override
  void build() {
    ref.onDispose(() {
      _cancelRetryTimer();
      _cancelLeakedCancelTimer();
      _pendingLeakedCancels.clear();
      unawaited(_memoSubscription?.cancel());
      _memoSubscription = null;
      _subscribedUserId = null;
      _latestMemos = null;
    });
    // デフォルトのリトライ遅延プロバイダー参照を維持し、失敗時は同じ経路で待機する
    ref.read(notificationRetryDelayProvider);

    _lastUserId = ref.read(currentUserIdProvider);
    _lastIsAuthenticated = ref.read(isAuthenticatedProvider);

    if (_lastIsAuthenticated && _lastUserId != null) {
      _subscribeToUserMemos(_lastUserId!);
    }

    ref
      ..listen<String?>(currentUserIdProvider, (_, _) => _handleAuthChange())
      ..listen<bool>(isAuthenticatedProvider, (_, _) => _handleAuthChange())
      ..listen<int>(
        notificationCleanupEpochProvider,
        (_, _) => _handleCleanupCompleted(),
      );
  }

  void _handleAuthChange() {
    final nextUserId = ref.read(currentUserIdProvider);
    final nextAuth = ref.read(isAuthenticatedProvider);
    if (_lastUserId == nextUserId && _lastIsAuthenticated == nextAuth) {
      return;
    }

    final prevUserId = _lastUserId;
    final prevAuth = _lastIsAuthenticated;
    _lastUserId = nextUserId;
    _lastIsAuthenticated = nextAuth;

    final isSignOut = !nextAuth || (prevUserId != null && nextUserId == null);
    final isUserSwitch =
        prevUserId != null && nextUserId != null && prevUserId != nextUserId;
    final needsCleanupWait =
        isSignOut || isUserSwitch || (prevAuth && !nextAuth);

    if (needsCleanupWait) {
      // ログアウトまたは別アカウント切替時は、NotificationNotifier による
      // cancelAllNotifications() の完了を待ってから新ユーザーの再予約を開始する
      _syncGeneration++;
      _resetSyncRetryState();
      unawaited(_memoSubscription?.cancel());
      _memoSubscription = null;
      _subscribedUserId = null;
      _latestMemos = null;
      _awaitingCleanup = true;
      return;
    }

    if (!_awaitingCleanup && nextAuth && nextUserId != null) {
      _subscribeToUserMemos(nextUserId);
    }
  }

  void _handleCleanupCompleted() {
    _awaitingCleanup = false;
    final currentUserId = ref.read(currentUserIdProvider);
    final isAuthenticated = ref.read(isAuthenticatedProvider);
    if (isAuthenticated && currentUserId != null) {
      _subscribeToUserMemos(currentUserId);
    }
  }

  void _subscribeToUserMemos(String userId) {
    if (_subscribedUserId == userId && _memoSubscription != null) {
      return;
    }

    unawaited(_memoSubscription?.cancel());
    _subscribedUserId = userId;
    final repository = ref.read(memoRepositoryProvider);

    // 検索・カテゴリ絞り込みに影響されない全有効メモを直接購読し、
    // フィルタ適用中も他メモのリマインダー通知が消えないよう保護する
    _memoSubscription = repository.watchAllMemos(userId).listen((memos) {
      final taskGen = _syncGeneration;
      final listRevision = ++_memoListRevision;
      _latestMemos = memos;
      _resetSyncRetryState();
      _enqueueUserSync(userId, taskGen, listRevision, memos);
    });
  }

  bool _canRunForUser(
    String userId,
    int expectedGeneration, {
    int? expectedRevision,
  }) {
    return ref.mounted &&
        expectedGeneration == _syncGeneration &&
        (expectedRevision == null || expectedRevision == _memoListRevision) &&
        !_awaitingCleanup &&
        ref.read(isAuthenticatedProvider) &&
        ref.read(currentUserIdProvider) == userId;
  }

  Future<void> _syncReminders(
    String userId,
    int expectedGeneration,
    int expectedRevision,
    List<MemoModel> memos,
  ) async {
    if (_pendingLeakedCancels.isNotEmpty) {
      return;
    }
    final clock = ref.read(clockProvider);
    final service = ref.read(pushNotificationServiceProvider);
    final timezoneInitializer = ref.read(timezoneInitializerProvider);
    final now = clock();

    final desiredById = <int, _DesiredReminder>{};
    for (final memo in memos) {
      final reminderAt = memo.reminderAt;
      if (memo.isDeleted || reminderAt == null || !reminderAt.isAfter(now)) {
        continue;
      }
      final notificationId = NotificationIdHelper.memoNotificationId(memo.id);
      final title = memo.title.trim().isNotEmpty
          ? memo.title.trim()
          : service.defaultTitle;
      final path = '/memos?memoId=${Uri.encodeQueryComponent(memo.id)}';
      desiredById[notificationId] = (
        id: notificationId,
        memo: memo,
        reminderAt: reminderAt,
        title: title,
        body: memo.content,
        path: path,
        scheduledAtIso: reminderAt.toUtc().toIso8601String(),
      );
    }

    final List<PendingNotificationRequest> pendingRequests;
    try {
      pendingRequests = await service.getPendingNotifications();
    } on Object {
      _scheduleSyncRetry(userId, expectedGeneration, expectedRevision, memos);
      rethrow;
    }
    if (!_canRunForUser(userId, expectedGeneration)) {
      return;
    }

    final existingMemoPendingById =
        <
          int,
          ({
            int id,
            String? title,
            String? body,
            String memoId,
            String? path,
            String? scheduledAt,
          })
        >{};

    for (final request in pendingRequests) {
      final details = NotificationIdHelper.extractMemoReminderDetails(
        request.payload,
      );
      if (details != null) {
        existingMemoPendingById[request.id] = (
          id: request.id,
          title: request.title,
          body: request.body,
          memoId: details.memoId,
          path: details.path,
          scheduledAt: details.scheduledAt,
        );
      }
    }

    var hasOperationFailure = false;

    // 1. 削除・リマインダー解除・過去化したメモ由来通知をキャンセル
    for (final existing in existingMemoPendingById.values) {
      if (!_canRunForUser(
        userId,
        expectedGeneration,
        expectedRevision: expectedRevision,
      )) {
        return;
      }
      if (!desiredById.containsKey(existing.id)) {
        final cancelled = await service.cancelNotification(existing.id);
        if (!cancelled) {
          hasOperationFailure = true;
        }
      }
    }

    // 2. 新規追加・日時変更・再ログインで未登録の未来リマインダーを予約
    var isTimezoneReady = false;
    for (final desired in desiredById.values) {
      if (!_canRunForUser(
        userId,
        expectedGeneration,
        expectedRevision: expectedRevision,
      )) {
        return;
      }
      final existing = existingMemoPendingById[desired.id];
      final isAlreadySynced =
          existing != null &&
          existing.memoId == desired.memo.id &&
          existing.title == desired.title &&
          existing.body == desired.body &&
          existing.path == desired.path &&
          existing.scheduledAt == desired.scheduledAtIso;
      if (isAlreadySynced) {
        continue;
      }

      if (!isTimezoneReady) {
        await timezoneInitializer.initialize();
        isTimezoneReady = true;
        if (!_canRunForUser(
          userId,
          expectedGeneration,
          expectedRevision: expectedRevision,
        )) {
          return;
        }
      }

      final scheduled = await service.scheduleNotification(
        id: desired.id,
        payload: NotificationPayload(
          path: desired.path,
          title: desired.title,
          body: desired.body,
          data: {
            NotificationIdHelper.typeKey: NotificationIdHelper.memoReminderType,
            NotificationIdHelper.memoIdKey: desired.memo.id,
            NotificationIdHelper.scheduledAtKey: desired.scheduledAtIso,
          },
        ),
        scheduledAt: desired.reminderAt,
      );
      final pendingCancel = (
        id: desired.id,
        userId: userId,
        generation: expectedGeneration,
        memoId: desired.memo.id,
        reminderAt: desired.reminderAt,
      );
      if (!_canRunForUser(userId, expectedGeneration)) {
        if (scheduled) {
          await _cancelLeakedNotification(service, pendingCancel);
        }
        return;
      }
      final latestMemos = _latestMemos;
      if (scheduled &&
          expectedRevision != _memoListRevision &&
          latestMemos != null) {
        final stillRequired = _isReminderStillRequired(
          latestMemos,
          desired.memo.id,
          desired.reminderAt,
        );
        if (!stillRequired) {
          await _cancelLeakedNotification(service, pendingCancel);
          return;
        }
      }
      if (!scheduled) {
        if (desired.reminderAt.isAfter(clock())) {
          hasOperationFailure = true;
        } else {
          // 待機中に新リマインダー日時が過去化したため、旧未来予約を確実に解除する
          // （一覧の版が変わっていれば新しい同期タスクの判断に委ねる）
          if (!_canRunForUser(
            userId,
            expectedGeneration,
            expectedRevision: expectedRevision,
          )) {
            return;
          }
          final cancelled = await service.cancelNotification(desired.id);
          if (!cancelled) {
            hasOperationFailure = true;
          }
        }
      }
    }

    if (hasOperationFailure) {
      _scheduleSyncRetry(userId, expectedGeneration, expectedRevision, memos);
    } else {
      _resetSyncRetryState();
    }
  }
}
