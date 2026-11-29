import 'package:flutter_sample/src/features/dev_tools/domain/rebuild_item.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'rebuild_demo_state.freezed.dart';

/// 再ビルド検証デモ画面の状態クラス
@freezed
sealed class RebuildDemoState with _$RebuildDemoState {
  /// コンストラクタ
  const factory({
    required bool isOptimized,
    required String searchQuery,
    required List<RebuildItem> items,
  }) = _RebuildDemoState;

  const new _();

  /// 初期状態
  factory initial() => const RebuildDemoState(
    isOptimized: false,
    searchQuery: '',
    items: defaultRebuildItems,
  );

  /// 検索クエリで絞り込まれたアイテム一覧
  List<RebuildItem> get filteredItems {
    final query = searchQuery.trim();
    if (query.isEmpty) {
      return items;
    }
    return items.where((item) => item.matchesQuery(query)).toList();
  }
}
