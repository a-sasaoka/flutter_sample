import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sample/src/core/ui/error_handler.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/utils/app_lifecycle_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/memos/application/memo_notifier.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_calendar_view.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// 📝 メモ作成・編集共通のモーダルボトムシートを表示する
Future<void> showMemoFormBottomSheet(
  BuildContext context, {
  MemoModel? memo,
  DateTime? initialReminderDate,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (context) => MemoFormBottomSheet(
      memo: memo,
      initialReminderDate: initialReminderDate,
    ),
  );
}

/// 📝 メモ作成・編集共通フォームウィジェット
class MemoFormBottomSheet extends HookConsumerWidget {
  /// コンストラクタ
  const new({this.memo, this.initialReminderDate, super.key});

  /// 編集対象のメモ（新規作成時は `null`）
  final MemoModel? memo;

  /// カレンダー選択日などから渡されるリマインダー日付の初期候補
  final DateTime? initialReminderDate;

  DateTime _buildDefaultReminderDateTime(DateTime now) {
    final baseDate = initialReminderDate?.toLocal();
    if (baseDate != null) {
      final candidate = DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        9,
      );
      if (candidate.isAfter(now)) {
        return candidate;
      }
      final eveningCandidate = DateTime(
        baseDate.year,
        baseDate.month,
        baseDate.day,
        now.hour,
      ).add(const Duration(hours: 1));
      if (eveningCandidate.isAfter(now)) {
        return eveningCandidate;
      }
    }
    return DateTime(
      now.year,
      now.month,
      now.day,
      now.hour,
    ).add(const Duration(hours: 1));
  }

  String _formatDate(DateTime dateTime) {
    final local = dateTime.toLocal();
    return '${local.year}/${local.month.toString().padLeft(2, '0')}/'
        '${local.day.toString().padLeft(2, '0')}';
  }

  String _formatTime(DateTime dateTime) {
    final local = dateTime.toLocal();
    return '${local.hour.toString().padLeft(2, '0')}:'
        '${local.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final isEdit = memo != null;
    final clock = ref.watch(clockProvider);
    final notificationState = ref.watch(notificationProvider);

    final titleController = useTextEditingController(text: memo?.title ?? '');
    final contentController = useTextEditingController(
      text: memo?.content ?? '',
    );
    final selectedCategory = useState<MemoCategory?>(memo?.category);
    final isReminderEnabled = useState<bool>(memo?.reminderAt != null);
    final selectedReminderAt = useState<DateTime?>(memo?.reminderAt?.toLocal());
    final validationError = useState<String?>(null);
    final isLoading = useState<bool>(false);

    final isNotificationDeniedFromState = switch (notificationState) {
      NotificationStateData(:final authorizationStatus) =>
        authorizationStatus == AuthorizationStatus.denied,
      _ => false,
    };
    final shouldShowPermissionDenied =
        isReminderEnabled.value && isNotificationDeniedFromState;

    // 設定画面で通知を許可して戻ってきた場合に、拒否状態バナーを即座に更新できるよう権限を再取得する
    ref.listen<AppLifecycleState>(appLifecycleProvider, (_, next) {
      if (next == AppLifecycleState.resumed && isReminderEnabled.value) {
        unawaited(
          ref.read(notificationProvider.notifier).refreshPermissionStatus(),
        );
      }
    });

    Future<void> ensureNotificationPermission() async {
      final currentState = ref.read(notificationProvider);
      if (currentState case final NotificationStateData data) {
        final status = data.authorizationStatus;
        if (status == AuthorizationStatus.authorized ||
            status == AuthorizationStatus.provisional ||
            status == AuthorizationStatus.denied) {
          return;
        }
      }

      await ref.read(notificationProvider.notifier).requestPermission();
    }

    Future<void> pickDate() async {
      final now = clock();
      final localNow = now.toLocal();
      final firstDate = DateTime(localNow.year, localNow.month, localNow.day);
      final baseLastDate = MemoCalendarView.maxScheduleLocalDate(now);
      final existingReminder = memo?.reminderAt?.toLocal();
      final existingDate = existingReminder == null
          ? null
          : DateTime(
              existingReminder.year,
              existingReminder.month,
              existingReminder.day,
            );
      final lastDate =
          existingDate != null && existingDate.isAfter(baseLastDate)
          ? existingDate
          : baseLastDate;
      final current =
          selectedReminderAt.value ?? _buildDefaultReminderDateTime(now);
      final normalizedCurrent = DateTime(
        current.year,
        current.month,
        current.day,
      );
      final initialPickerDate = normalizedCurrent.isBefore(firstDate)
          ? firstDate
          : (normalizedCurrent.isAfter(lastDate)
                ? lastDate
                : normalizedCurrent);

      final pickedDate = await showDatePicker(
        context: context,
        initialDate: initialPickerDate,
        firstDate: firstDate,
        lastDate: lastDate,
      );
      if (pickedDate == null || !context.mounted) return;

      selectedReminderAt.value = DateTime(
        pickedDate.year,
        pickedDate.month,
        pickedDate.day,
        current.hour,
        current.minute,
      );
      validationError.value = null;
    }

    Future<void> pickTime() async {
      final now = clock();
      final current =
          selectedReminderAt.value ?? _buildDefaultReminderDateTime(now);
      final pickedTime = await showTimePicker(
        context: context,
        initialTime: TimeOfDay.fromDateTime(current),
      );
      if (pickedTime == null || !context.mounted) return;

      selectedReminderAt.value = DateTime(
        current.year,
        current.month,
        current.day,
        pickedTime.hour,
        pickedTime.minute,
      );
      validationError.value = null;
    }

    final effectivePreviewDateTime =
        selectedReminderAt.value ?? _buildDefaultReminderDateTime(clock());

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      behavior: HitTestBehavior.opaque,
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(
          24,
          24,
          24,
          MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              isEdit ? l10n.memoEdit : l10n.memoAdd,
              style: Theme.of(context).textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: l10n.memoInputTitleHint,
                prefixIcon: const Icon(Icons.title),
                border: const OutlineInputBorder(),
              ),
              enabled: !isLoading.value,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: contentController,
              decoration: InputDecoration(
                labelText: l10n.memoInputContentHint,
                prefixIcon: const Icon(Icons.notes),
                border: const OutlineInputBorder(),
              ),
              maxLines: 3,
              enabled: !isLoading.value,
            ),
            const SizedBox(height: 16),
            // カテゴリ選択用のチップ
            Text(
              l10n.memoCategorySelect,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              children: MemoCategory.values.map((cat) {
                final isSelected = selectedCategory.value == cat;
                return ChoiceChip(
                  avatar: Icon(cat.icon, size: 16),
                  label: Text(cat.label(l10n)),
                  selected: isSelected,
                  onSelected: isLoading.value
                      ? null
                      : (selected) {
                          unawaited(HapticFeedback.selectionClick());
                          selectedCategory.value = selected ? cat : null;
                        },
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            // リマインダー通知設定セクション
            Text(
              l10n.memoReminderSection,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Card(
              margin: EdgeInsets.zero,
              elevation: 0,
              color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
                side: BorderSide(color: colorScheme.outlineVariant),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.memoReminderEnable),
                      secondary: const Icon(Icons.alarm_outlined),
                      value: isReminderEnabled.value,
                      onChanged: isLoading.value
                          ? null
                          : (enabled) async {
                              unawaited(HapticFeedback.selectionClick());
                              isReminderEnabled.value = enabled;
                              validationError.value = null;
                              if (enabled) {
                                selectedReminderAt.value ??=
                                    _buildDefaultReminderDateTime(clock());
                                await ensureNotificationPermission();
                              }
                            },
                    ),
                    if (isReminderEnabled.value) ...[
                      const Divider(height: 8),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: isLoading.value ? null : pickDate,
                              icon: const Icon(Icons.calendar_today, size: 16),
                              label: Text(
                                '${l10n.memoReminderDateLabel}: '
                                '${_formatDate(effectivePreviewDateTime)}',
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: isLoading.value ? null : pickTime,
                              icon: const Icon(Icons.access_time, size: 16),
                              label: Text(
                                '${l10n.memoReminderTimeLabel}: '
                                '${_formatTime(effectivePreviewDateTime)}',
                              ),
                            ),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton.icon(
                          onPressed: isLoading.value
                              ? null
                              : () {
                                  isReminderEnabled.value = false;
                                  selectedReminderAt.value = null;
                                  validationError.value = null;
                                },
                          icon: const Icon(Icons.clear, size: 16),
                          label: Text(l10n.memoReminderClear),
                        ),
                      ),
                    ],
                    if (shouldShowPermissionDenied) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: colorScheme.errorContainer.withValues(
                            alpha: 0.7,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.notifications_off_outlined,
                              size: 18,
                              color: colorScheme.onErrorContainer,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                l10n.memoReminderPermissionDenied,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                            TextButton(
                              onPressed: () {
                                unawaited(
                                  AppSettings.openAppSettings(
                                    type: AppSettingsType.notification,
                                  ),
                                );
                              },
                              child: Text(l10n.memoReminderOpenSettings),
                            ),
                          ],
                        ),
                      ),
                    ],
                    if (validationError.value case final String error) ...[
                      const SizedBox(height: 4),
                      Text(
                        error,
                        style: TextStyle(
                          color: colorScheme.error,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: isLoading.value
                  ? null
                  : () async {
                      final title = titleController.text;
                      if (title.isEmpty) {
                        return;
                      }

                      final reminderToSave = isReminderEnabled.value
                          ? selectedReminderAt.value
                          : null;
                      final isReminderUpdated =
                          reminderToSave?.toUtc() != memo?.reminderAt?.toUtc();

                      if (isReminderUpdated &&
                          reminderToSave != null &&
                          !reminderToSave.isAfter(clock())) {
                        validationError.value = l10n.memoReminderPastError;
                        return;
                      }

                      final sheetRoute = ModalRoute.of(context);
                      final logger = ref.read(loggerProvider);
                      isLoading.value = true;
                      validationError.value = null;
                      unawaited(HapticFeedback.lightImpact());
                      try {
                        final notifier = ref.read(memoProvider.notifier);
                        if (memo case final MemoModel target) {
                          await notifier.updateMemo(
                            target.id,
                            title,
                            contentController.text,
                            category: selectedCategory.value,
                            updateCategory: true,
                            reminderAt: reminderToSave,
                            updateReminderAt: true,
                          );
                        } else {
                          await notifier.addMemo(
                            title,
                            contentController.text,
                            category: selectedCategory.value,
                            reminderAt: reminderToSave,
                          );
                        }
                        unawaited(HapticFeedback.mediumImpact());
                        if (context.mounted &&
                            (sheetRoute?.isCurrent ?? true)) {
                          Navigator.pop(context);
                        }
                      } on Object catch (e, st) {
                        logger.handle(e, st, 'メモの保存に失敗しました');
                        if (context.mounted) {
                          validationError.value = ErrorHandler.message(
                            context,
                            e,
                          );
                        }
                      } finally {
                        if (context.mounted) {
                          isLoading.value = false;
                        }
                      }
                    },
              icon: isLoading.value
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white70,
                      ),
                    )
                  : const Icon(Icons.save),
              label: Text(l10n.memoSave),
            ),
          ],
        ),
      ),
    );
  }
}
