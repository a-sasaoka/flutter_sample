// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_font_loader.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [PdfFontLoader] を提供するプロバイダー（キャッシュ維持のため keepAlive）

@ProviderFor(pdfFontLoader)
final pdfFontLoaderProvider = PdfFontLoaderProvider._();

/// [PdfFontLoader] を提供するプロバイダー（キャッシュ維持のため keepAlive）

final class PdfFontLoaderProvider
    extends $FunctionalProvider<PdfFontLoader, PdfFontLoader, PdfFontLoader>
    with $Provider<PdfFontLoader> {
  /// [PdfFontLoader] を提供するプロバイダー（キャッシュ維持のため keepAlive）
  PdfFontLoaderProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'pdfFontLoaderProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$pdfFontLoaderHash();

  @$internal
  @override
  $ProviderElement<PdfFontLoader> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  PdfFontLoader create(Ref ref) {
    return pdfFontLoader(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PdfFontLoader value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PdfFontLoader>(value),
    );
  }
}

String _$pdfFontLoaderHash() => r'682121d17dbacce9bd3d33f32fe30dd09a5c31f5';
