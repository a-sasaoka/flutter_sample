import 'package:flutter_sample/src/features/user/domain/user_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_pagination_state.freezed.dart';

/// ユーザー一覧のページネーション状態モデル
@freezed
sealed class UserPaginationState with _$UserPaginationState {
  /// コンストラクタ
  const factory({
    required List<UserModel> items,
    DateTime? lastFetchedAt,
    @Default(1) int currentPage,
    @Default(false) bool hasMore,
    @Default(false) bool isLoadingNextPage,
    Object? nextPageError,
  }) = _UserPaginationState;
}
