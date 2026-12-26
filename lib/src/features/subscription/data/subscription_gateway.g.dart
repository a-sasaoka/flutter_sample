// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'subscription_gateway.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Flavor に応じた [SubscriptionGateway] 実装を提供する DI プロバイダー
///
/// - `local` / `dev`: [MockSubscriptionGateway]
/// - `stg` / `prod`: [UnconfiguredSubscriptionGateway]

@ProviderFor(subscriptionGateway)
final subscriptionGatewayProvider = SubscriptionGatewayProvider._();

/// Flavor に応じた [SubscriptionGateway] 実装を提供する DI プロバイダー
///
/// - `local` / `dev`: [MockSubscriptionGateway]
/// - `stg` / `prod`: [UnconfiguredSubscriptionGateway]

final class SubscriptionGatewayProvider
    extends
        $FunctionalProvider<
          SubscriptionGateway,
          SubscriptionGateway,
          SubscriptionGateway
        >
    with $Provider<SubscriptionGateway> {
  /// Flavor に応じた [SubscriptionGateway] 実装を提供する DI プロバイダー
  ///
  /// - `local` / `dev`: [MockSubscriptionGateway]
  /// - `stg` / `prod`: [UnconfiguredSubscriptionGateway]
  SubscriptionGatewayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'subscriptionGatewayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$subscriptionGatewayHash();

  @$internal
  @override
  $ProviderElement<SubscriptionGateway> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SubscriptionGateway create(Ref ref) {
    return subscriptionGateway(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SubscriptionGateway value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SubscriptionGateway>(value),
    );
  }
}

String _$subscriptionGatewayHash() =>
    r'fb1aeae1c6322cbb9f9ab483fcee0bce91426241';
