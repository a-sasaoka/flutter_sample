// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_search_query.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// ユーザー検索クエリ（キーワード）を管理するプロバイダー

@ProviderFor(UserSearchQuery)
final userSearchQueryProvider = UserSearchQueryProvider._();

/// ユーザー検索クエリ（キーワード）を管理するプロバイダー
final class UserSearchQueryProvider
    extends $NotifierProvider<UserSearchQuery, String> {
  /// ユーザー検索クエリ（キーワード）を管理するプロバイダー
  UserSearchQueryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'userSearchQueryProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$userSearchQueryHash();

  @$internal
  @override
  UserSearchQuery create() => UserSearchQuery();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String>(value),
    );
  }
}

String _$userSearchQueryHash() => r'52d6c1c2e880cea3d68105452150a0eac7679d72';

/// ユーザー検索クエリ（キーワード）を管理するプロバイダー

abstract class _$UserSearchQuery extends $Notifier<String> {
  String build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String, String>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String, String>,
              String,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 検索クエリによって絞り込まれたユーザー一覧を提供するプロバイダー

@ProviderFor(filteredUsers)
final filteredUsersProvider = FilteredUsersProvider._();

/// 検索クエリによって絞り込まれたユーザー一覧を提供するプロバイダー

final class FilteredUsersProvider
    extends
        $FunctionalProvider<
          AsyncValue<UserPaginationState>,
          AsyncValue<UserPaginationState>,
          AsyncValue<UserPaginationState>
        >
    with $Provider<AsyncValue<UserPaginationState>> {
  /// 検索クエリによって絞り込まれたユーザー一覧を提供するプロバイダー
  FilteredUsersProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'filteredUsersProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$filteredUsersHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<UserPaginationState>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<UserPaginationState> create(Ref ref) {
    return filteredUsers(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<UserPaginationState> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<UserPaginationState>>(
        value,
      ),
    );
  }
}

String _$filteredUsersHash() => r'bd4c6e146e2d6727d0959c49a54b1a572f8346f4';
