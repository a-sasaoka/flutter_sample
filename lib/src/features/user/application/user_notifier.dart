import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/user/data/user_repository.dart';
import 'package:flutter_sample/src/features/user/domain/user_model.dart';
import 'package:flutter_sample/src/features/user/domain/user_pagination_state.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'user_notifier.g.dart';

/// UserNotifier
@riverpod
class UserNotifier extends _$UserNotifier {
  int _requestGeneration = 0;

  @override
  Future<UserPaginationState> build() async {
    _requestGeneration++;
    // 初回表示時は1ページ目を取得（キャッシュがあればキャッシュを使う）
    final (pageData, fetchedAt) = await ref
        .watch(userRepositoryProvider)
        .fetchUsers();
    return UserPaginationState(
      items: _mergeUniqueUsers(const [], pageData.items),
      lastFetchedAt: fetchedAt,
      currentPage: pageData.page,
      hasMore: pageData.hasMore,
    );
  }

  /// 引っ張って更新などで強制的にAPIから1ページ目を再取得する
  Future<void> refresh() async {
    final generation = ++_requestGeneration;

    // 追加読み込み中にリフレッシュされた後、リフレッシュ自体も失敗した場合に
    // 末尾ローディング表示が残留しないよう事前にフラグを降ろす
    if (state.value case final current? when current.isLoadingNextPage) {
      state = AsyncData(current.copyWith(isLoadingNextPage: false));
    }

    // 状態を Loading にする（くるくるを表示したい場合）
    state = const AsyncValue.loading();

    // 非同期で状態を上書きする（forceRefresh: true で1ページ目からリセット）
    final result = await AsyncValue.guard(() async {
      final (pageData, fetchedAt) = await ref
          .read(userRepositoryProvider)
          .fetchUsers(forceRefresh: true);
      return UserPaginationState(
        items: _mergeUniqueUsers(const [], pageData.items),
        lastFetchedAt: fetchedAt,
        currentPage: pageData.page,
        hasMore: pageData.hasMore,
      );
    });

    if (!ref.mounted || generation != _requestGeneration) return;
    state = result;
  }

  /// 次ページを追加取得する
  /// [isRetry] 末尾エラーフッターの再試行ボタンからの呼び出しかどうか
  Future<void> fetchNextPage({bool isRetry = false}) async {
    // 初回ロード中または Pull-to-Refresh 中は追加読み込みを抑止
    if (state.isLoading) return;

    final current = state.value;
    if (current == null) return;
    if (!current.hasMore || current.isLoadingNextPage) return;
    // エラー保持中は自動スクロールでの再取得ループを止め、明示的な再試行のみ許可
    if (!isRetry && current.nextPageError != null) return;

    final generation = _requestGeneration;
    final nextPage = current.currentPage + 1;

    // 同期的に追加読み込み中状態へ遷移させ、同一フレーム内の二重発火を即遮断
    state = AsyncData(
      current.copyWith(isLoadingNextPage: true, nextPageError: null),
    );

    try {
      final (pageData, fetchedAt) = await ref
          .read(userRepositoryProvider)
          .fetchUsers(page: nextPage);

      if (!ref.mounted || generation != _requestGeneration) return;

      final latest = state.value ?? current;

      state = AsyncData(
        latest.copyWith(
          items: _mergeUniqueUsers(latest.items, pageData.items),
          lastFetchedAt: fetchedAt,
          currentPage: pageData.page,
          hasMore: pageData.hasMore,
          isLoadingNextPage: false,
          nextPageError: null,
        ),
      );
    } on Object catch (error, stackTrace) {
      if (!ref.mounted || generation != _requestGeneration) return;
      ref
          .read(loggerProvider)
          .handle(error, stackTrace, 'Failed to fetch next user page');
      final latest = state.value ?? current;
      state = AsyncData(
        latest.copyWith(isLoadingNextPage: false, nextPageError: error),
      );
    }
  }

  List<UserModel> _mergeUniqueUsers(
    List<UserModel> existing,
    List<UserModel> incoming,
  ) {
    final seenIds = existing.map((user) => user.id).toSet();
    final uniqueIncoming = <UserModel>[];
    for (final user in incoming) {
      if (seenIds.add(user.id)) {
        uniqueIncoming.add(user);
      }
    }
    return [...existing, ...uniqueIncoming];
  }
}
