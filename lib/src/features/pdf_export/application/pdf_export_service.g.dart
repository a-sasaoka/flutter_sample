// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_export_service.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [PdfExportService] を提供するプロバイダー

@ProviderFor(pdfExportService)
final pdfExportServiceProvider = PdfExportServiceProvider._();

/// [PdfExportService] を提供するプロバイダー

final class PdfExportServiceProvider
    extends
        $FunctionalProvider<
          PdfExportService,
          PdfExportService,
          PdfExportService
        >
    with $Provider<PdfExportService> {
  /// [PdfExportService] を提供するプロバイダー
  PdfExportServiceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pdfExportServiceProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pdfExportServiceHash();

  @$internal
  @override
  $ProviderElement<PdfExportService> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PdfExportService create(Ref ref) {
    return pdfExportService(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PdfExportService value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PdfExportService>(value),
    );
  }
}

String _$pdfExportServiceHash() => r'938aa3c67d005df4b364fe07c92a0cc1a393d39c';
