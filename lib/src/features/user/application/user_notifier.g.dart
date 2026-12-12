// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// UserNotifier

@ProviderFor(UserNotifier)
final userProvider = UserNotifierProvider._();

/// UserNotifier
final class UserNotifierProvider
    extends $AsyncNotifierProvider<UserNotifier, UserPaginationState> {
  /// UserNotifier
  UserNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userNotifierHash();

  @$internal
  @override
  UserNotifier create() => UserNotifier();
}

String _$userNotifierHash() => r'2bee8b787b1a8634714b7669059f4780b6f3ed78';

/// UserNotifier

abstract class _$UserNotifier extends $AsyncNotifier<UserPaginationState> {
  FutureOr<UserPaginationState> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<AsyncValue<UserPaginationState>, UserPaginationState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<UserPaginationState>, UserPaginationState>,
              AsyncValue<UserPaginationState>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
