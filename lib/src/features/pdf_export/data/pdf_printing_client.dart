import 'dart:async';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'pdf_printing_client.g.dart';

/// `printing` プラグインの印刷・ラスタライズ処理を抽象化するインターフェース
abstract interface class PdfPrintingClient {
  /// OS標準の印刷ダイアログを開いて PDF を印刷（または PDF 保存）する
  Future<bool> layoutPdf({
    required FutureOr<Uint8List> Function(PdfPageFormat format) onLayout,
    required String name,
  });

  /// PDF バイト列をページごとの PNG 画像バイト列へラスタライズする
  Stream<Uint8List> rasterPdf(Uint8List documentBytes, {double dpi = 150});
}

/// [PdfPrintingClient] の本番実装（`printing` プラグインへ委譲）
// coverage:ignore-start
class PdfPrintingClientImpl implements PdfPrintingClient {
  /// コンストラクタ
  const new();

  @override
  Future<bool> layoutPdf({
    required FutureOr<Uint8List> Function(PdfPageFormat format) onLayout,
    required String name,
  }) {
    return Printing.layoutPdf(onLayout: onLayout, name: name);
  }

  @override
  Stream<Uint8List> rasterPdf(Uint8List documentBytes, {double dpi = 150}) {
    return Printing.raster(
      documentBytes,
      dpi: dpi,
    ).asyncMap((page) => page.toPng());
  }
}
// coverage:ignore-end

/// [PdfPrintingClient] を提供するプロバイダー
@riverpod
PdfPrintingClient pdfPrintingClient(Ref ref) => const PdfPrintingClientImpl();
