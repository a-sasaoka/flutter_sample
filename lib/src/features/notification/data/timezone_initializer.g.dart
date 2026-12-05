// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'timezone_initializer.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 🕒 [TimezoneInitializer] を提供するプロバイダー

@ProviderFor(timezoneInitializer)
final timezoneInitializerProvider = TimezoneInitializerProvider._();

/// 🕒 [TimezoneInitializer] を提供するプロバイダー

final class TimezoneInitializerProvider
    extends
        $FunctionalProvider<
          TimezoneInitializer,
          TimezoneInitializer,
          TimezoneInitializer
        >
    with $Provider<TimezoneInitializer> {
  /// 🕒 [TimezoneInitializer] を提供するプロバイダー
  TimezoneInitializerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'timezoneInitializerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$timezoneInitializerHash();

  @$internal
  @override
  $ProviderElement<TimezoneInitializer> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  TimezoneInitializer create(Ref ref) {
    return timezoneInitializer(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(TimezoneInitializer value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<TimezoneInitializer>(value),
    );
  }
}

String _$timezoneInitializerHash() =>
    r'8f3c90b6b70eff4e14bc4ea43100801bc06a292f';
