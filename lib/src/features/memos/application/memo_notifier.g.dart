// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memo_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// メモ一覧のデータ（状態）を管理するためのクラス

@ProviderFor(MemoNotifier)
final memoProvider = MemoNotifierProvider._();

/// メモ一覧のデータ（状態）を管理するためのクラス
final class MemoNotifierProvider
    extends $StreamNotifierProvider<MemoNotifier, List<MemoModel>> {
  /// メモ一覧のデータ（状態）を管理するためのクラス
  MemoNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'memoProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$memoNotifierHash();

  @$internal
  @override
  MemoNotifier create() => MemoNotifier();
}

String _$memoNotifierHash() => r'6bac937a78debfd635080428a149378d5501d065';

/// メモ一覧のデータ（状態）を管理するためのクラス

abstract class _$MemoNotifier extends $StreamNotifier<List<MemoModel>> {
  Stream<List<MemoModel>> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<List<MemoModel>>, List<MemoModel>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<List<MemoModel>>, List<MemoModel>>,
              AsyncValue<List<MemoModel>>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
