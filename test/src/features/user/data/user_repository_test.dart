import 'package:checks/checks.dart';
import 'package:dio/dio.dart';
import 'package:flutter_sample/src/core/exceptions/app_exception.dart';
import 'package:flutter_sample/src/core/network/api_client.dart';
import 'package:flutter_sample/src/core/storage/cache_manager.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/user/data/user_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

// --- モックの定義 ---

class MockApiClient extends Mock implements ApiClient;

class MockCacheManager extends Mock implements CacheManager;

class MockTalker extends Mock implements Talker;

class MockMapResponse extends Mock implements Response<Map<String, dynamic>>;

class MockVoidResponse extends Mock implements Response<void>;

void main() {
  setUpAll(() {
    registerFallbackValue(StackTrace.current);
    registerFallbackValue(const AppException.dataParse());
  });

  late MockApiClient mockApi;
  late MockCacheManager mockCache;
  late MockTalker mockTalker;
  late UserRepository repository;

  setUp(() {
    mockApi = MockApiClient();
    mockCache = MockCacheManager();
    mockTalker = MockTalker();

    when(() => mockTalker.debug(any<dynamic>())).thenReturn(null);
    when(() => mockTalker.error(any<dynamic>())).thenReturn(null);
    when(
      () =>
          mockTalker.handle(any<Object>(), any<StackTrace?>(), any<dynamic>()),
    ).thenReturn(null);

    repository = UserRepository(
      api: mockApi,
      cache: mockCache,
      talker: mockTalker,
      clock: () => DateTime(2026, 5, 17, 10),
    );
  });

  // テスト用のダミーJSONデータ
  final dummyJson = {
    'id': 1,
    'name': 'Test User 1',
    'email': 'test1@example.com',
    'phone': '123-456-7890',
    'website': 'https://example.com',
    'address': {
      'street': 'Test Street',
      'suite': 'Suite 1',
      'city': 'Tokyo',
      'zipcode': '100-0000',
      'geo': {'lat': '35.6895', 'lng': '139.6917'},
    },
  };

  final dummyPageJson = <String, dynamic>{
    'items': [dummyJson],
    'page': 1,
    'limit': 20,
    'totalCount': 45,
    'hasMore': true,
  };
  final dummyTimestamp = DateTime(2026, 5, 17, 9);

  group('UserRepository - fetchUsers', () {
    test('1ページ目: キャッシュが存在する場合、APIは呼ばれずにキャッシュからデータが返されること', () async {
      // Arrange
      when(() => mockCache.getWithTimestamp('users'))
          .thenAnswer((_) async => (dummyPageJson, dummyTimestamp));

      // Act
      final (userPage, fetchedAt) = await repository.fetchUsers();

      // Assert
      check(userPage.items.length).equals(1);
      check(userPage.items.first.name).equals('Test User 1');
      check(userPage.page).equals(1);
      check(userPage.limit).equals(20);
      check(userPage.totalCount).equals(45);
      check(userPage.hasMore).equals(true);
      check(fetchedAt).equals(dummyTimestamp);

      verifyNever(
        () => mockApi.get<Map<String, dynamic>>(
          any(),
          queryParameters: any(named: 'queryParameters'),
        ),
      );
      verifyNever(() => mockCache.save(any<String>(), any<dynamic>()));
    });

    test('1ページ目: キャッシュのタイムスタンプが null の場合、現在時刻が返されること', () async {
      // Arrange
      when(() => mockCache.getWithTimestamp('users'))
          .thenAnswer((_) async => (dummyPageJson, null));

      // Act
      final (userPage, fetchedAt) = await repository.fetchUsers();

      // Assert
      check(userPage.items.length).equals(1);
      check(fetchedAt).equals(DateTime(2026, 5, 17, 10));
    });

    test('1ページ目: 旧配列形式など互換性のないキャッシュがある場合はクリアしてAPIから取得すること', () async {
      // Arrange
      when(() => mockCache.getWithTimestamp('users'))
          .thenAnswer((_) async => (<dynamic>[dummyJson], dummyTimestamp));
      when(() => mockCache.clear('users')).thenAnswer((_) async {});

      final mockResponse = MockMapResponse();
      when(() => mockResponse.data).thenReturn(dummyPageJson);
      when(
        () => mockApi.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'page': 1, 'limit': 20},
        ),
      ).thenAnswer((_) async => mockResponse);
      when(() => mockCache.save('users', dummyPageJson))
          .thenAnswer((_) async {});

      // Act
      final (userPage, fetchedAt) = await repository.fetchUsers();

      // Assert
      check(userPage.items.length).equals(1);
      check(fetchedAt).equals(DateTime(2026, 5, 17, 10));
      verify(() => mockCache.clear('users')).called(1);
      verify(
        () => mockApi.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'page': 1, 'limit': 20},
        ),
      ).called(1);
      verify(() => mockCache.save('users', dummyPageJson)).called(1);
    });

    test('1ページ目: キャッシュが存在しない場合、APIから取得してキャッシュに保存されること', () async {
      // Arrange
      when(() => mockCache.getWithTimestamp('users'))
          .thenAnswer((_) async => (null, null));

      final mockResponse = MockMapResponse();
      when(() => mockResponse.data).thenReturn(dummyPageJson);
      when(
        () => mockApi.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'page': 1, 'limit': 20},
        ),
      ).thenAnswer((_) async => mockResponse);
      when(() => mockCache.save('users', dummyPageJson))
          .thenAnswer((_) async {});

      // Act
      final (userPage, fetchedAt) = await repository.fetchUsers();

      // Assert
      check(userPage.items.length).equals(1);
      check(userPage.items.first.name).equals('Test User 1');
      check(userPage.hasMore).equals(true);
      check(fetchedAt).equals(DateTime(2026, 5, 17, 10));

      verify(
        () => mockApi.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'page': 1, 'limit': 20},
        ),
      ).called(1);
      verify(() => mockCache.save('users', dummyPageJson)).called(1);
    });

    test('2ページ目以降: キャッシュの参照も保存も行わず、指定page/limitでAPIを取得すること', () async {
      // Arrange
      final page2Json = <String, dynamic>{
        'items': [
          {...dummyJson, 'id': 21, 'name': 'Test User 21'},
        ],
        'page': 2,
        'limit': 10,
        'totalCount': 21,
        'hasMore': false,
      };
      final mockResponse = MockMapResponse();
      when(() => mockResponse.data).thenReturn(page2Json);
      when(
        () => mockApi.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'page': 2, 'limit': 10},
        ),
      ).thenAnswer((_) async => mockResponse);

      // Act
      final (userPage, fetchedAt) = await repository.fetchUsers(
        page: 2,
        limit: 10,
      );

      // Assert
      check(userPage.page).equals(2);
      check(userPage.limit).equals(10);
      check(userPage.hasMore).equals(false);
      check(userPage.items.first.id).equals(21);
      check(fetchedAt).equals(DateTime(2026, 5, 17, 10));

      verifyNever(() => mockCache.getWithTimestamp(any<String>()));
      verifyNever(() => mockCache.save(any<String>(), any<dynamic>()));
      verify(
        () => mockApi.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'page': 2, 'limit': 10},
        ),
      ).called(1);
    });

    test(
      'APIからのレスポンスデータが null の場合、AppException.dataParse をスローし、キャッシュは保存されないこと',
      () async {
        // Arrange
        when(() => mockCache.getWithTimestamp('users'))
            .thenAnswer((_) async => (null, null));

        final mockResponse = MockMapResponse();
        when(() => mockResponse.data).thenReturn(null);
        when(
          () => mockApi.get<Map<String, dynamic>>(
            '/users',
            queryParameters: {'page': 1, 'limit': 20},
          ),
        ).thenAnswer((_) async => mockResponse);

        // Act & Assert
        await check(repository.fetchUsers()).throws<DataParseException>();

        verify(
          () => mockApi.get<Map<String, dynamic>>(
            '/users',
            queryParameters: {'page': 1, 'limit': 20},
          ),
        ).called(1);
        verify(
          () => mockTalker.handle(
            const AppException.dataParse(),
            any<StackTrace>(),
            'Failed to parse API user data: Response data is invalid.',
          ),
        ).called(1);
        verifyNever(() => mockCache.save(any<String>(), any<dynamic>()));
      },
    );

    test('APIレスポンスが items: [] の正常な空ページMapの場合、空のUserPageとして受理されること', () async {
      // Arrange
      final emptyPageJson = <String, dynamic>{
        'items': <dynamic>[],
        'page': 2,
        'limit': 20,
        'totalCount': 20,
        'hasMore': false,
      };
      final mockResponse = MockMapResponse();
      when(() => mockResponse.data).thenReturn(emptyPageJson);
      when(
        () => mockApi.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'page': 2, 'limit': 20},
        ),
      ).thenAnswer((_) async => mockResponse);

      // Act
      final (userPage, _) = await repository.fetchUsers(page: 2);

      // Assert
      check(userPage.items).isEmpty();
      check(userPage.page).equals(2);
      check(userPage.limit).equals(20);
      check(userPage.totalCount).equals(20);
      check(userPage.hasMore).equals(false);
      verifyNever(() => mockCache.save(any<String>(), any<dynamic>()));
    });

    test('forceRefresh が true の場合、キャッシュを無視してAPIからデータを再取得し、保存すること', () async {
      // Arrange
      final mockResponse = MockMapResponse();
      when(() => mockResponse.data).thenReturn(dummyPageJson);
      when(
        () => mockApi.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'page': 1, 'limit': 20},
        ),
      ).thenAnswer((_) async => mockResponse);
      when(() => mockCache.save('users', dummyPageJson))
          .thenAnswer((_) async {});

      // Act
      final (userPage, fetchedAt) = await repository.fetchUsers(
        forceRefresh: true,
      );

      // Assert
      check(userPage.items.length).equals(1);
      check(userPage.items.first.name).equals('Test User 1');
      check(fetchedAt).equals(DateTime(2026, 5, 17, 10));

      verifyNever(() => mockCache.getWithTimestamp(any<String>()));
      verify(
        () => mockApi.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'page': 1, 'limit': 20},
        ),
      ).called(1);
      verify(() => mockCache.save('users', dummyPageJson)).called(1);
    });

    test('page または limit が1未満の場合、RangeError をスローすること', () async {
      await check(repository.fetchUsers(page: 0)).throws<RangeError>();
      await check(repository.fetchUsers(limit: 0)).throws<RangeError>();
      verifyNever(
        () => mockApi.get<Map<String, dynamic>>(
          any(),
          queryParameters: any(named: 'queryParameters'),
        ),
      );
    });

    test('API通信でエラーが発生した場合、例外がそのまま投げられ、キャッシュは保存されないこと', () async {
      // Arrange
      final exception = Exception('API Error');
      when(() => mockCache.getWithTimestamp('users'))
          .thenAnswer((_) async => (null, null));
      when(
        () => mockApi.get<Map<String, dynamic>>(
          '/users',
          queryParameters: {'page': 1, 'limit': 20},
        ),
      ).thenThrow(exception);

      // Act & Assert
      try {
        await repository.fetchUsers();
        fail('Exception not thrown');
      } on Exception catch (e) {
        check(e).equals(exception);
      }

      verifyNever(() => mockCache.save(any<String>(), any<dynamic>()));
    });

    test(
      'キャッシュ内のページメタデータが不正な場合、AppException.dataParse をスローしログを出力すること',
      () async {
        // Arrange
        when(() => mockCache.getWithTimestamp('users')).thenAnswer(
          (_) async => (
            <String, dynamic>{
              'items': [dummyJson],
              'page': 'invalid',
              'limit': 20,
              'totalCount': 1,
              'hasMore': false,
            },
            dummyTimestamp,
          ),
        );

        // Act & Assert
        await check(repository.fetchUsers()).throws<DataParseException>();
        verify(
          () => mockTalker.handle(
            const AppException.dataParse(),
            any<StackTrace>(),
            'Failed to parse cached user data: '
            'Response pagination metadata is invalid.',
          ),
        ).called(1);
      },
    );

    test('キャッシュ内のユーザー要素が不正な場合、AppException.dataParse をスローしログを出力すること', () async {
      // Arrange
      when(() => mockCache.getWithTimestamp('users')).thenAnswer(
        (_) async => (
          <String, dynamic>{
            'items': [
              {'id': 'invalid-id'},
            ],
            'page': 1,
            'limit': 20,
            'totalCount': 1,
            'hasMore': false,
          },
          dummyTimestamp,
        ),
      );

      // Act & Assert
      await check(repository.fetchUsers()).throws<DataParseException>();
      verify(
        () => mockTalker.handle(
          any<Object>(),
          any<StackTrace>(),
          'Failed to parse cached user data: Failed to parse UserModel',
        ),
      ).called(1);
    });

    test('imageBaseUrl が設定されている場合、avatarUrl が動的に付与されること', () async {
      final repoWithImage = UserRepository(
        api: mockApi,
        cache: mockCache,
        talker: mockTalker,
        clock: () => DateTime(2026, 5, 17, 10),
        imageBaseUrl: 'https://picsum.photos',
      );

      when(() => mockCache.getWithTimestamp('users'))
          .thenAnswer((_) async => (dummyPageJson, dummyTimestamp));

      final (userPage, _) = await repoWithImage.fetchUsers();

      check(userPage.items.first.avatarUrl)
          .equals('https://picsum.photos/seed/1/150/150');
    });

    test('imageBaseUrl が空文字の場合、avatarUrl は null のままであること', () async {
      when(() => mockCache.getWithTimestamp('users'))
          .thenAnswer((_) async => (dummyPageJson, dummyTimestamp));

      final (userPage, _) = await repository.fetchUsers();

      check(userPage.items.first.avatarUrl).isNull();
    });

    test(
      'APIレスポンスのページメタデータが不正な場合、AppException.dataParse をスローしログを出力すること',
      () async {
        // Arrange
        when(() => mockCache.getWithTimestamp('users'))
            .thenAnswer((_) async => (null, null));

        final mockResponse = MockMapResponse();
        when(() => mockResponse.data).thenReturn(<String, dynamic>{
          'items': 'not-a-list',
          'page': 1,
          'limit': 20,
          'totalCount': 1,
          'hasMore': false,
        });
        when(
          () => mockApi.get<Map<String, dynamic>>(
            '/users',
            queryParameters: {'page': 1, 'limit': 20},
          ),
        ).thenAnswer((_) async => mockResponse);

        // Act & Assert
        await check(repository.fetchUsers()).throws<DataParseException>();
        verify(
          () => mockTalker.handle(
            const AppException.dataParse(),
            any<StackTrace>(),
            'Failed to parse API user data: '
            'Response pagination metadata is invalid.',
          ),
        ).called(1);
      },
    );

    test(
      'APIレスポンスのリスト内に不正データが含まれる場合、AppException.dataParse をスローしログを出力すること',
      () async {
        // Arrange
        when(() => mockCache.getWithTimestamp('users'))
            .thenAnswer((_) async => (null, null));

        final mockResponse = MockMapResponse();
        when(() => mockResponse.data).thenReturn(<String, dynamic>{
          'items': [
            {'id': 'invalid-id'},
          ],
          'page': 1,
          'limit': 20,
          'totalCount': 1,
          'hasMore': false,
        });
        when(
          () => mockApi.get<Map<String, dynamic>>(
            '/users',
            queryParameters: {'page': 1, 'limit': 20},
          ),
        ).thenAnswer((_) async => mockResponse);

        // Act & Assert
        await check(repository.fetchUsers()).throws<DataParseException>();
        verify(
          () => mockTalker.handle(
            any<Object>(),
            any<StackTrace>(),
            'Failed to parse API user data: Failed to parse UserModel',
          ),
        ).called(1);
      },
    );
  });

  group('UserRepository - CRUD operations', () {
    test('createUser: 正しい引数でPOSTを呼び出し、UserModelを返すこと', () async {
      // Arrange
      final mockResponse = MockMapResponse();
      when(() => mockResponse.data).thenReturn(dummyJson);
      when(
        () => mockApi.post<Map<String, dynamic>>(
          '/users',
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => mockResponse);

      when(() => mockCache.clear(any())).thenAnswer((_) async {});

      // Act
      final result = await repository.createUser(
        'Test User 1',
        'test1@example.com',
      );

      // Assert
      check(result.id).equals(1);
      check(result.name).equals('Test User 1');
      verify(
        () => mockApi.post<Map<String, dynamic>>(
          '/users',
          data: any(
            named: 'data',
            that: isA<Map<String, dynamic>>().having(
              (m) => m['name'],
              'name',
              'Test User 1',
            ),
          ),
        ),
      ).called(1);
      verify(() => mockCache.clear('users')).called(1);
    });

    test('updateUserName: 正しいIDとデータでPATCHを呼び出し、更新されたUserModelを返すこと', () async {
      // Arrange
      final updatedJson = {...dummyJson, 'name': 'Updated Name'};
      final mockResponse = MockMapResponse();
      when(() => mockResponse.data).thenReturn(updatedJson);
      when(
        () => mockApi.patch<Map<String, dynamic>>(
          '/users/1',
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => mockResponse);

      when(() => mockCache.clear(any())).thenAnswer((_) async {});

      // Act
      final result = await repository.updateUserName(1, 'Updated Name');

      // Assert
      check(result.id).equals(1);
      check(result.name).equals('Updated Name');
      verify(
        () => mockApi.patch<Map<String, dynamic>>(
          '/users/1',
          data: {'name': 'Updated Name'},
        ),
      ).called(1);
      verify(() => mockCache.clear('users')).called(1);
    });

    test('deleteUser: 正しいIDでDELETEを呼び出すこと', () async {
      // Arrange
      final mockResponse = MockVoidResponse();
      when(() => mockApi.delete<void>('/users/1'))
          .thenAnswer((_) async => mockResponse);

      when(() => mockCache.clear(any())).thenAnswer((_) async {});

      // Act
      await repository.deleteUser(1);

      // Assert
      verify(() => mockApi.delete<void>('/users/1')).called(1);
      verify(() => mockCache.clear('users')).called(1);
    });

    test('createUser: レスポンスデータがnullの場合、例外を投げること', () async {
      // Arrange
      final mockResponse = MockMapResponse();
      when(() => mockResponse.data).thenReturn(null);
      when(
        () =>
            mockApi.post<Map<String, dynamic>>(any(), data: any(named: 'data')),
      ).thenAnswer((_) async => mockResponse);

      // Act & Assert
      await check(repository.createUser('Name', 'email@example.com'))
          .throws<DataParseException>();

      verify(
        () => mockTalker.handle(
          const AppException.dataParse(),
          any<StackTrace>(),
          'Failed to parse created user data: Response data is invalid.',
        ),
      ).called(1);
    });

    test('createUser: レスポンスデータがMapだが型不一致の場合、例外を投げること', () async {
      // Arrange
      final mockResponse = MockMapResponse();
      when(() => mockResponse.data).thenReturn({'id': 'not-an-int'});
      when(
        () =>
            mockApi.post<Map<String, dynamic>>(any(), data: any(named: 'data')),
      ).thenAnswer((_) async => mockResponse);

      // Act & Assert
      await check(repository.createUser('Name', 'email@example.com'))
          .throws<DataParseException>();

      verify(
        () => mockTalker.handle(
          any<Object>(),
          any<StackTrace>(),
          'Failed to parse created user data: Failed to parse UserModel',
        ),
      ).called(1);
    });

    test('updateUserName: レスポンスデータがnullの場合、例外を投げること', () async {
      // Arrange
      final mockResponse = MockMapResponse();
      when(() => mockResponse.data).thenReturn(null);
      when(
        () => mockApi.patch<Map<String, dynamic>>(
          any(),
          data: any(named: 'data'),
        ),
      ).thenAnswer((_) async => mockResponse);

      // Act & Assert
      await check(repository.updateUserName(1, 'New Name'))
          .throws<DataParseException>();

      verify(
        () => mockTalker.handle(
          const AppException.dataParse(),
          any<StackTrace>(),
          'Failed to parse updated user data: Response data is invalid.',
        ),
      ).called(1);
    });
  });

  group('userRepositoryProvider', () {
    test('依存関係（APIクライアントとキャッシュマネージャー）が正しく注入された '
        'UserRepository のインスタンスを提供すること', () {
      // 1. Arrange
      final mockApi = MockApiClient();
      final mockCache = MockCacheManager();

      final container = ProviderContainer(
        overrides: [
          apiClientProvider.overrideWithValue(mockApi),
          cacheManagerProvider.overrideWithValue(mockCache),
          loggerProvider.overrideWithValue(mockTalker),
          clockProvider.overrideWithValue(DateTime.now),
        ],
      );
      addTearDown(container.dispose);

      // 2. Act
      final repository = container.read(userRepositoryProvider);

      // 3. Assert
      check(repository).isA<UserRepository>();
      check(repository.api).equals(mockApi);
      check(repository.cache).equals(mockCache);
    });
  });
}
