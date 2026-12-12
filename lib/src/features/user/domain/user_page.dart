import 'package:flutter_sample/src/features/user/domain/user_model.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'user_page.freezed.dart';

/// ユーザー一覧APIの1ページ分のレスポンスモデル
@freezed
sealed class UserPage with _$UserPage {
  /// コンストラクタ
  const factory({
    required List<UserModel> items,
    required int page,
    required int limit,
    required int totalCount,
    required bool hasMore,
  }) = _UserPage;
}
