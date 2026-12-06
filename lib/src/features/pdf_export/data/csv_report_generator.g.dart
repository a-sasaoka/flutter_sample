// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'csv_report_generator.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [CsvReportGenerator] を提供するプロバイダー

@ProviderFor(csvReportGenerator)
final csvReportGeneratorProvider = CsvReportGeneratorProvider._();

/// [CsvReportGenerator] を提供するプロバイダー

final class CsvReportGeneratorProvider
    extends
        $FunctionalProvider<
          CsvReportGenerator,
          CsvReportGenerator,
          CsvReportGenerator
        >
    with $Provider<CsvReportGenerator> {
  /// [CsvReportGenerator] を提供するプロバイダー
  CsvReportGeneratorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'csvReportGeneratorProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$csvReportGeneratorHash();

  @$internal
  @override
  $ProviderElement<CsvReportGenerator> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  CsvReportGenerator create(Ref ref) {
    return csvReportGenerator(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CsvReportGenerator value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CsvReportGenerator>(value),
    );
  }
}

String _$csvReportGeneratorHash() =>
    r'a27dbdf784dffdcc55f07a255dbd78a4f3c94a00';
