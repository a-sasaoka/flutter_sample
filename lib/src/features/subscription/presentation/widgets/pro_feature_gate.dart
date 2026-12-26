import 'package:flutter_sample/src/app/router/app_router.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/features/subscription/application/subscription_notifier.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

/// Pro プラン加入状態（[isProProvider]）に応じて表示を切り替える共通ゲートウィジェット
///
/// - Pro 加入中: [child] をそのまま表示します。
/// - 未加入・期限切れ: ロックカードとアップグレード導線を表示します。
class ProFeatureGate extends ConsumerWidget {
  /// コンストラクタ
  const new({
    required this.child,
    this.title,
    this.description,
    this.onUpgradeTap,
    this.enabled = true,
    super.key,
  });

  /// Pro 加入時に解放されるコンテンツ
  final Widget child;

  /// ロックカードの見出し（未指定時は共通文言）
  final String? title;

  /// ロックカードの説明文（未指定時は共通文言）
  final String? description;

  /// アップグレードボタン押下時の処理（未指定時はペイウォール画面へ遷移）
  final VoidCallback? onUpgradeTap;

  /// アップグレードボタンを有効にするかどうか
  final bool enabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final unlocked = ref.watch(isProProvider);
    if (unlocked) {
      return child;
    }

    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Card(
      key: const Key('pro_feature_gate_locked'),
      elevation: 0,
      color: colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 16,
                    color: colorScheme.onPrimaryContainer,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    l10n.subscriptionBadgePro,
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title ?? l10n.proGateDefaultTitle,
              style: textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              description ?? l10n.proGateDefaultDescription,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('pro_gate_upgrade_button'),
              onPressed: enabled
                  ? (onUpgradeTap ??
                        () => const SubscriptionRoute().push<void>(context))
                  : null,
              icon: const Icon(Icons.workspace_premium_outlined),
              label: Text(l10n.proGateUpgradeButton),
            ),
          ],
        ),
      ),
    );
  }
}
