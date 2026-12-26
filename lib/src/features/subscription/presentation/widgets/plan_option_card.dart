import 'package:material_ui/material_ui.dart';

/// ペイウォール画面で月額・年額プランを選択するためのカードウィジェット
class PlanOptionCard extends StatelessWidget {
  /// コンストラクタ
  const new({
    required this.title,
    required this.priceLabel,
    required this.periodLabel,
    required this.isSelected,
    required this.onTap,
    this.badgeLabel,
    this.subPriceNote,
    super.key,
  });

  /// プラン名（例: Pro 年額プラン）
  final String title;

  /// 価格表示（例: ¥5,800）
  final String priceLabel;

  /// 請求期間ラベル（例: / 年）
  final String periodLabel;

  /// 選択中かどうか
  final bool isSelected;

  /// タップ時のコールバック
  final VoidCallback? onTap;

  /// おすすめ・割引バッジ文言（任意）
  final String? badgeLabel;

  /// 月あたり換算などの補足価格文言（任意）
  final String? subPriceNote;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final borderColor = isSelected
        ? colorScheme.primary
        : colorScheme.outlineVariant;
    final backgroundColor = isSelected
        ? colorScheme.primaryContainer.withValues(alpha: 0.35)
        : colorScheme.surface;

    return Semantics(
      selected: isSelected,
      button: true,
      child: Card(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: borderColor, width: isSelected ? 2 : 1),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  isSelected
                      ? Icons.check_circle_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: isSelected
                      ? colorScheme.primary
                      : colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            title,
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          if (badgeLabel case final String badge)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: colorScheme.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                badge,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onPrimary,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (subPriceNote case final String note) ...[
                        const SizedBox(height: 4),
                        Text(
                          note,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      priceLabel,
                      style: textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? colorScheme.primary
                            : colorScheme.onSurface,
                      ),
                    ),
                    Text(
                      periodLabel,
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
