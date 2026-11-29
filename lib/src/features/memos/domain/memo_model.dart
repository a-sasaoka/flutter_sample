import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'memo_model.freezed.dart';

/// メモモデル
@freezed
sealed class MemoModel with _$MemoModel {
  const factory({
    required String id,
    required String userId,
    required String title,
    required String content,
    required DateTime createdAt,
    required DateTime updatedAt,
    @Default(false) bool isDeleted,
    @Default(false) bool isSynced,
    MemoCategory? category,
    @Default(0) int sortOrder,
    DateTime? reminderAt,
  }) = _MemoModel;
}
