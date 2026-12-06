import 'dart:async';

import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sample/src/core/ui/error_handler.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/ui/snackbar_extension.dart';
import 'package:flutter_sample/src/features/chart/presentation/controllers/sales_chart_controller.dart';
import 'package:flutter_sample/src/features/chart/presentation/controllers/sales_chart_state.dart';
import 'package:flutter_sample/src/features/memos/application/memo_notifier.dart';
import 'package:flutter_sample/src/features/pdf_export/application/pdf_export_controller.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_export_config.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_preview_data.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:flutter_sample/src/features/share/application/share_position_origin_extension.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

/// 📄 日本語PDFレポートの印刷プレビュー＆PDF・CSVエクスポート操作画面
class PdfExportScreen extends HookConsumerWidget {
  /// コンストラクタ
  const new({this.initialSource = ReportSource.memos, super.key});

  /// 画面初期表示時に選択するレポートデータ種別
  final ReportSource initialSource;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final languageCode =
        Localizations.maybeLocaleOf(context)?.languageCode ?? 'ja';
    final config = ref.watch(pdfExportConfigProvider(initialSource));
    final previewAsync = ref.watch(
      pdfExportControllerProvider(
        initialSource: initialSource,
        languageCode: languageCode,
      ),
    );
    final isActionRunning = useState(false);

    Future<void> handlePrint() async {
      if (isActionRunning.value) {
        return;
      }
      isActionRunning.value = true;
      try {
        final printed = await ref
            .read(
              pdfExportControllerProvider(
                initialSource: initialSource,
                languageCode: languageCode,
              ).notifier,
            )
            .printReport();
        if (!context.mounted) {
          return;
        }
        if (printed) {
          context.showSuccessSnackBar(l10n.pdfExportPrintCompleted);
        } else {
          context.showSnackBar(l10n.pdfExportPrintCancelled);
        }
      } on Exception catch (e) {
        if (context.mounted) {
          ErrorHandler.showSnackBar(context, e);
        }
      } finally {
        if (context.mounted) {
          isActionRunning.value = false;
        }
      }
    }

    void handleShareResult(ShareResult result) {
      if (!context.mounted) {
        return;
      }
      switch (result.status) {
        case ShareResultStatus.success:
          context.showSuccessSnackBar(l10n.shareSuccess);
        case ShareResultStatus.dismissed:
          context.showSnackBar(l10n.shareDismissed);
        case ShareResultStatus.unavailable:
          context.showErrorSnackBar(l10n.shareUnavailable);
      }
    }

    Future<void> handleSharePdf(Rect? sharePositionOrigin) async {
      if (isActionRunning.value) {
        return;
      }
      isActionRunning.value = true;
      try {
        final result = await ref
            .read(
              pdfExportControllerProvider(
                initialSource: initialSource,
                languageCode: languageCode,
              ).notifier,
            )
            .sharePdf(sharePositionOrigin: sharePositionOrigin);
        handleShareResult(result);
      } on Exception catch (e) {
        if (context.mounted) {
          ErrorHandler.showSnackBar(context, e);
        }
      } finally {
        if (context.mounted) {
          isActionRunning.value = false;
        }
      }
    }

    Future<void> handleShareCsv(Rect? sharePositionOrigin) async {
      if (isActionRunning.value) {
        return;
      }
      isActionRunning.value = true;
      try {
        final result = await ref
            .read(
              pdfExportControllerProvider(
                initialSource: initialSource,
                languageCode: languageCode,
              ).notifier,
            )
            .shareCsv(sharePositionOrigin: sharePositionOrigin);
        handleShareResult(result);
      } on Exception catch (e) {
        if (context.mounted) {
          ErrorHandler.showSnackBar(context, e);
        }
      } finally {
        if (context.mounted) {
          isActionRunning.value = false;
        }
      }
    }

    final previewValue = previewAsync.value;
    final canExecuteAction =
        !isActionRunning.value &&
        previewValue != null &&
        !previewAsync.hasError &&
        !previewAsync.isLoading;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.pdfExportTitle)),
      body: Column(
        children: [
          _ExportControlPanel(
            initialSource: initialSource,
            config: config,
            recordCount: previewValue?.recordCount,
          ),
          const Divider(height: 1),
          Expanded(
            child: _PreviewContentArea(
              previewAsync: previewAsync,
              onRetry: () => ref.invalidate(
                pdfExportControllerProvider(
                  initialSource: initialSource,
                  languageCode: languageCode,
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _ExportActionBar(
        enabled: canExecuteAction,
        isRunning: isActionRunning.value,
        onPrint: handlePrint,
        onSharePdf: handleSharePdf,
        onShareCsv: handleShareCsv,
      ),
    );
  }
}

class _ExportControlPanel extends ConsumerWidget {
  const new({
    required this.initialSource,
    required this.config,
    required this.recordCount,
  });

  final ReportSource initialSource;
  final ReportExportConfig config;
  final int? recordCount;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final filter = ref.watch(memoFilterProvider);
    final salesPeriod = ref.watch(
      salesChartControllerProvider.select((s) => s.period),
    );

    return Container(
      width: double.infinity,
      color: theme.colorScheme.surfaceContainerLowest,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SegmentedButton<ReportSource>(
            key: const Key('pdf_export_source_selector'),
            segments: [
              ButtonSegment(
                value: ReportSource.memos,
                label: Text(l10n.pdfExportSourceMemos),
                icon: const Icon(Icons.description_outlined),
              ),
              ButtonSegment(
                value: ReportSource.sales,
                label: Text(l10n.pdfExportSourceSales),
                icon: const Icon(Icons.trending_up),
              ),
            ],
            selected: {config.source},
            onSelectionChanged: (selection) {
              ref
                  .read(pdfExportConfigProvider(initialSource).notifier)
                  .setSource(selection.first);
            },
          ),
          const SizedBox(height: 8),
          if (config.source == ReportSource.memos)
            Row(
              children: [
                if (filter.hasActiveFilter)
                  FilterChip(
                    key: const Key('pdf_export_include_all_memos_chip'),
                    label: Text(l10n.pdfExportMemoAllToggle),
                    selected: config.includeAllMemos,
                    onSelected: (selected) {
                      ref
                          .read(pdfExportConfigProvider(initialSource).notifier)
                          .setIncludeAllMemos(includeAllMemos: selected);
                    },
                  )
                else
                  Chip(
                    avatar: const Icon(Icons.list_alt_outlined, size: 16),
                    label: Text(l10n.pdfExportMemoAllScope),
                    visualDensity: VisualDensity.compact,
                  ),
                const Spacer(),
                if (recordCount case final count?)
                  Text(
                    l10n.pdfExportFormattedCount(count),
                    style: theme.textTheme.labelLarge?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
              ],
            )
          else
            SegmentedButton<SalesPeriod>(
              key: const Key('pdf_export_sales_period_selector'),
              segments: [
                ButtonSegment(
                  value: SalesPeriod.days7,
                  label: Text(l10n.salesChartPeriod7Days),
                ),
                ButtonSegment(
                  value: SalesPeriod.days14,
                  label: Text(l10n.salesChartPeriod14Days),
                ),
              ],
              selected: {salesPeriod},
              onSelectionChanged: (selection) {
                ref
                    .read(salesChartControllerProvider.notifier)
                    .switchPeriod(selection.first);
              },
            ),
          const SizedBox(height: 4),
          Row(
            children: [
              Icon(
                Icons.table_view_outlined,
                size: 18,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.pdfExportCsvBomLabel,
                      style: theme.textTheme.bodyMedium,
                    ),
                    Text(
                      l10n.pdfExportCsvBomDescription,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              Switch.adaptive(
                key: const Key('pdf_export_csv_bom_switch'),
                value: config.includeCsvBom,
                onChanged: (value) {
                  ref
                      .read(pdfExportConfigProvider(initialSource).notifier)
                      .setIncludeCsvBom(includeCsvBom: value);
                },
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PreviewContentArea extends StatelessWidget {
  const new({required this.previewAsync, required this.onRetry});

  final AsyncValue<ReportPreviewData> previewAsync;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final preview = previewAsync.value;

    if (previewAsync.hasError && !previewAsync.isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline,
                size: 48,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.pdfExportGenerateFailed,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                key: const Key('pdf_export_retry_button'),
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: Text(l10n.retry),
              ),
            ],
          ),
        ),
      );
    }

    if (preview == null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text(
              l10n.pdfExportGenerating,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        if (previewAsync.isLoading) const LinearProgressIndicator(minHeight: 2),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Icon(
                Icons.zoom_in,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  l10n.pdfExportPinchHint,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                l10n.pdfExportPageCount(preview.pageImages.length),
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: preview.pageImages.isEmpty
              ? Center(
                  child: Text(
                    l10n.pdfExportEmptyPreview,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                )
              : ColoredBox(
                  color: theme.colorScheme.surfaceContainerHighest,
                  child: InteractiveViewer(
                    maxScale: 4,
                    child: ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: preview.pageImages.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 16),
                      itemBuilder: (context, index) {
                        return DecoratedBox(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            border: Border.all(
                              color: theme.colorScheme.outlineVariant,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 8,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: AspectRatio(
                            aspectRatio: 210 / 297,
                            child: Image.memory(
                              preview.pageImages[index],
                              fit: BoxFit.contain,
                              gaplessPlayback: true,
                              errorBuilder: (_, _, _) => Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(24),
                                  child: Icon(
                                    Icons.broken_image_outlined,
                                    size: 48,
                                    color: theme.colorScheme.error,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _ExportActionBar extends StatelessWidget {
  const new({
    required this.enabled,
    required this.isRunning,
    required this.onPrint,
    required this.onSharePdf,
    required this.onShareCsv,
  });

  final bool enabled;
  final bool isRunning;
  final VoidCallback onPrint;
  final ValueChanged<Rect?> onSharePdf;
  final ValueChanged<Rect?> onShareCsv;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(
          top: BorderSide(color: theme.colorScheme.outlineVariant),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('pdf_export_print_button'),
                  onPressed: enabled ? onPrint : null,
                  icon: const Icon(Icons.print_outlined, size: 18),
                  label: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(l10n.pdfExportPrintButton),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Builder(
                  builder: (btnContext) {
                    return FilledButton.icon(
                      key: const Key('pdf_export_share_pdf_button'),
                      onPressed: enabled
                          ? () => onSharePdf(btnContext.sharePositionOrigin)
                          : null,
                      icon: isRunning
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.picture_as_pdf_outlined, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.pdfExportSharePdfButton),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Builder(
                  builder: (btnContext) {
                    return FilledButton.tonalIcon(
                      key: const Key('pdf_export_share_csv_button'),
                      onPressed: enabled
                          ? () => onShareCsv(btnContext.sharePositionOrigin)
                          : null,
                      icon: const Icon(Icons.table_chart_outlined, size: 18),
                      label: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Text(l10n.pdfExportShareCsvButton),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
