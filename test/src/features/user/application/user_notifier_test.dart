import 'dart:async';

import 'package:checks/checks.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/user/application/user_notifier.dart';
import 'package:flutter_sample/src/features/user/data/user_repository.dart';
import 'package:flutter_sample/src/features/user/domain/user_model.dart';
import 'package:flutter_sample/src/features/user/domain/user_page.dart';
import 'package:flutter_sample/src/features/user/domain/user_pagination_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

// --- モッククラス ---
class MockUserRepository extends Mock implements UserRepository;

class MockTalker extends Mock implements Talker;

void main() {
  setUpAll(() {
    registerFallbackValue(StackTrace.current);
  });

  late MockUserRepository mockRepository;
  late MockTalker mockTalker;

  setUp(() {
    mockRepository = MockUserRepository();
    mockTalker = MockTalker();
    when(
      () =>
          mockTalker.handle(any<Object>(), any<StackTrace?>(), any<dynamic>()),
    ).thenReturn(null);
  });

  // テスト用のコンテナを作成する
  ProviderContainer createContainer() {
    final container = ProviderContainer(
      overrides: [
        userRepositoryProvider.overrideWithValue(mockRepository),
        loggerProvider.overrideWithValue(mockTalker),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  // ダミーデータ生成ヘルパー
  UserModel createDummyUser(int id) {
    return UserModel.fromJson({
      'id': id,
      'name': 'Test User $id',
      'email': 'test$id@example.com',
      'phone': '123-456-7890',
      'website': 'https://example.com',
      'address': {
        'street': 'Test Street',
        'suite': 'Suite $id',
        'city': 'Tokyo',
        'zipcode': '100-0000',
        'geo': {'lat': '35.6895', 'lng': '139.6917'},
      },
    });
  }

  UserPage createDummyPage({
    required List<UserModel> items,
    int page = 1,
    int limit = 20,
    int? totalCount,
    bool hasMore = false,
  }) {
    return UserPage(
      items: items,
      page: page,
      limit: limit,
      totalCount: totalCount ?? items.length,
      hasMore: hasMore,
    );
  }

  Future<void> waitForInitialLoad(ProviderContainer container) async {
    final completer = Completer<void>();
    final sub = container.listen(userProvider, (prev, next) {
      if (!next.isLoading && !completer.isCompleted) {
        completer.complete();
      }
    }, fireImmediately: true);
    addTearDown(sub.close);
    await completer.future.timeout(const Duration(seconds: 5));
  }

  group('UserNotifier', () {
    test(
      '正常系: 1ページ目のデータが正しく取得でき、AsyncData<UserPaginationState> になること',
      () async {
        // Arrange
        final dummyUsers = [createDummyUser(1)];
        final dummyTimestamp = DateTime(2026, 5, 17, 10);
        when(() => mockRepository.fetchUsers()).thenAnswer(
          (_) async => (
            createDummyPage(items: dummyUsers, hasMore: true, totalCount: 25),
            dummyTimestamp,
          ),
        );

        final container = createContainer();
        await waitForInitialLoad(container);

        // Assert
        final state = container.read(userProvider);
        check(state).isA<AsyncData<UserPaginationState>>();
        final value = state.requireValue;
        check(value.items).deepEquals(dummyUsers);
        check(value.lastFetchedAt).equals(dummyTimestamp);
        check(value.currentPage).equals(1);
        check(value.hasMore).equals(true);
        check(value.isLoadingNextPage).equals(false);
        check(value.nextPageError).isNull();
      },
    );

    test('異常系: 初回取得でエラーが発生した場合、エラー状態を保持すること', () async {
      // Arrange
      final exception = Exception('API Error');
      when(() => mockRepository.fetchUsers())
          .thenAnswer((_) async => throw exception);

      final container = createContainer();
      final completer = Completer<void>();

      container.listen(userProvider, (prev, next) {
        if (next.hasError && !completer.isCompleted) {
          completer.complete();
        }
      }, fireImmediately: true);

      // Act
      await completer.future.timeout(const Duration(seconds: 5));

      // Assert
      final state = container.read(userProvider);
      check(state.hasError).equals(true);
      check(state.error).equals(exception);
    });

    test(
      'refresh: forceRefresh=true で1ページ目から再取得され、2ページ目以降の状態がリセットされること',
      () async {
        // Arrange
        final page1Users = [createDummyUser(1)];
        final page2Users = [createDummyUser(2)];
        final refreshedUsers = [createDummyUser(10)];
        final initialTimestamp = DateTime(2026, 5, 17, 10);
        final page2Timestamp = DateTime(2026, 5, 17, 10, 5);
        final refreshedTimestamp = DateTime(2026, 5, 17, 11);

        when(() => mockRepository.fetchUsers()).thenAnswer(
          (_) async => (
            createDummyPage(items: page1Users, hasMore: true, totalCount: 2),
            initialTimestamp,
          ),
        );
        when(() => mockRepository.fetchUsers(page: 2)).thenAnswer(
          (_) async => (
            createDummyPage(items: page2Users, page: 2, totalCount: 2),
            page2Timestamp,
          ),
        );
        when(() => mockRepository.fetchUsers(forceRefresh: true)).thenAnswer(
          (_) async => (
            createDummyPage(items: refreshedUsers, totalCount: 1),
            refreshedTimestamp,
          ),
        );

        final container = createContainer();
        await waitForInitialLoad(container);

        await container.read(userProvider.notifier).fetchNextPage();
        check(container.read(userProvider).requireValue.items.length).equals(2);
        check(container.read(userProvider).requireValue.currentPage).equals(2);

        // Act: refresh を実行
        await container.read(userProvider.notifier).refresh();

        // Assert: 1ページ目の内容にリセットされる
        final state = container.read(userProvider);
        check(state).isA<AsyncData<UserPaginationState>>();
        final value = state.requireValue;
        check(value.items).deepEquals(refreshedUsers);
        check(value.lastFetchedAt).equals(refreshedTimestamp);
        check(value.currentPage).equals(1);
        check(value.hasMore).equals(false);
      },
    );

    test('fetchNextPage: 正常に追加取得でき、既存リストに重複排除しつつ連結されること', () async {
      // Arrange
      final page1Users = [
        createDummyUser(1),
        createDummyUser(1).copyWith(name: 'Duplicate User 1'),
        createDummyUser(2),
      ];
      final page2Users = [
        createDummyUser(2),
        createDummyUser(3),
        createDummyUser(3).copyWith(name: 'Duplicate User 3'),
      ];
      final t1 = DateTime(2026, 5, 17, 10);
      final t2 = DateTime(2026, 5, 17, 10, 5);

      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (
          createDummyPage(items: page1Users, hasMore: true, totalCount: 3),
          t1,
        ),
      );
      when(() => mockRepository.fetchUsers(page: 2)).thenAnswer(
        (_) async =>
            (createDummyPage(items: page2Users, page: 2, totalCount: 3), t2),
      );

      final container = createContainer();
      await waitForInitialLoad(container);

      // Act
      await container.read(userProvider.notifier).fetchNextPage();

      // Assert: 同一ページ内およびページ間の重複IDがいずれも先着優先で除外される
      final value = container.read(userProvider).requireValue;
      check(value.items.map((u) => u.id).toList()).deepEquals([1, 2, 3]);
      check(value.items[0].name).equals('Test User 1');
      check(value.items[2].name).equals('Test User 3');
      check(value.lastFetchedAt).equals(t2);
      check(value.currentPage).equals(2);
      check(value.hasMore).equals(false);
      check(value.isLoadingNextPage).equals(false);
      check(value.nextPageError).isNull();
    });

    test(
      'fetchNextPage: ガード条件（初回ロード中・エラー状態・hasMore=false・追加読込中）ではリクエストしないこと',
      () async {
        // 1. 初回ロード中 / 初回エラー状態
        final initialCompleter = Completer<(UserPage, DateTime)>();
        when(() => mockRepository.fetchUsers())
            .thenAnswer((_) => initialCompleter.future);

        final loadingContainer = createContainer()
          ..listen(userProvider, (_, _) {});
        await loadingContainer.read(userProvider.notifier).fetchNextPage();
        verifyNever(() => mockRepository.fetchUsers(page: 2));

        // 初回エラー状態 (value == null)
        initialCompleter.completeError(Exception('Initial error'));
        await Future<void>.delayed(Duration.zero);
        await loadingContainer.read(userProvider.notifier).fetchNextPage();
        verifyNever(() => mockRepository.fetchUsers(page: 2));

        // 2. hasMore == false
        when(() => mockRepository.fetchUsers()).thenAnswer(
          (_) async => (
            createDummyPage(items: [createDummyUser(1)]),
            DateTime(2026, 5, 17, 10),
          ),
        );
        final noMoreContainer = createContainer();
        await waitForInitialLoad(noMoreContainer);
        await noMoreContainer.read(userProvider.notifier).fetchNextPage();
        verifyNever(() => mockRepository.fetchUsers(page: 2));

        // 3. 追加読み込み中の二重リクエスト防止
        final page2Completer = Completer<(UserPage, DateTime)>();
        when(() => mockRepository.fetchUsers()).thenAnswer(
          (_) async => (
            createDummyPage(items: [createDummyUser(1)], hasMore: true),
            DateTime(2026, 5, 17, 10),
          ),
        );
        when(() => mockRepository.fetchUsers(page: 2))
            .thenAnswer((_) => page2Completer.future);

        final dupContainer = createContainer();
        await waitForInitialLoad(dupContainer);

        final f1 = dupContainer.read(userProvider.notifier).fetchNextPage();
        check(dupContainer.read(userProvider).requireValue.isLoadingNextPage)
            .equals(true);
        final f2 = dupContainer.read(userProvider.notifier).fetchNextPage();

        page2Completer.complete((
          createDummyPage(items: [createDummyUser(2)], page: 2),
          DateTime(2026, 5, 17, 10, 5),
        ));
        await Future.wait([f1, f2]);
        verify(() => mockRepository.fetchUsers(page: 2)).called(1);
      },
    );

    test(
      'fetchNextPage: 失敗時は既存リストを維持してnextPageErrorを設定し、isRetry=trueでのみ再取得できること',
      () async {
        // Arrange
        final page1Users = [createDummyUser(1)];
        final page2Users = [createDummyUser(2)];
        final page2Exception = Exception('Page 2 failed');

        when(() => mockRepository.fetchUsers()).thenAnswer(
          (_) async => (
            createDummyPage(items: page1Users, hasMore: true, totalCount: 2),
            DateTime(2026, 5, 17, 10),
          ),
        );
        when(() => mockRepository.fetchUsers(page: 2))
            .thenAnswer((_) async => throw page2Exception);

        final container = createContainer();
        await waitForInitialLoad(container);

        // Act 1: 2ページ目取得失敗
        await container.read(userProvider.notifier).fetchNextPage();

        // Assert 1: 1ページ目のデータは消えず、エラー情報とログ記録が行われる
        final failedState = container.read(userProvider).requireValue;
        check(failedState.items).deepEquals(page1Users);
        check(failedState.isLoadingNextPage).equals(false);
        check(failedState.nextPageError).equals(page2Exception);
        verify(
          () => mockTalker.handle(
            page2Exception,
            any<StackTrace>(),
            'Failed to fetch next user page',
          ),
        ).called(1);

        // Act 2: エラー保持中の自動呼び出し（isRetry: false）は無視される
        await container.read(userProvider.notifier).fetchNextPage();
        verify(() => mockRepository.fetchUsers(page: 2)).called(1);

        // Act 3: 再試行（isRetry: true）で復旧する
        when(() => mockRepository.fetchUsers(page: 2)).thenAnswer(
          (_) async => (
            createDummyPage(items: page2Users, page: 2, totalCount: 2),
            DateTime(2026, 5, 17, 10, 5),
          ),
        );
        await container
            .read(userProvider.notifier)
            .fetchNextPage(isRetry: true);

        final recoveredState = container.read(userProvider).requireValue;
        check(recoveredState.items.map((u) => u.id).toList())
            .deepEquals([1, 2]);
        check(recoveredState.nextPageError).isNull();
        check(recoveredState.hasMore).equals(false);
      },
    );

    test(
      '世代競合: 追加読み込み中にrefreshが成功した場合、後から完了した古い2ページ目応答（成功・失敗）が無視されること',
      () async {
        // 1. 古い2ページ目が遅れて成功するケース
        final page1Users = [createDummyUser(1)];
        final refreshedUsers = [createDummyUser(10)];
        final stalePage2Completer = Completer<(UserPage, DateTime)>();

        when(() => mockRepository.fetchUsers()).thenAnswer(
          (_) async => (
            createDummyPage(items: page1Users, hasMore: true, totalCount: 2),
            DateTime(2026, 5, 17, 10),
          ),
        );
        when(() => mockRepository.fetchUsers(page: 2))
            .thenAnswer((_) => stalePage2Completer.future);
        when(() => mockRepository.fetchUsers(forceRefresh: true)).thenAnswer(
          (_) async => (
            createDummyPage(items: refreshedUsers),
            DateTime(2026, 5, 17, 11),
          ),
        );

        final container = createContainer();
        await waitForInitialLoad(container);

        final nextPageFuture = container
            .read(userProvider.notifier)
            .fetchNextPage();
        await container.read(userProvider.notifier).refresh();

        stalePage2Completer.complete((
          createDummyPage(items: [createDummyUser(2)], page: 2),
          DateTime(2026, 5, 17, 10, 5),
        ));
        await nextPageFuture;

        check(container.read(userProvider).requireValue.items)
            .deepEquals(refreshedUsers);

        // 2. 古い2ページ目が遅れて失敗するケース
        final staleErrorCompleter = Completer<(UserPage, DateTime)>();
        when(() => mockRepository.fetchUsers()).thenAnswer(
          (_) async => (
            createDummyPage(items: page1Users, hasMore: true, totalCount: 2),
            DateTime(2026, 5, 17, 10),
          ),
        );
        when(() => mockRepository.fetchUsers(page: 2))
            .thenAnswer((_) => staleErrorCompleter.future);

        final errContainer = createContainer();
        await waitForInitialLoad(errContainer);

        final errNextFuture = errContainer
            .read(userProvider.notifier)
            .fetchNextPage();
        await errContainer.read(userProvider.notifier).refresh();

        staleErrorCompleter.completeError(Exception('Stale page 2 error'));
        await errNextFuture;

        final afterState = errContainer.read(userProvider).requireValue;
        check(afterState.items).deepEquals(refreshedUsers);
        check(afterState.nextPageError).isNull();
      },
    );

    test('世代競合: 追加読み込み中のrefresh失敗でisLoadingNextPageがfalseに戻ること', () async {
      final page1Users = [createDummyUser(1)];
      final stalePage2Completer = Completer<(UserPage, DateTime)>();
      final refreshException = Exception('Refresh failed');

      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (
          createDummyPage(items: page1Users, hasMore: true, totalCount: 2),
          DateTime(2026, 5, 17, 10),
        ),
      );
      when(() => mockRepository.fetchUsers(page: 2))
          .thenAnswer((_) => stalePage2Completer.future);
      when(() => mockRepository.fetchUsers(forceRefresh: true))
          .thenAnswer((_) async => throw refreshException);

      final container = createContainer();
      await waitForInitialLoad(container);

      final nextPageFuture = container
          .read(userProvider.notifier)
          .fetchNextPage();
      check(container.read(userProvider).requireValue.isLoadingNextPage)
          .equals(true);

      await container.read(userProvider.notifier).refresh();

      final afterRefreshFail = container.read(userProvider);
      check(afterRefreshFail.hasError).equals(true);
      check(afterRefreshFail.hasValue).equals(true);
      check(afterRefreshFail.requireValue.items).deepEquals(page1Users);
      check(afterRefreshFail.requireValue.isLoadingNextPage).equals(false);

      // 後から完了した古い2ページ目も無視される
      stalePage2Completer.complete((
        createDummyPage(items: [createDummyUser(2)], page: 2),
        DateTime(2026, 5, 17, 10, 5),
      ));
      await nextPageFuture;

      check(container.read(userProvider).requireValue.items)
          .deepEquals(page1Users);
    });

    test(
      'ref.mounted ガード: fetchNextPage または refresh の通信中に dispose されても安全に終了すること',
      () async {
        final page2Completer = Completer<(UserPage, DateTime)>();
        when(() => mockRepository.fetchUsers()).thenAnswer(
          (_) async => (
            createDummyPage(items: [createDummyUser(1)], hasMore: true),
            DateTime(2026, 5, 17, 10),
          ),
        );
        when(() => mockRepository.fetchUsers(page: 2))
            .thenAnswer((_) => page2Completer.future);

        final container = ProviderContainer(
          overrides: [
            userRepositoryProvider.overrideWithValue(mockRepository),
            loggerProvider.overrideWithValue(mockTalker),
          ],
        );
        final sub = container.listen(userProvider, (_, _) {});
        while (container.read(userProvider).isLoading) {
          await Future<void>.delayed(Duration.zero);
        }

        final future = container.read(userProvider.notifier).fetchNextPage();
        sub.close();
        container.dispose();
        page2Completer.complete((
          createDummyPage(items: [createDummyUser(2)], page: 2),
          DateTime(2026, 5, 17, 10, 5),
        ));
        await future;

        // refresh 途中で dispose されるケース
        final refreshCompleter = Completer<(UserPage, DateTime)>();
        when(() => mockRepository.fetchUsers(forceRefresh: true))
            .thenAnswer((_) => refreshCompleter.future);

        final container2 = ProviderContainer(
          overrides: [
            userRepositoryProvider.overrideWithValue(mockRepository),
            loggerProvider.overrideWithValue(mockTalker),
          ],
        );
        final sub2 = container2.listen(userProvider, (_, _) {});
        while (container2.read(userProvider).isLoading) {
          await Future<void>.delayed(Duration.zero);
        }

        final refreshFuture = container2.read(userProvider.notifier).refresh();
        sub2.close();
        container2.dispose();
        refreshCompleter.complete((
          createDummyPage(items: [createDummyUser(3)]),
          DateTime(2026, 5, 17, 11),
        ));
        await refreshFuture;
      },
    );
  });
}
