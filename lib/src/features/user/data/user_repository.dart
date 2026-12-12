import 'package:flutter_sample/src/core/config/env_config.dart';
import 'package:flutter_sample/src/core/exceptions/app_exception.dart';
import 'package:flutter_sample/src/core/network/api_client.dart';
import 'package:flutter_sample/src/core/storage/cache_manager.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/user/domain/user_model.dart';
import 'package:flutter_sample/src/features/user/domain/user_page.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker_flutter/talker_flutter.dart';

part 'user_repository.g.dart';

/// UserRepositoryを提供するプロバイダ
@riverpod
UserRepository userRepository(Ref ref) {
  return UserRepository(
    api: ref.watch(apiClientProvider),
    cache: ref.watch(cacheManagerProvider),
    talker: ref.watch(loggerProvider),
    clock: ref.watch(clockProvider),
    imageBaseUrl: ref.watch(envConfigProvider).imageBaseUrl,
  );
}

/// UserRepository本体
class UserRepository {
  /// コンストラクタ
  const new({
    required this.api,
    required this.cache,
    required this.talker,
    required this.clock,
    this.imageBaseUrl = '',
  });

  /// APIクライアント
  final ApiClient api;

  /// キャッシュマネージャー
  final CacheManager cache;

  /// ロガー
  final Talker talker;

  /// 現在日時取得関数
  final DateTime Function() clock;

  /// 画像ベースURL
  final String imageBaseUrl;

  /// キャッシュのキー
  static const cacheKey = 'users';

  /// 1ページあたりのデフォルト取得件数
  static const defaultPageSize = 20;

  /// ユーザー一覧を指定ページ単位で取得
  /// [page] 取得ページ番号（1始まり）
  /// [limit] 1ページあたりの取得件数（1以上）
  /// [forceRefresh] true の場合はキャッシュを無視してAPIから再取得する
  Future<(UserPage, DateTime)> fetchUsers({
    int page = 1,
    int limit = defaultPageSize,
    bool forceRefresh = false,
  }) async {
    if (page < 1) {
      throw RangeError.value(page, 'page', 'must be >= 1');
    }
    if (limit < 1) {
      throw RangeError.value(limit, 'limit', 'must be >= 1');
    }

    // 1ページ目かつ強制更新でない場合のみ、キャッシュを確認する
    if (page == 1 && !forceRefresh) {
      final (cachedData, timestamp) = await cache.getWithTimestamp(cacheKey);
      if (cachedData case final Map<String, dynamic> data) {
        // キャッシュから読み込む
        talker.debug('Loaded users page 1 from cache.');
        final userPage = _parsePage(data, 'Failed to parse cached user data');
        return (userPage, timestamp ?? clock());
      }
      // 旧バージョンの配列形式など、互換性のないキャッシュは削除してAPIから取り直す
      if (cachedData != null) {
        talker.debug('Cleared incompatible users cache format.');
        await cache.clear(cacheKey);
      }
    }

    // APIから取得
    final response = await api.get<Map<String, dynamic>>(
      '/users',
      queryParameters: {'page': page, 'limit': limit},
    );
    if (response.data case final Map<String, dynamic> data) {
      final userPage = _parsePage(data, 'Failed to parse API user data');

      // 1ページ目のみキャッシュに保存（上書き）
      if (page == 1) {
        await cache.save(cacheKey, data);
        talker.debug('Fetched users page 1 from API and saved to cache.');
      } else {
        talker.debug('Fetched users page $page from API.');
      }

      return (userPage, clock());
    }

    talker.handle(
      const AppException.dataParse(),
      StackTrace.current,
      'Failed to parse API user data: Response data is invalid.',
    );
    throw const AppException.dataParse();
  }

  /// ユーザーを新規作成する (POSTのサンプル)
  Future<UserModel> createUser(String name, String email) async {
    final response = await api.post<Map<String, dynamic>>(
      '/users',
      data: {
        'name': name,
        'email': email,
        'phone': '000-0000-0000',
        'website': 'example.com',
        'address': {'city': '未設定', 'street': '未設定', 'suite': '未設定'},
      },
    );

    final user = _parseUser(response.data, 'Failed to parse created user data');

    // キャッシュをクリア
    await cache.clear(cacheKey);
    talker.debug('Created user and cleared cache.');

    return user;
  }

  /// ユーザー名を更新する (PATCHのサンプル)
  Future<UserModel> updateUserName(int id, String newName) async {
    final response = await api.patch<Map<String, dynamic>>(
      '/users/$id',
      data: {'name': newName},
    );

    final user = _parseUser(response.data, 'Failed to parse updated user data');

    // キャッシュをクリア
    await cache.clear(cacheKey);
    talker.debug('Updated user name and cleared cache.');

    return user;
  }

  /// ユーザーを削除する (DELETEのサンプル)
  Future<void> deleteUser(int id) async {
    await api.delete<void>('/users/$id');

    // キャッシュをクリア
    await cache.clear(cacheKey);
    talker.debug('Deleted user and cleared cache.');
  }

  UserPage _parsePage(Map<String, dynamic> data, String errorMessage) {
    final rawItems = data['items'];
    final rawPage = data['page'];
    final rawLimit = data['limit'];
    final rawTotalCount = data['totalCount'];
    final rawHasMore = data['hasMore'];

    if (rawItems is! List<dynamic> ||
        rawPage is! int ||
        rawLimit is! int ||
        rawTotalCount is! int ||
        rawHasMore is! bool) {
      talker.handle(
        const AppException.dataParse(),
        StackTrace.current,
        '$errorMessage: Response pagination metadata is invalid.',
      );
      throw const AppException.dataParse();
    }

    final users = rawItems
        .map((e) => _parseUser(e, errorMessage))
        .toList(growable: false);

    return UserPage(
      items: users,
      page: rawPage,
      limit: rawLimit,
      totalCount: rawTotalCount,
      hasMore: rawHasMore,
    );
  }

  UserModel _parseUser(Object? responseData, String errorMessage) {
    if (responseData case final Map<String, dynamic> data) {
      try {
        final user = UserModel.fromJson(data);
        if (user.avatarUrl == null && imageBaseUrl.isNotEmpty) {
          return user.copyWith(
            avatarUrl: '$imageBaseUrl/seed/${user.id}/150/150',
          );
        }
        return user;
      } on Object catch (e, st) {
        talker.handle(e, st, '$errorMessage: Failed to parse UserModel');
        throw const AppException.dataParse();
      }
    }
    talker.handle(
      const AppException.dataParse(),
      StackTrace.current,
      '$errorMessage: Response data is invalid.',
    );
    throw const AppException.dataParse();
  }
}
