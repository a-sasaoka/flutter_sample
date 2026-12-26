// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_dev_tools_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 開発者ツール（モック課金シミュレーション）用の設定・クイック状態操作 Notifier

@ProviderFor(SubscriptionDevToolsNotifier)
final subscriptionDevToolsProvider = SubscriptionDevToolsNotifierProvider._();

/// 開発者ツール（モック課金シミュレーション）用の設定・クイック状態操作 Notifier
final class SubscriptionDevToolsNotifierProvider
    extends
        $AsyncNotifierProvider<
          SubscriptionDevToolsNotifier,
          MockBillingConfig?
        > {
  /// 開発者ツール（モック課金シミュレーション）用の設定・クイック状態操作 Notifier
  SubscriptionDevToolsNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionDevToolsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionDevToolsNotifierHash();

  @$internal
  @override
  SubscriptionDevToolsNotifier create() => SubscriptionDevToolsNotifier();
}

String _$subscriptionDevToolsNotifierHash() =>
    r'7fbb989b489573e3989138b8ee9014de9f82ade1';

/// 開発者ツール（モック課金シミュレーション）用の設定・クイック状態操作 Notifier

abstract class _$SubscriptionDevToolsNotifier
    extends $AsyncNotifier<MockBillingConfig?> {
  FutureOr<MockBillingConfig?> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<MockBillingConfig?>, MockBillingConfig?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<MockBillingConfig?>, MockBillingConfig?>,
              AsyncValue<MockBillingConfig?>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
