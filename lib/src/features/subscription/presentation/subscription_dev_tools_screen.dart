import 'dart:async';

import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/app/router/app_router.dart';
import 'package:flutter_sample/src/core/config/flavor_provider.dart';
import 'package:flutter_sample/src/core/ui/error_handler.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/ui/snackbar_extension.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/core/widgets/not_found_screen.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/subscription/application/subscription_dev_tools_notifier.dart';
import 'package:flutter_sample/src/features/subscription/application/subscription_notifier.dart';
import 'package:flutter_sample/src/features/subscription/domain/mock_billing_config.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_state.dart';
import 'package:flutter_sample/src/features/subscription/presentation/widgets/pro_feature_gate.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// 開発者向けサブスクリプション（モック課金エンジン）検証画面
class SubscriptionDevToolsScreen extends ConsumerWidget {
  /// コンストラクタ
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // 本番環境ガード（直接URLアクセス時も404画面を表示）
    final currentFlavor = ref.watch(flavorProvider);
    if (currentFlavor == Flavor.prod) {
      var path = '/dev-tools/subscription';
      try {
        path = GoRouterState.of(context).uri.path;
      } on Object catch (_) {
        // GoRouter コンテキスト外（テストなど）の場合はデフォルトパスを使用
      }
      return NotFoundScreen(unknownPath: path);
    }

    final l10n = context.l10n;
    final subAsync = ref.watch(subscriptionProvider);
    final configAsync = ref.watch(subscriptionDevToolsProvider);
    final userId = ref.watch(currentUserIdProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.devSubscriptionTitle),
        actions: [
          IconButton(
            tooltip: l10n.devNotificationRefresh,
            icon: const Icon(Icons.refresh_rounded),
            onPressed: () => unawaited(
              _runDevAction(context, ref, () async {
                await ref.read(subscriptionProvider.notifier).refresh();
                if (!context.mounted) return;
                ref.invalidate(subscriptionDevToolsProvider);
              }),
            ),
          ),
        ],
      ),
      body: switch ((subAsync, configAsync)) {
        (AsyncData(value: final subState), AsyncData(value: final config)) =>
          ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // 1. 現在の利用権モニター
              _StatusMonitorCard(userId: userId, state: subState),
              const SizedBox(height: 16),

              if (config == null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(l10n.devSubscriptionMockUnavailable),
                  ),
                )
              else ...[
                // 2. 購入シミュレーションシナリオ切替
                _PurchaseScenarioCard(
                  selected: config.purchaseScenario,
                  onChanged: (scenario) => unawaited(
                    _runDevAction(
                      context,
                      ref,
                      () => ref
                          .read(subscriptionDevToolsProvider.notifier)
                          .setPurchaseScenario(scenario),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 3. 復元シミュレーションシナリオ切替
                _RestoreScenarioCard(
                  selected: config.restoreScenario,
                  onChanged: (scenario) => unawaited(
                    _runDevAction(
                      context,
                      ref,
                      () => ref
                          .read(subscriptionDevToolsProvider.notifier)
                          .setRestoreScenario(scenario),
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 4. クイック状態切替ボタン
                const _QuickActionsCard(),
                const SizedBox(height: 16),
              ],

              // 5. ProFeatureGate 体験デモ & ペイウォール画面への導線
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        l10n.proGateDemoSectionTitle,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      ProFeatureGate(
                        child: ListTile(
                          leading: Icon(
                            Icons.verified_rounded,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                          title: Text(l10n.proGateDemoUnlockedTitle),
                          subtitle: Text(l10n.proGateDemoUnlockedDescription),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FilledButton.tonalIcon(
                        key: const Key('open_paywall_button'),
                        onPressed: () =>
                            const SubscriptionRoute().push<void>(context),
                        icon: const Icon(Icons.workspace_premium_outlined),
                        label: Text(l10n.devSubscriptionOpenPaywall),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        (AsyncError(), _) ||
        (_, AsyncError()) => Center(child: Text(l10n.subscriptionLoadError)),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }
}

class _StatusMonitorCard extends StatelessWidget {
  const new({required this.userId, required this.state});

  final String? userId;
  final SubscriptionState state;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final entitlement = state.entitlement;
    final expiryText = entitlement.expiresAt != null
        ? DateFormat.yMMMd(localeTag)
              .add_Hm()
              .format(entitlement.expiresAt!.toLocal())
        : '-';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.devSubscriptionStatusTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _InfoLine(
              label: l10n.devSubscriptionUserIdLabel,
              value: userId ?? '-',
            ),
            _InfoLine(
              label: l10n.subscriptionCurrentPlanLabel,
              value: entitlement.plan.name,
            ),
            _InfoLine(
              label: l10n.devSubscriptionStatusLabel,
              value: entitlement.status.name,
            ),
            _InfoLine(label: 'isPro', value: state.isPro.toString()),
            _InfoLine(
              label: l10n.subscriptionExpiresAtLabel,
              value: expiryText,
            ),
            _InfoLine(
              label: l10n.devSubscriptionEngineLabel,
              value: state.isMockEngine ? 'Mock' : 'Unconfigured',
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontFamily: 'monospace',
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _PurchaseScenarioCard extends StatelessWidget {
  const new({required this.selected, required this.onChanged});

  final MockBillingScenario selected;
  final ValueChanged<MockBillingScenario> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.devSubscriptionPurchaseScenarioTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final scenario in MockBillingScenario.values)
                  ChoiceChip(
                    key: Key('purchase_scenario_${scenario.name}'),
                    label: Text(_purchaseScenarioLabel(l10n, scenario)),
                    selected: selected == scenario,
                    onSelected: (isSelected) {
                      if (isSelected) {
                        onChanged(scenario);
                      }
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RestoreScenarioCard extends StatelessWidget {
  const new({required this.selected, required this.onChanged});

  final MockRestoreScenario selected;
  final ValueChanged<MockRestoreScenario> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.devSubscriptionRestoreScenarioTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final scenario in MockRestoreScenario.values)
                  ChoiceChip(
                    key: Key('restore_scenario_${scenario.name}'),
                    label: Text(_restoreScenarioLabel(l10n, scenario)),
                    selected: selected == scenario,
                    onSelected: (isSelected) {
                      if (isSelected) {
                        onChanged(scenario);
                      }
                    },
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionsCard extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final notifier = ref.read(subscriptionDevToolsProvider.notifier);

    Future<void> runAction(Future<void> Function() action) {
      return _runDevAction(
        context,
        ref,
        action,
        successMessage: l10n.devSubscriptionStateUpdated,
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.devSubscriptionQuickActionsTitle,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.tonal(
                  key: const Key('dev_grant_monthly_pro'),
                  onPressed: () =>
                      unawaited(runAction(notifier.grantMonthlyPro)),
                  child: Text(l10n.devSubscriptionGrantMonthly),
                ),
                FilledButton.tonal(
                  key: const Key('dev_grant_yearly_pro'),
                  onPressed: () =>
                      unawaited(runAction(notifier.grantYearlyPro)),
                  child: Text(l10n.devSubscriptionGrantYearly),
                ),
                OutlinedButton(
                  key: const Key('dev_expire_now'),
                  onPressed: () => unawaited(runAction(notifier.expireNow)),
                  child: Text(l10n.devSubscriptionExpireNow),
                ),
                OutlinedButton(
                  key: const Key('dev_reset_free'),
                  onPressed: () => unawaited(runAction(notifier.resetToFree)),
                  child: Text(l10n.devSubscriptionResetFree),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _purchaseScenarioLabel(
  AppLocalizations l10n,
  MockBillingScenario scenario,
) {
  return switch (scenario) {
    MockBillingScenario.success => l10n.devSubscriptionScenarioSuccess,
    MockBillingScenario.userCancelled => l10n.devSubscriptionScenarioCancel,
    MockBillingScenario.paymentError =>
      l10n.devSubscriptionScenarioPaymentError,
    MockBillingScenario.expiredImmediately =>
      l10n.devSubscriptionScenarioExpired,
  };
}

Future<void> _runDevAction(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() action, {
  String? successMessage,
}) async {
  // await 後に画面が破棄されていても WidgetRef に触れずログ記録できるよう先に取得
  final logger = ref.read(loggerProvider);
  try {
    await action();
    if (successMessage != null && context.mounted) {
      context.showSuccessSnackBar(successMessage);
    }
  } on Object catch (e, st) {
    logger.handle(e, st, '[SubscriptionDevToolsScreen] DevTools action failed');
    if (context.mounted) {
      ErrorHandler.showSnackBar(context, e);
    }
  }
}

String _restoreScenarioLabel(
  AppLocalizations l10n,
  MockRestoreScenario scenario,
) {
  return switch (scenario) {
    MockRestoreScenario.followPersisted =>
      l10n.devSubscriptionRestoreFollowPersisted,
    MockRestoreScenario.activeProMonthly =>
      l10n.devSubscriptionRestoreActiveMonthly,
    MockRestoreScenario.activeProYearly =>
      l10n.devSubscriptionRestoreActiveYearly,
    MockRestoreScenario.expiredReceipt => l10n.devSubscriptionRestoreExpired,
    MockRestoreScenario.noPurchaseHistory => l10n.devSubscriptionRestoreEmpty,
    MockRestoreScenario.restoreError => l10n.devSubscriptionRestoreError,
  };
}
