// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_report_generator.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [PdfReportGenerator] を提供するプロバイダー

@ProviderFor(pdfReportGenerator)
final pdfReportGeneratorProvider = PdfReportGeneratorProvider._();

/// [PdfReportGenerator] を提供するプロバイダー

final class PdfReportGeneratorProvider
    extends
        $FunctionalProvider<
          PdfReportGenerator,
          PdfReportGenerator,
          PdfReportGenerator
        >
    with $Provider<PdfReportGenerator> {
  /// [PdfReportGenerator] を提供するプロバイダー
  PdfReportGeneratorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pdfReportGeneratorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pdfReportGeneratorHash();

  @$internal
  @override
  $ProviderElement<PdfReportGenerator> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PdfReportGenerator create(Ref ref) {
    return pdfReportGenerator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PdfReportGenerator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PdfReportGenerator>(value),
    );
  }
}

String _$pdfReportGeneratorHash() =>
    r'eb8803194c3a4fab8772f2b5faa1b63478618d23';
