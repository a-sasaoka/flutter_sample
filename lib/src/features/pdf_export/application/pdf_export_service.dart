import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter_sample/src/core/services/lock_suppression_handler.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/pdf_export/data/csv_report_generator.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_printing_client.dart';
import 'package:flutter_sample/src/features/pdf_export/data/pdf_report_generator.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_labels.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_preview_data.dart';
import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:flutter_sample/src/features/share/application/share_service.dart';
import 'package:intl/intl.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:talker_flutter/talker_flutter.dart';

part 'pdf_export_service.g.dart';

/// PDF帳票・プレビュー画像・CSVファイルの生成、印刷、およびOS共有を統括するサービス
class PdfExportService {
  /// コンストラクタ
  const new({
    required this._pdfGenerator,
    required this._csvGenerator,
    required this._printingClient,
    required this._shareService,
    required this._lockSuppressionRunner,
    required this._clock,
    required this._logger,
  });

  final PdfReportGenerator _pdfGenerator;
  final CsvReportGenerator _csvGenerator;
  final PdfPrintingClient _printingClient;
  final ShareService _shareService;
  final LockSuppressionRunner _lockSuppressionRunner;
  final DateTime Function() _clock;
  final Talker _logger;

  /// メモ一覧の PDF バイナリとプレビュー用ページ画像を生成する
  Future<ReportPreviewData> buildMemoPreview({
    required List<MemoModel> memos,
    required MemoReportLabels labels,
    required bool isFiltered,
  }) async {
    final generatedAt = _clock();
    final pdfBytes = await _pdfGenerator.generateMemoReport(
      memos: memos,
      generatedAt: generatedAt,
      labels: labels,
      isFiltered: isFiltered,
    );
    final pageImages = await _printingClient.rasterPdf(pdfBytes).toList();
    final timestamp = DateFormat('yyyyMMdd_HHmm').format(generatedAt.toLocal());
    final fileBaseName = 'memos_report_$timestamp';

    _logger.info(
      '📄 [PdfExportService] Generated memo PDF: '
      'records=${memos.length}, pages=${pageImages.length}, '
      'bytes=${pdfBytes.length}, isFiltered=$isFiltered',
    );

    return ReportPreviewData(
      source: ReportSource.memos,
      pdfBytes: pdfBytes,
      pageImages: pageImages,
      fileBaseName: fileBaseName,
      recordCount: memos.length,
      generatedAt: generatedAt,
    );
  }

  /// 売上集計の PDF バイナリとプレビュー用ページ画像を生成する
  Future<ReportPreviewData> buildSalesPreview({
    required List<({String date, int amount})> entries,
    required int totalSales,
    required int dailyAverage,
    required String periodKey,
    required String periodDisplayLabel,
    required SalesReportLabels labels,
  }) async {
    final generatedAt = _clock();
    final pdfBytes = await _pdfGenerator.generateSalesReport(
      entries: entries,
      totalSales: totalSales,
      dailyAverage: dailyAverage,
      periodDisplayLabel: periodDisplayLabel,
      generatedAt: generatedAt,
      labels: labels,
    );
    final pageImages = await _printingClient.rasterPdf(pdfBytes).toList();
    final timestamp = DateFormat('yyyyMMdd_HHmm').format(generatedAt.toLocal());
    final fileBaseName = 'sales_report_${periodKey}_$timestamp';

    _logger.info(
      '📄 [PdfExportService] Generated sales PDF: '
      'period=$periodKey, records=${entries.length}, '
      'pages=${pageImages.length}, bytes=${pdfBytes.length}',
    );

    return ReportPreviewData(
      source: ReportSource.sales,
      pdfBytes: pdfBytes,
      pageImages: pageImages,
      fileBaseName: fileBaseName,
      recordCount: entries.length,
      generatedAt: generatedAt,
    );
  }

  /// OS標準の印刷ダイアログを開いて PDF を印刷または保存する（誤ロック抑止付き）
  Future<bool> printPdf({
    required Uint8List pdfBytes,
    required String fileBaseName,
  }) async {
    final name = '$fileBaseName.pdf';
    _logger.info(
      '🖨️ [PdfExportService] Starting print: '
      'name=$name, bytes=${pdfBytes.length}',
    );

    final printed = await _lockSuppressionRunner<bool>(
      () => _printingClient.layoutPdf(onLayout: (_) => pdfBytes, name: name),
    );

    _logger.info(
      printed
          ? '🖨️ [PdfExportService] Print completed: name=$name'
          : 'ℹ️ [PdfExportService] Print cancelled: name=$name',
    );
    return printed;
  }

  /// 生成済み PDF ファイルを OS 標準シェアシートで共有・保存する
  Future<ShareResult> sharePdf({
    required Uint8List pdfBytes,
    required String fileBaseName,
    Rect? sharePositionOrigin,
  }) {
    final fileName = '$fileBaseName.pdf';
    final file = XFile.fromData(
      pdfBytes,
      mimeType: 'application/pdf',
      name: fileName,
    );

    _logger.info(
      '📤 [PdfExportService] Sharing PDF: '
      'name=$fileName, bytes=${pdfBytes.length}',
    );
    return _shareService.shareXFiles(
      files: [file],
      subject: fileName,
      sharePositionOrigin: sharePositionOrigin,
      fileNameOverrides: [fileName],
    );
  }

  /// メモ一覧データを CSV ファイルとして OS 標準シェアシートで共有・保存する
  Future<ShareResult> shareMemoCsv({
    required List<MemoModel> memos,
    required MemoReportLabels labels,
    required String fileBaseName,
    required bool includeBom,
    Rect? sharePositionOrigin,
  }) {
    final csvString = _csvGenerator.generateMemoCsvString(
      memos: memos,
      labels: labels,
    );
    final csvBytes = _csvGenerator.encodeCsvBytes(
      csvString,
      includeBom: includeBom,
    );
    final fileName = '$fileBaseName.csv';
    final file = XFile.fromData(csvBytes, mimeType: 'text/csv', name: fileName);

    _logger.info(
      '📤 [PdfExportService] Sharing memo CSV: '
      'name=$fileName, records=${memos.length}, '
      'bytes=${csvBytes.length}, includeBom=$includeBom',
    );
    return _shareService.shareXFiles(
      files: [file],
      subject: fileName,
      sharePositionOrigin: sharePositionOrigin,
      fileNameOverrides: [fileName],
    );
  }

  /// 売上集計データを CSV ファイルとして OS 標準シェアシートで共有・保存する
  Future<ShareResult> shareSalesCsv({
    required List<({String date, int amount})> entries,
    required int dailyAverage,
    required SalesReportLabels labels,
    required String fileBaseName,
    required bool includeBom,
    Rect? sharePositionOrigin,
  }) {
    final csvString = _csvGenerator.generateSalesCsvString(
      entries: entries,
      dailyAverage: dailyAverage,
      labels: labels,
    );
    final csvBytes = _csvGenerator.encodeCsvBytes(
      csvString,
      includeBom: includeBom,
    );
    final fileName = '$fileBaseName.csv';
    final file = XFile.fromData(csvBytes, mimeType: 'text/csv', name: fileName);

    _logger.info(
      '📤 [PdfExportService] Sharing sales CSV: '
      'name=$fileName, records=${entries.length}, '
      'bytes=${csvBytes.length}, includeBom=$includeBom',
    );
    return _shareService.shareXFiles(
      files: [file],
      subject: fileName,
      sharePositionOrigin: sharePositionOrigin,
      fileNameOverrides: [fileName],
    );
  }
}

/// [PdfExportService] を提供するプロバイダー
@riverpod
PdfExportService pdfExportService(Ref ref) {
  return PdfExportService(
    pdfGenerator: ref.watch(pdfReportGeneratorProvider),
    csvGenerator: ref.watch(csvReportGeneratorProvider),
    printingClient: ref.watch(pdfPrintingClientProvider),
    shareService: ref.watch(shareServiceProvider),
    lockSuppressionRunner: ref.watch(lockSuppressionRunnerProvider),
    clock: ref.watch(clockProvider),
    logger: ref.watch(loggerProvider),
  );
}
