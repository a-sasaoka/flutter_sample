import 'package:flutter_sample/src/features/user/application/user_notifier.dart';
import 'package:flutter_sample/src/features/user/domain/user_pagination_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_search_query.g.dart';

/// ユーザー検索クエリ（キーワード）を管理するプロバイダー
@riverpod
class UserSearchQuery extends _$UserSearchQuery {
  @override
  String build() => '';

  /// 検索クエリを更新します
  void setQuery(String query) {
    if (state != query) {
      state = query;
    }
  }

  /// 検索クエリをクリア（空文字にリセット）します
  void clear() {
    state = '';
  }
}

/// 検索クエリによって絞り込まれたユーザー一覧を提供するプロバイダー
@riverpod
AsyncValue<UserPaginationState> filteredUsers(Ref ref) {
  final usersAsync = ref.watch(userProvider);
  final query = ref.watch(userSearchQueryProvider).trim().toLowerCase();

  UserPaginationState filterData(UserPaginationState paginationState) {
    if (query.isEmpty) {
      return paginationState;
    }
    final filtered = paginationState.items
        .where((user) {
          final matchesName = user.name.toLowerCase().contains(query);
          final matchesEmail = user.email.toLowerCase().contains(query);
          return matchesName || matchesEmail;
        })
        .toList(growable: false);
    return paginationState.copyWith(items: filtered);
  }

  if (usersAsync.hasValue) {
    return AsyncData(filterData(usersAsync.requireValue));
  }
  if (usersAsync.hasError) {
    return AsyncError(usersAsync.error!, usersAsync.stackTrace!);
  }
  return const AsyncLoading();
}
