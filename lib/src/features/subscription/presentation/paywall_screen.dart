import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sample/gen/assets.gen.dart';
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/app/router/app_router.dart';
import 'package:flutter_sample/src/core/services/url_launcher_service.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/ui/snackbar_extension.dart';
import 'package:flutter_sample/src/core/widgets/app_lottie_widget.dart';
import 'package:flutter_sample/src/features/subscription/application/subscription_notifier.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_entitlement.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_plan.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_result.dart';
import 'package:flutter_sample/src/features/subscription/domain/subscription_state.dart';
import 'package:flutter_sample/src/features/subscription/presentation/widgets/plan_option_card.dart';
import 'package:flutter_sample/src/features/subscription/presentation/widgets/pro_feature_gate.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

/// サブスクリプション（プラン比較・購入・復元・契約管理）ペイウォール画面
class PaywallScreen extends HookConsumerWidget {
  /// コンストラクタ
  const new({super.key});

  static const _iosManageSubscriptionsUrl =
      'https://apps.apple.com/account/subscriptions';
  static const _androidManageSubscriptionsUrl =
      'https://play.google.com/store/account/subscriptions';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final stateAsync = ref.watch(subscriptionProvider);
    final selectedPlan = useState<SubscriptionPlanId>(
      SubscriptionPlanId.proYearly,
    );

    return Scaffold(
      appBar: AppBar(title: Text(l10n.subscriptionTitle)),
      body: switch (stateAsync) {
        AsyncData(:final value) => _PaywallContent(
          state: value,
          selectedPlan: selectedPlan.value,
          onSelectPlan: (plan) => selectedPlan.value = plan,
          onPurchase: () => _handlePurchase(context, ref, selectedPlan.value),
          onRestore: () => _handleRestore(context, ref),
          onManage: () => _handleManage(context, ref, value),
        ),
        AsyncError() => Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.error_outline,
                  size: 48,
                  color: Theme.of(context).colorScheme.error,
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.subscriptionLoadError,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: () => ref.invalidate(subscriptionProvider),
                  icon: const Icon(Icons.refresh),
                  label: Text(l10n.retry),
                ),
              ],
            ),
          ),
        ),
        _ => const Center(child: CircularProgressIndicator()),
      },
    );
  }

  Future<void> _handlePurchase(
    BuildContext context,
    WidgetRef ref,
    SubscriptionPlanId plan,
  ) async {
    final l10n = context.l10n;
    final result = await ref.read(subscriptionProvider.notifier).purchase(plan);
    if (!context.mounted) return;

    switch (result) {
      case SubscriptionPurchaseSucceeded(:final entitlement):
        if (entitlement.status == SubscriptionStatus.active) {
          await showDialog<void>(
            context: context,
            builder: (dialogContext) => _PurchaseSuccessDialog(
              planLabel: _planDisplayName(l10n, entitlement.plan),
            ),
          );
          if (context.mounted) {
            context.showSuccessSnackBar(l10n.subscriptionPurchaseSuccess);
          }
        } else {
          context.showSnackBar(l10n.subscriptionPurchaseExpiredNotice);
        }
      case SubscriptionPurchaseCancelled():
        context.showSnackBar(l10n.subscriptionPurchaseCancelled);
      case SubscriptionPurchaseSuperseded():
        return;
      case SubscriptionPurchaseFailed(:final reason):
        context.showErrorSnackBar(_failureMessage(l10n, reason));
    }
  }

  Future<void> _handleRestore(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final result = await ref
        .read(subscriptionProvider.notifier)
        .restorePurchases();
    if (!context.mounted) return;

    switch (result) {
      case SubscriptionRestoreSucceeded():
        context.showSuccessSnackBar(l10n.subscriptionRestoreSuccess);
      case SubscriptionRestoreExpired():
        context.showSnackBar(l10n.subscriptionRestoreExpired);
      case SubscriptionRestoreEmpty():
        context.showSnackBar(l10n.subscriptionRestoreEmpty);
      case SubscriptionRestoreSuperseded():
        return;
      case SubscriptionRestoreFailed(:final reason):
        context.showErrorSnackBar(_failureMessage(l10n, reason));
    }
  }

  Future<void> _handleManage(
    BuildContext context,
    WidgetRef ref,
    SubscriptionState state,
  ) async {
    final l10n = context.l10n;
    if (state.isMockEngine) {
      context.showSnackBar(l10n.subscriptionManageMockNotice);
      return;
    }

    final url = Theme.of(context).platform == TargetPlatform.iOS
        ? _iosManageSubscriptionsUrl
        : _androidManageSubscriptionsUrl;
    final opened = await ref.read(urlLauncherServiceProvider).openUrl(url);
    if (!opened && context.mounted) {
      context.showErrorSnackBar(l10n.legalOpenUrlFailed);
    }
  }

  String _failureMessage(
    AppLocalizations l10n,
    SubscriptionFailureReason reason,
  ) {
    return switch (reason) {
      SubscriptionFailureReason.paymentError =>
        l10n.subscriptionErrorPaymentFailed,
      SubscriptionFailureReason.networkError => l10n.errorNetwork,
      SubscriptionFailureReason.notConfigured =>
        l10n.subscriptionErrorNotConfigured,
      SubscriptionFailureReason.unauthenticated => l10n.errorUnauthenticated,
      SubscriptionFailureReason.unknown => l10n.errorUnknown,
    };
  }
}

class _PaywallContent extends StatelessWidget {
  const new({
    required this.state,
    required this.selectedPlan,
    required this.onSelectPlan,
    required this.onPurchase,
    required this.onRestore,
    required this.onManage,
  });

  final SubscriptionState state;
  final SubscriptionPlanId selectedPlan;
  final ValueChanged<SubscriptionPlanId> onSelectPlan;
  final VoidCallback onPurchase;
  final VoidCallback onRestore;
  final VoidCallback onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final entitlement = state.entitlement;

    return ListView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
      children: [
        // 環境バナー（モック / 未接続スタブ）
        _EnvironmentBanner(isMockEngine: state.isMockEngine),
        const SizedBox(height: 16),

        // ヒーローヘッダーカード
        _HeroHeaderCard(entitlement: entitlement),
        const SizedBox(height: 24),

        // 特典一覧
        Text(
          l10n.subscriptionBenefitsTitle,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        _BenefitsCard(isActivePro: state.isPro),
        const SizedBox(height: 24),

        if (state.isPro) ...[
          // 加入中プラン情報カード
          _ActivePlanSummaryCard(entitlement: entitlement),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            key: const Key('manage_subscription_button'),
            onPressed: state.isProcessing ? null : onManage,
            icon: const Icon(Icons.open_in_new_rounded),
            label: Text(l10n.subscriptionManageButton),
          ),
        ] else ...[
          // プラン選択カード
          Text(
            l10n.subscriptionSelectPlanTitle,
            style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          for (final product in state.products) ...[
            PlanOptionCard(
              key: Key('plan_option_${product.id.name}'),
              title: _planDisplayName(l10n, product.id),
              priceLabel: _planPriceLabel(l10n, product.id),
              periodLabel: _planPeriodLabel(l10n, product.id),
              badgeLabel: product.isRecommended
                  ? l10n.subscriptionYearlyBadge
                  : null,
              subPriceNote: product.id == SubscriptionPlanId.proYearly
                  ? l10n.subscriptionYearlyMonthlyEquivalent
                  : null,
              isSelected: selectedPlan == product.id,
              onTap: state.isProcessing ? null : () => onSelectPlan(product.id),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),

          // 購入ボタン
          FilledButton(
            key: const Key('purchase_button'),
            onPressed: state.isProcessing ? null : onPurchase,
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(52),
            ),
            child: state.isProcessing
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: colorScheme.onPrimary,
                    ),
                  )
                : Text(l10n.subscriptionUpgradeButton),
          ),
          const SizedBox(height: 12),

          // 自動更新・解約規約の説明（審査必須表記）
          Text(
            l10n.subscriptionAutoRenewNotice,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
              height: 1.5,
            ),
          ),
        ],

        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 12),

        // 審査必須アクション: 購入を復元 & 規約・プライバシーポリシーリンク
        Center(
          child: TextButton.icon(
            key: const Key('restore_purchases_button'),
            onPressed: state.isProcessing ? null : onRestore,
            icon: const Icon(Icons.restore_rounded),
            label: Text(l10n.subscriptionRestoreButton),
          ),
        ),
        const SizedBox(height: 4),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          children: [
            TextButton(
              key: const Key('paywall_terms_link'),
              onPressed: () =>
                  unawaited(const TermsRoute().push<void>(context)),
              child: Text(l10n.termsOfServiceTitle),
            ),
            TextButton(
              key: const Key('paywall_privacy_link'),
              onPressed: () =>
                  unawaited(const PrivacyPolicyRoute().push<void>(context)),
              child: Text(l10n.privacyPolicyTitle),
            ),
          ],
        ),

        const SizedBox(height: 24),

        // ProFeatureGate 体験デモ
        Text(
          l10n.proGateDemoSectionTitle,
          style: textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        ProFeatureGate(
          enabled: !state.isProcessing,
          onUpgradeTap: onPurchase,
          child: Card(
            key: const Key('pro_feature_gate_unlocked'),
            elevation: 0,
            color: colorScheme.primaryContainer.withValues(alpha: 0.4),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: BorderSide(color: colorScheme.primary),
            ),
            child: ListTile(
              leading: Icon(Icons.verified_rounded, color: colorScheme.primary),
              title: Text(
                l10n.proGateDemoUnlockedTitle,
                style: textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              subtitle: Text(l10n.proGateDemoUnlockedDescription),
            ),
          ),
        ),
      ],
    );
  }
}

class _EnvironmentBanner extends StatelessWidget {
  const new({required this.isMockEngine});

  final bool isMockEngine;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final background = isMockEngine
        ? colorScheme.secondaryContainer
        : colorScheme.tertiaryContainer;
    final foreground = isMockEngine
        ? colorScheme.onSecondaryContainer
        : colorScheme.onTertiaryContainer;

    return Container(
      key: Key(isMockEngine ? 'mock_engine_banner' : 'unconfigured_banner'),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(
            isMockEngine ? Icons.science_outlined : Icons.info_outline_rounded,
            size: 20,
            color: foreground,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              isMockEngine
                  ? l10n.subscriptionMockBanner
                  : l10n.subscriptionUnconfiguredBanner,
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroHeaderCard extends StatelessWidget {
  const new({required this.entitlement});

  final SubscriptionEntitlement entitlement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    final badgeText = switch (entitlement.status) {
      SubscriptionStatus.active => l10n.subscriptionBadgePro,
      SubscriptionStatus.expired => l10n.subscriptionBadgeExpired,
      SubscriptionStatus.free => l10n.subscriptionBadgeFree,
    };
    final badgeColor = switch (entitlement.status) {
      SubscriptionStatus.active => colorScheme.primary,
      SubscriptionStatus.expired => colorScheme.error,
      SubscriptionStatus.free => colorScheme.secondary,
    };
    final headline = switch (entitlement.status) {
      SubscriptionStatus.active => l10n.subscriptionHeroProTitle,
      SubscriptionStatus.expired => l10n.subscriptionHeroExpiredTitle,
      SubscriptionStatus.free => l10n.subscriptionHeroFreeTitle,
    };
    final subtitle = switch (entitlement.status) {
      SubscriptionStatus.active => l10n.subscriptionHeroProSubtitle,
      SubscriptionStatus.expired => l10n.subscriptionHeroExpiredSubtitle,
      SubscriptionStatus.free => l10n.subscriptionHeroFreeSubtitle,
    };

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            colorScheme.primaryContainer,
            colorScheme.secondaryContainer,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.workspace_premium_rounded,
                size: 32,
                color: colorScheme.primary,
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: badgeColor,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  badgeText,
                  style: textTheme.labelMedium?.copyWith(
                    color: switch (entitlement.status) {
                      SubscriptionStatus.active => colorScheme.onPrimary,
                      SubscriptionStatus.expired => colorScheme.onError,
                      SubscriptionStatus.free => colorScheme.onSecondary,
                    },
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            headline,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: colorScheme.onPrimaryContainer,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: textTheme.bodyMedium?.copyWith(
              color: colorScheme.onPrimaryContainer,
            ),
          ),
        ],
      ),
    );
  }
}

class _BenefitsCard extends StatelessWidget {
  const new({required this.isActivePro});

  final bool isActivePro;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final benefits = [
      l10n.subscriptionBenefitAiLimit,
      l10n.subscriptionBenefitPdfExport,
      l10n.subscriptionBenefitThemes,
      l10n.subscriptionBenefitPrioritySupport,
    ];

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Column(
          children: [
            for (final benefit in benefits)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(
                  children: [
                    Icon(
                      isActivePro
                          ? Icons.verified_rounded
                          : Icons.check_circle_outline_rounded,
                      size: 20,
                      color: colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(child: Text(benefit)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ActivePlanSummaryCard extends StatelessWidget {
  const new({required this.entitlement});

  final SubscriptionEntitlement entitlement;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final localeTag = Localizations.localeOf(context).toLanguageTag();
    final expiresAt = entitlement.expiresAt;
    final formattedExpiry = expiresAt != null
        ? DateFormat.yMMMd(localeTag).add_Hm().format(expiresAt.toLocal())
        : '-';

    return Card(
      key: const Key('active_plan_summary_card'),
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Theme.of(context).colorScheme.primary),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _SummaryRow(
              label: l10n.subscriptionCurrentPlanLabel,
              value: _planDisplayName(l10n, entitlement.plan),
            ),
            const Divider(height: 20),
            _SummaryRow(
              label: l10n.subscriptionExpiresAtLabel,
              value: formattedExpiry,
            ),
            const Divider(height: 20),
            _SummaryRow(
              label: l10n.subscriptionAutoRenewLabel,
              value: entitlement.autoRenewing
                  ? l10n.subscriptionAutoRenewOn
                  : l10n.subscriptionAutoRenewOff,
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const new({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: textTheme.bodyMedium?.copyWith(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
        ),
        Text(
          value,
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
      ],
    );
  }
}

class _PurchaseSuccessDialog extends StatelessWidget {
  const new({required this.planLabel});

  final String planLabel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      key: const Key('purchase_success_dialog'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppLottieWidget.asset(
            lottie: Assets.animations.successCheck,
            width: 112,
            height: 112,
            repeat: false,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.subscriptionPurchaseSuccessTitle,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            l10n.subscriptionPurchaseSuccessBody(planLabel),
            textAlign: TextAlign.center,
          ),
        ],
      ),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.ok),
        ),
      ],
    );
  }
}

String _planDisplayName(AppLocalizations l10n, SubscriptionPlanId plan) {
  return switch (plan) {
    SubscriptionPlanId.proYearly => l10n.subscriptionPlanYearly,
    SubscriptionPlanId.proMonthly => l10n.subscriptionPlanMonthly,
    // coverage:ignore-start
    SubscriptionPlanId.free => l10n.subscriptionBadgeFree,
    // coverage:ignore-end
  };
}

String _planPriceLabel(AppLocalizations l10n, SubscriptionPlanId plan) {
  return switch (plan) {
    SubscriptionPlanId.proYearly => l10n.subscriptionPriceYearly,
    SubscriptionPlanId.proMonthly => l10n.subscriptionPriceMonthly,
    SubscriptionPlanId.free => '-', // coverage:ignore-line
  };
}

String _planPeriodLabel(AppLocalizations l10n, SubscriptionPlanId plan) {
  return switch (plan) {
    SubscriptionPlanId.proYearly => l10n.subscriptionPeriodYearly,
    SubscriptionPlanId.proMonthly => l10n.subscriptionPeriodMonthly,
    SubscriptionPlanId.free => '', // coverage:ignore-line
  };
}
