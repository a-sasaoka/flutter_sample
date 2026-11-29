import 'dart:async';
import 'dart:convert';

import 'package:checks/checks.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/notification/application/memo_reminder_coordinator.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service_provider.dart';
import 'package:flutter_sample/src/features/notification/data/timezone_initializer.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_id_helper.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MockMemoRepository extends Mock implements MemoRepository;

class MockPushNotificationService extends Mock
    implements PushNotificationService;

class MockTimezoneInitializer extends Mock implements TimezoneInitializer;

class MockTalker extends Mock implements Talker;

class _TestUserIdNotifier extends Notifier<String?> {
  @override
  String? build() => 'user-a';

  String? get userId => state;
  set userId(String? value) => state = value;
}

final _testUserIdProvider = NotifierProvider<_TestUserIdNotifier, String?>(
  _TestUserIdNotifier.new,
);

class _TestAuthNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  bool get isAuthenticated => state;
  set isAuthenticated(bool value) => state = value;
}

final _testAuthProvider = NotifierProvider<_TestAuthNotifier, bool>(
  _TestAuthNotifier.new,
);

void main() {
  late MockMemoRepository mockRepository;
  late MockPushNotificationService mockService;
  late MockTimezoneInitializer mockTimezoneInitializer;
  late MockTalker mockTalker;
  final fixedNow = DateTime(2026, 11, 29, 10);

  setUpAll(() {
    registerFallbackValue(const NotificationPayload());
    registerFallbackValue(DateTime(2026));
    registerFallbackValue(StackTrace.current);
  });

  setUp(() {
    mockRepository = MockMemoRepository();
    mockService = MockPushNotificationService();
    mockTimezoneInitializer = MockTimezoneInitializer();
    mockTalker = MockTalker();

    when(() => mockService.defaultTitle).thenReturn('新しい通知');
    when(() => mockService.getPendingNotifications())
        .thenAnswer((_) async => const []);
    when(() => mockService.cancelNotification(any())).thenAnswer((_) async {});
    when(
      () => mockService.scheduleNotification(
        id: any(named: 'id'),
        payload: any(named: 'payload'),
        scheduledAt: any(named: 'scheduledAt'),
      ),
    ).thenAnswer((_) async => true);
    when(() => mockTimezoneInitializer.initialize()).thenAnswer((_) async {});
    when(
      () =>
          mockTalker.handle(any<Object>(), any<StackTrace?>(), any<dynamic>()),
    ).thenReturn(null);
  });

  ProviderContainer createContainer({
    String? initialUserId = 'user-a',
    bool initialAuthenticated = true,
  }) {
    final container = ProviderContainer(
      overrides: [
        memoRepositoryProvider.overrideWithValue(mockRepository),
        pushNotificationServiceProvider.overrideWithValue(mockService),
        timezoneInitializerProvider.overrideWithValue(mockTimezoneInitializer),
        clockProvider.overrideWithValue(() => fixedNow),
        loggerProvider.overrideWithValue(mockTalker),
        currentUserIdProvider.overrideWith(
          (ref) => ref.watch(_testUserIdProvider),
        ),
        isAuthenticatedProvider.overrideWith(
          (ref) => ref.watch(_testAuthProvider),
        ),
      ],
    );
    addTearDown(container.dispose);

    container.read(_testUserIdProvider.notifier).userId = initialUserId;
    container.read(_testAuthProvider.notifier).isAuthenticated =
        initialAuthenticated;
    return container;
  }

  String memoPayloadJson(
    String memoId,
    DateTime reminderAt, {
    String? title,
    String? body,
  }) {
    return jsonEncode(
      NotificationPayload(
        path: '/memos?memoId=${Uri.encodeQueryComponent(memoId)}',
        title: title,
        body: body,
        data: {
          NotificationIdHelper.typeKey: NotificationIdHelper.memoReminderType,
          NotificationIdHelper.memoIdKey: memoId,
          NotificationIdHelper.scheduledAtKey: reminderAt
              .toUtc()
              .toIso8601String(),
        },
      ).toJson(),
    );
  }

  group('MemoReminderCoordinator', () {
    test('未来のリマインダーのみを予約し、過去・未設定・論理削除済み・重複一致・テスト通知を適切に扱うこと', () async {
      final controller = StreamController<List<MemoModel>>.broadcast();
      addTearDown(controller.close);
      when(() => mockRepository.watchAllMemos('user-a'))
          .thenAnswer((_) => controller.stream);

      final futureTime1 = fixedNow.add(const Duration(hours: 2));
      final futureTime2 = fixedNow.add(const Duration(days: 1));
      final pastTime = fixedNow.subtract(const Duration(minutes: 10));

      final alreadySyncedId = NotificationIdHelper.memoNotificationId(
        'm-synced',
      );
      final staleMemoId = NotificationIdHelper.memoNotificationId('m-stale');

      when(() => mockService.getPendingNotifications()).thenAnswer(
        (_) async => [
          // 既に同じ内容で予約済み（再予約スキップされる）
          PendingNotificationRequest(
            alreadySyncedId,
            '同期済みメモ',
            '本文A',
            memoPayloadJson(
              'm-synced',
              futureTime1,
              title: '同期済みメモ',
              body: '本文A',
            ),
          ),
          // 既に削除/解除されたメモ由来の通知（キャンセルされる）
          PendingNotificationRequest(
            staleMemoId,
            '古いメモ',
            '古い本文',
            memoPayloadJson(
              'm-stale',
              futureTime1,
              title: '古いメモ',
              body: '古い本文',
            ),
          ),
          // 開発者ツール等のテスト通知（絶対にキャンセルされない）
          const PendingNotificationRequest(
            1,
            'テスト通知',
            '開発者テスト',
            '{"path":"/memos","data":{"type":"test"}}',
          ),
        ],
      );

      createContainer().read(memoReminderCoordinatorProvider);

      controller.add([
        MemoModel(
          id: 'm-synced',
          userId: 'user-a',
          title: '同期済みメモ',
          content: '本文A',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureTime1,
        ),
        MemoModel(
          id: 'm-new',
          userId: 'user-a',
          title: '   ', // 空タイトルは defaultTitle にフォールバック
          content: '新規予定',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureTime2,
        ),
        MemoModel(
          id: 'm-past',
          userId: 'user-a',
          title: '過去メモ',
          content: '期限切れ',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: pastTime,
        ),
        MemoModel(
          id: 'm-deleted',
          userId: 'user-a',
          title: '削除済み',
          content: '本文',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          isDeleted: true,
          reminderAt: futureTime2,
        ),
        MemoModel(
          id: 'm-none',
          userId: 'user-a',
          title: '予定なし',
          content: '本文',
          createdAt: fixedNow,
          updatedAt: fixedNow,
        ),
      ]);

      await pumpEventQueue();

      // 古いメモ通知のみキャンセル（テスト通知 id=1 は残る）
      verify(() => mockService.cancelNotification(staleMemoId)).called(1);
      verifyNever(() => mockService.cancelNotification(1));
      verifyNever(() => mockService.cancelNotification(alreadySyncedId));

      // 新規未来リマインダーのみ予約（既同期分はスキップ）
      final newId = NotificationIdHelper.memoNotificationId('m-new');
      verify(() => mockTimezoneInitializer.initialize()).called(1);
      verify(
        () => mockService.scheduleNotification(
          id: newId,
          payload: NotificationPayload(
            path: '/memos?memoId=m-new',
            title: '新しい通知',
            body: '新規予定',
            data: {
              NotificationIdHelper.typeKey:
                  NotificationIdHelper.memoReminderType,
              NotificationIdHelper.memoIdKey: 'm-new',
              NotificationIdHelper.scheduledAtKey: futureTime2
                  .toUtc()
                  .toIso8601String(),
            },
          ),
          scheduledAt: futureTime2,
        ),
      ).called(1);
      verifyNever(
        () => mockService.scheduleNotification(
          id: alreadySyncedId,
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );
    });

    test('未ログイン起動から初回ログイン時に即座に監視・予約同期が開始されること', () async {
      final controller = StreamController<List<MemoModel>>.broadcast();
      addTearDown(controller.close);
      when(() => mockRepository.watchAllMemos('user-a'))
          .thenAnswer((_) => controller.stream);

      final container = createContainer(
        initialUserId: null,
        initialAuthenticated: false,
      )..read(memoReminderCoordinatorProvider);
      verifyNever(() => mockRepository.watchAllMemos(any()));

      // 初回ログイン
      container.read(_testUserIdProvider.notifier).userId = 'user-a';
      container.read(_testAuthProvider.notifier).isAuthenticated = true;
      container
        ..read(currentUserIdProvider)
        ..read(isAuthenticatedProvider);

      final futureTime = fixedNow.add(const Duration(hours: 3));
      controller.add([
        MemoModel(
          id: 'm-login',
          userId: 'user-a',
          title: 'ログイン後メモ',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureTime,
        ),
      ]);

      await pumpEventQueue();

      final expectedId = NotificationIdHelper.memoNotificationId('m-login');
      verify(
        () => mockService.scheduleNotification(
          id: expectedId,
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).called(1);
    });

    test('アカウント切替・ログアウト再ログイン時はクリーンアップ完了通知を待ってから再予約すること', () async {
      final userAController = StreamController<List<MemoModel>>.broadcast();
      final userBController = StreamController<List<MemoModel>>.broadcast();
      addTearDown(userAController.close);
      addTearDown(userBController.close);

      when(() => mockRepository.watchAllMemos('user-a'))
          .thenAnswer((_) => userAController.stream);
      when(() => mockRepository.watchAllMemos('user-b'))
          .thenAnswer((_) => userBController.stream);

      final container = createContainer()
        ..read(memoReminderCoordinatorProvider);

      // 1. ユーザーAからユーザーBへ直接切替
      container.read(_testUserIdProvider.notifier).userId = 'user-b';
      container.read(currentUserIdProvider);
      await pumpEventQueue();

      // クリーンアップ完了前はまだユーザーBの監視・予約を開始しない
      verifyNever(() => mockRepository.watchAllMemos('user-b'));

      // クリーンアップ完了を通知 → ユーザーBの監視と再予約が開始される
      container.read(notificationCleanupEpochProvider.notifier).markCompleted();
      final futureB = fixedNow.add(const Duration(hours: 5));
      userBController.add([
        MemoModel(
          id: 'memo-b',
          userId: 'user-b',
          title: 'Bの予定',
          content: '内容B',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureB,
        ),
      ]);
      await pumpEventQueue();

      final idB = NotificationIdHelper.memoNotificationId('memo-b');
      verify(
        () => mockService.scheduleNotification(
          id: idB,
          payload: any(named: 'payload'),
          scheduledAt: futureB,
        ),
      ).called(1);

      // 2. ユーザーBからログアウト → 完了通知 → 同一ユーザーBで再ログイン
      container.read(_testUserIdProvider.notifier).userId = null;
      container.read(_testAuthProvider.notifier).isAuthenticated = false;
      container
        ..read(currentUserIdProvider)
        ..read(isAuthenticatedProvider);
      container.read(notificationCleanupEpochProvider.notifier).markCompleted();
      await pumpEventQueue();

      clearInteractions(mockService);

      container.read(_testUserIdProvider.notifier).userId = 'user-b';
      container.read(_testAuthProvider.notifier).isAuthenticated = true;
      container
        ..read(currentUserIdProvider)
        ..read(isAuthenticatedProvider);

      // 再ログイン後、DBから未来リマインダーが再予約されること
      userBController.add([
        MemoModel(
          id: 'memo-b',
          userId: 'user-b',
          title: 'Bの予定',
          content: '内容B',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureB,
        ),
      ]);
      await pumpEventQueue();

      verify(
        () => mockService.scheduleNotification(
          id: idB,
          payload: any(named: 'payload'),
          scheduledAt: futureB,
        ),
      ).called(1);
    });

    test('非同期処理待機中にユーザー切替が起きた場合は古い予約・キャンセルを中断すること', () async {
      final controller = StreamController<List<MemoModel>>.broadcast();
      addTearDown(controller.close);
      when(() => mockRepository.watchAllMemos('user-a'))
          .thenAnswer((_) => controller.stream);
      when(() => mockRepository.watchAllMemos('user-b'))
          .thenAnswer((_) => const Stream.empty());

      final pendingCompleter = Completer<List<PendingNotificationRequest>>();
      when(() => mockService.getPendingNotifications())
          .thenAnswer((_) => pendingCompleter.future);

      final container = createContainer()
        ..read(memoReminderCoordinatorProvider);

      final futureA = fixedNow.add(const Duration(hours: 2));
      controller.add([
        MemoModel(
          id: 'memo-a',
          userId: 'user-a',
          title: 'Aの予定',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureA,
        ),
      ]);
      await pumpEventQueue();

      // getPendingNotifications 完了前に別ユーザーへ切り替え
      container.read(_testUserIdProvider.notifier).userId = 'user-b';
      container.read(currentUserIdProvider);

      pendingCompleter.complete(const []);
      await pumpEventQueue();

      // 古いユーザーAのスケジュール予約が実行されないこと
      verifyNever(
        () => mockService.scheduleNotification(
          id: any(named: 'id'),
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );
    });

    test('timezoneInitializer 待機中にユーザー切替が起きた場合もスケジュール予約を中断すること', () async {
      final controller = StreamController<List<MemoModel>>.broadcast();
      addTearDown(controller.close);
      when(() => mockRepository.watchAllMemos('user-a'))
          .thenAnswer((_) => controller.stream);
      when(() => mockRepository.watchAllMemos('user-b'))
          .thenAnswer((_) => const Stream.empty());

      final tzCompleter = Completer<void>();
      when(() => mockTimezoneInitializer.initialize())
          .thenAnswer((_) => tzCompleter.future);

      final container = createContainer()
        ..read(memoReminderCoordinatorProvider);

      controller.add([
        MemoModel(
          id: 'memo-a',
          userId: 'user-a',
          title: 'Aの予定',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: fixedNow.add(const Duration(hours: 2)),
        ),
      ]);
      await pumpEventQueue();

      container.read(_testUserIdProvider.notifier).userId = 'user-b';
      container.read(currentUserIdProvider);

      tzCompleter.complete();
      await pumpEventQueue();

      verifyNever(
        () => mockService.scheduleNotification(
          id: any(named: 'id'),
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );
    });

    test('同期中に予期せぬ例外が発生しても Talker へ記録し、後続の同期が継続できること', () async {
      final controller = StreamController<List<MemoModel>>.broadcast();
      addTearDown(controller.close);
      when(() => mockRepository.watchAllMemos('user-a'))
          .thenAnswer((_) => controller.stream);

      var callCount = 0;
      when(() => mockService.getPendingNotifications()).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          throw StateError('Unexpected notification error');
        }
        return const [];
      });

      createContainer().read(memoReminderCoordinatorProvider);

      final futureTime = fixedNow.add(const Duration(hours: 1));
      final memo = MemoModel(
        id: 'memo-err',
        userId: 'user-a',
        title: 'エラー復旧確認',
        content: '内容',
        createdAt: fixedNow,
        updatedAt: fixedNow,
        reminderAt: futureTime,
      );

      // 1回目: 例外発生
      controller.add([memo]);
      await pumpEventQueue();

      verify(
        () => mockTalker.handle(
          any<Object>(),
          any<StackTrace?>(),
          'メモリマインダー同期中に予期せぬエラーが発生しました',
        ),
      ).called(1);

      // 2回目: 直列化キューが破断せず正常に予約が実行されること
      controller.add([memo]);
      await pumpEventQueue();

      final expectedId = NotificationIdHelper.memoNotificationId('memo-err');
      verify(
        () => mockService.scheduleNotification(
          id: expectedId,
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).called(1);
    });

    test('削除済みメモやリマインダー解除後にキャンセルが行われ、復元で再予約されること', () async {
      final controller = StreamController<List<MemoModel>>.broadcast();
      addTearDown(controller.close);
      when(() => mockRepository.watchAllMemos('user-a'))
          .thenAnswer((_) => controller.stream);

      final futureTime = fixedNow.add(const Duration(hours: 4));
      final memoId = NotificationIdHelper.memoNotificationId('m-undo');
      final pendingList = <PendingNotificationRequest>[];

      when(() => mockService.getPendingNotifications())
          .thenAnswer((_) async => List.of(pendingList));
      when(
        () => mockService.scheduleNotification(
          id: any(named: 'id'),
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      ).thenAnswer((invocation) async {
        final id = invocation.namedArguments[#id] as int;
        final payload =
            invocation.namedArguments[#payload] as NotificationPayload;
        pendingList
          ..removeWhere((e) => e.id == id)
          ..add(
            PendingNotificationRequest(
              id,
              payload.title,
              payload.body,
              jsonEncode(payload.toJson()),
            ),
          );
        return true;
      });
      when(() => mockService.cancelNotification(any()))
          .thenAnswer((invocation) async {
            final id =
                invocation.namedArguments[#id] as int? ??
                invocation.positionalArguments.first as int;
            pendingList.removeWhere((e) => e.id == id);
          });

      createContainer().read(memoReminderCoordinatorProvider);

      final memo = MemoModel(
        id: 'm-undo',
        userId: 'user-a',
        title: 'Undoテスト',
        content: '本文',
        createdAt: fixedNow,
        updatedAt: fixedNow,
        reminderAt: futureTime,
      );

      // 1. 追加 → 予約される
      controller.add([memo]);
      await pumpEventQueue();
      check(pendingList.length).equals(1);

      // 2. スワイプ削除（watchAllMemos から消える）→ キャンセルされる
      controller.add([]);
      await pumpEventQueue();
      check(pendingList).isEmpty();

      // 3. Undo 復元 → 再予約される
      controller.add([memo]);
      await pumpEventQueue();
      check(pendingList.length).equals(1);
      check(pendingList.first.id).equals(memoId);
    });

    test(
      'NotificationNotifier との連携で A→B→C 連続切替時、全消去が完了するまで C の予約を開始しないこと',
      () async {
        final userAController = StreamController<List<MemoModel>>.broadcast();
        final userCController = StreamController<List<MemoModel>>.broadcast();
        addTearDown(userAController.close);
        addTearDown(userCController.close);

        when(() => mockRepository.watchAllMemos('user-a'))
            .thenAnswer((_) => userAController.stream);
        when(() => mockRepository.watchAllMemos('user-b'))
            .thenAnswer((_) => const Stream.empty());
        when(() => mockRepository.watchAllMemos('user-c'))
            .thenAnswer((_) => userCController.stream);

        when(() => mockService.initialize()).thenAnswer((_) async {});
        when(() => mockService.getToken()).thenAnswer((_) async => 'token');
        when(() => mockService.getNotificationSettings())
            .thenAnswer((_) async => null);
        when(() => mockService.getInitialNotification())
            .thenAnswer((_) async => null);
        when(() => mockService.onTokenRefresh)
            .thenAnswer((_) => const Stream.empty());
        when(() => mockService.deleteToken()).thenAnswer((_) async {});

        final cleanupCompleter1 = Completer<void>();
        final cleanupCompleter2 = Completer<void>();
        var cancelAllCallCount = 0;
        when(() => mockService.cancelAllNotifications()).thenAnswer((_) {
          cancelAllCallCount++;
          return cancelAllCallCount == 1
              ? cleanupCompleter1.future
              : cleanupCompleter2.future;
        });

        final container = createContainer()
          ..read(notificationProvider)
          ..read(memoReminderCoordinatorProvider);
        await pumpEventQueue();

        // A -> B の切替後、完了前に B -> C へ連続切替
        container.read(_testUserIdProvider.notifier).userId = 'user-b';
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        container.read(_testUserIdProvider.notifier).userId = 'user-c';
        container.read(currentUserIdProvider);
        await pumpEventQueue();

        // 1件目の全消去が終わった段階では C の監視・予約はまだ始まらない
        cleanupCompleter1.complete();
        await pumpEventQueue();
        verifyNever(() => mockRepository.watchAllMemos('user-c'));
        verifyNever(
          () => mockService.scheduleNotification(
            id: any(named: 'id'),
            payload: any(named: 'payload'),
            scheduledAt: any(named: 'scheduledAt'),
          ),
        );

        // 2件目（最終）の全消去完了後に C の購読が始まり、C の未来リマインダーが予約されること
        cleanupCompleter2.complete();
        await pumpEventQueue();

        final futureC = fixedNow.add(const Duration(hours: 6));
        userCController.add([
          MemoModel(
            id: 'memo-c',
            userId: 'user-c',
            title: 'Cの予定',
            content: '内容C',
            createdAt: fixedNow,
            updatedAt: fixedNow,
            reminderAt: futureC,
          ),
        ]);
        await pumpEventQueue();

        final idC = NotificationIdHelper.memoNotificationId('memo-c');
        verify(
          () => mockService.scheduleNotification(
            id: idC,
            payload: any(named: 'payload'),
            scheduledAt: futureC,
          ),
        ).called(1);
      },
    );
  });
}
