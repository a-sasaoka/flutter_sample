// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_printing_client.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [PdfPrintingClient] を提供するプロバイダー

@ProviderFor(pdfPrintingClient)
final pdfPrintingClientProvider = PdfPrintingClientProvider._();

/// [PdfPrintingClient] を提供するプロバイダー

final class PdfPrintingClientProvider
    extends
        $FunctionalProvider<
          PdfPrintingClient,
          PdfPrintingClient,
          PdfPrintingClient
        >
    with $Provider<PdfPrintingClient> {
  /// [PdfPrintingClient] を提供するプロバイダー
  PdfPrintingClientProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pdfPrintingClientProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pdfPrintingClientHash();

  @$internal
  @override
  $ProviderElement<PdfPrintingClient> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  PdfPrintingClient create(Ref ref) {
    return pdfPrintingClient(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PdfPrintingClient value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PdfPrintingClient>(value),
    );
  }
}

String _$pdfPrintingClientHash() => r'4103edde39305f8fc199762e88496fdae02cb0f3';
