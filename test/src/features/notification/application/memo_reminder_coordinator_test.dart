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
    when(() => mockService.cancelNotification(any()))
        .thenAnswer((_) async => true);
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
    when(() => mockTalker.warning(any<dynamic>())).thenReturn(null);
  });

  ProviderContainer createContainer({
    String? initialUserId = 'user-a',
    bool initialAuthenticated = true,
    Duration? retryDelay,
  }) {
    final container = ProviderContainer(
      overrides: [
        memoRepositoryProvider.overrideWithValue(mockRepository),
        pushNotificationServiceProvider.overrideWithValue(mockService),
        timezoneInitializerProvider.overrideWithValue(mockTimezoneInitializer),
        clockProvider.overrideWithValue(() => fixedNow),
        loggerProvider.overrideWithValue(mockTalker),
        if (retryDelay != null)
          notificationRetryDelayProvider.overrideWithValue(retryDelay),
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
      final staleId = NotificationIdHelper.memoNotificationId('stale-memo');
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

      // 切替前に getPendingNotifications() が呼ばれていること
      verify(() => mockService.getPendingNotifications()).called(1);

      // getPendingNotifications 完了前に別ユーザーへ切り替え
      container.read(_testUserIdProvider.notifier).userId = 'user-b';
      container.read(currentUserIdProvider);

      // 古い保留通知が返ってもキャンセル・予約ともに行われないこと
      pendingCompleter.complete([
        PendingNotificationRequest(
          staleId,
          '古い通知',
          '古い本文',
          memoPayloadJson('stale-memo', futureA),
        ),
      ]);
      await pumpEventQueue();

      verifyNever(() => mockService.cancelNotification(staleId));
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
            return true;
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

        final cleanupCompleter1 = Completer<bool>();
        final cleanupCompleter2 = Completer<bool>();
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
        cleanupCompleter1.complete(true);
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
        cleanupCompleter2.complete(true);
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

    test(
      'scheduleNotification 実行中にログアウト／ユーザー切替が発生した場合は予約直後に該当通知を取り消すこと',
      () async {
        final controller = StreamController<List<MemoModel>>.broadcast();
        addTearDown(controller.close);
        when(() => mockRepository.watchAllMemos('user-a'))
            .thenAnswer((_) => controller.stream);
        when(() => mockRepository.watchAllMemos('user-b'))
            .thenAnswer((_) => const Stream.empty());

        final scheduleCompleter = Completer<bool>();
        when(
          () => mockService.scheduleNotification(
            id: any(named: 'id'),
            payload: any(named: 'payload'),
            scheduledAt: any(named: 'scheduledAt'),
          ),
        ).thenAnswer((_) => scheduleCompleter.future);

        final container = createContainer()
          ..read(memoReminderCoordinatorProvider);

        final memoId = NotificationIdHelper.memoNotificationId('m-race');
        controller.add([
          MemoModel(
            id: 'm-race',
            userId: 'user-a',
            title: '切替競合テスト',
            content: '本文',
            createdAt: fixedNow,
            updatedAt: fixedNow,
            reminderAt: fixedNow.add(const Duration(hours: 2)),
          ),
        ]);
        await pumpEventQueue();

        // scheduleNotification 完了前に別ユーザーへ切り替え
        container.read(_testUserIdProvider.notifier).userId = 'user-b';
        container.read(currentUserIdProvider);

        scheduleCompleter.complete(true);
        await pumpEventQueue();

        verify(() => mockService.cancelNotification(memoId)).called(1);
      },
    );

    test('getPendingNotifications・cancelNotification・scheduleNotification '
        '失敗時は自動で再同期されること', () async {
      final controller = StreamController<List<MemoModel>>.broadcast();
      addTearDown(controller.close);
      when(() => mockRepository.watchAllMemos('user-a'))
          .thenAnswer((_) => controller.stream);

      final futureTime = fixedNow.add(const Duration(hours: 3));
      final staleId = NotificationIdHelper.memoNotificationId('stale-id');
      final desiredId = NotificationIdHelper.memoNotificationId('desired-id');

      var getPendingCount = 0;
      var cancelCount = 0;
      var scheduleCount = 0;
      when(() => mockService.getPendingNotifications()).thenAnswer((_) async {
        getPendingCount++;
        if (getPendingCount == 1) {
          throw StateError('transient getPending error');
        }
        return cancelCount < 2
            ? [
                PendingNotificationRequest(
                  staleId,
                  '旧通知',
                  '内容',
                  memoPayloadJson('stale-id', futureTime),
                ),
              ]
            : const [];
      });
      when(() => mockService.cancelNotification(staleId)).thenAnswer((_) async {
        cancelCount++;
        return cancelCount >= 2;
      });
      when(
        () => mockService.scheduleNotification(
          id: desiredId,
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).thenAnswer((_) async {
        scheduleCount++;
        return scheduleCount >= 2;
      });

      createContainer(retryDelay: const Duration(milliseconds: 10))
          .read(memoReminderCoordinatorProvider);

      controller.add([
        MemoModel(
          id: 'desired-id',
          userId: 'user-a',
          title: '再試行テスト',
          content: '本文',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureTime,
        ),
      ]);

      // 1. getPending失敗 -> 2. cancel失敗/schedule失敗 -> 3. cancel/schedule成功
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await pumpEventQueue();

      check(getPendingCount).equals(3);
      check(cancelCount).equals(2);
      check(scheduleCount).equals(2);
    });

    test('同期リトライ上限到達時は警告ログを出して終了し、例外待機中のユーザー切替ではリトライを予約しないこと', () async {
      final controller = StreamController<List<MemoModel>>.broadcast();
      addTearDown(controller.close);
      when(() => mockRepository.watchAllMemos('user-a'))
          .thenAnswer((_) => controller.stream);
      when(() => mockRepository.watchAllMemos('user-b'))
          .thenAnswer((_) => const Stream.empty());

      // 1. scheduleNotification 失敗が上限（3回リトライ=計4回）に達した場合の警告
      final futureTime = fixedNow.add(const Duration(hours: 1));
      when(
        () => mockService.scheduleNotification(
          id: any(named: 'id'),
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      ).thenAnswer((_) async => false);

      final container = createContainer(
        retryDelay: const Duration(milliseconds: 5),
      )..read(memoReminderCoordinatorProvider);

      controller.add([
        MemoModel(
          id: 'always-fail',
          userId: 'user-a',
          title: '常に失敗',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureTime,
        ),
      ]);
      await Future<void>.delayed(const Duration(milliseconds: 60));
      await pumpEventQueue();

      verify(() => mockTalker.warning('メモリマインダー同期のリトライ上限に達しました')).called(1);

      // 2. getPendingNotifications 待機中のユーザー切替 + 例外時はリトライをスケジュールしない
      clearInteractions(mockService);
      final pendingCompleter = Completer<List<PendingNotificationRequest>>();
      when(() => mockService.getPendingNotifications())
          .thenAnswer((_) => pendingCompleter.future);
      controller.add([
        MemoModel(
          id: 'switch-error',
          userId: 'user-a',
          title: '切替中エラー',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureTime,
        ),
      ]);
      await pumpEventQueue();

      container.read(_testUserIdProvider.notifier).userId = 'user-b';
      container.read(currentUserIdProvider);
      pendingCompleter.completeError(StateError('failed after user switch'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      await pumpEventQueue();

      verify(() => mockService.getPendingNotifications()).called(1);
      verifyNever(() => mockRepository.watchAllMemos('user-b'));
    });

    test('旧一覧のリトライ無効化・切替直後キャンセル失敗再試行・待機中過去化での旧予約取消が動作すること', () async {
      final controllerA = StreamController<List<MemoModel>>.broadcast();
      final controllerB = StreamController<List<MemoModel>>.broadcast();
      addTearDown(controllerA.close);
      addTearDown(controllerB.close);
      when(() => mockRepository.watchAllMemos('user-a'))
          .thenAnswer((_) => controllerA.stream);
      when(() => mockRepository.watchAllMemos('user-b'))
          .thenAnswer((_) => controllerB.stream);

      var mutableNow = fixedNow;
      final futureTime = fixedNow.add(const Duration(hours: 2));
      final staleMemo = MemoModel(
        id: 'rev-stale',
        userId: 'user-a',
        title: '旧リビジョン',
        content: '旧本文',
        createdAt: fixedNow,
        updatedAt: fixedNow,
        reminderAt: futureTime,
      );
      final newMemo = MemoModel(
        id: 'rev-new',
        userId: 'user-a',
        title: '新リビジョン',
        content: '新本文',
        createdAt: fixedNow,
        updatedAt: fixedNow,
        reminderAt: futureTime,
      );

      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => mutableNow),
          loggerProvider.overrideWithValue(mockTalker),
          pushNotificationServiceProvider.overrideWithValue(mockService),
          timezoneInitializerProvider.overrideWithValue(
            mockTimezoneInitializer,
          ),
          memoRepositoryProvider.overrideWithValue(mockRepository),
          currentUserIdProvider.overrideWith(
            (ref) => ref.watch(_testUserIdProvider),
          ),
          isAuthenticatedProvider.overrideWith(
            (ref) => ref.watch(_testAuthProvider),
          ),
          notificationRetryDelayProvider.overrideWithValue(
            const Duration(milliseconds: 10),
          ),
        ],
      );
      addTearDown(container.dispose);
      container.read(memoReminderCoordinatorProvider);

      // 1. 一覧更新が連続した場合は旧リビジョンがスキップされ、待機中に次一覧が来たら旧リトライも抑止される
      final firstGetPending = Completer<List<PendingNotificationRequest>>();
      final scheduleNewCompleter = Completer<void>();
      when(() => mockService.getPendingNotifications())
          .thenAnswer((_) => firstGetPending.future);
      when(
        () => mockService.scheduleNotification(
          id: NotificationIdHelper.memoNotificationId('rev-new'),
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).thenAnswer((_) async {
        if (!scheduleNewCompleter.isCompleted) {
          scheduleNewCompleter.complete();
        }
        return true;
      });
      controllerA
        ..add([staleMemo])
        ..add([staleMemo]);
      await pumpEventQueue();
      verify(() => mockService.getPendingNotifications()).called(1);

      when(() => mockService.getPendingNotifications())
          .thenAnswer((_) async => const []);
      controllerA.add([newMemo]);
      firstGetPending.completeError(StateError('stale getPending failed'));
      await scheduleNewCompleter.future.timeout(const Duration(seconds: 2));
      await pumpEventQueue();

      verifyNever(
        () => mockService.scheduleNotification(
          id: NotificationIdHelper.memoNotificationId('rev-stale'),
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );
      verify(
        () => mockService.scheduleNotification(
          id: NotificationIdHelper.memoNotificationId('rev-new'),
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).called(1);

      // 2. 待機中に新しい予約日時が過去になった場合も、既存予約のキャンセル（失敗時リトライ含む）を行う
      clearInteractions(mockService);
      final stalePastId = NotificationIdHelper.memoNotificationId('pass-memo');
      final targetPassTime = mutableNow.add(const Duration(minutes: 30));
      final oldPendingTime = mutableNow.add(const Duration(hours: 3));
      final tzCompleter = Completer<void>();
      when(() => mockTimezoneInitializer.initialize())
          .thenAnswer((_) => tzCompleter.future);
      var passCancelCount = 0;
      final passSecondCancelCompleter = Completer<void>();
      when(() => mockService.getPendingNotifications()).thenAnswer(
        (_) async => [
          PendingNotificationRequest(
            stalePastId,
            '旧予定',
            '内容',
            memoPayloadJson('pass-memo', oldPendingTime),
          ),
        ],
      );
      when(
        () => mockService.scheduleNotification(
          id: stalePastId,
          payload: any(named: 'payload'),
          scheduledAt: targetPassTime,
        ),
      ).thenAnswer((_) async => false);
      when(() => mockService.cancelNotification(stalePastId))
          .thenAnswer((_) async {
            passCancelCount++;
            final ok = passCancelCount >= 2;
            if (ok && !passSecondCancelCompleter.isCompleted) {
              passSecondCancelCompleter.complete();
            }
            return ok;
          });

      controllerA.add([
        MemoModel(
          id: 'pass-memo',
          userId: 'user-a',
          title: '過去化テスト',
          content: '内容',
          createdAt: mutableNow,
          updatedAt: mutableNow,
          reminderAt: targetPassTime,
        ),
      ]);
      await pumpEventQueue();

      mutableNow = targetPassTime.add(const Duration(minutes: 1));
      when(() => mockTimezoneInitializer.initialize()).thenAnswer((_) async {});
      tzCompleter.complete();
      await passSecondCancelCompleter.future.timeout(
        const Duration(seconds: 2),
      );
      await pumpEventQueue();

      check(passCancelCount).equals(2);

      // 2.5 一覧版が変わった後の過去化では、旧一覧タスクが cancelNotification を実行しないこと
      clearInteractions(mockService);
      mutableNow = fixedNow;
      final revPastTime = mutableNow.add(const Duration(minutes: 30));
      final revFutureTime = mutableNow.add(const Duration(hours: 4));
      final revScheduleCompleter = Completer<bool>();
      when(() => mockService.getPendingNotifications())
          .thenAnswer((_) async => const []);
      when(
        () => mockService.scheduleNotification(
          id: stalePastId,
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      ).thenAnswer((invocation) {
        final at = invocation.namedArguments[#scheduledAt] as DateTime;
        return at == revFutureTime
            ? Future<bool>.value(true)
            : revScheduleCompleter.future;
      });

      controllerA.add([
        MemoModel(
          id: 'pass-memo',
          userId: 'user-a',
          title: '版変更前',
          content: '内容',
          createdAt: mutableNow,
          updatedAt: mutableNow,
          reminderAt: revPastTime,
        ),
      ]);
      await pumpEventQueue();
      verify(
        () => mockService.scheduleNotification(
          id: stalePastId,
          payload: any(named: 'payload'),
          scheduledAt: revPastTime,
        ),
      ).called(1);

      mutableNow = revPastTime.add(const Duration(minutes: 1));
      controllerA.add([
        MemoModel(
          id: 'pass-memo',
          userId: 'user-a',
          title: '版変更後',
          content: '内容',
          createdAt: mutableNow,
          updatedAt: mutableNow,
          reminderAt: revFutureTime,
        ),
      ]);
      revScheduleCompleter.complete(false);
      await pumpEventQueue();

      verifyNever(() => mockService.cancelNotification(stalePastId));
      verify(
        () => mockService.scheduleNotification(
          id: stalePastId,
          payload: any(named: 'payload'),
          scheduledAt: revFutureTime,
        ),
      ).called(1);

      // 2.6 不要予約キャンセル前にも一覧版を確認し、新一覧で復元された予約を誤取消しないこと
      clearInteractions(mockService);
      mutableNow = fixedNow;
      final cancelRevId = NotificationIdHelper.memoNotificationId(
        'rev-cancel-memo',
      );
      final cancelRevFutureTime = fixedNow.add(const Duration(hours: 2));
      final cancelRevPending = PendingNotificationRequest(
        cancelRevId,
        '復元予定メモ',
        '内容',
        memoPayloadJson(
          'rev-cancel-memo',
          cancelRevFutureTime,
          title: '復元予定メモ',
          body: '内容',
        ),
      );
      final pendingRevCompleter = Completer<List<PendingNotificationRequest>>();
      var revGetPendingCount = 0;
      when(() => mockService.getPendingNotifications()).thenAnswer((_) {
        revGetPendingCount++;
        return revGetPendingCount == 1
            ? pendingRevCompleter.future
            : Future.value([cancelRevPending]);
      });

      controllerA.add(const []);
      await pumpEventQueue();
      verify(() => mockService.getPendingNotifications()).called(1);

      controllerA.add([
        MemoModel(
          id: 'rev-cancel-memo',
          userId: 'user-a',
          title: '復元予定メモ',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: cancelRevFutureTime,
        ),
      ]);
      pendingRevCompleter.complete([cancelRevPending]);
      await pumpEventQueue();

      verifyNever(() => mockService.cancelNotification(cancelRevId));

      // 2.7 新規予約前（getPendingNotifications / timezoneInitializer 待機中）に解除一覧が届いた場合は予約しないこと
      clearInteractions(mockService);
      mutableNow = fixedNow;
      final schedRevId = NotificationIdHelper.memoNotificationId(
        'rev-schedule-memo',
      );
      final schedRevCompleter = Completer<List<PendingNotificationRequest>>();
      when(() => mockService.getPendingNotifications()).thenAnswer((_) {
        return schedRevCompleter.future;
      });
      controllerA.add([
        MemoModel(
          id: 'rev-schedule-memo',
          userId: 'user-a',
          title: '予約中断テスト1',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: fixedNow.add(const Duration(hours: 2)),
        ),
      ]);
      await pumpEventQueue();
      verify(() => mockService.getPendingNotifications()).called(1);

      when(() => mockService.getPendingNotifications())
          .thenAnswer((_) async => const []);
      controllerA.add(const []);
      schedRevCompleter.complete(const []);
      await pumpEventQueue();
      verifyNever(
        () => mockService.scheduleNotification(
          id: schedRevId,
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );

      final schedTzCompleter = Completer<void>();
      when(() => mockTimezoneInitializer.initialize())
          .thenAnswer((_) => schedTzCompleter.future);
      controllerA.add([
        MemoModel(
          id: 'rev-schedule-memo',
          userId: 'user-a',
          title: '予約中断テスト2',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: fixedNow.add(const Duration(hours: 2)),
        ),
      ]);
      await pumpEventQueue();

      when(() => mockTimezoneInitializer.initialize()).thenAnswer((_) async {});
      controllerA.add(const []);
      schedTzCompleter.complete();
      await pumpEventQueue();
      verifyNever(
        () => mockService.scheduleNotification(
          id: schedRevId,
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );

      // 2.8 scheduleNotification 完了時にも一覧版を確認し、不要予約は即取り消して必要予約は維持すること
      clearInteractions(mockService);
      mutableNow = fixedNow;
      final postCancelId = NotificationIdHelper.memoNotificationId(
        'post-sched-cancel',
      );
      final postSchedFutureTime = fixedNow.add(const Duration(hours: 2));
      final postSchedCompleter = Completer<bool>();
      when(() => mockService.getPendingNotifications())
          .thenAnswer((_) async => const []);
      when(
        () => mockService.scheduleNotification(
          id: postCancelId,
          payload: any(named: 'payload'),
          scheduledAt: postSchedFutureTime,
        ),
      ).thenAnswer((_) => postSchedCompleter.future);

      controllerA.add([
        MemoModel(
          id: 'post-sched-cancel',
          userId: 'user-a',
          title: '完了後取消テスト',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: postSchedFutureTime,
        ),
      ]);
      await pumpEventQueue();
      verify(
        () => mockService.scheduleNotification(
          id: postCancelId,
          payload: any(named: 'payload'),
          scheduledAt: postSchedFutureTime,
        ),
      ).called(1);

      // 後続の一覧取得が失敗しても、schedule 完了時の版変化検知で不要予約が即取り消されること
      when(() => mockService.getPendingNotifications())
          .thenThrow(StateError('next sync failed'));
      controllerA.add([
        MemoModel(
          id: 'post-sched-cancel',
          userId: 'user-a',
          title: '完了後取消テスト（削除済）',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: postSchedFutureTime,
          isDeleted: true,
        ),
      ]);
      postSchedCompleter.complete(true);
      await pumpEventQueue();
      verify(() => mockService.cancelNotification(postCancelId)).called(1);

      // 最新一覧で同じメモ・同じ時刻の予約が引き続き必要なら取り消さず維持すること
      clearInteractions(mockService);
      final keepSchedId = NotificationIdHelper.memoNotificationId(
        'post-sched-keep',
      );
      final keepCompleter = Completer<bool>();
      final keepPending = PendingNotificationRequest(
        keepSchedId,
        '維持テスト',
        '内容',
        memoPayloadJson(
          'post-sched-keep',
          postSchedFutureTime,
          title: '維持テスト',
          body: '内容',
        ),
      );
      var keepGetPendingCount = 0;
      when(() => mockService.getPendingNotifications()).thenAnswer((_) async {
        keepGetPendingCount++;
        return keepGetPendingCount == 1 ? const [] : [keepPending];
      });
      when(
        () => mockService.scheduleNotification(
          id: keepSchedId,
          payload: any(named: 'payload'),
          scheduledAt: postSchedFutureTime,
        ),
      ).thenAnswer((_) => keepCompleter.future);

      controllerA.add([
        MemoModel(
          id: 'post-sched-keep',
          userId: 'user-a',
          title: '維持テスト',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: postSchedFutureTime,
        ),
      ]);
      await pumpEventQueue();

      controllerA.add([
        MemoModel(
          id: 'other-memo',
          userId: 'user-a',
          title: '別メモ',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
        ),
        MemoModel(
          id: 'post-sched-keep',
          userId: 'user-a',
          title: '維持テスト',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: postSchedFutureTime,
        ),
      ]);
      keepCompleter.complete(true);
      await pumpEventQueue();
      verifyNever(() => mockService.cancelNotification(keepSchedId));

      // 2.9 予約完了後の取消失敗中に同一ユーザー・同一世代で同じメモと同一時刻が復元された場合、再試行でキャンセルせず予約を維持すること
      clearInteractions(mockService);
      mutableNow = fixedNow;
      final restoreId = NotificationIdHelper.memoNotificationId(
        'post-sched-restore',
      );
      final restoreTime = fixedNow.add(const Duration(hours: 3));
      final restoreSchedCompleter = Completer<bool>();
      final restoreFirstCancelStarted = Completer<void>();
      final restoreFirstCancelGate = Completer<bool>();
      final restoreResyncStarted = Completer<void>();
      var restoreCancelCount = 0;
      var restorePendingList = <PendingNotificationRequest>[];
      var awaitRestoreResync = false;

      when(() => mockService.getPendingNotifications()).thenAnswer((_) async {
        if (awaitRestoreResync && !restoreResyncStarted.isCompleted) {
          restoreResyncStarted.complete();
        }
        return [...restorePendingList];
      });
      when(
        () => mockService.scheduleNotification(
          id: restoreId,
          payload: any(named: 'payload'),
          scheduledAt: restoreTime,
        ),
      ).thenAnswer((_) async {
        final scheduled = await restoreSchedCompleter.future;
        if (scheduled) {
          restorePendingList = [
            PendingNotificationRequest(
              restoreId,
              '復元メモ',
              '内容',
              memoPayloadJson(
                'post-sched-restore',
                restoreTime,
                title: '復元メモ',
                body: '内容',
              ),
            ),
          ];
        }
        return scheduled;
      });
      when(() => mockService.cancelNotification(restoreId)).thenAnswer((
        _,
      ) async {
        restoreCancelCount++;
        if (restoreCancelCount == 1 && !restoreFirstCancelStarted.isCompleted) {
          restoreFirstCancelStarted.complete();
        }
        return await restoreFirstCancelGate.future;
      });

      final restoreMemo = MemoModel(
        id: 'post-sched-restore',
        userId: 'user-a',
        title: '復元メモ',
        content: '内容',
        createdAt: fixedNow,
        updatedAt: fixedNow,
        reminderAt: restoreTime,
      );
      controllerA.add([restoreMemo]);
      await pumpEventQueue();

      // scheduleNotification の完了前に一度削除する
      controllerA.add(const []);
      await pumpEventQueue();

      // scheduleNotification 完了後に初回キャンセルが始まるまで待機する
      restoreSchedCompleter.complete(true);
      await restoreFirstCancelStarted.future.timeout(
        const Duration(seconds: 2),
      );
      check(restoreCancelCount).equals(1);

      // 初回キャンセルを失敗させて保留状態にした上で、リトライ前に同一メモ・同一時刻を復元する
      awaitRestoreResync = true;
      restoreFirstCancelGate.complete(false);
      controllerA.add([restoreMemo]);
      await restoreResyncStarted.future.timeout(const Duration(seconds: 2));
      await pumpEventQueue();

      // 再試行時はキャンセルを再実行せず、既存の予約がそのまま維持されること
      check(restoreCancelCount).equals(1);
      verify(() => mockService.cancelNotification(restoreId)).called(1);
      verify(
        () => mockService.scheduleNotification(
          id: restoreId,
          payload: any(named: 'payload'),
          scheduledAt: restoreTime,
        ),
      ).called(1);

      // 2.10 予約完了後の取消失敗中に別時刻へ変更された場合、再試行で旧予約をキャンセルしてから新時刻を予約すること
      clearInteractions(mockService);
      final staleId = NotificationIdHelper.memoNotificationId(
        'post-sched-stale',
      );
      final staleTime = fixedNow.add(const Duration(hours: 3));
      final updatedStaleTime = fixedNow.add(const Duration(hours: 4));
      final staleSchedCompleter = Completer<bool>();
      final staleFirstCancelStarted = Completer<void>();
      final staleFirstCancelGate = Completer<bool>();
      final staleSecondCancelStarted = Completer<void>();
      final staleUpdatedSchedDone = Completer<void>();
      var staleCancelCount = 0;
      var staleOperations = <String>[];
      var stalePendingList = <PendingNotificationRequest>[];

      when(() => mockService.getPendingNotifications())
          .thenAnswer((_) async => [...stalePendingList]);
      when(
        () => mockService.scheduleNotification(
          id: staleId,
          payload: any(named: 'payload'),
          scheduledAt: staleTime,
        ),
      ).thenAnswer((_) async {
        final scheduled = await staleSchedCompleter.future;
        if (scheduled) {
          stalePendingList = [
            ...stalePendingList,
            PendingNotificationRequest(
              staleId,
              '別時刻更新メモ',
              '内容',
              memoPayloadJson(
                'post-sched-stale',
                staleTime,
                title: '別時刻更新メモ',
                body: '内容',
              ),
            ),
          ];
        }
        return scheduled;
      });
      when(
        () => mockService.scheduleNotification(
          id: staleId,
          payload: any(named: 'payload'),
          scheduledAt: updatedStaleTime,
        ),
      ).thenAnswer((_) async {
        staleOperations = [...staleOperations, 'scheduleUpdated'];
        stalePendingList = [
          PendingNotificationRequest(
            staleId,
            '別時刻更新メモ',
            '内容',
            memoPayloadJson(
              'post-sched-stale',
              updatedStaleTime,
              title: '別時刻更新メモ',
              body: '内容',
            ),
          ),
        ];
        if (!staleUpdatedSchedDone.isCompleted) {
          staleUpdatedSchedDone.complete();
        }
        return true;
      });
      when(() => mockService.cancelNotification(staleId)).thenAnswer((_) async {
        staleCancelCount++;
        if (staleCancelCount == 1) {
          if (!staleFirstCancelStarted.isCompleted) {
            staleFirstCancelStarted.complete();
          }
          return await staleFirstCancelGate.future;
        }
        staleOperations = [...staleOperations, 'cancelOld'];
        stalePendingList = <PendingNotificationRequest>[];
        if (!staleSecondCancelStarted.isCompleted) {
          staleSecondCancelStarted.complete();
        }
        return true;
      });

      controllerA.add([
        MemoModel(
          id: 'post-sched-stale',
          userId: 'user-a',
          title: '別時刻更新メモ',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: staleTime,
        ),
      ]);
      await pumpEventQueue();

      controllerA.add(const []);
      await pumpEventQueue();

      staleSchedCompleter.complete(true);
      await staleFirstCancelStarted.future.timeout(const Duration(seconds: 2));
      check(staleCancelCount).equals(1);

      staleFirstCancelGate.complete(false);
      controllerA.add([
        MemoModel(
          id: 'post-sched-stale',
          userId: 'user-a',
          title: '別時刻更新メモ',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: updatedStaleTime,
        ),
      ]);
      await staleSecondCancelStarted.future.timeout(const Duration(seconds: 2));
      await staleUpdatedSchedDone.future.timeout(const Duration(seconds: 2));
      await pumpEventQueue();

      check(staleCancelCount).equals(2);
      check(staleOperations).deepEquals(['cancelOld', 'scheduleUpdated']);
      check(stalePendingList).length.equals(1);
      final finalPendingPayload = stalePendingList.single.payload;
      check(finalPendingPayload).equals(
        memoPayloadJson(
          'post-sched-stale',
          updatedStaleTime,
          title: '別時刻更新メモ',
          body: '内容',
        ),
      );
      check(
            NotificationIdHelper.extractMemoReminderDetails(
              finalPendingPayload,
            ),
          )
          .isNotNull()
          .has((d) => d.scheduledAt, 'scheduledAt')
          .equals(updatedStaleTime.toUtc().toIso8601String());
      verify(
        () => mockService.scheduleNotification(
          id: staleId,
          payload: any(named: 'payload'),
          scheduledAt: updatedStaleTime,
        ),
      ).called(1);

      // 3. 切替直後に前ユーザー通知のキャンセルに失敗しても再試行し、成功後に新ユーザー同期を開始する
      clearInteractions(mockService);
      mutableNow = fixedNow;
      final leakId = NotificationIdHelper.memoNotificationId('leak-a');
      final leakScheduleCompleter = Completer<bool>();
      final firstLeakCancelGate = Completer<bool>();
      final secondCancelStarted = Completer<void>();
      final secondCancelGate = Completer<bool>();
      final scheduleBCompleter = Completer<void>();
      final scheduledBPending = <PendingNotificationRequest>[];
      var leakCancelCount = 0;
      when(() => mockService.getPendingNotifications())
          .thenAnswer((_) async => [...scheduledBPending]);
      when(
        () => mockService.scheduleNotification(
          id: leakId,
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).thenAnswer((_) => leakScheduleCompleter.future);
      when(() => mockService.cancelNotification(leakId)).thenAnswer((_) async {
        leakCancelCount++;
        if (leakCancelCount == 1) {
          return await firstLeakCancelGate.future;
        }
        if (!secondCancelStarted.isCompleted) {
          secondCancelStarted.complete();
        }
        return await secondCancelGate.future;
      });

      controllerA.add([
        MemoModel(
          id: 'leak-a',
          userId: 'user-a',
          title: '漏れ通知A',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureTime,
        ),
      ]);
      await pumpEventQueue();

      container.read(_testUserIdProvider.notifier).userId = 'user-b';
      container.read(currentUserIdProvider);
      container.read(notificationCleanupEpochProvider.notifier).markCompleted();
      await pumpEventQueue();

      final bId = NotificationIdHelper.memoNotificationId('memo-b');
      when(
        () => mockService.scheduleNotification(
          id: bId,
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).thenAnswer((_) async {
        scheduledBPending.add(
          PendingNotificationRequest(
            bId,
            'ユーザーBメモ',
            '内容',
            memoPayloadJson('memo-b', futureTime, title: 'ユーザーBメモ', body: '内容'),
          ),
        );
        if (!scheduleBCompleter.isCompleted) {
          scheduleBCompleter.complete();
        }
        return true;
      });

      leakScheduleCompleter.complete(true);
      await pumpEventQueue();
      check(leakCancelCount).equals(1);

      // 保留中（初回リーク取消完了前）に B の一覧を先にキューへ投入しても、
      // 初回取消失敗による保留ガードで B の予約が抑止され、再試行の成功後に自動再開すること
      controllerB.add([
        MemoModel(
          id: 'memo-b',
          userId: 'user-b',
          title: 'ユーザーBメモ',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureTime,
        ),
      ]);
      await pumpEventQueue();
      verifyNever(
        () => mockService.scheduleNotification(
          id: bId,
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );

      firstLeakCancelGate.complete(false);
      await secondCancelStarted.future.timeout(const Duration(seconds: 2));
      verifyNever(
        () => mockService.scheduleNotification(
          id: bId,
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );

      secondCancelGate.complete(true);
      await scheduleBCompleter.future.timeout(const Duration(seconds: 2));
      await pumpEventQueue();

      check(leakCancelCount).equals(2);
      verify(
        () => mockService.scheduleNotification(
          id: bId,
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).called(1);

      // 4. 漏れ通知キャンセルがリトライ上限を超えた場合は警告ログを出して次ユーザー同期を再開すること
      clearInteractions(mockService);
      clearInteractions(mockTalker);
      final leakMaxId = NotificationIdHelper.memoNotificationId('leak-b-max');
      final resumeAId = NotificationIdHelper.memoNotificationId('resume-a');
      final leakMaxCompleter = Completer<bool>();
      final firstMaxCancelGate = Completer<bool>();
      final maxWarningCompleter = Completer<void>();
      final resumeAScheduleCompleter = Completer<void>();
      when(() => mockTalker.warning('前ユーザー通知の取り消しリトライ上限に達しました'))
          .thenAnswer((_) {
            if (!maxWarningCompleter.isCompleted) {
              maxWarningCompleter.complete();
            }
          });
      when(
        () => mockService.scheduleNotification(
          id: leakMaxId,
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).thenAnswer((_) => leakMaxCompleter.future);
      when(
        () => mockService.scheduleNotification(
          id: resumeAId,
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).thenAnswer((_) async {
        if (!resumeAScheduleCompleter.isCompleted) {
          resumeAScheduleCompleter.complete();
        }
        return true;
      });
      var leakMaxCancelCalls = 0;
      when(() => mockService.cancelNotification(leakMaxId))
          .thenAnswer((_) async {
            leakMaxCancelCalls++;
            if (leakMaxCancelCalls == 1) {
              return await firstMaxCancelGate.future;
            }
            return false;
          });

      controllerB.add([
        MemoModel(
          id: 'leak-b-max',
          userId: 'user-b',
          title: '漏れ通知上限',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureTime,
        ),
      ]);
      await pumpEventQueue();

      container.read(_testUserIdProvider.notifier).userId = 'user-a';
      container.read(currentUserIdProvider);
      container.read(notificationCleanupEpochProvider.notifier).markCompleted();
      await pumpEventQueue();

      leakMaxCompleter.complete(true);
      await pumpEventQueue();

      // B取消保留中に A の予定を流し、上限到達前は予約されず、上限到達後に1回だけ再開されること
      controllerA.add([
        MemoModel(
          id: 'resume-a',
          userId: 'user-a',
          title: '再開ユーザーA',
          content: '内容',
          createdAt: fixedNow,
          updatedAt: fixedNow,
          reminderAt: futureTime,
        ),
      ]);
      await pumpEventQueue();
      verifyNever(
        () => mockService.scheduleNotification(
          id: resumeAId,
          payload: any(named: 'payload'),
          scheduledAt: any(named: 'scheduledAt'),
        ),
      );

      firstMaxCancelGate.complete(false);
      await maxWarningCompleter.future.timeout(const Duration(seconds: 2));
      await resumeAScheduleCompleter.future.timeout(const Duration(seconds: 2));
      await pumpEventQueue();

      verify(() => mockService.cancelNotification(leakMaxId)).called(4);
      verify(() => mockTalker.warning('前ユーザー通知の取り消しリトライ上限に達しました')).called(1);
      verify(
        () => mockService.scheduleNotification(
          id: resumeAId,
          payload: any(named: 'payload'),
          scheduledAt: futureTime,
        ),
      ).called(1);
    });

    test(
      '予約処理の完了待機中にコンテナが破棄されても UnmountedRefException を起こさず初回取り消しを実行すること',
      () async {
        final controller = StreamController<List<MemoModel>>.broadcast();
        addTearDown(controller.close);
        when(() => mockRepository.watchAllMemos('user-a'))
            .thenAnswer((_) => controller.stream);

        final futureTime = fixedNow.add(const Duration(hours: 2));
        final disposeId = NotificationIdHelper.memoNotificationId(
          'dispose-memo',
        );
        final scheduleCompleter = Completer<bool>();
        when(
          () => mockService.scheduleNotification(
            id: disposeId,
            payload: any(named: 'payload'),
            scheduledAt: futureTime,
          ),
        ).thenAnswer((_) => scheduleCompleter.future);

        final container = createContainer()
          ..read(memoReminderCoordinatorProvider);
        controller.add([
          MemoModel(
            id: 'dispose-memo',
            userId: 'user-a',
            title: '破棄テスト',
            content: '内容',
            createdAt: fixedNow,
            updatedAt: fixedNow,
            reminderAt: futureTime,
          ),
        ]);
        await pumpEventQueue();

        container.dispose();
        scheduleCompleter.complete(true);
        await pumpEventQueue();

        verify(() => mockService.cancelNotification(disposeId)).called(1);
      },
    );
  });
}
