import 'dart:async';

import 'package:app_settings/app_settings.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sample/src/core/services/document_scanner_service.dart';
import 'package:flutter_sample/src/core/services/image_picker_service.dart';
import 'package:flutter_sample/src/core/ui/error_handler.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/utils/app_lifecycle_provider.dart';
import 'package:flutter_sample/src/core/utils/connectivity_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/memos/application/ai_document_formatter.dart';
import 'package:flutter_sample/src/features/memos/application/memo_notifier.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/ai_document_scan_section.dart';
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
  const new({
    this.memo,
    this.initialReminderDate,
    @visibleForTesting this.initialAiScanState,
    super.key,
  });

  /// 編集対象のメモ（新規作成時は `null`）
  final MemoModel? memo;

  /// カレンダー選択日などから渡されるリマインダー日付の初期候補
  final DateTime? initialReminderDate;

  /// テスト・ゴールデンテスト用のAIスキャン初期状態
  final AiScanState? initialAiScanState;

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

  DateTime _normalizeLocalDay(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateTime(local.year, local.month, local.day);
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
    final isOnline = ref.watch(isOnlineProvider);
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
    final isScanning = useState<bool>(false);
    final scanState = useState<AiScanState>(
      initialAiScanState ?? const AiScanState.idle(),
    );
    // 画像選択中・AI解析中のアカウント切り替えやログアウト結果を破棄するための世代カウンター
    final authGeneration = useRef(0);

    final isAnalyzing = scanState.value is AiScanStateAnalyzing;
    final isFormDisabled = isLoading.value || isAnalyzing || isScanning.value;

    // 認証ユーザー変化（ログアウト・アカウント切り替え）を検知して進行中のスキャン結果・プレビュー・入力内容を破棄
    ref.listen<String?>(currentUserIdProvider, (previous, next) {
      if (previous != next) {
        authGeneration.value++;
        isScanning.value = false;
        scanState.value = const AiScanState.idle();
        titleController.clear();
        contentController.clear();
        selectedCategory.value = null;
        isReminderEnabled.value = false;
        selectedReminderAt.value = null;
        validationError.value = null;
      }
    });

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
      final firstDate = _normalizeLocalDay(now);
      var lastDate = MemoCalendarView.maxScheduleLocalDate(now);
      for (final source in [memo?.reminderAt, initialReminderDate]) {
        if (source != null) {
          final sourceDay = _normalizeLocalDay(source);
          if (sourceDay.isAfter(lastDate)) {
            lastDate = sourceDay;
          }
        }
      }
      final current =
          selectedReminderAt.value ?? _buildDefaultReminderDateTime(now);
      final normalizedCurrent = _normalizeLocalDay(current);
      final initialPickerDate = normalizedCurrent.isBefore(firstDate)
          ? firstDate
          : normalizedCurrent;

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

    Future<void> handleAiScan() async {
      // 同一フレーム内の連打でも再描画前の値を読まないよう、現在の状態を直接参照してガードする
      if (!ref.read(isOnlineProvider) ||
          isLoading.value ||
          isScanning.value ||
          scanState.value is AiScanStateAnalyzing) {
        return;
      }

      final startGeneration = authGeneration.value;
      final sheetRoute = ModalRoute.of(context);
      final logger = ref.read(loggerProvider);
      isScanning.value = true;

      try {
        final source = await showModalBottomSheet<ImagePickSource>(
          context: context,
          builder: (sheetContext) => SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: Text(l10n.chatCamera),
                  onTap: () =>
                      Navigator.pop(sheetContext, ImagePickSource.camera),
                ),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: Text(l10n.chatGallery),
                  onTap: () =>
                      Navigator.pop(sheetContext, ImagePickSource.gallery),
                ),
              ],
            ),
          ),
        );

        if (source == null ||
            !context.mounted ||
            startGeneration != authGeneration.value) {
          return;
        }

        final Uint8List imageBytes;
        try {
          final pickedFile = await ref
              .read(imagePickerServiceProvider)
              .pickImage(source: source);
          if (pickedFile == null) {
            return;
          }
          imageBytes = await pickedFile.readAsBytes();
        } on ImagePermissionDeniedException {
          logger.warning('Image permission denied for AI document scan');
          if (context.mounted && startGeneration == authGeneration.value) {
            scanState.value = AiScanState.error(
              message: l10n.memoAiScanErrorPermission,
              canRetry: true,
            );
          }
          return;
        } on Object catch (e, st) {
          if (startGeneration == authGeneration.value) {
            logger.handle(e, st, 'AI書類スキャンの画像取得に失敗しました');
          }
          if (context.mounted && startGeneration == authGeneration.value) {
            scanState.value = AiScanState.error(
              message: l10n.memoAiScanErrorGeneric,
              canRetry: true,
            );
          }
          return;
        }

        if (!context.mounted || startGeneration != authGeneration.value) {
          return;
        }

        if (!ref.read(isOnlineProvider)) {
          scanState.value = AiScanState.error(
            message: l10n.memoAiScanOfflineHint,
            canRetry: true,
          );
          return;
        }

        final previousScanState = scanState.value;
        scanState.value = AiScanState.analyzing(imageBytes: imageBytes);

        final ScannedDocumentData scanned;
        try {
          scanned = await ref
              .read(documentScannerServiceProvider)
              .scanDocument(
                imageBytes: imageBytes,
                prompt: l10n.memoAiScanPrompt,
              );
        } on DocumentScanUnsupportedImageException {
          logger.warning('Unsupported image format selected for AI scan');
          if (context.mounted && startGeneration == authGeneration.value) {
            scanState.value = AiScanState.error(
              message: l10n.memoAiScanErrorUnsupportedImage,
              canRetry: true,
            );
          }
          return;
        } on DocumentScanEmptyResponseException catch (e, st) {
          if (startGeneration == authGeneration.value) {
            logger.handle(e, st, 'AI書類解析の応答が空でした');
          }
          if (context.mounted && startGeneration == authGeneration.value) {
            scanState.value = AiScanState.error(
              message: l10n.memoAiScanErrorEmpty,
              canRetry: true,
            );
          }
          return;
        } on DocumentScanParseException catch (_, st) {
          if (startGeneration == authGeneration.value) {
            logger.handle(
              const DocumentScanParseException(),
              st,
              'AI書類解析結果のパースに失敗しました',
            );
          }
          if (context.mounted && startGeneration == authGeneration.value) {
            scanState.value = AiScanState.error(
              message: l10n.memoAiScanErrorParse,
              canRetry: true,
            );
          }
          return;
        } on Object catch (e, st) {
          if (startGeneration == authGeneration.value) {
            logger.handle(e, st, 'AI書類解析に失敗しました');
          }
          if (context.mounted && startGeneration == authGeneration.value) {
            scanState.value = AiScanState.error(
              message: l10n.memoAiScanErrorGeneric,
              canRetry: true,
            );
          }
          return;
        }

        if (!context.mounted || startGeneration != authGeneration.value) {
          return;
        }
        if (!(sheetRoute?.isCurrent ?? true)) {
          scanState.value = previousScanState;
          return;
        }

        final hasExistingInput =
            titleController.text.trim().isNotEmpty ||
            contentController.text.trim().isNotEmpty;
        var applyMode = AiApplyMode.overwrite;

        if (hasExistingInput) {
          final selectedMode = await showDialog<AiApplyMode>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(l10n.memoAiScanConfirmTitle),
              content: Text(l10n.memoAiScanConfirmMessage),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: Text(l10n.close),
                ),
                TextButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, AiApplyMode.append),
                  child: Text(l10n.memoAiScanAppend),
                ),
                FilledButton(
                  onPressed: () =>
                      Navigator.pop(dialogContext, AiApplyMode.overwrite),
                  child: Text(l10n.memoAiScanOverwrite),
                ),
              ],
            ),
          );

          if (!context.mounted || startGeneration != authGeneration.value) {
            return;
          }
          if (selectedMode == null) {
            scanState.value = previousScanState;
            return;
          }
          applyMode = selectedMode;
        }

        final (:title, :content, :category) = mergeScannedDocument(
          existingTitle: titleController.text,
          existingContent: contentController.text,
          existingCategory: selectedCategory.value,
          scanned: scanned,
          mode: applyMode,
          l10n: l10n,
        );
        titleController.text = title;
        contentController.text = content;
        selectedCategory.value = category;
        validationError.value = null;
        scanState.value = AiScanState.completed(
          imageBytes: imageBytes,
          data: scanned,
        );
        unawaited(HapticFeedback.mediumImpact());
      } finally {
        if (context.mounted && startGeneration == authGeneration.value) {
          isScanning.value = false;
        }
      }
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
            const SizedBox(height: 16),
            AiDocumentScanSection(
              state: scanState.value,
              isOnline: isOnline,
              isBusy: isFormDisabled,
              onScanPressed: () => unawaited(handleAiScan()),
              onDismissError: () => scanState.value = const AiScanState.idle(),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: l10n.memoInputTitleHint,
                prefixIcon: const Icon(Icons.title),
                border: const OutlineInputBorder(),
              ),
              enabled: !isFormDisabled,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: contentController,
              decoration: InputDecoration(
                labelText: l10n.memoInputContentHint,
                prefixIcon: const Icon(Icons.notes),
                border: const OutlineInputBorder(),
              ),
              minLines: 3,
              maxLines: 6,
              enabled: !isFormDisabled,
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
                  onSelected: isFormDisabled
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
                      onChanged: isFormDisabled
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
                              onPressed: isFormDisabled ? null : pickDate,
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
                              onPressed: isFormDisabled ? null : pickTime,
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
                          onPressed: isFormDisabled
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
              onPressed: isFormDisabled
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
