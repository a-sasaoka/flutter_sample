// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'document_scanner_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [DocumentScannerService] を提供するプロバイダー
///
/// Core層が個別Featureに依存しないよう、デフォルトは未設定（UnimplementedError）とし、
/// アプリ起動時（`main.dart`）やテスト時に具体的な実装でオーバーライドします。

@ProviderFor(documentScannerService)
final documentScannerServiceProvider = DocumentScannerServiceProvider._();

/// [DocumentScannerService] を提供するプロバイダー
///
/// Core層が個別Featureに依存しないよう、デフォルトは未設定（UnimplementedError）とし、
/// アプリ起動時（`main.dart`）やテスト時に具体的な実装でオーバーライドします。

final class DocumentScannerServiceProvider
    extends
        $FunctionalProvider<
          DocumentScannerService,
          DocumentScannerService,
          DocumentScannerService
        >
    with $Provider<DocumentScannerService> {
  /// [DocumentScannerService] を提供するプロバイダー
  ///
  /// Core層が個別Featureに依存しないよう、デフォルトは未設定（UnimplementedError）とし、
  /// アプリ起動時（`main.dart`）やテスト時に具体的な実装でオーバーライドします。
  DocumentScannerServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'documentScannerServiceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$documentScannerServiceHash();

  @$internal
  @override
  $ProviderElement<DocumentScannerService> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DocumentScannerService create(Ref ref) {
    return documentScannerService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DocumentScannerService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DocumentScannerService>(value),
    );
  }
}

String _$documentScannerServiceHash() =>
    r'2c7b796adca3edfac732c004f5d77d45ba288048';
