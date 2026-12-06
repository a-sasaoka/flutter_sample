import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sample/src/app/router/app_router.dart';
import 'package:flutter_sample/src/core/services/app_lock_state_provider.dart';
import 'package:flutter_sample/src/core/ui/error_handler.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/ui/snackbar_extension.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/debouncer.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/core/widgets/empty_state_widget.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/memos/application/memo_notifier.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_sort_order.dart';
import 'package:flutter_sample/src/features/memos/presentation/memo_list_shimmer.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_calendar_view.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_card.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_form_bottom_sheet.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// メモ画面
class MemoScreen extends HookConsumerWidget {
  /// コンストラクタ
  const new({this.action, this.initialMemoId, super.key});

  /// ウィジェット等から渡されるアクション（'create' など）
  final String? action;

  /// 通知ディープリンク等から渡される対象メモID
  final String? initialMemoId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final isCalendarView = useState(false);
    final selectedCalendarDate = useState<DateTime?>(null);
    final handledMemoIdRef = useRef<String?>(null);
    final deepLinkRequestSeqRef = useRef(0);
    final pendingLockedDeepLinkRef =
        useRef<({MemoModel? memo, String? userId, int requestSeq})?>(null);
    final hasPendingLockedDeepLink = useState(false);

    // 📱 新規追加アクションが指定されている場合のみ、アプリロック解除を待機して入力シートを開く
    final isCreateAction = action == 'create';
    final targetMemoId = initialMemoId?.trim();
    final hasMemoIdAction = targetMemoId != null && targetMemoId.isNotEmpty;
    final needsUnlockWatch =
        isCreateAction || hasMemoIdAction || hasPendingLockedDeepLink.value;
    final appUnlocked = needsUnlockWatch && ref.watch(isAppUnlockedProvider);
    final isUnlocked = (isCreateAction || hasMemoIdAction) && appUnlocked;
    final memosAsyncValue = hasMemoIdAction ? ref.watch(memoProvider) : null;

    Future<void> presentTargetMemo(MemoModel? targetMemo) async {
      if (targetMemo != null) {
        await showMemoFormBottomSheet(context, memo: targetMemo);
      } else {
        context.showErrorSnackBar(l10n.memoNotFound);
      }
    }

    useEffect(() {
      if (isCreateAction && isUnlocked) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (context.mounted) {
            context.replace('/memos');
            unawaited(showMemoFormBottomSheet(context));
          }
        });
      }
      return null;
    }, [isCreateAction, isUnlocked]);

    void clearPendingLockedDeepLink() {
      pendingLockedDeepLinkRef.value = null;
      hasPendingLockedDeepLink.value = false;
    }

    // 🔒 ローカル取得中に再ロックされた場合、再解除後に同じユーザー・連番で編集シートを再開する
    useEffect(() {
      final pending = pendingLockedDeepLinkRef.value;
      if (!appUnlocked || pending == null) {
        return null;
      }
      if (deepLinkRequestSeqRef.value != pending.requestSeq ||
          ref.read(currentUserIdProvider) != pending.userId) {
        clearPendingLockedDeepLink();
        return null;
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted &&
            identical(pendingLockedDeepLinkRef.value, pending)) {
          if (deepLinkRequestSeqRef.value != pending.requestSeq ||
              ref.read(currentUserIdProvider) != pending.userId) {
            clearPendingLockedDeepLink();
            return;
          }
          if (ref.read(isAppUnlockedProvider)) {
            clearPendingLockedDeepLink();
            unawaited(presentTargetMemo(pending.memo));
          }
        }
      });
      return null;
    }, [appUnlocked, hasPendingLockedDeepLink.value]);

    // 🔔 通知タップ等で新しい memoId が指定された時点で、一覧の読み込み状態に関わらず
    // 先行取得中の古いリクエストを無効化できるよう連番を進める
    useEffect(() {
      if (hasMemoIdAction) {
        deepLinkRequestSeqRef.value++;
        clearPendingLockedDeepLink();
      }
      return null;
    }, [hasMemoIdAction, targetMemoId]);

    // 🔔 通知タップ等で memoId が指定された場合、アプリロック解除後に対象メモの編集シートを開く
    useEffect(() {
      if (!hasMemoIdAction) {
        handledMemoIdRef.value = null;
        return null;
      }
      if (!isUnlocked || handledMemoIdRef.value == targetMemoId) {
        return null;
      }
      if (memosAsyncValue case AsyncData(
        isLoading: false,
        value: final memos,
      )) {
        handledMemoIdRef.value = targetMemoId;
        final targetId = targetMemoId;
        final requestSeq = deepLinkRequestSeqRef.value;
        final logger = ref.read(loggerProvider);
        final expectedUserId = ref.read(currentUserIdProvider);
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted || deepLinkRequestSeqRef.value != requestSeq) {
            return;
          }
          context.replace('/memos');
          Future<void> openTargetMemo() async {
            var targetMemo = memos.where((m) => m.id == targetId).firstOrNull;
            if (targetMemo == null && expectedUserId != null) {
              try {
                final allLocal = await ref
                    .read(memoRepositoryProvider)
                    .getLocalMemos(expectedUserId);
                if (!context.mounted ||
                    deepLinkRequestSeqRef.value != requestSeq ||
                    ref.read(currentUserIdProvider) != expectedUserId) {
                  return;
                }
                targetMemo = allLocal
                    .where((m) => m.id == targetId)
                    .firstOrNull;
              } on Exception catch (e, st) {
                logger.handle(e, st, '通知対象メモのローカル取得に失敗しました');
                if (context.mounted &&
                    deepLinkRequestSeqRef.value == requestSeq &&
                    ref.read(currentUserIdProvider) == expectedUserId) {
                  context.showSnackBar(
                    ErrorHandler.message(context, e),
                    type: SnackBarType.error,
                    action: SnackBarAction(
                      label: l10n.retry,
                      textColor: Theme.of(context).colorScheme.onErrorContainer,
                      onPressed: () {
                        if (context.mounted &&
                            deepLinkRequestSeqRef.value == requestSeq &&
                            ref.read(currentUserIdProvider) == expectedUserId) {
                          unawaited(openTargetMemo());
                        }
                      },
                    ),
                  );
                }
                return;
              }
            }
            if (!ref.read(isAppUnlockedProvider)) {
              pendingLockedDeepLinkRef.value = (
                memo: targetMemo,
                userId: expectedUserId,
                requestSeq: requestSeq,
              );
              hasPendingLockedDeepLink.value = true;
              return;
            }
            await presentTargetMemo(targetMemo);
          }

          unawaited(openTargetMemo());
        });
      }
      return null;
    }, [hasMemoIdAction, targetMemoId, isUnlocked, memosAsyncValue]);

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l10n.memoTitle),
          actions: [
            IconButton(
              icon: Icon(
                isCalendarView.value ? Icons.view_list : Icons.calendar_month,
              ),
              tooltip: isCalendarView.value
                  ? l10n.memoViewList
                  : l10n.memoViewCalendar,
              onPressed: () {
                unawaited(HapticFeedback.selectionClick());
                isCalendarView.value = !isCalendarView.value;
              },
            ),
            IconButton(
              icon: const Icon(Icons.sync),
              onPressed: () async {
                unawaited(HapticFeedback.lightImpact());
                try {
                  await ref.read(memoProvider.notifier).sync();
                } on Exception catch (e, st) {
                  ref.read(loggerProvider).handle(e, st, '手動同期中にエラーが発生しました');
                  if (context.mounted) {
                    ErrorHandler.showSnackBar(context, e);
                  }
                } finally {
                  unawaited(HapticFeedback.mediumImpact());
                }
              },
              tooltip: l10n.memoSyncing,
            ),
            IconButton(
              key: const Key('memo_export_report_button'),
              icon: const Icon(Icons.picture_as_pdf_outlined),
              tooltip: l10n.memoExportReport,
              onPressed: () => unawaited(
                const PdfExportRoute(source: 'memos').push<void>(context),
              ),
            ),
          ],
        ),
        body: Column(
          children: [
            // 検索窓とソートボタンを上部に配置
            const _MemoSearchAndSortBar(),
            // カテゴリタグ・未同期の絞り込みチップを配置
            const _MemoFilterChipsBar(),
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => ref.read(memoProvider.notifier).sync(),
                child: _MemoListView(
                  isCalendarView: isCalendarView.value,
                  selectedCalendarDate: selectedCalendarDate.value,
                  onDateSelected: (date) => selectedCalendarDate.value = date,
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            unawaited(HapticFeedback.lightImpact());
            DateTime? initialReminderDate;
            if (isCalendarView.value) {
              final selected = selectedCalendarDate.value;
              if (selected != null) {
                final currentMemos =
                    ref.read(memoProvider).asData?.value ?? const <MemoModel>[];
                initialReminderDate = MemoCalendarView.resolveCalendarLocalDate(
                  selected,
                  now: ref.read(clockProvider)(),
                  memos: currentMemos,
                );
              }
            }
            unawaited(
              showMemoFormBottomSheet(
                context,
                initialReminderDate: initialReminderDate,
              ),
            );
          },
          icon: const Icon(Icons.add),
          label: Text(l10n.memoAdd),
        ),
      ),
    );
  }
}

/// メモ一覧の上部に表示する、検索窓と並び替え（ソート）ボタンのバー
class _MemoSearchAndSortBar extends HookConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(memoFilterProvider);

    // デバウンス用のタイマー管理インスタンス
    final debouncer = useMemoized(Debouncer.new);
    useEffect(() => debouncer.dispose, [debouncer]);

    // 入力窓の文字を管理するためのコントローラ
    final controller = useTextEditingController(text: filter.query);
    // 入力中の文字の有無に応じてクリアボタン（×）を即座に再描画するために購読
    useListenable(controller);

    // 外部からクエリが変更された場合に入力欄を同期
    useEffect(() {
      if (filter.query != controller.text) {
        controller.text = filter.query;
      }
      return null;
    }, [filter.query]);

    // 「すべて」チップや「条件をクリア」による明示的な全解除時のみ検索欄と保留中タイマーを取り消す
    ref.listen<int>(memoFilterProvider.select((s) => s.resetCount), (
      previous,
      next,
    ) {
      if (previous != null && next > previous) {
        controller.clear();
        debouncer.cancel();
      }
    });

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          // 検索窓（400msデバウンス検索）
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: l10n.memoSearchHint,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: controller.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          controller.clear();
                          debouncer.cancel();
                          ref.read(memoFilterProvider.notifier).setQuery('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
                contentPadding: const EdgeInsets.symmetric(horizontal: 16),
              ),
              onChanged: (value) {
                // 文字入力の手が400ms止まったタイミングで検索クエリを発火
                debouncer.run(() {
                  ref.read(memoFilterProvider.notifier).setQuery(value);
                });
              },
            ),
          ),
          const SizedBox(width: 8),
          // 並び替えルールを選択するポップアップメニューボタン
          PopupMenuButton<MemoSortOrder>(
            initialValue: filter.sortOrder,
            icon: const Icon(Icons.sort),
            onSelected: (order) {
              ref.read(memoFilterProvider.notifier).setSortOrder(order);
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: MemoSortOrder.createdAtDesc,
                child: Text(l10n.memoSortCreatedAtDesc),
              ),
              PopupMenuItem(
                value: MemoSortOrder.createdAtAsc,
                child: Text(l10n.memoSortCreatedAtAsc),
              ),
              PopupMenuItem(
                value: MemoSortOrder.updatedAtDesc,
                child: Text(l10n.memoSortUpdatedAtDesc),
              ),
              PopupMenuItem(
                value: MemoSortOrder.updatedAtAsc,
                child: Text(l10n.memoSortUpdatedAtAsc),
              ),
              PopupMenuItem(
                value: MemoSortOrder.titleAsc,
                child: Text(l10n.memoSortTitleAsc),
              ),
              PopupMenuItem(
                value: MemoSortOrder.titleDesc,
                child: Text(l10n.memoSortTitleDesc),
              ),
              PopupMenuItem(
                value: MemoSortOrder.custom,
                child: Text(l10n.memoSortCustom),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// カテゴリタグおよび未同期フラグによる横スクロール絞り込みバー
class _MemoFilterChipsBar extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final filter = ref.watch(memoFilterProvider);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Row(
        children: [
          // 「すべて」チップ
          FilterChip(
            label: Text(l10n.memoCategoryAll),
            selected: filter.category == null && !filter.unsyncedOnly,
            onSelected: (_) {
              unawaited(HapticFeedback.selectionClick());
              ref.read(memoFilterProvider.notifier).resetFilter();
            },
          ),
          const SizedBox(width: 8),
          // 各カテゴリチップ
          ...MemoCategory.values.map((cat) {
            final isSelected = filter.category == cat;
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                avatar: Icon(cat.icon, size: 16),
                label: Text(cat.label(l10n)),
                selected: isSelected,
                onSelected: (_) {
                  unawaited(HapticFeedback.selectionClick());
                  ref.read(memoFilterProvider.notifier).toggleCategory(cat);
                },
              ),
            );
          }),
          // 「未同期のみ」チップ
          FilterChip(
            avatar: Icon(
              Icons.cloud_off,
              size: 16,
              color: filter.unsyncedOnly
                  ? Theme.of(context).colorScheme.onErrorContainer
                  : null,
            ),
            label: Text(l10n.memoFilterUnsyncedOnly),
            selected: filter.unsyncedOnly,
            onSelected: (_) {
              unawaited(HapticFeedback.selectionClick());
              ref.read(memoFilterProvider.notifier).toggleUnsyncedOnly();
            },
          ),
        ],
      ),
    );
  }
}

/// タブ非アクティブ中も再表示できるよう保持する Undo / 再試行通知情報
class _PendingUndo {
  const new({
    required this.buildMessage,
    required this.actionLabel,
    required this.onPressed,
  });

  final String Function(BuildContext context) buildMessage;
  final String actionLabel;
  final Future<void> Function() onPressed;
}

/// メモ一覧（リスト・カレンダー）を表示するウィジェット
class _MemoListView extends HookConsumerWidget {
  const new({
    required this.isCalendarView,
    required this.selectedCalendarDate,
    required this.onDateSelected,
  });

  final bool isCalendarView;
  final DateTime? selectedCalendarDate;
  final ValueChanged<DateTime> onDateSelected;

  /// メモ画面が現在アクティブ（表示中）かどうかを判定する
  /// - TickerMode: StatefulShellRoute で非選択タブ（非表示・お休み中）になっていないかを判定
  static bool _isScreenActive(BuildContext context) {
    return TickerMode.valuesOf(context).enabled;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 📱 メモ画面そのものの寿命を表すコンテキスト（カードが破棄されても画面にいる間はmounted）
    final screenContext = context;
    final l10n = screenContext.l10n;
    final isScreenActive = _isScreenActive(screenContext);
    final wasScreenActive = usePrevious(isScreenActive);
    final messenger = ScaffoldMessenger.of(screenContext);
    final memosAsyncValue = ref.watch(memoProvider);
    final filter = ref.watch(memoFilterProvider);
    final canReorder = !filter.hasActiveFilter;
    // 別タブ切り替えに伴う一時クローズ後も復元手段を保てるよう Undo 通知状態を保持
    final pendingUndoRef = useRef<_PendingUndo?>(null);
    final activeUndoControllerRef =
        useRef<ScaffoldFeatureController<SnackBar, SnackBarClosedReason>?>(
          null,
        );
    final suppressedControllersRef =
        useRef<Set<ScaffoldFeatureController<SnackBar, SnackBarClosedReason>>>(
          {},
        );

    void presentPendingUndo() {
      final pending = pendingUndoRef.value;
      // メモ画面が有効かつ「現在選択中（表示中）」の場合のみ通知を表示
      // （別タブ選択中、ログアウト、別画面遷移時は表示しない）
      if (pending == null ||
          !screenContext.mounted ||
          !_isScreenActive(screenContext)) {
        return;
      }
      // 通知表示中に画面遷移しても「元に戻す」が機能するようNotifierを一時保持する
      final releaseKeepAlive = ref.read(memoProvider.notifier).retainForUndo();
      messenger
        ..clearSnackBars()
        ..removeCurrentSnackBar();
      final controller = messenger.showSnackBar(
        SnackBar(
          content: Text(pending.buildMessage(screenContext)),
          action: SnackBarAction(
            label: pending.actionLabel,
            onPressed: () {
              pendingUndoRef.value = null;
              unawaited(pending.onPressed());
            },
          ),
        ),
      );
      activeUndoControllerRef.value = controller;
      unawaited(
        controller.closed.then((_) {
          releaseKeepAlive();
          if (activeUndoControllerRef.value == controller) {
            activeUndoControllerRef.value = null;
          }
          if (suppressedControllersRef.value.remove(controller)) {
            return;
          }
          if (pendingUndoRef.value == pending) {
            pendingUndoRef.value = null;
          }
        }),
      );
    }

    // タブ切り替えでメモ画面が非アクティブになった際は表示中のSnackBarを一時的に閉じ、
    // 保留中のUndoが残っていればメモタブへ戻った際に再表示する
    useEffect(() {
      if (wasScreenActive == true && !isScreenActive) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (screenContext.mounted && !_isScreenActive(screenContext)) {
            final activeController = activeUndoControllerRef.value;
            if (activeController != null) {
              suppressedControllersRef.value.add(activeController);
            }
            messenger.clearSnackBars();
          }
        });
      } else if (wasScreenActive == false &&
          isScreenActive &&
          pendingUndoRef.value != null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          presentPendingUndo();
        });
      }
      return null;
    }, [isScreenActive, messenger]);

    // スワイプ削除の処理（ローカル削除完了時点でUndoを提供し、画面の有効性に応じて通知を管理）
    Future<bool> handleDismissMemo(MemoModel memo) async {
      unawaited(HapticFeedback.mediumImpact());
      final memoNotifier = ref.read(memoProvider.notifier);
      final logger = ref.read(loggerProvider);
      late final Future<void> Function() handleRestoreMemo;

      void showUndoSnackBar({
        required String Function(BuildContext context) buildMessage,
        required String actionLabel,
      }) {
        if (!screenContext.mounted) {
          return;
        }
        pendingUndoRef.value = _PendingUndo(
          buildMessage: buildMessage,
          actionLabel: actionLabel,
          onPressed: handleRestoreMemo,
        );
        presentPendingUndo();
      }

      handleRestoreMemo = () async {
        unawaited(HapticFeedback.lightImpact());
        try {
          await memoNotifier.restoreMemo(memo.id, expectedUserId: memo.userId);
        } on Exception catch (e, st) {
          logger.handle(e, st, 'メモの復元中にエラーが発生しました');
          showUndoSnackBar(
            buildMessage: (context) => ErrorHandler.message(context, e),
            actionLabel: l10n.retry,
          );
        }
      };

      try {
        await memoNotifier.deleteMemo(memo.id);
        showUndoSnackBar(
          buildMessage: (_) => l10n.memoDeleted,
          actionLabel: l10n.memoUndo,
        );
        return true; // 削除成功：消去アニメーションを進める
      } on Exception catch (e) {
        // 削除失敗：メモ画面が有効かつ選択中の場合のみエラーSnackBarを表示し、カードを元の位置へ戻す（再操作可能）
        if (screenContext.mounted && _isScreenActive(screenContext)) {
          ErrorHandler.showSnackBar(screenContext, e);
        }
        return false;
      }
    }

    return switch (memosAsyncValue) {
      AsyncData(value: final memos) when isCalendarView => MemoCalendarView(
        memos: memos,
        selectedDate: selectedCalendarDate,
        onDateSelected: onDateSelected,
        onMemoTap: (memo) =>
            unawaited(showMemoFormBottomSheet(context, memo: memo)),
        onMemoDismiss: handleDismissMemo,
      ),
      AsyncData(value: final memos) when memos.isEmpty => ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          SizedBox(height: MediaQuery.sizeOf(context).height * 0.15),
          if (filter.hasActiveFilter)
            EmptyStateWidget(
              title: l10n.memoSearchEmpty,
              actionLabel: l10n.memoClearFilter,
              onAction: () {
                unawaited(HapticFeedback.lightImpact());
                ref.read(memoFilterProvider.notifier).resetFilter();
              },
            )
          else
            EmptyStateWidget(title: l10n.memoEmpty),
        ],
      ),
      AsyncData(value: final memos) => ReorderableListView.builder(
        buildDefaultDragHandles: false,
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
        itemCount: memos.length,
        onReorderItem: (oldIndex, newIndex) async {
          // 操作時の触覚フィードバック
          unawaited(HapticFeedback.mediumImpact());
          try {
            // 並び替え処理を実行（DB保存完了まで待機）
            await ref
                .read(memoProvider.notifier)
                .reorderMemos(oldIndex, newIndex);
          } on Exception catch (e) {
            // 保存に失敗し、画面が有効かつアクティブな場合のみエラー通知を表示
            if (screenContext.mounted && _isScreenActive(screenContext)) {
              ErrorHandler.showSnackBar(screenContext, e);
            }
          }
        },
        itemBuilder: (_, index) {
          final memo = memos[index];
          return MemoCard(
            key: ValueKey(memo.id),
            index: index,
            memo: memo,
            canReorder: canReorder,
            onTap: () =>
                unawaited(showMemoFormBottomSheet(context, memo: memo)),
            onDismiss: () => handleDismissMemo(memo),
          );
        },
      ),
      AsyncError() => Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(l10n.errorUnknown),
          ],
        ),
      ),
      _ => const MemoListShimmer(),
    };
  }
}
