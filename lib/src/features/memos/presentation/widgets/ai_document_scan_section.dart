import 'dart:typed_data';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sample/gen/assets.gen.dart';
import 'package:flutter_sample/src/core/services/document_scanner_service.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/widgets/app_lottie_widget.dart';
import 'package:flutter_sample/src/features/memos/application/ai_document_formatter.dart';
import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shimmer/shimmer.dart';

part 'ai_document_scan_section.freezed.dart';

/// 写真からのAI自動入力セクションの状態
@freezed
sealed class AiScanState with _$AiScanState {
  /// 初期状態（未スキャン）
  const factory idle() = AiScanStateIdle;

  /// 画像解析中
  const factory analyzing({required Uint8List imageBytes}) =
      AiScanStateAnalyzing;

  /// 解析完了・プレビュー表示中
  const factory completed({
    required Uint8List imageBytes,
    required ScannedDocumentData data,
  }) = AiScanStateCompleted;

  /// 解析エラー表示中
  const factory error({required String message, required bool canRetry}) =
      AiScanStateError;
}

/// メモフォーム内でAI写真スキャンの操作・解析中演出・プレビュー表示を担うウィジェット
class AiDocumentScanSection extends StatelessWidget {
  /// コンストラクタ
  const new({
    required this.state,
    required this.isOnline,
    required this.isBusy,
    required this.onScanPressed,
    required this.onDismissError,
    this.animateCheck,
    super.key,
  });

  /// 現在のスキャン状態
  final AiScanState state;

  /// オンライン状態かどうか
  final bool isOnline;

  /// フォーム全体が処理中（保存中など）かどうか
  final bool isBusy;

  /// 「AIで写真から自動入力」または再スキャンボタン押下時
  final VoidCallback onScanPressed;

  /// エラーバナーを閉じる押下時
  final VoidCallback onDismissError;

  /// 完了チェックアニメーションを再生するかどうか（未指定時は実機でtrue、テスト環境でfalse）
  final bool? animateCheck;

  @override
  Widget build(BuildContext context) {
    final canTriggerScan = isOnline && !isBusy;

    return switch (state) {
      AiScanStateIdle() => _IdleScanButton(
        isOnline: isOnline,
        onPressed: canTriggerScan ? onScanPressed : null,
      ),
      AiScanStateAnalyzing(:final imageBytes) => _AnalyzingScanCard(
        imageBytes: imageBytes,
      ),
      AiScanStateCompleted(:final imageBytes, :final data) =>
        _CompletedPreviewCard(
          imageBytes: imageBytes,
          data: data,
          isOnline: isOnline,
          animateCheck: animateCheck,
          onRescan: canTriggerScan ? onScanPressed : null,
        ),
      AiScanStateError(:final message, :final canRetry) => _ErrorScanBanner(
        message: message,
        isOnline: isOnline,
        onRetry: (canRetry && canTriggerScan) ? onScanPressed : null,
        onDismiss: onDismissError,
      ),
    };
  }
}

class _IdleScanButton extends StatelessWidget {
  const new({required this.isOnline, required this.onPressed});

  final bool isOnline;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        OutlinedButton.icon(
          key: const Key('memo_ai_scan_button'),
          onPressed: onPressed,
          icon: const Icon(Icons.document_scanner_outlined),
          label: Text(l10n.memoAiScanButton),
        ),
        if (!isOnline) ...[
          const SizedBox(height: 6),
          Row(
            children: [
              Icon(
                Icons.cloud_off,
                size: 14,
                color: colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.memoAiScanOfflineHint,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _AnalyzingScanCard extends StatelessWidget {
  const new({required this.imageBytes});

  final Uint8List imageBytes;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final baseColor = colorScheme.surfaceContainerHighest;
    final highlightColor = colorScheme.surface;

    return Card(
      key: const Key('memo_ai_scan_analyzing_card'),
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colorScheme.primaryContainer.withValues(alpha: 0.25),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.primary.withValues(alpha: 0.4)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    imageBytes,
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                AppLottieWidget.asset(
                  lottie: Assets.animations.onboardingChat,
                  width: 40,
                  height: 40,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    l10n.memoAiScanAnalyzing,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Shimmer.fromColors(
              baseColor: baseColor,
              highlightColor: highlightColor,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 180,
                    height: 14,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    height: 12,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 72,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 96,
                        height: 22,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletedPreviewCard extends HookWidget {
  const new({
    required this.imageBytes,
    required this.data,
    required this.isOnline,
    required this.onRescan,
    this.animateCheck,
  });

  final Uint8List imageBytes;
  final ScannedDocumentData data;
  final bool isOnline;
  final VoidCallback? onRescan;
  final bool? animateCheck;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final memoCategory = mapScannedCategory(data.category);
    final shouldAnimate =
        animateCheck ??
        !WidgetsBinding.instance.runtimeType.toString().contains('Test');
    final checkController = useAnimationController(
      duration: const Duration(milliseconds: 700),
      // success_check.json は frame 0 がスケール0（非表示）のため、テスト静止画では
      // チェックマークが完全に描画された frame 60〜119 の中間（0.75）を表示する
      initialValue: shouldAnimate ? 0.0 : 0.75,
    );

    useEffect(() {
      if (shouldAnimate) {
        checkController.forward();
      }
      return null;
    }, [shouldAnimate, checkController]);

    return Card(
      key: const Key('memo_ai_scan_preview_card'),
      margin: EdgeInsets.zero,
      elevation: 0,
      color: colorScheme.secondaryContainer.withValues(alpha: 0.35),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.memory(
                    imageBytes,
                    width: 64,
                    height: 64,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppLottieWidget.asset(
                            lottie: Assets.animations.successCheck,
                            controller: checkController,
                            animate: true,
                            repeat: false,
                            width: 24,
                            height: 24,
                          ),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              l10n.memoAiScanPreviewTitle,
                              style: Theme.of(context).textTheme.bodySmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    color: colorScheme.onSurface,
                                  ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _PreviewChip(
                            icon: memoCategory.icon,
                            label: memoCategory.label(l10n),
                          ),
                          if (data.amount case final int amount)
                            _PreviewChip(
                              icon: Icons.payments_outlined,
                              label: formatScannedAmount(
                                amount,
                                l10n.localeName,
                              ),
                            ),
                          if (data.date case final DateTime date)
                            _PreviewChip(
                              icon: Icons.event_outlined,
                              label: formatScannedDate(date),
                            ),
                          for (final tag in data.tags)
                            _PreviewChip(
                              icon: Icons.tag,
                              label: tag.replaceFirst(RegExp('^#+'), ''),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                key: const Key('memo_ai_rescan_button'),
                onPressed: onRescan,
                icon: const Icon(Icons.refresh, size: 16),
                label: Text(l10n.memoAiScanRescan),
              ),
            ),
            if (!isOnline) ...[
              const SizedBox(height: 4),
              Text(
                l10n.memoAiScanOfflineHint,
                style: Theme.of(context).textTheme.bodySmall
                    ?.copyWith(color: colorScheme.onSurfaceVariant),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PreviewChip extends StatelessWidget {
  const new({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: colorScheme.primary),
          const SizedBox(width: 4),
          Flexible(
            child: Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                fontWeight: FontWeight.w600,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorScanBanner extends StatelessWidget {
  const new({
    required this.message,
    required this.isOnline,
    required this.onRetry,
    required this.onDismiss,
  });

  final String message;
  final bool isOnline;
  final VoidCallback? onRetry;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: const Key('memo_ai_scan_error_banner'),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: colorScheme.errorContainer.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colorScheme.error.withValues(alpha: 0.5)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.error_outline,
                    size: 18,
                    color: colorScheme.onErrorContainer,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      message,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: colorScheme.onErrorContainer,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      size: 18,
                      color: colorScheme.onErrorContainer,
                    ),
                    tooltip: l10n.close,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                    onPressed: onDismiss,
                  ),
                ],
              ),
              if (onRetry != null || !isOnline) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    key: const Key('memo_ai_scan_retry_button'),
                    onPressed: onRetry,
                    icon: const Icon(Icons.refresh, size: 16),
                    label: Text(l10n.memoAiScanRescan),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
