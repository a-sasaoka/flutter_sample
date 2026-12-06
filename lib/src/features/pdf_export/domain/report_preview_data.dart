import 'dart:typed_data';

import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'report_preview_data.freezed.dart';

/// 生成されたPDF・プレビュー画像およびメタ情報を保持するモデル
@Freezed(toStringOverride: false)
sealed class ReportPreviewData with _$ReportPreviewData {
  /// コンストラクタ
  const factory({
    /// 現在のレポート対象種別
    required ReportSource source,

    /// 生成されたPDFバイナリ
    required Uint8List pdfBytes,

    /// ラスタライズされた各ページのPNG画像バイト列リスト
    required List<Uint8List> pageImages,

    /// 共有・印刷時の拡張子なしベースファイル名
    required String fileBaseName,

    /// レポート対象レコード件数
    required int recordCount,

    /// レポート生成日時
    required DateTime generatedAt,
  }) = _ReportPreviewData;

  const new _();

  @override
  String toString() =>
      'ReportPreviewData('
      'source: $source, '
      'pdfBytes: ${pdfBytes.length} bytes, '
      'pageImages: ${pageImages.length} pages, '
      'fileBaseName: $fileBaseName, '
      'recordCount: $recordCount, '
      'generatedAt: $generatedAt'
      ')';
}
