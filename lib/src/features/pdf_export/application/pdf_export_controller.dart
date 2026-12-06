import 'dart:math' as math;
import 'dart:ui';

import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/chart/presentation/controllers/sales_chart_controller.dart';
import 'package:flutter_sample/src/features/chart/presentation/controllers/sales_chart_state.dart';
import 'package:flutter_sample/src/features/memos/application/memo_notifier.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/pdf_export/application/pdf_export_service.dart';
import 'package:flutter_sample/src/features/pdf_export/application/report_labels_l10n.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_export_config.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_preview_data.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';

part 'pdf_export_controller.g.dart';

/// 検索・カテゴリ絞り込みを無視して全メモを現在のソート順で監視するプロバイダー
@riverpod
Stream<List<MemoModel>> allExportMemos(Ref ref) {
  final userId = ref.watch(currentUserIdProvider);
  if (userId == null) {
    return Stream.value(const <MemoModel>[]);
  }
  final repository = ref.watch(memoRepositoryProvider);
  final sortOrder = ref.watch(memoFilterProvider.select((s) => s.sortOrder));
  return repository
      .watchAllMemos(userId)
      .map((memos) => MemoNotifier.sortMemos(memos, sortOrder));
}

/// レポート出力設定（対象種別・全件切替・CSV BOM付与）を管理する Notifier
@riverpod
class PdfExportConfigNotifier extends _$PdfExportConfigNotifier {
  @override
  ReportExportConfig build(ReportSource initialSource) {
    return ReportExportConfig(source: initialSource);
  }

  /// 出力対象種別（メモ / 売上）を切り替える
  void setSource(ReportSource source) {
    state = state.copyWith(source: source);
  }

  /// メモ出力時に検索・絞り込みを無視して全件を対象とするかどうかを切り替える
  void setIncludeAllMemos({required bool includeAllMemos}) {
    state = state.copyWith(includeAllMemos: includeAllMemos);
  }

  /// CSV出力時の UTF-8 BOM 付与を切り替える
  void setIncludeCsvBom({required bool includeCsvBom}) {
    state = state.copyWith(includeCsvBom: includeCsvBom);
  }
}

/// PDFプレビュー生成と印刷・共有アクションを管理する AsyncNotifier
@riverpod
class PdfExportController extends _$PdfExportController {
  List<MemoModel> _latestMemos = const <MemoModel>[];
  List<({String date, int amount})> _latestSalesEntries =
      const <({String date, int amount})>[];
  int _latestSalesAverage = 0;
  int _buildGeneration = 0;

  @override
  Future<ReportPreviewData> build({
    required ReportSource initialSource,
    required String languageCode,
  }) async {
    final generation = ++_buildGeneration;
    final (:source, :includeAllMemos) = ref.watch(
      pdfExportConfigProvider(initialSource).select(
        (config) =>
            (source: config.source, includeAllMemos: config.includeAllMemos),
      ),
    );
    final service = ref.watch(pdfExportServiceProvider);
    final l10n = resolveReportAppLocalizations(languageCode);

    if (source == ReportSource.memos) {
      final filter = ref.watch(memoFilterProvider);
      final isFiltered = filter.hasActiveFilter && !includeAllMemos;
      final memos = includeAllMemos
          ? await ref.watch(allExportMemosProvider.future)
          : await ref.watch(memoProvider.future);
      final labels = buildMemoReportLabels(l10n);

      final preview = await service.buildMemoPreview(
        memos: memos,
        labels: labels,
        isFiltered: isFiltered,
      );
      if (ref.mounted && generation == _buildGeneration) {
        _latestMemos = memos;
      }
      return preview;
    }

    final salesState = ref.watch(salesChartControllerProvider);
    final entries = extractSalesEntries(salesState);
    final labels = buildSalesReportLabels(l10n);
    final periodKey = salesState.period == SalesPeriod.days7
        ? '7days'
        : '14days';
    final periodDisplayLabel = salesState.period == SalesPeriod.days7
        ? labels.period7Days
        : labels.period14Days;

    final preview = await service.buildSalesPreview(
      entries: entries,
      totalSales: salesState.totalSales,
      dailyAverage: salesState.dailyAverage,
      periodKey: periodKey,
      periodDisplayLabel: periodDisplayLabel,
      labels: labels,
    );
    if (ref.mounted && generation == _buildGeneration) {
      _latestSalesEntries = entries;
      _latestSalesAverage = salesState.dailyAverage;
    }
    return preview;
  }

  /// [SalesChartState] から日別の売上レコード一覧を抽出する
  static List<({String date, int amount})> extractSalesEntries(
    SalesChartState state,
  ) {
    final count = math.min(state.dateLabels.length, state.spots.length);
    return [
      for (var i = 0; i < count; i++)
        (date: state.dateLabels[i], amount: state.spots[i].y.round()),
    ];
  }

  /// 現在のプレビュー対象 PDF を印刷する
  Future<bool> printReport() async {
    final preview = state.asData?.value;
    if (preview == null) {
      return false;
    }
    return await ref
        .read(pdfExportServiceProvider)
        .printPdf(
          pdfBytes: preview.pdfBytes,
          fileBaseName: preview.fileBaseName,
        );
  }

  /// 現在のプレビュー対象 PDF を共有・保存する
  Future<ShareResult> sharePdf({Rect? sharePositionOrigin}) async {
    final preview = state.asData?.value;
    if (preview == null) {
      return const ShareResult('', ShareResultStatus.unavailable);
    }
    return await ref
        .read(pdfExportServiceProvider)
        .sharePdf(
          pdfBytes: preview.pdfBytes,
          fileBaseName: preview.fileBaseName,
          sharePositionOrigin: sharePositionOrigin,
        );
  }

  /// 現在のレポートデータを CSV として共有・保存する
  Future<ShareResult> shareCsv({Rect? sharePositionOrigin}) async {
    final preview = state.asData?.value;
    if (preview == null) {
      return const ShareResult('', ShareResultStatus.unavailable);
    }

    final config = ref.read(pdfExportConfigProvider(initialSource));
    final service = ref.read(pdfExportServiceProvider);
    final l10n = resolveReportAppLocalizations(languageCode);

    if (preview.source == ReportSource.memos) {
      return await service.shareMemoCsv(
        memos: _latestMemos,
        labels: buildMemoReportLabels(l10n),
        fileBaseName: preview.fileBaseName,
        includeBom: config.includeCsvBom,
        sharePositionOrigin: sharePositionOrigin,
      );
    }

    return await service.shareSalesCsv(
      entries: _latestSalesEntries,
      dailyAverage: _latestSalesAverage,
      labels: buildSalesReportLabels(l10n),
      fileBaseName: preview.fileBaseName,
      includeBom: config.includeCsvBom,
      sharePositionOrigin: sharePositionOrigin,
    );
  }
}
