import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/utils/app_lifecycle_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/widgets/highlighted_text.dart';
import 'package:flutter_sample/src/features/memos/application/memo_notifier.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// 📝 メモ1件を表示するカードウィジェット（リスト・カレンダー共通）
class MemoCard extends HookConsumerWidget {
  /// コンストラクタ
  const new({
    required this.index,
    required this.memo,
    required this.canReorder,
    required this.onDismiss,
    this.onTap,
    this.showDragHandle = true,
    super.key,
  });

  /// 一覧内のインデックス（ドラッグ並び替え用）
  final int index;

  /// 表示対象のメモデータ
  final MemoModel memo;

  /// ドラッグ並び替えが現在許可されているか
  final bool canReorder;

  /// 削除実行時のコールバック（戻り値 `true` でスワイプ消去アニメーション完了）
  final Future<bool> Function() onDismiss;

  /// カードタップ時のコールバック
  final VoidCallback? onTap;

  /// ドラッグハンドルを表示するかどうか
  final bool showDragHandle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final searchQuery = ref.watch(memoFilterProvider).query;
    final reminderAt = memo.reminderAt;
    final clock = ref.watch(clockProvider);
    final resumedEpoch = useState(0);
    final timerTick = useState(0);

    // アプリ復帰時に現在時刻から期限状態を判定し直し、期限前の場合はタイマーを再設定する
    ref.listen<AppLifecycleState>(appLifecycleProvider, (_, next) {
      if (next == AppLifecycleState.resumed) {
        resumedEpoch.value++;
      }
    });

    // 表示中に期限へ達した時点で 1 度だけ再描画して期限切れ表示へ切り替える
    useEffect(() {
      if (reminderAt == null) {
        return null;
      }
      final remaining = reminderAt.difference(clock());
      if (remaining <= Duration.zero) {
        return null;
      }
      final delay = remaining + const Duration(milliseconds: 1);
      final timer = Timer(delay, () {
        if (context.mounted) {
          timerTick.value++;
        }
      });
      return timer.cancel;
    }, [reminderAt, clock, resumedEpoch.value, timerTick.value]);

    // timerTick.value の更新に伴う再描画でも常に最新時刻を取得して判定する
    final now = clock();
    final isReminderExpired = reminderAt != null && !reminderAt.isAfter(now);

    return Dismissible(
      key: ValueKey(memo.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: colorScheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete, color: colorScheme.onError),
      ),
      // スワイプ完了前に非同期削除を試行し、画面の生存状態に応じてUndoを表示
      confirmDismiss: (_) => onDismiss(),
      child: Card(
        margin: const EdgeInsets.only(bottom: 12),
        child: ListTile(
          onTap: onTap,
          contentPadding: const EdgeInsets.fromLTRB(16, 8, 8, 8),
          title: Row(
            children: [
              Expanded(
                child: HighlightedText(
                  text: memo.title,
                  highlight: searchQuery,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (memo.category case final MemoCategory cat) ...[
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        cat.icon,
                        size: 12,
                        color: colorScheme.onSecondaryContainer,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        cat.label(l10n),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: colorScheme.onSecondaryContainer,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 4),
              HighlightedText(
                text: memo.content,
                highlight: searchQuery,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              if (reminderAt != null) ...[
                const SizedBox(height: 6),
                _ReminderBadge(
                  reminderAt: reminderAt,
                  isExpired: isReminderExpired,
                ),
              ],
              const SizedBox(height: 8),
              Row(
                children: [
                  Icon(
                    memo.isSynced ? Icons.cloud_done : Icons.cloud_off,
                    size: 14,
                    color: memo.isSynced
                        ? colorScheme.primary
                        : colorScheme.error,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    memo.isSynced ? l10n.memoSynced : l10n.memoUnsynced,
                    style: TextStyle(
                      fontSize: 10,
                      color: memo.isSynced
                          ? colorScheme.primary
                          : colorScheme.error,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${memo.createdAt.month}/${memo.createdAt.day} '
                    '${memo.createdAt.hour.toString().padLeft(2, '0')}:'
                    '${memo.createdAt.minute.toString().padLeft(2, '0')}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(fontSize: 10),
                  ),
                ],
              ),
            ],
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                icon: Icon(
                  Icons.delete_outline,
                  color: colorScheme.onSurfaceVariant,
                ),
                tooltip: l10n.delete,
                onPressed: () => unawaited(onDismiss()),
              ),
              if (showDragHandle)
                if (canReorder)
                  ReorderableDragStartListener(
                    index: index,
                    child: Icon(
                      Icons.drag_handle,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  )
                else
                  Icon(
                    Icons.drag_handle,
                    color: colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReminderBadge extends StatelessWidget {
  const new({required this.reminderAt, required this.isExpired});

  final DateTime reminderAt;
  final bool isExpired;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final local = reminderAt.toLocal();
    final formatted =
        '${local.year}/${local.month}/${local.day} '
        '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';

    final backgroundColor = isExpired
        ? colorScheme.errorContainer
        : colorScheme.primaryContainer;
    final foregroundColor = isExpired
        ? colorScheme.onErrorContainer
        : colorScheme.onPrimaryContainer;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isExpired ? Icons.notifications_off_outlined : Icons.alarm_outlined,
            size: 13,
            color: foregroundColor,
          ),
          const SizedBox(width: 4),
          Text(
            isExpired ? '$formatted (${l10n.memoReminderExpired})' : formatted,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: foregroundColor,
            ),
          ),
        ],
      ),
    );
  }
}
