import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/ui/error_handler.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/ui/snackbar_extension.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// 🔔 Push通知・ディープリンク検証画面（開発者ツール）
class PushNotificationDemoScreen extends HookConsumerWidget {
  /// コンストラクタ
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notificationState = ref.watch(notificationProvider);
    final pendingNotifications = useState<List<PendingNotificationRequest>>([]);
    final isLoadingPending = useState(false);
    final pendingLoadError = useState<Object?>(null);
    final requestSeq = useRef(0);

    Future<void> refreshPendingNotifications() async {
      if (!context.mounted) return;
      final requestId = ++requestSeq.value;
      isLoadingPending.value = true;
      pendingLoadError.value = null;
      try {
        final list = await ref
            .read(notificationProvider.notifier)
            .getPendingNotifications();
        if (context.mounted && requestId == requestSeq.value) {
          pendingNotifications.value = list;
        }
      } on Object catch (e) {
        if (context.mounted && requestId == requestSeq.value) {
          pendingLoadError.value = e;
        }
      } finally {
        if (context.mounted && requestId == requestSeq.value) {
          isLoadingPending.value = false;
        }
      }
    }

    useEffect(() {
      if (notificationState is NotificationStateData) {
        unawaited(refreshPendingNotifications());
      }
      return null;
    }, [notificationState is NotificationStateData]);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.devNotificationTitle)),
      body: switch (notificationState) {
        NotificationStateLoading() => const Center(
          child: CircularProgressIndicator(),
        ),
        NotificationStateError(:final message) => Center(child: Text(message)),
        NotificationStateData(
          :final fcmToken,
          :final authorizationStatus,
          :final lastReceivedPayload,
        ) =>
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1. FCM トークン表示・コピーカード
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.vpn_key_rounded),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.devNotificationTokenLabel,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      SelectableText(
                        fcmToken ?? l10n.devNotificationTokenNotObtained,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        onPressed: fcmToken == null
                            ? null
                            : () async {
                                await Clipboard.setData(
                                  ClipboardData(text: fcmToken),
                                );
                                if (context.mounted) {
                                  context.showSuccessSnackBar(
                                    l10n.devNotificationTokenCopied,
                                  );
                                }
                              },
                        icon: const Icon(Icons.copy_rounded),
                        label: Text(l10n.devNotificationTokenCopy),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 2. 通知権限ステータスカード
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.notifications_active_rounded),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.devNotificationPermissionLabel(
                                _getPermissionStatusText(
                                  l10n,
                                  authorizationStatus,
                                ),
                              ),
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        onPressed: () {
                          unawaited(
                            ref
                                .read(notificationProvider.notifier)
                                .requestPermission(),
                          );
                        },
                        icon: const Icon(Icons.security_rounded),
                        label: Text(l10n.devNotificationRequestPermission),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 3. テスト通知発火（ディープリンク検証）カード
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.send_rounded),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.devNotificationTestSection,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // AI チャット通知テスト
                      ListTile(
                        leading: const Icon(Icons.chat_bubble_outline_rounded),
                        title: Text(l10n.devNotificationTestChatTitle),
                        subtitle: Text(l10n.devNotificationTestChatBody),
                        trailing: IconButton.filledTonal(
                          onPressed: () {
                            unawaited(
                              ref
                                  .read(notificationProvider.notifier)
                                  .sendTestNotification(
                                    NotificationPayload(
                                      path: '/chat',
                                      title: l10n.devNotificationTestChatTitle,
                                      body: l10n.devNotificationTestChatBody,
                                    ),
                                  ),
                            );
                          },
                          icon: const Icon(Icons.send),
                        ),
                      ),
                      const Divider(),

                      // メモ一覧通知テスト
                      ListTile(
                        leading: const Icon(Icons.note_alt_outlined),
                        title: Text(l10n.devNotificationTestMemoTitle),
                        subtitle: Text(l10n.devNotificationTestMemoBody),
                        trailing: IconButton.filledTonal(
                          onPressed: () {
                            unawaited(
                              ref
                                  .read(notificationProvider.notifier)
                                  .sendTestNotification(
                                    NotificationPayload(
                                      path: '/memos',
                                      title: l10n.devNotificationTestMemoTitle,
                                      body: l10n.devNotificationTestMemoBody,
                                    ),
                                  ),
                            );
                          },
                          icon: const Icon(Icons.send),
                        ),
                      ),
                      const Divider(),

                      // プロフィール通知テスト
                      ListTile(
                        leading: const Icon(Icons.person_outline_rounded),
                        title: Text(l10n.devNotificationTestProfileTitle),
                        subtitle: Text(l10n.devNotificationTestProfileBody),
                        trailing: IconButton.filledTonal(
                          onPressed: () {
                            unawaited(
                              ref
                                  .read(notificationProvider.notifier)
                                  .sendTestNotification(
                                    NotificationPayload(
                                      path: '/settings/profile',
                                      title:
                                          l10n.devNotificationTestProfileTitle,
                                      body: l10n.devNotificationTestProfileBody,
                                    ),
                                  ),
                            );
                          },
                          icon: const Icon(Icons.send),
                        ),
                      ),
                      const Divider(),

                      // 10秒後スケジュール通知テスト
                      ListTile(
                        leading: const Icon(Icons.schedule_send_rounded),
                        title: Text(l10n.devNotificationScheduleTestTitle),
                        subtitle: Text(l10n.devNotificationScheduleTestBody),
                        trailing: IconButton.filledTonal(
                          onPressed: () async {
                            final scheduledAt = ref
                                .read(clockProvider)()
                                .add(const Duration(seconds: 10));
                            final scheduled = await ref
                                .read(notificationProvider.notifier)
                                .scheduleTestNotification(
                                  NotificationPayload(
                                    path: '/memos',
                                    title:
                                        l10n.devNotificationScheduleTestTitle,
                                    body: l10n.devNotificationScheduleTestBody,
                                  ),
                                  scheduledAt: scheduledAt,
                                );
                            if (scheduled && context.mounted) {
                              context.showSuccessSnackBar(
                                l10n.devNotificationScheduleReserved,
                              );
                            }
                            await refreshPendingNotifications();
                          },
                          icon: const Icon(Icons.alarm_add_rounded),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // 4. 予約済み通知一覧カード
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Icons.event_note_rounded),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              l10n.devNotificationPendingSection,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            onPressed: isLoadingPending.value
                                ? null
                                : () =>
                                      unawaited(refreshPendingNotifications()),
                            tooltip: l10n.devNotificationRefresh,
                            icon: const Icon(Icons.refresh_rounded),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (pendingLoadError.value case final Object error)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text(
                            ErrorHandler.message(context, error),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.error,
                                ),
                          ),
                        ),
                      if (isLoadingPending.value &&
                          pendingNotifications.value.isEmpty)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 12),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (pendingNotifications.value.isEmpty &&
                          pendingLoadError.value == null)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 8),
                          child: Text(
                            l10n.devNotificationPendingEmpty,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        )
                      else
                        ...pendingNotifications.value.map((request) {
                          final idLabel = l10n.devNotificationPendingId(
                            request.id,
                          );
                          final body = request.body;
                          final subtitleText = body != null && body.isNotEmpty
                              ? '$idLabel • $body'
                              : idLabel;
                          return ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(
                              request.title ?? l10n.notificationDefaultTitle,
                            ),
                            subtitle: Text(subtitleText),
                            trailing: IconButton(
                              tooltip: l10n.devNotificationCancel,
                              icon: const Icon(Icons.cancel_outlined),
                              onPressed: () async {
                                final cancelled = await ref
                                    .read(notificationProvider.notifier)
                                    .cancelNotification(request.id);
                                if (!context.mounted) return;
                                if (cancelled) {
                                  context.showSuccessSnackBar(
                                    l10n.devNotificationCancelled,
                                  );
                                  await refreshPendingNotifications();
                                } else {
                                  context.showErrorSnackBar(l10n.errorUnknown);
                                }
                              },
                            ),
                          );
                        }),
                    ],
                  ),
                ),
              ),

              // 5. 直近検知ペイロード表示
              if (lastReceivedPayload != null) ...[
                const SizedBox(height: 16),
                Card(
                  color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.devNotificationLatestPayloadLabel,
                          style: Theme.of(context).textTheme.titleSmall,
                        ),
                        const SizedBox(height: 4),
                        SelectableText(
                          lastReceivedPayload.toString(),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ],
          ),
      },
    );
  }

  String _getPermissionStatusText(
    AppLocalizations l10n,
    AuthorizationStatus? status,
  ) {
    return switch (status) {
      AuthorizationStatus.authorized => l10n.devNotificationStatusAuthorized,
      AuthorizationStatus.denied => l10n.devNotificationStatusDenied,
      AuthorizationStatus.provisional => l10n.devNotificationStatusProvisional,
      _ => l10n.devNotificationStatusNotDetermined,
    };
  }
}
