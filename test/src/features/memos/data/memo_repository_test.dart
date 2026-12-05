import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:checks/checks.dart';
import 'package:dio/dio.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter_sample/src/app/database/app_database.dart';
import 'package:flutter_sample/src/core/database/database_provider.dart';
import 'package:flutter_sample/src/core/exceptions/app_exception.dart';
import 'package:flutter_sample/src/core/network/api_client.dart';
import 'package:flutter_sample/src/core/network/dio_interceptor.dart';
import 'package:flutter_sample/src/core/network/dio_provider.dart';
import 'package:flutter_sample/src/core/utils/connectivity_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/core/utils/uuid_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/auth/data/token_interceptor.dart';
import 'package:flutter_sample/src/features/auth/data/token_storage.dart';
import 'package:flutter_sample/src/features/memos/data/memo_remote_service.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/data/memos_dao.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MockMemoRemoteService extends Mock implements MemoRemoteService;

class MockTokenStorage extends Mock implements TokenStorage;

class _RecordingHttpClientAdapter implements HttpClientAdapter {
  new(this._onFetch);

  final Future<ResponseBody> Function(RequestOptions options) _onFetch;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) {
    return _onFetch(options);
  }

  @override
  void close({bool force = false}) {}
}

class _HookedMemosDao extends MemosDao {
  new(
    super.attachedDatabase, {
    this.onBeforeGetMemoById,
    this.onBeforeGetMemosByIds,
  });

  final Future<void> Function()? onBeforeGetMemoById;
  final Future<void> Function()? onBeforeGetMemosByIds;

  @override
  Future<Memo> getMemoById(String id, String userId) async {
    await onBeforeGetMemoById?.call();
    return await super.getMemoById(id, userId);
  }

  @override
  Future<List<Memo>> getMemosByIds(List<String> ids, String userId) async {
    await onBeforeGetMemosByIds?.call();
    return await super.getMemosByIds(ids, userId);
  }
}

class _TestUserIdNotifier extends Notifier<String?> {
  @override
  String? build() => 'test-user-id';

  String? get userId => state;

  set userId(String? id) => state = id;
}

final _testUserIdProvider = NotifierProvider<_TestUserIdNotifier, String?>(
  _TestUserIdNotifier.new,
);

class HandleCall {
  const new({required this.exception, this.stackTrace, this.message});

  final Object exception;
  final StackTrace? stackTrace;
  final dynamic message;
}

class SpyTalker extends Talker {
  new() : super(settings: TalkerSettings(enabled: false));

  final List<HandleCall> handleCalls = [];

  @override
  void handle(Object exception, [StackTrace? stackTrace, dynamic msg]) {
    handleCalls.add(
      HandleCall(exception: exception, stackTrace: stackTrace, message: msg),
    );
    super.handle(exception, stackTrace, msg);
  }
}

void main() {
  group('MemoRepository', () {
    late AppDatabase database;
    late MockMemoRemoteService mockRemoteService;
    late SpyTalker spyTalker;
    final now = DateTime(2026, 5);
    const testUserId = 'test-user-id';
    const otherUserId = 'other-user-id';

    setUpAll(() {
      registerFallbackValue(DateTime.now());
    });

    setUp(() {
      database = AppDatabase(NativeDatabase.memory());
      mockRemoteService = MockMemoRemoteService();
      spyTalker = SpyTalker();

      // デフォルトの振る舞い（Future<void>などのエラーを防ぐため）
      when(
        () => mockRemoteService.fetchMemos(
          expectedUserId: any(named: 'expectedUserId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => []);
      when(
        () => mockRemoteService.uploadMemo(
          id: any(named: 'id'),
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: any(named: 'isDeleted'),
          expectedUserId: any(named: 'expectedUserId'),
        ),
      ).thenAnswer((_) async => null);
    });

    tearDown(() async {
      await database.close();
    });

    ProviderContainer createContainer({bool isOnline = true}) {
      return ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(database),
          memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
          clockProvider.overrideWithValue(() => now),
          isOnlineProvider.overrideWithValue(isOnline),
          loggerProvider.overrideWithValue(spyTalker),
          currentUserIdProvider.overrideWith(
            (ref) => ref.watch(_testUserIdProvider),
          ),
        ],
      );
    }

    test('addMemo: オフラインの場合、ローカルに保存され isSynced が false になること', () async {
      final container = createContainer(isOnline: false);
      final repository = container.read(memoRepositoryProvider);

      await repository.addMemo('title', 'content', testUserId);

      final memos = await database.select(database.memos).get();
      check(memos.length).equals(1);
      check(memos.first.userId).equals(testUserId);
      check(memos.first.title).equals('title');
      check(memos.first.isSynced).equals(false);
      verifyNever(
        () => mockRemoteService.uploadMemo(
          id: any(named: 'id'),
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: any(named: 'isDeleted'),
          expectedUserId: any(named: 'expectedUserId'),
        ),
      );
    });

    test('addMemo: オンラインの場合、ローカルとリモートに保存され isSynced が true になること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);

      await repository.addMemo('title', 'content', testUserId);

      final memos = await database.select(database.memos).get();
      check(memos.length).equals(1);
      check(memos.first.userId).equals(testUserId);
      check(memos.first.title).equals('title');
      check(memos.first.isSynced).equals(true);
      verify(
        () => mockRemoteService.uploadMemo(
          id: memos.first.id,
          title: 'title',
          content: 'content',
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
          expectedUserId: testUserId,
        ),
      ).called(1);
    });

    test('addMemo: オンラインでアップロードに失敗した場合、isSynced が false のままになること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      final uploadError = Exception('error');
      when(
        () => mockRemoteService.uploadMemo(
          id: any(named: 'id'),
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: any(named: 'isDeleted'),
          expectedUserId: any(named: 'expectedUserId'),
        ),
      ).thenThrow(uploadError);

      await repository.addMemo('title', 'content', testUserId);

      final memos = await database.select(database.memos).get();
      check(memos.first.userId).equals(testUserId);
      check(memos.first.isSynced).equals(false);
      check(spyTalker.handleCalls).length.equals(1);
      check(spyTalker.handleCalls.first.exception).equals(uploadError);
      check(spyTalker.handleCalls.first.stackTrace).isNotNull();
      check(spyTalker.handleCalls.first.message)
          .equals('Failed to save data to the server');
    });

    test('updateMemo: オフラインの場合、ローカルが更新され isSynced が false になること', () async {
      final container = createContainer(isOnline: false);
      final repository = container.read(memoRepositoryProvider);
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: 'id1',
              userId: testUserId,
              title: 'old',
              content: 'old',
              createdAt: now,
              updatedAt: now,
              isSynced: const drift.Value(true),
            ),
          );

      await repository.updateMemo(
        'id1',
        'new title',
        'new content',
        testUserId,
      );

      final memo = await (database.select(
        database.memos,
      )..where((m) => m.id.equals('id1'))).getSingle();
      check(memo.title).equals('new title');
      check(memo.isSynced).equals(false);
      verifyNever(
        () => mockRemoteService.uploadMemo(
          id: any(named: 'id'),
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: any(named: 'isDeleted'),
          expectedUserId: any(named: 'expectedUserId'),
        ),
      );
    });

    test('updateMemo: オンラインの場合、ローカルとリモートが更新され isSynced が true になること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: 'id1',
              userId: testUserId,
              title: 'old',
              content: 'old',
              createdAt: now,
              updatedAt: now,
            ),
          );

      await repository.updateMemo(
        'id1',
        'new title',
        'new content',
        testUserId,
      );

      final memo = await (database.select(
        database.memos,
      )..where((m) => m.id.equals('id1'))).getSingle();
      check(memo.isSynced).equals(true);
      verify(
        () => mockRemoteService.uploadMemo(
          id: 'id1',
          title: 'new title',
          content: 'new content',
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
          expectedUserId: testUserId,
        ),
      ).called(1);
    });

    test('updateMemo: オンラインでアップロードに失敗した場合、isSynced が false のままになること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: 'id1',
              userId: testUserId,
              title: 'old',
              content: 'old',
              createdAt: now,
              updatedAt: now,
            ),
          );
      final uploadError = Exception('error');
      when(
        () => mockRemoteService.uploadMemo(
          id: any(named: 'id'),
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: any(named: 'isDeleted'),
          expectedUserId: any(named: 'expectedUserId'),
        ),
      ).thenThrow(uploadError);

      await repository.updateMemo(
        'id1',
        'new title',
        'new content',
        testUserId,
      );

      final memo = await (database.select(
        database.memos,
      )..where((m) => m.id.equals('id1'))).getSingle();
      check(memo.isSynced).equals(false);
      check(spyTalker.handleCalls).length.equals(1);
      check(spyTalker.handleCalls.first.exception).equals(uploadError);
      check(spyTalker.handleCalls.first.stackTrace).isNotNull();
      check(spyTalker.handleCalls.first.message)
          .equals('Failed to update data to the server');
    });

    test('deleteMemo: オフラインの場合、ローカルで論理削除され isSynced が false になること', () async {
      final container = createContainer(isOnline: false);
      final repository = container.read(memoRepositoryProvider);
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: 'id1',
              userId: testUserId,
              title: 'old',
              content: 'old',
              createdAt: now,
              updatedAt: now,
              isSynced: const drift.Value(true),
            ),
          );

      await repository.deleteMemo('id1', testUserId);

      final memo = await (database.select(
        database.memos,
      )..where((m) => m.id.equals('id1'))).getSingle();
      check(memo.isDeleted).equals(true);
      check(memo.isSynced).equals(false);
      verifyNever(
        () => mockRemoteService.uploadMemo(
          id: any(named: 'id'),
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: any(named: 'isDeleted'),
          expectedUserId: any(named: 'expectedUserId'),
        ),
      );
    });

    test(
      'deleteMemo: オンラインの場合、ローカルとリモートで論理削除され isSynced が true になること',
      () async {
        final container = createContainer();
        final repository = container.read(memoRepositoryProvider);
        await database
            .into(database.memos)
            .insert(
              MemosCompanion.insert(
                id: 'id1',
                userId: testUserId,
                title: 'old',
                content: 'old',
                createdAt: now,
                updatedAt: now,
              ),
            );

        await repository.deleteMemo('id1', testUserId);

        final memo = await (database.select(
          database.memos,
        )..where((m) => m.id.equals('id1'))).getSingle();
        check(memo.isDeleted).equals(true);
        check(memo.isSynced).equals(true);
      },
    );

    test('deleteMemo: オンラインでアップロードに失敗した場合、isSynced が false のままになること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: 'id1',
              userId: testUserId,
              title: 'old',
              content: 'old',
              createdAt: now,
              updatedAt: now,
            ),
          );
      final uploadError = Exception('error');
      when(
        () => mockRemoteService.uploadMemo(
          id: any(named: 'id'),
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: any(named: 'isDeleted'),
          expectedUserId: any(named: 'expectedUserId'),
        ),
      ).thenThrow(uploadError);

      await repository.deleteMemo('id1', testUserId);

      final memo = await (database.select(
        database.memos,
      )..where((m) => m.id.equals('id1'))).getSingle();
      check(memo.isDeleted).equals(true);
      check(memo.isSynced).equals(false);
      check(spyTalker.handleCalls).length.equals(1);
      check(spyTalker.handleCalls.first.exception).equals(uploadError);
      check(spyTalker.handleCalls.first.stackTrace).isNotNull();
      check(spyTalker.handleCalls.first.message)
          .equals('Failed to delete data on the server');
    });

    test('syncUnsentMemos: 未送信のメモがない場合、何もしないこと', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      await repository.syncUnsentMemos(testUserId);
      verifyNever(
        () => mockRemoteService.uploadMemo(
          id: any(named: 'id'),
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: any(named: 'isDeleted'),
          expectedUserId: any(named: 'expectedUserId'),
        ),
      );
    });

    test('syncUnsentMemos: すべての未送信メモを同期すること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: '1',
              userId: testUserId,
              title: '1',
              content: '1',
              createdAt: now,
              updatedAt: now,
              isSynced: const drift.Value(false),
            ),
          );
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: '2',
              userId: testUserId,
              title: '2',
              content: '2',
              createdAt: now,
              updatedAt: now,
              isSynced: const drift.Value(true),
            ),
          );

      await repository.syncUnsentMemos(testUserId);

      final memo1 = await (database.select(
        database.memos,
      )..where((m) => m.id.equals('1'))).getSingle();
      check(memo1.isSynced).equals(true);
      verify(
        () => mockRemoteService.uploadMemo(
          id: '1',
          title: '1',
          content: '1',
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
          expectedUserId: testUserId,
        ),
      ).called(1);
    });

    test('syncUnsentMemos: エラー発生時もループを継続し、後続のメモを同期すること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: '1',
              userId: testUserId,
              title: '1',
              content: '1',
              createdAt: now,
              updatedAt: now,
              isSynced: const drift.Value(false),
            ),
          );
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: '2',
              userId: testUserId,
              title: '2',
              content: '2',
              createdAt: now,
              updatedAt: now,
              isSynced: const drift.Value(false),
            ),
          );
      final syncError = Exception('error');
      when(
        () => mockRemoteService.uploadMemo(
          id: '1',
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: any(named: 'isDeleted'),
          expectedUserId: any(named: 'expectedUserId'),
        ),
      ).thenThrow(syncError);

      await repository.syncUnsentMemos(testUserId);

      final memos = await database.select(database.memos).get();
      check(memos.firstWhere((m) => m.id == '1').isSynced).equals(false);
      check(memos.firstWhere((m) => m.id == '2').isSynced).equals(true);
      verify(
        () => mockRemoteService.uploadMemo(
          id: '2',
          title: '2',
          content: '2',
          createdAt: now,
          updatedAt: now,
          isDeleted: false,
          expectedUserId: testUserId,
        ),
      ).called(1);
      check(spyTalker.handleCalls).length.equals(1);
      check(spyTalker.handleCalls.first.exception).equals(syncError);
      check(spyTalker.handleCalls.first.stackTrace).isNotNull();
      check(spyTalker.handleCalls.first.message)
          .equals('Failed to sync memo (id: 1) to server');
    });

    test('getAllMemos: オフラインの場合、同期をスキップしローカルの未削除メモを返すこと', () async {
      final container = createContainer(isOnline: false);
      final repository = container.read(memoRepositoryProvider);
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: '1',
              userId: testUserId,
              title: '1',
              content: '1',
              createdAt: now,
              updatedAt: now,
              isDeleted: const drift.Value(false),
            ),
          );
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: '2',
              userId: testUserId,
              title: '2',
              content: '2',
              createdAt: now,
              updatedAt: now,
              isDeleted: const drift.Value(true),
            ),
          );

      final memos = await repository.getAllMemos(testUserId);

      check(memos.length).equals(1);
      check(memos.first.id).equals('1');
      check(memos.first.userId).equals(testUserId);
      // オフラインでも fetchMemos は呼ばれる実装になっている
      verify(
        () => mockRemoteService.fetchMemos(
          expectedUserId: any(named: 'expectedUserId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).called(1);
    });

    test('getAllMemos: オンラインの場合、リモートから取得して新しいメモをマージすること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      when(
        () => mockRemoteService.fetchMemos(
          expectedUserId: any(named: 'expectedUserId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => [
          {
            'id': 'remote1',
            'title': 'rtitle',
            'content': 'rcontent',
            'createdAt': now,
            'updatedAt': now,
            'isDeleted': false,
          },
        ],
      );

      final memos = await repository.getAllMemos(testUserId);

      check(memos.length).equals(1);
      check(memos.first.id).equals('remote1');
      check(memos.first.userId).equals(testUserId);
      check(memos.first.title).equals('rtitle');
    });

    test(
      'getAllMemos: オンラインの場合、リモートから取得して更新されたメモをマージすること（リモートが新しい場合）',
      () async {
        final container = createContainer();
        final repository = container.read(memoRepositoryProvider);
        await database
            .into(database.memos)
            .insert(
              MemosCompanion.insert(
                id: '1',
                userId: testUserId,
                title: 'local',
                content: 'local',
                createdAt: now,
                updatedAt: now,
              ),
            );

        final newerTime = now.add(const Duration(minutes: 1));
        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => [
            {
              'id': '1',
              'title': 'remote',
              'content': 'remote content',
              'createdAt': now,
              'updatedAt': newerTime,
              'isDeleted': false,
            },
          ],
        );

        final memos = await repository.getAllMemos(testUserId);

        check(memos.length).equals(1);
        check(memos.first.title).equals('remote');
      },
    );

    test(
      'getAllMemos: オンラインの場合、リモートから取得してもローカルのメモを保持すること（ローカルが新しいか同じ場合）',
      () async {
        final container = createContainer();
        final repository = container.read(memoRepositoryProvider);
        final newerTime = now.add(const Duration(minutes: 1));
        await database
            .into(database.memos)
            .insert(
              MemosCompanion.insert(
                id: '1',
                userId: testUserId,
                title: 'local',
                content: 'local',
                createdAt: now,
                updatedAt: newerTime,
              ),
            );

        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => [
            {
              'id': '1',
              'title': 'remote',
              'content': 'remote content',
              'createdAt': now,
              'updatedAt': now, // older
              'isDeleted': false,
            },
          ],
        );

        final memos = await repository.getAllMemos(testUserId);

        check(memos.length).equals(1);
        check(memos.first.title).equals('local');
      },
    );

    test('getAllMemos: fetchMemos で例外が発生した場合、エラーを適切に処理すること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      final fetchError = Exception('fetch error');
      when(
        () => mockRemoteService.fetchMemos(
          expectedUserId: any(named: 'expectedUserId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenThrow(fetchError);

      final memos = await repository.getAllMemos(testUserId);

      check(memos.length).equals(0); // local is empty
      check(spyTalker.handleCalls).length.equals(1);
      check(spyTalker.handleCalls.first.exception).equals(fetchError);
      check(spyTalker.handleCalls.first.stackTrace).isNotNull();
      check(spyTalker.handleCalls.first.message)
          .equals('Failed to fetch data from the server');
    });

    test(
      'getAllMemos: syncUnsent が false の場合、未送信メモの送信（uploadMemo）をスキップすること',
      () async {
        final container = createContainer();
        final repository = container.read(memoRepositoryProvider);

        // 未送信のローカルメモを直接挿入（isSynced = false）
        await database
            .into(database.memos)
            .insert(
              MemosCompanion.insert(
                id: 'unsent-memo-1',
                userId: testUserId,
                title: '未送信メモ',
                content: '内容',
                createdAt: now,
                updatedAt: now,
                isSynced: const drift.Value(false),
              ),
            );

        // getAllMemos(syncUnsent: false) を呼び出し
        await repository.getAllMemos(testUserId, syncUnsent: false);

        // uploadMemo は一度も呼ばれないこと（未送信メモの送信がスキップされたこと）
        verifyNever(
          () => mockRemoteService.uploadMemo(
            id: any(named: 'id'),
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: any(named: 'expectedUserId'),
          ),
        );
        // リモートからの取得自体は行われること
        verify(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).called(1);
      },
    );

    test('getLocalMemos: オンラインでもリモート取得を行わずローカルの未削除メモのみを返すこと', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: 'local-1',
              userId: testUserId,
              title: 'Local 1',
              content: 'Content 1',
              createdAt: now,
              updatedAt: now,
              isDeleted: const drift.Value(false),
            ),
          );
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: 'local-deleted',
              userId: testUserId,
              title: 'Deleted',
              content: 'Deleted Content',
              createdAt: now,
              updatedAt: now,
              isDeleted: const drift.Value(true),
            ),
          );
      await database
          .into(database.memos)
          .insert(
            MemosCompanion.insert(
              id: 'other-user-memo',
              userId: 'other_user',
              title: 'Other',
              content: 'Other Content',
              createdAt: now,
              updatedAt: now,
              isDeleted: const drift.Value(false),
            ),
          );

      final memos = await repository.getLocalMemos(testUserId);

      check(memos.length).equals(1);
      check(memos.first.id).equals('local-1');
      check(memos.first.userId).equals(testUserId);
      verifyNever(
        () => mockRemoteService.fetchMemos(
          expectedUserId: any(named: 'expectedUserId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      );
    });

    test('memoRepositoryProvider が正しいインスタンスを提供すること', () {
      final container = createContainer();
      final repo = container.read(memoRepositoryProvider);
      check(repo).isA<MemoRepository>();
    });

    test('watchAllMemos: データベースに保存されたメモを Stream で取得でき、変更が通知されること', () async {
      final container = createContainer(isOnline: false);
      final repository = container.read(memoRepositoryProvider);

      final emissions = <List<MemoModel>>[];
      // Streamの購読を開始
      final subscription = repository
          .watchAllMemos(testUserId)
          .listen(emissions.add);

      // 1. 初期状態（空リスト）のイベントが届くのを待つ
      await Future<void>.delayed(const Duration(milliseconds: 10));
      check(emissions.length).equals(1);
      check(emissions.first).isEmpty();

      // 2. 1つ目のメモを追加
      await repository.addMemo('watch1', 'content1', testUserId);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      check(emissions.length).equals(2);
      check(emissions[1].length).equals(1);
      check(emissions[1][0].title).equals('watch1');

      // 3. 2つ目のメモを追加
      await repository.addMemo('watch2', 'content2', testUserId);
      await Future<void>.delayed(const Duration(milliseconds: 10));
      check(emissions.length).equals(3);
      check(emissions[2].length).equals(2);

      // 4. 最新リストに両方のメモが含まれていることを確認
      final titles = emissions[2].map((m) => m.title).toList();
      check(titles).contains('watch1');
      check(titles).contains('watch2');

      // 購読を解除
      await subscription.cancel();
    });

    test(
      'watchFilteredMemos: 指定した条件（クエリ・カテゴリ・未同期）で絞り込まれたメモを Stream で取得できること',
      () async {
        final container = createContainer(isOnline: false);
        final repository = container.read(memoRepositoryProvider);

        // テストデータの準備（オフライン保存のため isSynced は false）
        await repository.addMemo(
          '買物リスト',
          '牛乳を買う',
          testUserId,
          category: MemoCategory.personal,
        );
        await repository.addMemo(
          '仕事のタスク',
          '資料作成',
          testUserId,
          category: MemoCategory.work,
        );

        // 1. クエリ（部分一致）絞り込みの検証
        final queryEmissions = <List<MemoModel>>[];
        final querySub = repository
            .watchFilteredMemos(testUserId, query: '買物')
            .listen(queryEmissions.add);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        check(queryEmissions.last.length).equals(1);
        check(queryEmissions.last.first.title).equals('買物リスト');
        await querySub.cancel();

        // 2. カテゴリ絞り込みの検証
        final categoryEmissions = <List<MemoModel>>[];
        final categorySub = repository
            .watchFilteredMemos(testUserId, category: MemoCategory.work)
            .listen(categoryEmissions.add);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        check(categoryEmissions.last.length).equals(1);
        check(categoryEmissions.last.first.title).equals('仕事のタスク');
        await categorySub.cancel();

        // 3. 未同期（unsyncedOnly: true）絞り込みの検証
        final unsyncedEmissions = <List<MemoModel>>[];
        final unsyncedSub = repository
            .watchFilteredMemos(testUserId, unsyncedOnly: true)
            .listen(unsyncedEmissions.add);
        await Future<void>.delayed(const Duration(milliseconds: 10));
        check(unsyncedEmissions.last.length).equals(2);
        await unsyncedSub.cancel();
      },
    );

    test('fetchAndMergeRemoteMemos: オンラインの場合、リモートから取得してマージすること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);
      when(
        () => mockRemoteService.fetchMemos(
          expectedUserId: any(named: 'expectedUserId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => [
          {
            'id': 'remote_fetch',
            'title': 'fetch_title',
            'content': 'fetch_content',
            'createdAt': now,
            'updatedAt': now,
            'isDeleted': false,
          },
        ],
      );

      await repository.fetchAndMergeRemoteMemos(testUserId);

      final memos = await database.select(database.memos).get();
      check(memos.length).equals(1);
      check(memos.first.id).equals('remote_fetch');
      check(memos.first.userId).equals(testUserId);
      check(memos.first.title).equals('fetch_title');
    });

    test('fetchAndMergeRemoteMemos: リモート更新マージ時に既存のローカルカテゴリが維持されること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);

      // 事前にローカルにカテゴリ付きメモを作成
      await repository.addMemo(
        '既存タイトル',
        '既存本文',
        testUserId,
        category: MemoCategory.work,
      );
      final localMemos = await database.select(database.memos).get();
      final memoId = localMemos.first.id;

      // リモートから更新（より新しい updatedAt）を受信
      final remoteUpdatedAt = now.add(const Duration(minutes: 5));
      when(
        () => mockRemoteService.fetchMemos(
          expectedUserId: any(named: 'expectedUserId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => [
          {
            'id': memoId,
            'title': 'リモート更新タイトル',
            'content': 'リモート更新本文',
            'createdAt': now,
            'updatedAt': remoteUpdatedAt,
            'isDeleted': false,
          },
        ],
      );

      await repository.fetchAndMergeRemoteMemos(testUserId);

      final mergedMemos = await database.select(database.memos).get();
      check(mergedMemos.length).equals(1);
      check(mergedMemos.first.id).equals(memoId);
      check(mergedMemos.first.title).equals('リモート更新タイトル');
      // ローカルで設定していたカテゴリが保持されていること
      check(mergedMemos.first.category).equals(MemoCategory.work);
    });

    test('fetchAndMergeRemoteMemos: '
        '既存メモがある場合、リモート新規メモは重複せず先頭になるsortOrderが割り当てられること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);

      // 事前にローカルにメモを作成（sortOrder: 0）
      await repository.addMemo('既存メモ', '既存内容', testUserId);
      final initialLocalMemos = await database.select(database.memos).get();
      check(initialLocalMemos.first.sortOrder).equals(0);

      // リモートから新規メモが2件届く
      when(
        () => mockRemoteService.fetchMemos(
          expectedUserId: any(named: 'expectedUserId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => [
          {
            'id': 'remote_new_1',
            'title': 'リモート新規1',
            'content': '本文1',
            'createdAt': now.add(const Duration(minutes: 1)),
            'updatedAt': now.add(const Duration(minutes: 1)),
            'isDeleted': false,
          },
          {
            'id': 'remote_new_2',
            'title': 'リモート新規2',
            'content': '本文2',
            'createdAt': now,
            'updatedAt': now,
            'isDeleted': false,
          },
        ],
      );

      await repository.fetchAndMergeRemoteMemos(testUserId);

      final mergedMemos = await database.select(database.memos).get();
      check(mergedMemos.length).equals(3);

      final newMemo1 = mergedMemos.firstWhere((m) => m.id == 'remote_new_1');
      final newMemo2 = mergedMemos.firstWhere((m) => m.id == 'remote_new_2');
      final existingMemo = mergedMemos.firstWhere(
        (m) => m.id == initialLocalMemos.first.id,
      );

      // 既存メモは新規件数分シフトされ、新規メモは0, 1に配置されること
      check(existingMemo.sortOrder).equals(2);
      check(newMemo1.sortOrder).equals(0);
      check(newMemo2.sortOrder).equals(1);
    });

    test('マルチユーザー分離: 異なるユーザーIDのメモは互いに取得・更新・削除されないこと', () async {
      final container = createContainer(isOnline: false);
      final repository = container.read(memoRepositoryProvider);

      // ユーザーA（testUserId）とユーザーB（otherUserId）のメモを追加
      await repository.addMemo('User A Memo', 'Content A', testUserId);
      await repository.addMemo('User B Memo', 'Content B', otherUserId);

      // ユーザーAで取得するとユーザーAのメモのみ返る
      final userAMemos = await repository.getAllMemos(testUserId);
      check(userAMemos.length).equals(1);
      check(userAMemos.first.title).equals('User A Memo');
      check(userAMemos.first.userId).equals(testUserId);

      // ユーザーBで取得するとユーザーBのメモのみ返る
      final userBMemos = await repository.getAllMemos(otherUserId);
      check(userBMemos.length).equals(1);
      check(userBMemos.first.title).equals('User B Memo');
      check(userBMemos.first.userId).equals(otherUserId);

      // ユーザーAがユーザーBのメモIDを指定して更新しようとしても変更されない
      await repository.updateMemo(
        userBMemos.first.id,
        'Hacked Title',
        'Hacked Content',
        testUserId,
      );
      final userBMemosAfterUpdate = await repository.getAllMemos(otherUserId);
      check(userBMemosAfterUpdate.first.title).equals('User B Memo');

      // ユーザーAがユーザーBのメモIDを指定して削除しようとしても削除されない
      await repository.deleteMemo(userBMemos.first.id, testUserId);
      final userBMemosAfterDelete = await repository.getAllMemos(otherUserId);
      check(userBMemosAfterDelete.length).equals(1);
    });

    test('addMemo: 先頭（sortOrder: 0）に追加され、既存メモが後ろにシフトされること', () async {
      final container = createContainer(isOnline: false);
      final repository = container.read(memoRepositoryProvider);

      await repository.addMemo('1つ目のメモ', '内容1', testUserId);
      await repository.addMemo('2つ目のメモ', '内容2', testUserId);

      final memos = await repository.getAllMemos(testUserId);
      check(memos.length).equals(2);

      final secondAdded = memos.firstWhere((m) => m.title == '2つ目のメモ');
      final firstAdded = memos.firstWhere((m) => m.title == '1つ目のメモ');

      // 2つ目（最新）が0、1つ目が1にシフトされていること
      check(secondAdded.sortOrder).equals(0);
      check(firstAdded.sortOrder).equals(1);
    });

    test('fetchAndMergeRemoteMemos後にaddMemoを実行した際、'
        '新規ローカルメモが先頭（0）になり既存メモがシフトされ重複しないこと', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);

      // 1. リモートからメモを2件取り込む（sortOrder: 0, 1）
      when(
        () => mockRemoteService.fetchMemos(
          expectedUserId: any(named: 'expectedUserId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer(
        (_) async => [
          {
            'id': 'remote_1',
            'title': 'リモート1',
            'content': '内容1',
            'createdAt': now,
            'updatedAt': now,
            'isDeleted': false,
          },
          {
            'id': 'remote_2',
            'title': 'リモート2',
            'content': '内容2',
            'createdAt': now.add(const Duration(minutes: 1)),
            'updatedAt': now.add(const Duration(minutes: 1)),
            'isDeleted': false,
          },
        ],
      );

      await repository.fetchAndMergeRemoteMemos(testUserId);
      final remoteMemos = await database.select(database.memos).get();
      check(remoteMemos.length).equals(2);

      // 2. その後、ローカルで新規メモを追加
      await repository.addMemo('ローカルメモ', 'ローカル内容', testUserId);

      final allMemos = await database.select(database.memos).get();
      check(allMemos.length).equals(3);

      final localMemo = allMemos.firstWhere((m) => m.title == 'ローカルメモ');
      final remote1 = allMemos.firstWhere((m) => m.id == 'remote_1');
      final remote2 = allMemos.firstWhere((m) => m.id == 'remote_2');

      // 新規ローカルメモが先頭（0）であり、リモートメモが1, 2にシフトされること
      check(localMemo.sortOrder).equals(0);
      check(remote1.sortOrder).equals(1);
      check(remote2.sortOrder).equals(2);

      // すべてのメモのsortOrderが一意（重複なし）であること
      final sortOrders = allMemos.map((m) => m.sortOrder).toSet();
      check(sortOrders.length).equals(3);
    });

    test('updateSortOrders: 渡されたID順にsortOrderが一括更新されること', () async {
      final container = createContainer(isOnline: false);
      final repository = container.read(memoRepositoryProvider);

      await repository.addMemo('A', 'CA', testUserId);
      await repository.addMemo('B', 'CB', testUserId);

      final memos = await repository.getAllMemos(testUserId);
      final idB = memos.firstWhere((m) => m.title == 'B').id;
      final idA = memos.firstWhere((m) => m.title == 'A').id;

      // 順序を反転（Aを先頭、Bを2番目）
      await repository.updateSortOrders([idA, idB], testUserId);

      final reordered = await repository.getAllMemos(testUserId);
      check(reordered.firstWhere((m) => m.id == idA).sortOrder).equals(0);
      check(reordered.firstWhere((m) => m.id == idB).sortOrder).equals(1);
    });

    test('restoreMemo: オフライン時、論理削除されたメモがisDeleted=falseに復元されること', () async {
      final container = createContainer(isOnline: false);
      final repository = container.read(memoRepositoryProvider);

      await repository.addMemo('削除予定', '内容', testUserId);
      final memos = await repository.getAllMemos(testUserId);
      final memoId = memos.first.id;

      await repository.deleteMemo(memoId, testUserId);
      check((await repository.getAllMemos(testUserId)).isEmpty).isTrue();

      await repository.restoreMemo(memoId, testUserId);
      final restoredMemos = await repository.getAllMemos(testUserId);
      check(restoredMemos.length).equals(1);
      check(restoredMemos.first.id).equals(memoId);
      check(restoredMemos.first.isDeleted).isFalse();
      check(restoredMemos.first.isSynced).isFalse();
    });

    test('restoreMemo: オンライン時、サーバーに復元が送信されisSynced=trueになること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);

      await repository.addMemo('復元オンライン', '内容', testUserId);
      final memos = await repository.getAllMemos(testUserId);
      final memoId = memos.first.id;

      await repository.deleteMemo(memoId, testUserId);
      await repository.restoreMemo(memoId, testUserId);

      final restored = (await repository.getAllMemos(testUserId)).first;
      check(restored.isSynced).isTrue();
      verify(
        () => mockRemoteService.uploadMemo(
          id: memoId,
          title: '復元オンライン',
          content: '内容',
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: false,
          expectedUserId: testUserId,
        ),
      ).called(2); // addMemo時とrestoreMemo時
    });

    test('restoreMemo: オンライン時、サーバー同期が例外を投げた場合にTalkerで捕捉されること', () async {
      final container = createContainer();
      final repository = container.read(memoRepositoryProvider);

      await repository.addMemo('エラーテスト', '内容', testUserId);
      final memos = await repository.getAllMemos(testUserId);
      final memoId = memos.first.id;

      await repository.deleteMemo(memoId, testUserId);

      when(
        () => mockRemoteService.uploadMemo(
          id: memoId,
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: false,
          expectedUserId: testUserId,
        ),
      ).thenThrow(Exception('Server error on restore'));

      await repository.restoreMemo(memoId, testUserId);

      // ローカルでは復元されているがisSyncedはfalse
      final restored = (await repository.getAllMemos(
        testUserId,
        syncUnsent: false,
      )).first;
      check(restored.isDeleted).isFalse();
      check(restored.isSynced).isFalse();
      check(spyTalker.handleCalls.length).equals(1);
      check(spyTalker.handleCalls.first.message)
          .equals('Failed to restore data on the server');
    });

    group('deleteMemo / restoreMemo のバックグラウンド同期と順序保証', () {
      test('waitForRemoteSync=false時はローカル削除完了後に即返却され、'
          '削除通信中にrestoreMemoしても削除→復元の順で送信されisSyncedが正しく保たれること', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final repository = container.read(memoRepositoryProvider);

        await repository.addMemo('順序テスト', '内容', testUserId);
        final memoId = (await repository.getAllMemos(testUserId)).first.id;

        final deleteUploadCompleter = Completer<UploadedMemoTimestamps?>();
        final restoreUploadCompleter = Completer<UploadedMemoTimestamps?>();
        final uploadSequence = <bool>[];

        when(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) {
          uploadSequence.add(true);
          return deleteUploadCompleter.future;
        });
        when(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) {
          uploadSequence.add(false);
          return restoreUploadCompleter.future;
        });

        // リモート通信完了を待たずにローカル削除の完了時点で戻る
        await repository.deleteMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await Future<void>.delayed(Duration.zero);

        var current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isTrue();
        check(current.isSynced).isFalse();
        check(uploadSequence).deepEquals([true]);

        // 削除通信が未完了のまま Undo 復元を実行
        await repository.restoreMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await Future<void>.delayed(Duration.zero);

        current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isFalse();
        check(current.isSynced).isFalse();
        // 先行する削除通信が完了するまで、復元通信はまだ開始されない
        check(uploadSequence).deepEquals([true]);

        // 削除通信が完了しても後続の復元トークンがあるため isSynced は true にならない
        deleteUploadCompleter.complete();
        await Future<void>.delayed(Duration.zero);

        check(uploadSequence).deepEquals([true, false]);
        current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isSynced).isFalse();

        // 復元通信が完了した時点で初めて isSynced=true になる
        restoreUploadCompleter.complete();
        await Future<void>.delayed(Duration.zero);

        current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isFalse();
        check(current.isSynced).isTrue();
      });

      test('削除通信が失敗しても、後続のrestoreMemoの通信は遮断されず実行されること', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final repository = container.read(memoRepositoryProvider);

        await repository.addMemo('失敗継続テスト', '内容', testUserId);
        final memoId = (await repository.getAllMemos(testUserId)).first.id;

        final deleteUploadCompleter = Completer<UploadedMemoTimestamps?>();
        when(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) => deleteUploadCompleter.future);

        await repository.deleteMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await repository.restoreMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );

        deleteUploadCompleter.completeError(Exception('delete error'));
        await Future<void>.delayed(Duration.zero);

        final current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isFalse();
        check(current.isSynced).isTrue();
        check(spyTalker.handleCalls.first.message)
            .equals('Failed to delete data on the server');
        verify(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).called(2); // addMemo と restoreMemo
      });

      test(
        'memoRepositoryProviderが再生成されてもmemoSyncQueueProviderにより順序が保証されること',
        () async {
          final container = createContainer();
          addTearDown(container.dispose);
          final repo1 = container.read(memoRepositoryProvider);

          await repo1.addMemo('再生成テスト', '内容', testUserId);
          final memoId = (await repo1.getAllMemos(testUserId)).first.id;

          final deleteCompleter = Completer<UploadedMemoTimestamps?>();
          final uploadSequence = <bool>[];
          when(
            () => mockRemoteService.uploadMemo(
              id: memoId,
              title: any(named: 'title'),
              content: any(named: 'content'),
              createdAt: any(named: 'createdAt'),
              updatedAt: any(named: 'updatedAt'),
              isDeleted: true,
              expectedUserId: testUserId,
            ),
          ).thenAnswer((_) {
            uploadSequence.add(true);
            return deleteCompleter.future;
          });
          when(
            () => mockRemoteService.uploadMemo(
              id: memoId,
              title: any(named: 'title'),
              content: any(named: 'content'),
              createdAt: any(named: 'createdAt'),
              updatedAt: any(named: 'updatedAt'),
              isDeleted: false,
              expectedUserId: testUserId,
            ),
          ).thenAnswer((_) async {
            uploadSequence.add(false);
            return null;
          });

          await repo1.deleteMemo(memoId, testUserId, waitForRemoteSync: false);
          await Future<void>.delayed(Duration.zero);

          // Repository が再生成されて別のインスタンスになっても同一キューが共有される
          container.invalidate(memoRepositoryProvider);
          final repo2 = container.read(memoRepositoryProvider);

          await repo2.restoreMemo(memoId, testUserId, waitForRemoteSync: false);
          await Future<void>.delayed(Duration.zero);

          // まだ削除通信完了前のため復元通信は開始されない
          check(uploadSequence).deepEquals([true]);

          deleteCompleter.complete();
          await Future<void>.delayed(Duration.zero);
          check(uploadSequence).deepEquals([true, false]);
        },
      );

      test('削除通信中にsyncUnsentMemosとrestoreMemoを行い復元通信が失敗した場合、'
          '古い削除状態は送信されずisSynced=falseのまま維持されること', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final repository = container.read(memoRepositoryProvider);

        await repository.addMemo('手動同期競合テスト', '内容', testUserId);
        final memoId = (await repository.getAllMemos(testUserId)).first.id;

        final deleteCompleter = Completer<UploadedMemoTimestamps?>();
        final uploadSequence = <bool>[];
        when(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) {
          uploadSequence.add(true);
          return deleteCompleter.future;
        });

        // 削除通信を開始（HTTP待機中）
        await repository.deleteMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await Future<void>.delayed(Duration.zero);
        check(uploadSequence).deepEquals([true]);

        // 削除通信の待機中に手動同期を開始（キューで待機する）
        final syncFuture = repository.syncUnsentMemos(testUserId);
        await Future<void>.delayed(Duration.zero);
        check(uploadSequence).deepEquals([true]);

        // その後 Undo を行い、復元通信は失敗するよう設定する
        when(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) async {
          uploadSequence.add(false);
          throw Exception('restore error');
        });
        await repository.restoreMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await Future<void>.delayed(Duration.zero);
        check(uploadSequence).deepEquals([true]);

        // 先行する削除通信が完了したあと、古い削除状態の再送は起きないこと
        deleteCompleter.complete();
        await syncFuture;
        await Future<void>.delayed(Duration.zero);

        verify(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: testUserId,
          ),
        ).called(1);

        final current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isFalse();
        check(current.isSynced).isFalse();
      });

      test('syncUnsentMemosの削除状態送信中にrestoreMemoを実行し、'
          '手動同期成功・復元通信失敗となった場合もisSynced=falseが保たれ再送できること', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final repository = container.read(memoRepositoryProvider);

        await database.memosDao.insertMemo(
          MemosCompanion.insert(
            id: 'unsent-del-1',
            userId: testUserId,
            title: '未送信削除メモ',
            content: '内容',
            createdAt: now,
            updatedAt: now,
            isDeleted: const drift.Value(true),
            isSynced: const drift.Value(false),
          ),
        );

        final syncCompleter = Completer<UploadedMemoTimestamps?>();
        when(
          () => mockRemoteService.uploadMemo(
            id: 'unsent-del-1',
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) => syncCompleter.future);

        when(
          () => mockRemoteService.uploadMemo(
            id: 'unsent-del-1',
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).thenThrow(Exception('restore error'));

        // 手動同期で isDeleted=true を送信開始（待機中）
        final syncFuture = repository.syncUnsentMemos(testUserId);
        await Future<void>.delayed(Duration.zero);

        // 送信待機中に Undo 復元を実行
        await repository.restoreMemo(
          'unsent-del-1',
          testUserId,
          waitForRemoteSync: false,
        );

        // 手動同期（古い削除状態）が成功し、続く復元通信は失敗する
        syncCompleter.complete();
        await syncFuture;
        await Future<void>.delayed(Duration.zero);

        // 古い削除状態の送信成功で isSynced=true に上書きされていないこと
        var current = await database.memosDao.getMemoById(
          'unsent-del-1',
          testUserId,
        );
        check(current.isDeleted).isFalse();
        check(current.isSynced).isFalse();

        // 次回の手動同期が成功すれば未同期のまま残っていた復元状態を再送できること
        when(
          () => mockRemoteService.uploadMemo(
            id: 'unsent-del-1',
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) async => null);
        await repository.syncUnsentMemos(testUserId);

        current = await database.memosDao.getMemoById(
          'unsent-del-1',
          testUserId,
        );
        check(current.isDeleted).isFalse();
        check(current.isSynced).isTrue();
      });

      test('削除通信待機中にsyncUnsentMemosが呼ばれても、先行削除が成功した場合は重複送信をスキップすること', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final repository = container.read(memoRepositoryProvider);

        await repository.addMemo('重複スキップテスト', '内容', testUserId);
        final memoId = (await repository.getAllMemos(testUserId)).first.id;

        final deleteCompleter = Completer<UploadedMemoTimestamps?>();
        when(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) => deleteCompleter.future);

        await repository.deleteMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await Future<void>.delayed(Duration.zero);

        final syncFuture = repository.syncUnsentMemos(testUserId);
        await Future<void>.delayed(Duration.zero);

        deleteCompleter.complete();
        await syncFuture;

        verify(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: testUserId,
          ),
        ).called(1);
        final current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isTrue();
        check(current.isSynced).isTrue();
      });

      test('削除通信待機中に別ユーザーへ切り替わった場合、後続のrestoreMemoタスクは送信されず'
          'isSynced=falseのまま保たれ本人再ログイン後に再送できること', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final repository = container.read(memoRepositoryProvider);

        await repository.addMemo('切替テスト', '内容', testUserId);
        final memoId = (await repository.getAllMemos(testUserId)).first.id;

        final deleteCompleter = Completer<UploadedMemoTimestamps?>();
        when(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) => deleteCompleter.future);

        // 削除通信を開始（HTTP待機中）
        await repository.deleteMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await Future<void>.delayed(Duration.zero);

        // 削除通信待機中に Undo 復元をキューへ登録
        await repository.restoreMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );

        // ログアウト → 別ユーザーへ切り替え
        container.read(_testUserIdProvider.notifier).userId = null;
        container.read(_testUserIdProvider.notifier).userId = otherUserId;
        // 再構築後も同一キュー・最新認証状態が参照されること
        container.invalidate(memoRepositoryProvider);

        // 先行していた削除通信が完了する
        deleteCompleter.complete();
        await Future<void>.delayed(Duration.zero);

        // addMemo 時の 1 回以外、別ユーザー権限での restore 送信は行われていないこと
        verify(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).called(1);

        // 別ユーザー切り替え中に通信が行われず、isSynced=false のまま保たれていること
        var current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isFalse();
        check(current.isSynced).isFalse();

        // 元のユーザーが再ログインして手動同期すると安全に再送されること
        container.read(_testUserIdProvider.notifier).userId = testUserId;
        await container
            .read(memoRepositoryProvider)
            .syncUnsentMemos(testUserId);

        current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isFalse();
        check(current.isSynced).isTrue();
        verify(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).called(1);
      });

      test('キュー待機中にProviderContainerが破棄されても破棄済みRef例外を起こさず'
          '後続の削除リモート送信を省略すること', () async {
        final container = createContainer();
        final repository = container.read(memoRepositoryProvider);

        await repository.addMemo('破棄テスト', '内容', testUserId);
        final memoId = (await repository.getAllMemos(testUserId)).first.id;

        final firstDeleteCompleter = Completer<UploadedMemoTimestamps?>();
        when(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) => firstDeleteCompleter.future);

        // 1つ目の削除通信を待機中にする
        await repository.deleteMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await Future<void>.delayed(Duration.zero);

        // 復元後に再削除をキューへ積み、後続削除タスクがキュー待ちになる状態を作る
        final restoreCompleter = Completer<UploadedMemoTimestamps?>();
        when(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) => restoreCompleter.future);

        await repository.restoreMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await repository.deleteMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );

        // 先行タスクをエラーで終わらせる前にコンテナを破棄（!ref.mounted）
        container.dispose();
        firstDeleteCompleter.complete();
        restoreCompleter.complete();
        await Future<void>.delayed(Duration.zero);

        // 破棄後は後続の restore / delete 送信が呼ばれないこと
        verify(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: testUserId,
          ),
        ).called(1);
        verify(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).called(1); // addMemo 時の 1 回のみ
        final current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isTrue();
        check(current.isSynced).isFalse();
      });

      test('DB取得中（getMemoById）に別ユーザーへ切り替わった場合、'
          'deleteMemoのリモート送信を省略してisSynced=falseを保ち本人再ログイン後に再送できること', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final dbCompleter = Completer<void>();
        var shouldDelayDb = false;
        final hookedDao = _HookedMemosDao(
          database,
          onBeforeGetMemoById: () async {
            if (shouldDelayDb) {
              await dbCompleter.future;
            }
          },
        );
        final repository = MemoRepository(
          dao: hookedDao,
          remote: mockRemoteService,
          clock: container.read(clockProvider),
          talker: spyTalker,
          isOnline: true,
          uuid: container.read(uuidProvider),
          syncQueue: container.read(memoSyncQueueProvider),
          currentUserId: container.read(memoAuthUserIdReaderProvider),
        );

        await repository.addMemo('DB待機削除テスト', '内容', testUserId);
        final memoId = (await repository.getAllMemos(testUserId)).first.id;

        shouldDelayDb = true;
        final deleteFuture = repository.deleteMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await Future<void>.delayed(Duration.zero);

        // getMemoById 待機中に別ユーザーへ切り替える
        container.read(_testUserIdProvider.notifier).userId = otherUserId;
        dbCompleter.complete();
        await deleteFuture;
        await Future<void>.delayed(Duration.zero);

        verifyNever(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: true,
            expectedUserId: any(named: 'expectedUserId'),
          ),
        );
        var current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isTrue();
        check(current.isSynced).isFalse();

        // 元のユーザーが再ログインして同期すれば安全に再送される
        shouldDelayDb = false;
        container.read(_testUserIdProvider.notifier).userId = testUserId;
        await repository.syncUnsentMemos(testUserId);

        current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isSynced).isTrue();
      });

      test('DB取得中（getMemosByIds）に別ユーザーへ切り替わった場合、'
          'syncUnsentMemosのリモート送信を省略してisSynced=falseを保つこと', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final dbCompleter = Completer<void>();
        final hookedDao = _HookedMemosDao(
          database,
          onBeforeGetMemosByIds: () => dbCompleter.future,
        );
        final repository = MemoRepository(
          dao: hookedDao,
          remote: mockRemoteService,
          clock: container.read(clockProvider),
          talker: spyTalker,
          isOnline: true,
          uuid: container.read(uuidProvider),
          syncQueue: container.read(memoSyncQueueProvider),
          currentUserId: container.read(memoAuthUserIdReaderProvider),
        );

        await database.memosDao.insertMemo(
          MemosCompanion.insert(
            id: 'unsent-db-switch',
            userId: testUserId,
            title: '未送信',
            content: '内容',
            createdAt: now,
            updatedAt: now,
            isSynced: const drift.Value(false),
          ),
        );

        final syncFuture = repository.syncUnsentMemos(testUserId);
        await Future<void>.delayed(Duration.zero);

        // getMemosByIds 待機中に別ユーザーへ切り替える
        container.read(_testUserIdProvider.notifier).userId = otherUserId;
        dbCompleter.complete();
        await syncFuture;

        verifyNever(
          () => mockRemoteService.uploadMemo(
            id: 'unsent-db-switch',
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: any(named: 'expectedUserId'),
          ),
        );
        final current = await database.memosDao.getMemoById(
          'unsent-db-switch',
          testUserId,
        );
        check(current.isSynced).isFalse();
      });

      test('DB取得中（getMemoById）に別ユーザーへ切り替わった場合、'
          'updateMemoのリモート送信を省略してisSynced=falseを保つこと', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final dbCompleter = Completer<void>();
        var shouldDelayDb = false;
        final hookedDao = _HookedMemosDao(
          database,
          onBeforeGetMemoById: () async {
            if (shouldDelayDb) {
              await dbCompleter.future;
            }
          },
        );
        final repository = MemoRepository(
          dao: hookedDao,
          remote: mockRemoteService,
          clock: container.read(clockProvider),
          talker: spyTalker,
          isOnline: true,
          uuid: container.read(uuidProvider),
          syncQueue: container.read(memoSyncQueueProvider),
          currentUserId: container.read(memoAuthUserIdReaderProvider),
        );

        await repository.addMemo('更新DBテスト', '旧内容', testUserId);
        final memoId = (await repository.getAllMemos(testUserId)).first.id;

        shouldDelayDb = true;
        final updateFuture = repository.updateMemo(
          memoId,
          '新タイトル',
          '新内容',
          testUserId,
        );
        await Future<void>.delayed(Duration.zero);

        container.read(_testUserIdProvider.notifier).userId = otherUserId;
        dbCompleter.complete();
        await updateFuture;

        verify(
          () => mockRemoteService.uploadMemo(
            id: memoId,
            title: '更新DBテスト',
            content: '旧内容',
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).called(1); // addMemo のみで updateMemo の送信はされない
        final current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.title).equals('新タイトル');
        check(current.isSynced).isFalse();
      });

      test('認証情報取得前（TokenInterceptor実行直前）に別ユーザーへ切り替わった場合、'
          'HTTP送信を行わずisSynced=falseを保ち本人再ログイン後に送信できること', () async {
        var storageUserId = testUserId;
        var storageToken = 'token-a';
        var switchBeforeTokenInterceptor = false;
        final sentRequests = <(String method, String path, String? auth)>[];

        final mockStorage = MockTokenStorage();
        when(mockStorage.getUserId).thenAnswer((_) async => storageUserId);
        when(mockStorage.getAccessToken).thenAnswer((_) async => storageToken);

        final adapter = _RecordingHttpClientAdapter((options) async {
          sentRequests.add((
            options.method,
            options.path,
            options.headers['Authorization'] as String?,
          ));
          return ResponseBody.fromString('', 200);
        });

        final baseDio = Dio(BaseOptions(baseUrl: 'https://example.com'))
          ..httpClientAdapter = adapter;
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            clockProvider.overrideWithValue(() => now),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
            tokenStorageInternalProvider.overrideWithValue(mockStorage),
            baseDioProvider.overrideWithValue(baseDio),
            tokenRefreshCallbackProvider.overrideWithValue((_) async => false),
          ],
        );
        addTearDown(container.dispose);

        final mainDio = Dio(BaseOptions(baseUrl: 'https://example.com'))
          ..httpClientAdapter = adapter
          ..interceptors.addAll([
            InterceptorsWrapper(
              onRequest: (options, handler) {
                if (switchBeforeTokenInterceptor) {
                  // DB取得完了後、TokenInterceptorの認証情報取得直前に別ユーザーへ切り替え
                  container.read(_testUserIdProvider.notifier).userId =
                      otherUserId;
                  storageUserId = otherUserId;
                  storageToken = 'token-b';
                }
                handler.next(options);
              },
            ),
            container.read(tokenInterceptorProvider),
            container.read(dioInterceptorProvider),
          ]);

        final repository = MemoRepository(
          dao: database.memosDao,
          remote: MemoRemoteService(DioApiClient(mainDio)),
          clock: container.read(clockProvider),
          talker: spyTalker,
          isOnline: true,
          uuid: container.read(uuidProvider),
          syncQueue: container.read(memoSyncQueueProvider),
          currentUserId: container.read(memoAuthUserIdReaderProvider),
        );

        await repository.addMemo('認証直前切替', '内容', testUserId);
        final memoId = (await database.memosDao.getAllMemos(testUserId))
            .first
            .id;
        check(sentRequests.length).equals(1);
        check(sentRequests.single.$3).equals('Bearer token-a');

        switchBeforeTokenInterceptor = true;
        await repository.deleteMemo(memoId, testUserId);

        // TokenInterceptor の getUserId() 確認で拒否されるため、
        // getAccessToken()・追加の HTTP 送信・token-b 参照は一切起きない
        check(sentRequests.length).equals(1);
        verify(mockStorage.getUserId).called(greaterThanOrEqualTo(3));
        verify(mockStorage.getAccessToken).called(1); // addMemo 時のみ
        check(spyTalker.handleCalls).isEmpty();
        var current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isTrue();
        check(current.isSynced).isFalse();

        // 元のユーザー再ログイン後に同期すると Bearer token-a で安全に再送される
        switchBeforeTokenInterceptor = false;
        container.read(_testUserIdProvider.notifier).userId = testUserId;
        storageUserId = testUserId;
        storageToken = 'token-a';
        await repository.syncUnsentMemos(testUserId);

        check(sentRequests.length).equals(2);
        check(sentRequests.last)
            .equals(('PUT', '/memos/$memoId', 'Bearer token-a'));
        current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isSynced).isTrue();
      });

      test('同一秒内でサブ秒を含む削除成功・復元失敗の後にmergeRemoteMemosが実行されても、'
          'サーバー採番時刻との比較で未同期の復元が保持・再送されること', () async {
        final createdTime = DateTime.utc(2026, 11, 14, 0, 59, 0, 450);
        final serverCreatedTime = DateTime.utc(2026, 11, 14, 0, 59, 0, 600);
        final deleteClockTime = DateTime.utc(2026, 11, 14, 1, 0, 0, 200);
        final serverDeleteTime = DateTime.utc(2026, 11, 14, 1, 0, 0, 500);
        final restoreClockTime = DateTime.utc(2026, 11, 14, 1, 0, 0, 800);
        final serverRestoreTime = DateTime.utc(2026, 11, 14, 1, 0, 1, 100);
        check(serverDeleteTime.isAfter(deleteClockTime)).isTrue();
        check(restoreClockTime.isAfter(serverDeleteTime)).isTrue();
        var currentClock = createdTime;
        var currentServerClock = serverCreatedTime;

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            clockProvider.overrideWithValue(() => currentClock),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        addTearDown(container.dispose);

        final serverMemos = <String, Map<String, dynamic>>{};
        final uploadedRecords =
            <({bool isDeleted, DateTime createdAt, DateTime updatedAt})>[];
        var shouldFailRestore = false;

        when(
          () => mockRemoteService.uploadMemo(
            id: any(named: 'id'),
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: testUserId,
          ),
        ).thenAnswer((invocation) async {
          final id = invocation.namedArguments[#id] as String;
          final title = invocation.namedArguments[#title] as String;
          final content = invocation.namedArguments[#content] as String;
          final isDeleted = invocation.namedArguments[#isDeleted] as bool;
          final uploadedCreatedAt =
              invocation.namedArguments[#createdAt] as DateTime;
          final uploadedUpdatedAt =
              invocation.namedArguments[#updatedAt] as DateTime;
          if (!isDeleted && shouldFailRestore) {
            throw Exception('restore upload failed');
          }
          uploadedRecords.add((
            isDeleted: isDeleted,
            createdAt: uploadedCreatedAt,
            updatedAt: uploadedUpdatedAt,
          ));

          // 実APIと同じくクライアント時刻ではなくサーバー採番時刻を保存・返却する
          final existing = serverMemos[id];
          final assignedCreatedAt = existing != null
              ? existing['createdAt'] as DateTime
              : currentServerClock;
          final assignedUpdatedAt = currentServerClock;
          serverMemos[id] = {
            'id': id,
            'title': title,
            'content': content,
            'createdAt': assignedCreatedAt,
            'updatedAt': assignedUpdatedAt,
            'isDeleted': isDeleted,
          };
          return (createdAt: assignedCreatedAt, updatedAt: assignedUpdatedAt);
        });

        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => [
            for (final memo in serverMemos.values)
              Map<String, dynamic>.from(memo),
          ],
        );

        final repository = container.read(memoRepositoryProvider);
        await repository.addMemo('サブ秒テスト', '本文', testUserId);
        final memoId = (await database.memosDao.getAllMemos(testUserId))
            .first
            .id;

        // 1. 削除をサブ秒（01:00:00.200Z）で実行し、サーバー採番時刻（.500Z）がローカルへ反映されること
        currentClock = deleteClockTime;
        currentServerClock = serverDeleteTime;
        await repository.deleteMemo(memoId, testUserId);

        final deletedLocal = await database.memosDao.getMemoById(
          memoId,
          testUserId,
        );
        check(deletedLocal.updatedAtMicros)
            .equals(serverDeleteTime.microsecondsSinceEpoch);
        check(uploadedRecords.last.isDeleted).isTrue();
        check(uploadedRecords.last.updatedAt).equals(deleteClockTime);

        // 2. 同じ秒（01:00:00.800Z）で復元を実行し、リモート送信だけ失敗させる
        currentClock = restoreClockTime;
        shouldFailRestore = true;
        await repository.restoreMemo(memoId, testUserId);

        var restoredLocal = await database.memosDao.getMemoById(
          memoId,
          testUserId,
        );
        check(restoredLocal.isDeleted).isFalse();
        check(restoredLocal.isSynced).isFalse();
        check(restoredLocal.updatedAtMicros)
            .equals(restoreClockTime.microsecondsSinceEpoch);

        // 3. リモートがサーバー採番の削除時刻（.500）を返しても未同期の復元を維持すること
        await repository.fetchAndMergeRemoteMemos(testUserId);

        restoredLocal = await database.memosDao.getMemoById(memoId, testUserId);
        check(restoredLocal.isDeleted).isFalse();
        check(restoredLocal.isSynced).isFalse();
        check(restoredLocal.updatedAtMicros)
            .equals(restoreClockTime.microsecondsSinceEpoch);
        final localModels = await repository.getLocalMemos(testUserId);
        check(localModels.single.updatedAt.toUtc()).equals(restoreClockTime);

        // 4. 通信回復後の同期で未同期の復元が再送され、サーバー採番時刻で同期済みになること
        shouldFailRestore = false;
        currentServerClock = serverRestoreTime;
        await repository.syncUnsentMemos(testUserId);

        restoredLocal = await database.memosDao.getMemoById(memoId, testUserId);
        check(restoredLocal.isDeleted).isFalse();
        check(restoredLocal.isSynced).isTrue();
        check(restoredLocal.updatedAtMicros)
            .equals(serverRestoreTime.microsecondsSinceEpoch);
        check(uploadedRecords.last.isDeleted).isFalse();
        check(uploadedRecords.last.updatedAt.toUtc()).equals(restoreClockTime);
      });

      test('削除通信を停止した状態でUndoし、サーバーで削除時刻が復元時刻より後に採番され'
          '復元送信が失敗しても未同期の復元が上書きされず再送できること', () async {
        final createdTime = DateTime.utc(2026, 11, 14, 0, 59);
        final serverCreatedTime = DateTime.utc(2026, 11, 14, 0, 59, 1);
        final deleteClockTime = DateTime.utc(2026, 11, 14, 1, 0, 0, 200);
        final restoreClockTime = DateTime.utc(2026, 11, 14, 1, 0, 0, 800);
        // 削除通信が Undo より後にサーバーへ到達したため、サーバー採番時刻が復元時刻より後になる
        final serverDeleteTime = DateTime.utc(2026, 11, 14, 1, 0, 1, 200);
        final serverRestoreTime = DateTime.utc(2026, 11, 14, 1, 0, 2, 100);
        final serverSubsequentDeleteTime = DateTime.utc(
          2026,
          11,
          14,
          1,
          0,
          3,
          500,
        );
        check(serverDeleteTime.isAfter(restoreClockTime)).isTrue();

        var currentClock = createdTime;
        var currentServerClock = serverCreatedTime;
        var shouldFailRestore = false;
        final deleteUploadStarted = Completer<void>();
        final deleteUploadGate = Completer<void>();
        final serverMemos = <String, Map<String, dynamic>>{};

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            clockProvider.overrideWithValue(() => currentClock),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        addTearDown(container.dispose);

        when(
          () => mockRemoteService.uploadMemo(
            id: any(named: 'id'),
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: testUserId,
          ),
        ).thenAnswer((invocation) async {
          final id = invocation.namedArguments[#id] as String;
          final title = invocation.namedArguments[#title] as String;
          final content = invocation.namedArguments[#content] as String;
          final isDeleted = invocation.namedArguments[#isDeleted] as bool;

          if (isDeleted && !deleteUploadGate.isCompleted) {
            deleteUploadStarted.complete();
            await deleteUploadGate.future;
          }
          if (!isDeleted && shouldFailRestore) {
            throw Exception('restore upload failed');
          }

          final existing = serverMemos[id];
          final assignedCreatedAt = existing != null
              ? existing['createdAt'] as DateTime
              : currentServerClock;
          final assignedUpdatedAt = currentServerClock;
          serverMemos[id] = {
            'id': id,
            'title': title,
            'content': content,
            'createdAt': assignedCreatedAt,
            'updatedAt': assignedUpdatedAt,
            'isDeleted': isDeleted,
          };
          return (createdAt: assignedCreatedAt, updatedAt: assignedUpdatedAt);
        });

        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => [
            for (final memo in serverMemos.values)
              Map<String, dynamic>.from(memo),
          ],
        );

        final repository = container.read(memoRepositoryProvider);
        await repository.addMemo('遅延削除テスト', '本文', testUserId);
        final memoId = (await database.memosDao.getAllMemos(testUserId))
            .first
            .id;

        // 1. 削除を開始し、削除通信を途中で停止させる
        currentClock = deleteClockTime;
        await repository.deleteMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await deleteUploadStarted.future;

        // 2. 削除通信が停止している間に Undo（restoreMemo）を実行し、復元送信が失敗する状態にする
        currentClock = restoreClockTime;
        shouldFailRestore = true;
        await repository.restoreMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );

        // 3. Undo の後に削除通信が完了し、サーバーが復元時刻より後の時刻で削除を採番。続く復元送信は失敗する
        currentServerClock = serverDeleteTime;
        deleteUploadGate.complete();
        await Future<void>.delayed(const Duration(milliseconds: 20));

        var localMemo = await database.memosDao.getMemoById(memoId, testUserId);
        check(localMemo.isDeleted).isFalse();
        check(localMemo.isSynced).isFalse();
        check(localMemo.updatedAtMicros)
            .equals(restoreClockTime.microsecondsSinceEpoch);
        check(serverMemos[memoId]!['isDeleted']).equals(true);
        check(serverMemos[memoId]!['updatedAt']).equals(serverDeleteTime);

        // 4. 復元送信が依然失敗する状態でリモート取得・マージしても、未同期の復元は上書きされないこと
        await repository.fetchAndMergeRemoteMemos(
          testUserId,
          syncUnsent: false,
        );
        await repository.fetchAndMergeRemoteMemos(testUserId);

        localMemo = await database.memosDao.getMemoById(memoId, testUserId);
        check(localMemo.isDeleted).isFalse();
        check(localMemo.isSynced).isFalse();
        check(localMemo.updatedAtMicros)
            .equals(restoreClockTime.microsecondsSinceEpoch);

        // 5. 通信回復後の再送で復元が成功し、サーバー採番時刻と整合した同期済み状態になること
        shouldFailRestore = false;
        currentServerClock = serverRestoreTime;
        await repository.syncUnsentMemos(testUserId);

        localMemo = await database.memosDao.getMemoById(memoId, testUserId);
        check(localMemo.isDeleted).isFalse();
        check(localMemo.isSynced).isTrue();
        check(localMemo.updatedAtMicros)
            .equals(serverRestoreTime.microsecondsSinceEpoch);
        check(serverMemos[memoId]!['isDeleted']).equals(false);

        // 6. 同期済みとなった後であれば、別端末によるさらに新しいサーバー削除も正常に取り込まれること
        serverMemos[memoId] = {
          ...serverMemos[memoId]!,
          'updatedAt': serverSubsequentDeleteTime,
          'isDeleted': true,
        };
        await repository.fetchAndMergeRemoteMemos(testUserId);

        localMemo = await database.memosDao.getMemoById(memoId, testUserId);
        check(localMemo.isDeleted).isTrue();
        check(localMemo.isSynced).isTrue();
        check(localMemo.updatedAtMicros)
            .equals(serverSubsequentDeleteTime.microsecondsSinceEpoch);
      });

      test('別端末で削除（同期済み）を取得した後、同秒内の復元（サブ秒更新および同一updatedAt更新）を'
          '取得するとローカルに復元が反映されること', () async {
        final createdTime = DateTime(2026, 11, 14, 9, 59);
        final deleteSubSecTime = DateTime(2026, 11, 14, 10, 0, 0, 200);
        final restoreSubSecTime = DateTime(2026, 11, 14, 10, 0, 0, 700);
        final sameTimestampTime = DateTime(2026, 11, 14, 10, 0, 0, 500);

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        addTearDown(container.dispose);

        final repository = container.read(memoRepositoryProvider);

        // 1. 端末Bで他端末による削除（サブ秒 / 同一秒同値）を取得する
        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => [
            {
              'id': 'remote-memo-subsec',
              'title': '別端末メモ1',
              'content': '本文1',
              'createdAt': createdTime,
              'updatedAt': deleteSubSecTime,
              'isDeleted': true,
            },
            {
              'id': 'remote-memo-same-ts',
              'title': '別端末メモ2',
              'content': '本文2',
              'createdAt': createdTime,
              'updatedAt': sameTimestampTime,
              'isDeleted': true,
            },
          ],
        );

        var activeMemos = await repository.getAllMemos(testUserId);
        check(activeMemos).isEmpty();

        // 2. 同秒内に他端末で復元されたデータを受信する
        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => [
            {
              'id': 'remote-memo-subsec',
              'title': '別端末メモ1',
              'content': '本文1',
              'createdAt': createdTime,
              'updatedAt': restoreSubSecTime,
              'isDeleted': false,
            },
            {
              'id': 'remote-memo-same-ts',
              'title': '別端末メモ2',
              'content': '本文2',
              'createdAt': createdTime,
              'updatedAt': sameTimestampTime,
              'isDeleted': false,
            },
          ],
        );

        activeMemos = await repository.getAllMemos(testUserId);
        check(activeMemos.length).equals(2);
        final byId = {for (final memo in activeMemos) memo.id: memo};
        check(byId['remote-memo-subsec']!.isDeleted).isFalse();
        check(byId['remote-memo-subsec']!.isSynced).isTrue();
        check(byId['remote-memo-subsec']!.updatedAt).equals(restoreSubSecTime);
        check(byId['remote-memo-same-ts']!.isDeleted).isFalse();
        check(byId['remote-memo-same-ts']!.isSynced).isTrue();
        check(byId['remote-memo-same-ts']!.updatedAt).equals(sameTimestampTime);
      });

      test('updatedAtMicrosがNULL（v5移行直後）の未同期メモに対して'
          'getLocalMemosとsyncUnsentMemosがupdatedAtへフォールバックすること', () async {
        final fallbackTime = DateTime(2026, 11, 14, 10);
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        addTearDown(container.dispose);

        await database.memosDao.insertMemo(
          MemosCompanion.insert(
            id: 'memo-legacy-null-micros',
            userId: testUserId,
            title: 'レガシー',
            content: '本文',
            createdAt: fallbackTime,
            updatedAt: fallbackTime,
            updatedAtMicros: const drift.Value(null),
          ),
        );

        when(
          () => mockRemoteService.uploadMemo(
            id: 'memo-legacy-null-micros',
            title: 'レガシー',
            content: '本文',
            createdAt: fallbackTime,
            updatedAt: fallbackTime,
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) async => null);

        final repository = container.read(memoRepositoryProvider);
        final local = await repository.getLocalMemos(testUserId);
        check(local.single.updatedAt).equals(fallbackTime);

        await repository.syncUnsentMemos(testUserId);
        verify(
          () => mockRemoteService.uploadMemo(
            id: 'memo-legacy-null-micros',
            title: 'レガシー',
            content: '本文',
            createdAt: fallbackTime,
            updatedAt: fallbackTime,
            isDeleted: false,
            expectedUserId: testUserId,
          ),
        ).called(1);
        final synced = await database.memosDao.getMemoById(
          'memo-legacy-null-micros',
          testUserId,
        );
        check(synced.isSynced).isTrue();
      });

      test('fetchMemos待機中に同一updatedAtでローカル復元とリモート送信が完了した場合、'
          '遅延した古い削除取得結果で復元が取り消されないこと', () async {
        final createdTime = DateTime(2026, 11, 14, 9, 59);
        final sameTime = DateTime(2026, 11, 14, 10, 0, 0, 500);
        var currentClock = createdTime;

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            clockProvider.overrideWithValue(() => currentClock),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        addTearDown(container.dispose);

        when(
          () => mockRemoteService.uploadMemo(
            id: any(named: 'id'),
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) async => null);

        final repository = container.read(memoRepositoryProvider);
        await repository.addMemo('競合レーステスト', '本文', testUserId);
        final memoId = (await database.memosDao.getAllMemos(testUserId))
            .first
            .id;

        // 1. sameTime で削除済み・同期済みの状態を作成
        currentClock = sameTime;
        await repository.deleteMemo(memoId, testUserId);
        var current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isTrue();
        check(current.isSynced).isTrue();

        // 2. fetchMemos を待機状態にし、その間に同一 updatedAt (sameTime) で復元・送信を完了
        final fetchStarted = Completer<void>();
        final fetchResponseGate = Completer<List<Map<String, dynamic>>>();
        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((_) {
          fetchStarted.complete();
          return fetchResponseGate.future;
        });

        final fetchFuture = repository.fetchAndMergeRemoteMemos(testUserId);
        await fetchStarted.future;

        await repository.restoreMemo(memoId, testUserId);
        current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isFalse();
        check(current.isSynced).isTrue();
        check(current.updatedAtMicros).equals(sameTime.microsecondsSinceEpoch);

        // 3. 取得開始時点でサーバーにあった古い削除済みスナップショット（同一 updatedAt）が遅延到着
        fetchResponseGate.complete([
          {
            'id': memoId,
            'title': '競合レーステスト',
            'content': '本文',
            'createdAt': createdTime,
            'updatedAt': sameTime,
            'isDeleted': true,
          },
        ]);
        await fetchFuture;

        // 復元状態（isDeleted: false, isSynced: true）が取り消されず維持されること
        current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isFalse();
        check(current.isSynced).isTrue();
        check((await repository.getLocalMemos(testUserId)).length).equals(1);

        // 4. 次回以降の取得（待機中のローカル変更なし）では同一時刻のサーバー変更も通常通り反映されること
        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer(
          (_) async => [
            {
              'id': memoId,
              'title': '競合レーステスト',
              'content': '本文',
              'createdAt': createdTime,
              'updatedAt': sameTime,
              'isDeleted': true,
            },
          ],
        );
        await repository.fetchAndMergeRemoteMemos(testUserId);

        current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isTrue();
        check(current.isSynced).isTrue();
      });

      test('waitForRemoteSyncがfalseのときsyncFutureの拒否が未処理エラーにならず'
          'Talkerへ記録されること', () async {
        final unhandledErrors = <Object>[];

        await runZonedGuarded(
          () async {
            final container = ProviderContainer(
              overrides: [
                appDatabaseProvider.overrideWithValue(database),
                memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
                isOnlineProvider.overrideWithValue(true),
                loggerProvider.overrideWithValue(spyTalker),
                currentUserIdProvider.overrideWith(
                  (ref) => ref.watch(_testUserIdProvider),
                ),
              ],
            );
            addTearDown(container.dispose);

            when(
              () => mockRemoteService.uploadMemo(
                id: any(named: 'id'),
                title: any(named: 'title'),
                content: any(named: 'content'),
                createdAt: any(named: 'createdAt'),
                updatedAt: any(named: 'updatedAt'),
                isDeleted: any(named: 'isDeleted'),
                expectedUserId: testUserId,
              ),
            ).thenAnswer((_) async => null);

            var failMode = 0;
            final hookedDao = _HookedMemosDao(
              database,
              onBeforeGetMemoById: () async {
                if (failMode == 1) {
                  throw StateError('db state error');
                }
                if (failMode == 2) {
                  throw Exception('db exception');
                }
              },
            );
            final repository = MemoRepository(
              dao: hookedDao,
              remote: mockRemoteService,
              clock: container.read(clockProvider),
              talker: spyTalker,
              isOnline: true,
              uuid: container.read(uuidProvider),
              syncQueue: container.read(memoSyncQueueProvider),
              currentUserId: container.read(memoAuthUserIdReaderProvider),
            );

            await repository.addMemo('非同期拒否テスト', '内容', testUserId);
            final memoId = (await database.memosDao.getAllMemos(testUserId))
                .first
                .id;

            // 1. deleteMemo(waitForRemoteSync: false) で syncFuture が Error 拒否
            failMode = 1;
            await repository.deleteMemo(
              memoId,
              testUserId,
              waitForRemoteSync: false,
            );
            await Future<void>.delayed(Duration.zero);

            check(unhandledErrors).isEmpty();
            check(spyTalker.handleCalls.length).equals(1);
            check(spyTalker.handleCalls.last.exception).isA<StateError>();
            check(spyTalker.handleCalls.last.message)
                .equals('Failed to delete data on the server');

            // 2. restoreMemo(waitForRemoteSync: false) での Exception 拒否
            failMode = 2;
            await repository.restoreMemo(
              memoId,
              testUserId,
              waitForRemoteSync: false,
            );
            await Future<void>.delayed(Duration.zero);

            check(unhandledErrors).isEmpty();
            check(spyTalker.handleCalls.length).equals(2);
            check(spyTalker.handleCalls.last.exception).isA<Exception>();
            check(spyTalker.handleCalls.last.message)
                .equals('Failed to restore data on the server');
          },
          (error, _) {
            unhandledErrors.add(error);
          },
        );
      });

      test('addMemoの送信待機中に新しい編集が保存された場合、'
          '送信完了後も最新のローカル内容とisSynced=falseを保つこと', () async {
        var currentClock = DateTime(2026, 11, 14, 10);
        final onlineContainer = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            clockProvider.overrideWithValue(() => currentClock),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        final offlineContainer = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            clockProvider.overrideWithValue(() => currentClock),
            isOnlineProvider.overrideWithValue(false),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        addTearDown(() {
          onlineContainer.dispose();
          offlineContainer.dispose();
        });

        final uploadStarted = Completer<void>();
        final uploadGate = Completer<UploadedMemoTimestamps?>();
        when(
          () => mockRemoteService.uploadMemo(
            id: any(named: 'id'),
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) {
          uploadStarted.complete();
          return uploadGate.future;
        });

        final repository = onlineContainer.read(memoRepositoryProvider);
        final offlineRepo = offlineContainer.read(memoRepositoryProvider);

        final addFuture = repository.addMemo('追加時タイトル', '追加時内容', testUserId);
        await uploadStarted.future;

        final memoId = (await database.memosDao.getAllMemos(testUserId))
            .first
            .id;
        currentClock = currentClock.add(const Duration(seconds: 1));
        await offlineRepo.updateMemo(memoId, '送信中編集', '最新内容', testUserId);

        uploadGate.complete();
        await addFuture;

        final current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.title).equals('送信中編集');
        check(current.content).equals('最新内容');
        check(current.isSynced).isFalse();
      });

      test('updateMemoの送信待機中に新しい編集が保存された場合、'
          '送信完了後も最新のローカル内容とisSynced=falseを保つこと', () async {
        var currentClock = DateTime(2026, 11, 14, 10);
        final onlineContainer = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            clockProvider.overrideWithValue(() => currentClock),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        final offlineContainer = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            clockProvider.overrideWithValue(() => currentClock),
            isOnlineProvider.overrideWithValue(false),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        addTearDown(() {
          onlineContainer.dispose();
          offlineContainer.dispose();
        });

        final repository = onlineContainer.read(memoRepositoryProvider);
        final offlineRepo = offlineContainer.read(memoRepositoryProvider);

        await repository.addMemo('初期タイトル', '初期内容', testUserId);
        final memoId = (await database.memosDao.getAllMemos(testUserId))
            .first
            .id;

        final uploadStarted = Completer<void>();
        final uploadGate = Completer<UploadedMemoTimestamps?>();
        when(
          () => mockRemoteService.uploadMemo(
            id: any(named: 'id'),
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) {
          uploadStarted.complete();
          return uploadGate.future;
        });

        currentClock = currentClock.add(const Duration(seconds: 1));
        final updateFuture = repository.updateMemo(
          memoId,
          '編集1',
          '本文1',
          testUserId,
        );
        await uploadStarted.future;

        currentClock = currentClock.add(const Duration(seconds: 1));
        await offlineRepo.updateMemo(memoId, '編集2', '本文2', testUserId);

        uploadGate.complete();
        await updateFuture;

        final current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.title).equals('編集2');
        check(current.content).equals('本文2');
        check(current.isSynced).isFalse();
      });

      test('addMemoとupdateMemoの送信待機中に別ユーザーへ切り替わった場合、'
          'isSyncedをtrueに更新しないこと', () async {
        final container = createContainer();
        addTearDown(container.dispose);

        var uploadStarted = Completer<void>();
        var uploadGate = Completer<UploadedMemoTimestamps?>();
        when(
          () => mockRemoteService.uploadMemo(
            id: any(named: 'id'),
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) {
          uploadStarted.complete();
          return uploadGate.future;
        });

        final repository = container.read(memoRepositoryProvider);

        final addFuture = repository.addMemo('ユーザー切替追加', '内容', testUserId);
        await uploadStarted.future;
        container.read(_testUserIdProvider.notifier).userId = otherUserId;
        uploadGate.complete();
        await addFuture;

        final memoId = (await database.memosDao.getAllMemos(testUserId))
            .first
            .id;
        final afterAdd = await database.memosDao.getMemoById(
          memoId,
          testUserId,
        );
        check(afterAdd.isSynced).isFalse();

        // 元のユーザーに戻して updateMemo 中に再度ユーザー切替
        container.read(_testUserIdProvider.notifier).userId = testUserId;
        uploadStarted = Completer<void>();
        uploadGate = Completer<UploadedMemoTimestamps?>();

        final updateFuture = repository.updateMemo(
          memoId,
          'ユーザー切替編集',
          '更新内容',
          testUserId,
        );
        await uploadStarted.future;
        container.read(_testUserIdProvider.notifier).userId = otherUserId;
        uploadGate.complete();
        await updateFuture;

        final afterUpdate = await database.memosDao.getMemoById(
          memoId,
          testUserId,
        );
        check(afterUpdate.title).equals('ユーザー切替編集');
        check(afterUpdate.isSynced).isFalse();
      });

      test('fetchAndMergeRemoteMemos実行中に別ユーザーへ切り替わった場合、'
          'RequestAuthPinによりGET送信と他ユーザーデータの誤マージを防ぎ、既存のcatchで処理されること', () async {
        var storageUserId = testUserId;
        var storageToken = 'token-a';
        var switchBeforeGetRequest = true;
        final sentRequests = <(String method, String path, String? auth)>[];

        final mockStorage = MockTokenStorage();
        when(mockStorage.getUserId).thenAnswer((_) async => storageUserId);
        when(mockStorage.getAccessToken).thenAnswer((_) async => storageToken);

        final adapter = _RecordingHttpClientAdapter((options) async {
          sentRequests.add((
            options.method,
            options.path,
            options.headers['Authorization'] as String?,
          ));
          return ResponseBody.fromString(
            jsonEncode([
              {
                'id': 'remote-$storageUserId',
                'title': 'ユーザー別メモ',
                'content': '内容',
                'createdAt': now.toIso8601String(),
                'updatedAt': now.toIso8601String(),
                'isDeleted': false,
              },
            ]),
            200,
            headers: {
              Headers.contentTypeHeader: [Headers.jsonContentType],
            },
          );
        });

        final baseDio = Dio(BaseOptions(baseUrl: 'https://example.com'))
          ..httpClientAdapter = adapter;
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            clockProvider.overrideWithValue(() => now),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
            tokenStorageInternalProvider.overrideWithValue(mockStorage),
            baseDioProvider.overrideWithValue(baseDio),
            tokenRefreshCallbackProvider.overrideWithValue((_) async => false),
          ],
        );
        addTearDown(container.dispose);

        final mainDio = Dio(BaseOptions(baseUrl: 'https://example.com'))
          ..httpClientAdapter = adapter
          ..interceptors.addAll([
            InterceptorsWrapper(
              onRequest: (options, handler) {
                if (switchBeforeGetRequest) {
                  container.read(_testUserIdProvider.notifier).userId =
                      otherUserId;
                  storageUserId = otherUserId;
                  storageToken = 'token-b';
                }
                handler.next(options);
              },
            ),
            container.read(tokenInterceptorProvider),
            container.read(dioInterceptorProvider),
          ]);

        final repository = MemoRepository(
          dao: database.memosDao,
          remote: MemoRemoteService(DioApiClient(mainDio)),
          clock: container.read(clockProvider),
          talker: spyTalker,
          isOnline: true,
          uuid: container.read(uuidProvider),
          syncQueue: container.read(memoSyncQueueProvider),
          currentUserId: container.read(memoAuthUserIdReaderProvider),
        );

        // 1. GET直前に別ユーザーへ切り替わった場合は送信されず、catchで記録されマージもされないこと
        await repository.fetchAndMergeRemoteMemos(testUserId);

        check(sentRequests).isEmpty();
        check(spyTalker.handleCalls.length).equals(1);
        check(spyTalker.handleCalls.single.message)
            .equals('Failed to fetch data from the server');
        check(await repository.getLocalMemos(testUserId)).isEmpty();

        // 2. 認証ユーザーが一致していれば期待ユーザーのトークンで取得してマージされること
        switchBeforeGetRequest = false;
        container.read(_testUserIdProvider.notifier).userId = testUserId;
        storageUserId = testUserId;
        storageToken = 'token-a';

        await repository.fetchAndMergeRemoteMemos(testUserId);

        check(sentRequests).deepEquals([('GET', '/memos', 'Bearer token-a')]);
        final merged = await repository.getLocalMemos(testUserId);
        check(merged.length).equals(1);
        check(merged.single.id).equals('remote-$testUserId');
        check(merged.single.userId).equals(testUserId);
      });

      test('MemoSyncQueue: 先行失敗時も後続は直列実行され自身の成否を返すこと', () async {
        final queue = MemoSyncQueue();
        final events = <String>[];
        final firstGate = Completer<void>();

        final firstFuture = queue.enqueue(testUserId, 'memo-1', () async {
          events.add('start-1');
          await firstGate.future;
        });
        final secondFuture = queue.enqueue(testUserId, 'memo-1', () async {
          events.add('run-2');
        });

        await Future<void>.delayed(Duration.zero);
        // 先行タスクの完了まで後続タスクは開始されないこと
        check(events).deepEquals(['start-1']);

        Object? firstError;
        final firstDone = firstFuture.then<void>(
          (_) {},
          onError: (Object e) => firstError = e,
        );
        firstGate.completeError(StateError('first error'));

        // 先行タスクが失敗しても、成功した後続タスクのFutureは正常完了すること
        await Future.wait([firstDone, secondFuture]);
        check(firstError).isA<StateError>();
        check(events).deepEquals(['start-1', 'run-2']);

        // 後続タスク自体が失敗した場合は、先行例外ではなく後続自身の例外が返ること
        final thirdGate = Completer<void>();
        final thirdFuture = queue.enqueue(testUserId, 'memo-1', () async {
          events.add('start-3');
          await thirdGate.future;
        });
        final fourthFuture = queue.enqueue(testUserId, 'memo-1', () async {
          events.add('run-4');
          throw const FormatException('fourth error');
        });

        await Future<void>.delayed(Duration.zero);
        check(events).deepEquals(['start-1', 'run-2', 'start-3']);

        Object? thirdError;
        Object? fourthError;
        final thirdDone = thirdFuture.then<void>(
          (_) {},
          onError: (Object e) => thirdError = e,
        );
        final fourthDone = fourthFuture.then<void>(
          (_) {},
          onError: (Object e) => fourthError = e,
        );
        thirdGate.completeError(ArgumentError('third error'));

        await Future.wait([thirdDone, fourthDone]);
        check(thirdError).isA<ArgumentError>();
        check(fourthError).isA<FormatException>();
        check(events).deepEquals(['start-1', 'run-2', 'start-3', 'run-4']);
      });

      test('deleteMemo失敗後も後続restoreMemoは先行例外を引き継がないこと', () async {
        var isFirstGetMemoCall = true;
        final deleteDbGate = Completer<void>();
        final hookedDao = _HookedMemosDao(
          database,
          onBeforeGetMemoById: () async {
            if (isFirstGetMemoCall) {
              isFirstGetMemoCall = false;
              await deleteDbGate.future;
            }
          },
        );

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        addTearDown(container.dispose);

        final repository = MemoRepository(
          dao: hookedDao,
          remote: mockRemoteService,
          clock: container.read(clockProvider),
          talker: spyTalker,
          isOnline: true,
          uuid: container.read(uuidProvider),
          syncQueue: container.read(memoSyncQueueProvider),
          currentUserId: container.read(memoAuthUserIdReaderProvider),
        );

        await repository.addMemo('キューエラー回復テスト', '本文', testUserId);
        final memoId = (await database.memosDao.getAllMemos(testUserId))
            .first
            .id;

        await repository.deleteMemo(
          memoId,
          testUserId,
          waitForRemoteSync: false,
        );
        await Future<void>.delayed(Duration.zero);

        final restoreFuture = repository.restoreMemo(memoId, testUserId);
        deleteDbGate.completeError(StateError('delete sync db failure'));

        // whenComplete 時代と異なり、後続の restoreMemo は先行の StateError を引き継がず完了する
        await restoreFuture;

        final current = await database.memosDao.getMemoById(memoId, testUserId);
        check(current.isDeleted).isFalse();
        check(current.isSynced).isTrue();
        check(spyTalker.handleCalls.length).equals(1);
        check(spyTalker.handleCalls.single.exception).isA<StateError>();
      });
    });

    group('deleteAllMemosByUser テスト', () {
      test('対象ユーザーの全メモ（通常・論理削除済み）が物理削除され、他ユーザーのデータと同期トークンは残ること', () async {
        final container = createContainer(isOnline: false);
        addTearDown(container.dispose);
        final repository = container.read(memoRepositoryProvider);
        final syncQueue = container.read(memoSyncQueueProvider);

        await database.memosDao.insertMemo(
          MemosCompanion.insert(
            id: 'user-active',
            userId: testUserId,
            title: '通常メモ',
            content: '本文1',
            createdAt: now,
            updatedAt: now,
          ),
        );
        await database.memosDao.insertMemo(
          MemosCompanion.insert(
            id: 'user-deleted',
            userId: testUserId,
            title: '論理削除済みメモ',
            content: '本文2',
            createdAt: now,
            updatedAt: now,
            isDeleted: const drift.Value(true),
          ),
        );
        await database.memosDao.insertMemo(
          MemosCompanion.insert(
            id: 'other-user-memo',
            userId: otherUserId,
            title: '他ユーザーメモ',
            content: '他ユーザー本文',
            createdAt: now,
            updatedAt: now,
          ),
        );

        syncQueue
          ..nextToken(testUserId, 'user-active')
          ..nextToken(otherUserId, 'other-user-memo');

        final deletedCount = await repository.deleteAllMemosByUser(testUserId);

        check(deletedCount).equals(2);
        check(syncQueue.currentToken(testUserId, 'user-active')).isNull();
        check(syncQueue.currentToken(otherUserId, 'other-user-memo'))
            .isNotNull();

        final remainingRows = await database.select(database.memos).get();
        check(remainingRows.length).equals(1);
        check(remainingRows.single.id).equals('other-user-memo');
        check(remainingRows.single.userId).equals(otherUserId);
      });

      test('MemoSyncQueue: 進行中取得の CancelToken は対象ユーザーのみキャンセルされ、 '
          '個別解除で空きになったマップ要素も安全に整理されること', () {
        final queue = MemoSyncQueue();
        final userToken1 = CancelToken();
        final userToken2 = CancelToken();
        final otherToken = CancelToken();

        // 1つだけ解除しても2つ目が残るため testUserId のエントリは維持される
        queue
          ..registerFetchCancelToken(testUserId, userToken1)
          ..registerFetchCancelToken(testUserId, userToken2)
          ..registerFetchCancelToken(otherUserId, otherToken)
          ..unregisterFetchCancelToken(testUserId, userToken1);
        check(userToken1.isCancelled).isFalse();
        check(userToken2.isCancelled).isFalse();

        // 既にキャンセル済みのトークンを含んでいても例外なく残りトークンをキャンセルできる
        userToken1.cancel('already cancelled');
        queue
          ..registerFetchCancelToken(testUserId, userToken1)
          ..cancelUserFetches(testUserId);

        check(userToken2.isCancelled).isTrue();
        check(otherToken.isCancelled).isFalse();

        // キャンセル後に finally 相当の解除が呼ばれても安全に無視される
        queue
          ..unregisterFetchCancelToken(testUserId, userToken2)
          ..unregisterFetchCancelToken(otherUserId, otherToken);
        check(otherToken.isCancelled).isFalse();
      });

      test('deleteAllMemosByUser 実行前に開始した fetchMemos が遅れて応答しても '
          'CancelToken 中止と削除世代検証により再挿入されないこと', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final subscription = container.listen(
          memoRepositoryProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);
        final repository = subscription.read();

        final testFetchTokenCompleter = Completer<CancelToken>();
        final otherFetchTokenCompleter = Completer<CancelToken>();
        final testFetchGate = Completer<List<Map<String, dynamic>>>();
        final otherFetchGate = Completer<List<Map<String, dynamic>>>();

        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((invocation) {
          final uid = invocation.namedArguments[#expectedUserId] as String?;
          final token = invocation.namedArguments[#cancelToken] as CancelToken?;
          if (uid == testUserId) {
            if (token != null && !testFetchTokenCompleter.isCompleted) {
              testFetchTokenCompleter.complete(token);
            }
            return testFetchGate.future;
          }
          if (token != null && !otherFetchTokenCompleter.isCompleted) {
            otherFetchTokenCompleter.complete(token);
          }
          return otherFetchGate.future;
        });

        await database.memosDao.insertMemo(
          MemosCompanion.insert(
            id: 'local-before-delete',
            userId: testUserId,
            title: '削除前ローカルメモ',
            content: '本文',
            createdAt: now,
            updatedAt: now,
          ),
        );

        // 1. testUserId で取得を開始し、リモート応答待ちのまま停止
        final testFetchFuture = repository.fetchAndMergeRemoteMemos(testUserId);
        final testCancelToken = await testFetchTokenCompleter.future;
        check(testCancelToken.isCancelled).isFalse();

        // 別ユーザーの取得も並行開始しておく
        container.read(_testUserIdProvider.notifier).userId = otherUserId;
        final otherFetchFuture = repository.fetchAndMergeRemoteMemos(
          otherUserId,
        );
        final otherCancelToken = await otherFetchTokenCompleter.future;

        // 2. 取得完了前に testUserId の退会（一括削除）を実行
        container.read(_testUserIdProvider.notifier).userId = testUserId;
        final deletedCount = await repository.deleteAllMemosByUser(testUserId);
        check(deletedCount).equals(1);
        check(testCancelToken.isCancelled).isTrue();
        check(otherCancelToken.isCancelled).isFalse();

        // 3. CancelToken 中止前に受信済みだった古い応答が遅れて返っても破棄されること
        testFetchGate.complete([
          {
            'id': 'stale-remote-memo',
            'title': '亡霊メモ',
            'content': '退会後に残ってはいけない',
            'createdAt': now,
            'updatedAt': now,
            'isDeleted': false,
          },
        ]);
        await testFetchFuture;

        final testUserRows = await (database.select(
          database.memos,
        )..where((t) => t.userId.equals(testUserId))).get();
        check(testUserRows).isEmpty();
        check(spyTalker.handleCalls).isEmpty();

        // 4. 別ユーザーの並行取得はキャンセルされず正常にマージされること
        container.read(_testUserIdProvider.notifier).userId = otherUserId;
        otherFetchGate.complete([
          {
            'id': 'other-valid-memo',
            'title': '他ユーザー正常メモ',
            'content': '内容',
            'createdAt': now,
            'updatedAt': now,
            'isDeleted': false,
          },
        ]);
        await otherFetchFuture;

        final otherUserMemos = await repository.getLocalMemos(otherUserId);
        check(otherUserMemos.length).equals(1);
        check(otherUserMemos.single.id).equals('other-valid-memo');
      });

      test('deleteAllMemosByUser により CancelToken が中止され '
          'DioException(cancel) が投げられた場合、Crashlytics へ報告せず安全に終了すること', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final subscription = container.listen(
          memoRepositoryProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);
        final repository = subscription.read();

        final fetchStarted = Completer<void>();
        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: testUserId,
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((invocation) async {
          final token = invocation.namedArguments[#cancelToken] as CancelToken;
          fetchStarted.complete();
          final cancelError = await token.whenCancel;
          // DioInterceptor が cancel を AppException.cancel() へ変換する挙動も再現
          throw DioException(
            requestOptions: cancelError.requestOptions,
            error: const AppException.cancel(),
          );
        });

        final fetchFuture = repository.fetchAndMergeRemoteMemos(testUserId);
        await fetchStarted.future;

        await repository.deleteAllMemosByUser(testUserId);
        await fetchFuture;

        check(spyTalker.handleCalls).isEmpty();
        check(
          await (database.select(
            database.memos,
          )..where((t) => t.userId.equals(testUserId))).get(),
        ).isEmpty();
      });

      test('fetchAndMergeRemoteMemos の開始前に認証ユーザー不一致、 '
          'または syncUnsentMemos 中に削除・取得中にユーザー切替が起きた場合はマージしないこと', () async {
        final container = createContainer();
        addTearDown(container.dispose);
        final subscription = container.listen(
          memoRepositoryProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);
        final repository = subscription.read();

        // 1. 開始時点で未ログイン（null）なら fetchMemos を呼ばず終了
        container.read(_testUserIdProvider.notifier).userId = null;
        await repository.fetchAndMergeRemoteMemos(testUserId);
        verifyNever(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        );

        // 2. syncUnsentMemos 中に deleteAllMemosByUser が起きた場合は fetchMemos を開始しない
        container.read(_testUserIdProvider.notifier).userId = testUserId;
        await database.memosDao.insertMemo(
          MemosCompanion.insert(
            id: 'unsent-before-delete',
            userId: testUserId,
            title: '未送信メモ',
            content: '本文',
            createdAt: now,
            updatedAt: now,
            isSynced: const drift.Value(false),
          ),
        );
        final uploadStarted = Completer<void>();
        final uploadGate = Completer<UploadedMemoTimestamps?>();
        when(
          () => mockRemoteService.uploadMemo(
            id: any(named: 'id'),
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: testUserId,
          ),
        ).thenAnswer((_) {
          uploadStarted.complete();
          return uploadGate.future;
        });

        final fetchDuringSyncFuture = repository.fetchAndMergeRemoteMemos(
          testUserId,
        );
        await uploadStarted.future;

        await repository.deleteAllMemosByUser(testUserId);
        uploadGate.complete();
        await fetchDuringSyncFuture;

        verifyNever(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        );

        // 3. fetchMemos 応答待機中に別ユーザーへ切り替わった場合、応答が返ってもマージしないこと
        final fetchStarted = Completer<void>();
        final fetchGate = Completer<List<Map<String, dynamic>>>();
        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: testUserId,
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((_) {
          fetchStarted.complete();
          return fetchGate.future;
        });

        final fetchWithSwitchFuture = repository.fetchAndMergeRemoteMemos(
          testUserId,
        );
        await fetchStarted.future;
        container.read(_testUserIdProvider.notifier).userId = otherUserId;
        fetchGate.complete([
          {
            'id': 'switched-out-memo',
            'title': '切替前の応答',
            'content': '破棄されるべき本文',
            'createdAt': now,
            'updatedAt': now,
            'isDeleted': false,
          },
        ]);
        await fetchWithSwitchFuture;

        check(
          await (database.select(
            database.memos,
          )..where((t) => t.userId.equals(testUserId))).get(),
        ).isEmpty();
      });
    });

    group('reminderAt', () {
      test('addMemo / updateMemo で reminderAt の設定・変更・維持・解除ができること', () async {
        final container = createContainer(isOnline: false);
        addTearDown(container.dispose);
        final subscription = container.listen(
          memoRepositoryProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);
        final repository = subscription.read();

        final initialReminder = DateTime(2026, 5, 2, 9, 30);
        final updatedReminder = DateTime(2026, 5, 3, 18);

        // 1. reminderAt 付きで追加し MemoModel へ変換されること
        await repository.addMemo(
          '予定メモ',
          '持ち物を準備する',
          testUserId,
          reminderAt: initialReminder,
        );

        var localMemos = await repository.getLocalMemos(testUserId);
        check(localMemos.length).equals(1);
        final memoId = localMemos.first.id;
        check(localMemos.first.reminderAt).equals(initialReminder);

        // 2. reminderAt を変更できること
        await repository.updateMemo(
          memoId,
          '予定メモ更新',
          '持ち物を準備する',
          testUserId,
          reminderAt: drift.Value(updatedReminder),
        );
        localMemos = await repository.getLocalMemos(testUserId);
        check(localMemos.first.reminderAt).equals(updatedReminder);

        // 3. reminderAt を指定しない（absent）更新では既存値が維持されること
        await repository.updateMemo(memoId, 'タイトルのみ変更', '持ち物を準備する', testUserId);
        localMemos = await repository.getLocalMemos(testUserId);
        check(localMemos.first.title).equals('タイトルのみ変更');
        check(localMemos.first.reminderAt).equals(updatedReminder);

        // 4. Value(null) でリマインダーを解除できること
        await repository.updateMemo(
          memoId,
          'タイトルのみ変更',
          '持ち物を準備する',
          testUserId,
          reminderAt: const drift.Value(null),
        );
        localMemos = await repository.getLocalMemos(testUserId);
        check(localMemos.first.reminderAt).isNull();
      });

      test(
        'fetchAndMergeRemoteMemos: リモート更新マージ時に既存のローカル reminderAt が維持されること',
        () async {
          final container = createContainer();
          addTearDown(container.dispose);
          final subscription = container.listen(
            memoRepositoryProvider,
            (_, _) {},
          );
          addTearDown(subscription.close);
          final repository = subscription.read();

          final localReminder = DateTime(2026, 5, 10, 8, 15);
          await repository.addMemo(
            '既存タイトル',
            '既存本文',
            testUserId,
            reminderAt: localReminder,
          );
          final localMemos = await database.select(database.memos).get();
          final memoId = localMemos.first.id;

          when(
            () => mockRemoteService.fetchMemos(
              expectedUserId: any(named: 'expectedUserId'),
              cancelToken: any(named: 'cancelToken'),
            ),
          ).thenAnswer(
            (_) async => [
              {
                'id': memoId,
                'title': 'リモート更新タイトル',
                'content': 'リモート更新本文',
                'createdAt': now,
                'updatedAt': now.add(const Duration(minutes: 5)),
                'isDeleted': false,
              },
            ],
          );

          await repository.fetchAndMergeRemoteMemos(testUserId);

          final mergedMemos = await repository.getLocalMemos(testUserId);
          check(mergedMemos.length).equals(1);
          check(mergedMemos.first.title).equals('リモート更新タイトル');
          check(mergedMemos.first.reminderAt).equals(localReminder);
        },
      );

      test('updateMemo: オンライン状態で本文・タイトルを変えず reminderAt や '
          'category のみ更新した場合、updatedAt と isSynced を維持しサーバー送信しないこと', () async {
        var currentClock = now;
        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(database),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            clockProvider.overrideWithValue(() => currentClock),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(spyTalker),
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
          ],
        );
        addTearDown(container.dispose);
        final subscription = container.listen(
          memoRepositoryProvider,
          (_, _) {},
        );
        addTearDown(subscription.close);
        final repository = subscription.read();

        const memoId = 'local-only-memo';
        final initialUpdatedAt = DateTime(2026, 5, 1, 9);
        await database
            .into(database.memos)
            .insert(
              MemosCompanion.insert(
                id: memoId,
                userId: testUserId,
                title: '共有タイトル',
                content: '共有本文',
                createdAt: initialUpdatedAt,
                updatedAt: initialUpdatedAt,
                updatedAtMicros: drift.Value(
                  initialUpdatedAt.microsecondsSinceEpoch,
                ),
                isSynced: const drift.Value(true),
              ),
            );

        currentClock = DateTime(2026, 5, 2, 12);
        final reminderAt = DateTime(2026, 5, 10, 8);
        await repository.updateMemo(
          memoId,
          '共有タイトル',
          '共有本文',
          testUserId,
          category: const drift.Value(MemoCategory.work),
          reminderAt: drift.Value(reminderAt),
        );

        // 変更なし保存でも不要な DB 更新・サーバー送信が走らないこと
        await repository.updateMemo(memoId, '共有タイトル', '共有本文', testUserId);

        verifyNever(
          () => mockRemoteService.uploadMemo(
            id: any(named: 'id'),
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: any(named: 'expectedUserId'),
          ),
        );

        final saved = await database.memosDao.getMemoById(memoId, testUserId);
        check(saved.category).equals(MemoCategory.work);
        check(saved.reminderAt).equals(reminderAt);
        check(saved.isSynced).isTrue();
        check(saved.updatedAt).equals(initialUpdatedAt);
        check(saved.updatedAtMicros)
            .equals(initialUpdatedAt.microsecondsSinceEpoch);
      });
    });
  });
}
