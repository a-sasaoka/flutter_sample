// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'pdf_export_controller.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 検索・カテゴリ絞り込みを無視して全メモを現在のソート順で監視するプロバイダー

@ProviderFor(allExportMemos)
final allExportMemosProvider = AllExportMemosProvider._();

/// 検索・カテゴリ絞り込みを無視して全メモを現在のソート順で監視するプロバイダー

final class AllExportMemosProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MemoModel>>,
          List<MemoModel>,
          Stream<List<MemoModel>>
        >
    with $FutureModifier<List<MemoModel>>, $StreamProvider<List<MemoModel>> {
  /// 検索・カテゴリ絞り込みを無視して全メモを現在のソート順で監視するプロバイダー
  AllExportMemosProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'allExportMemosProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$allExportMemosHash();

  @$internal
  @override
  $StreamProviderElement<List<MemoModel>> $createElement(
    $ProviderPointer pointer,
  ) => $StreamProviderElement(pointer);

  @override
  Stream<List<MemoModel>> create(Ref ref) {
    return allExportMemos(ref);
  }
}

String _$allExportMemosHash() => r'429c471f7754b42ca7f0fd0e948b3fea35651022';

/// レポート出力設定（対象種別・全件切替・CSV BOM付与）を管理する Notifier

@ProviderFor(PdfExportConfigNotifier)
final pdfExportConfigProvider = PdfExportConfigNotifierFamily._();

/// レポート出力設定（対象種別・全件切替・CSV BOM付与）を管理する Notifier
final class PdfExportConfigNotifierProvider
    extends $NotifierProvider<PdfExportConfigNotifier, ReportExportConfig> {
  /// レポート出力設定（対象種別・全件切替・CSV BOM付与）を管理する Notifier
  PdfExportConfigNotifierProvider._({
    required PdfExportConfigNotifierFamily super.from,
    required ReportSource super.argument,
  }) : super(
         retry: null,
         name: r'pdfExportConfigProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pdfExportConfigNotifierHash();

  @override
  String toString() {
    return r'pdfExportConfigProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  PdfExportConfigNotifier create() => PdfExportConfigNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(ReportExportConfig value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<ReportExportConfig>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is PdfExportConfigNotifierProvider &&
        other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pdfExportConfigNotifierHash() =>
    r'36a0b09bf20728a49cc3db4948881af3ca87310c';

/// レポート出力設定（対象種別・全件切替・CSV BOM付与）を管理する Notifier

final class PdfExportConfigNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          PdfExportConfigNotifier,
          ReportExportConfig,
          ReportExportConfig,
          ReportExportConfig,
          ReportSource
        > {
  PdfExportConfigNotifierFamily._()
    : super(
        retry: null,
        name: r'pdfExportConfigProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// レポート出力設定（対象種別・全件切替・CSV BOM付与）を管理する Notifier

  PdfExportConfigNotifierProvider call(ReportSource initialSource) =>
      PdfExportConfigNotifierProvider._(argument: initialSource, from: this);

  @override
  String toString() => r'pdfExportConfigProvider';
}

/// レポート出力設定（対象種別・全件切替・CSV BOM付与）を管理する Notifier

abstract class _$PdfExportConfigNotifier extends $Notifier<ReportExportConfig> {
  late final _$args = ref.$arg as ReportSource;
  ReportSource get initialSource => _$args;

  ReportExportConfig build(ReportSource initialSource);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<ReportExportConfig, ReportExportConfig>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<ReportExportConfig, ReportExportConfig>,
              ReportExportConfig,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}

/// PDFプレビュー生成と印刷・共有アクションを管理する AsyncNotifier

@ProviderFor(PdfExportController)
final pdfExportControllerProvider = PdfExportControllerFamily._();

/// PDFプレビュー生成と印刷・共有アクションを管理する AsyncNotifier
final class PdfExportControllerProvider
    extends $AsyncNotifierProvider<PdfExportController, ReportPreviewData> {
  /// PDFプレビュー生成と印刷・共有アクションを管理する AsyncNotifier
  PdfExportControllerProvider._({
    required PdfExportControllerFamily super.from,
    required ({ReportSource initialSource, String languageCode}) super.argument,
  }) : super(
         retry: null,
         name: r'pdfExportControllerProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$pdfExportControllerHash();

  @override
  String toString() {
    return r'pdfExportControllerProvider'
        ''
        '$argument';
  }

  @$internal
  @override
  PdfExportController create() => PdfExportController();

  @override
  bool operator ==(Object other) {
    return other is PdfExportControllerProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$pdfExportControllerHash() =>
    r'7945dc16997622a509d41aab774810454d0ac182';

/// PDFプレビュー生成と印刷・共有アクションを管理する AsyncNotifier

final class PdfExportControllerFamily extends $Family
    with
        $ClassFamilyOverride<
          PdfExportController,
          AsyncValue<ReportPreviewData>,
          ReportPreviewData,
          FutureOr<ReportPreviewData>,
          ({ReportSource initialSource, String languageCode})
        > {
  PdfExportControllerFamily._()
    : super(
        retry: null,
        name: r'pdfExportControllerProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// PDFプレビュー生成と印刷・共有アクションを管理する AsyncNotifier

  PdfExportControllerProvider call({
    required ReportSource initialSource,
    required String languageCode,
  }) => PdfExportControllerProvider._(
    argument: (initialSource: initialSource, languageCode: languageCode),
    from: this,
  );

  @override
  String toString() => r'pdfExportControllerProvider';
}

/// PDFプレビュー生成と印刷・共有アクションを管理する AsyncNotifier

abstract class _$PdfExportController extends $AsyncNotifier<ReportPreviewData> {
  late final _$args =
      ref.$arg as ({ReportSource initialSource, String languageCode});
  ReportSource get initialSource => _$args.initialSource;
  String get languageCode => _$args.languageCode;

  FutureOr<ReportPreviewData> build({
    required ReportSource initialSource,
    required String languageCode,
  });
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<ReportPreviewData>, ReportPreviewData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<ReportPreviewData>, ReportPreviewData>,
              AsyncValue<ReportPreviewData>,
              Object?,
              Object?
            >;
    return element.handleCreate(
      ref,
      () => build(
        initialSource: _$args.initialSource,
        languageCode: _$args.languageCode,
      ),
    );
  }
}
