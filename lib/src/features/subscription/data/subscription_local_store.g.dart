// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_local_store.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// [SubscriptionLocalStore] を提供するプロバイダー

@ProviderFor(subscriptionLocalStore)
final subscriptionLocalStoreProvider = SubscriptionLocalStoreProvider._();

/// [SubscriptionLocalStore] を提供するプロバイダー

final class SubscriptionLocalStoreProvider
    extends
        $FunctionalProvider<
          SubscriptionLocalStore,
          SubscriptionLocalStore,
          SubscriptionLocalStore
        >
    with $Provider<SubscriptionLocalStore> {
  /// [SubscriptionLocalStore] を提供するプロバイダー
  SubscriptionLocalStoreProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionLocalStoreProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionLocalStoreHash();

  @$internal
  @override
  $ProviderElement<SubscriptionLocalStore> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubscriptionLocalStore create(Ref ref) {
    return subscriptionLocalStore(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionLocalStore value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionLocalStore>(value),
    );
  }
}

String _$subscriptionLocalStoreHash() =>
    r'0963aad0a4a209cf55077e78cdff02b368bfc791';
