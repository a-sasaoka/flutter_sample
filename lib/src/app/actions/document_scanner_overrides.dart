import 'package:flutter_sample/src/app/actions/document_scanner_service_impl.dart';
import 'package:flutter_sample/src/core/services/document_scanner_service.dart';

/// AI書類スキャナーサービスのオーバーライド設定を取得します。
List<dynamic> getDocumentScannerOverrides() {
  return [
    documentScannerServiceProvider.overrideWith(DocumentScannerServiceImpl.new),
  ];
}
