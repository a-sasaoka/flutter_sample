// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notification_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 🔔 サインアウト・アカウント切替時の通知一括消去完了を通知するエポック管理

@ProviderFor(NotificationCleanupEpoch)
final notificationCleanupEpochProvider = NotificationCleanupEpochProvider._();

/// 🔔 サインアウト・アカウント切替時の通知一括消去完了を通知するエポック管理
final class NotificationCleanupEpochProvider
    extends $NotifierProvider<NotificationCleanupEpoch, int> {
  /// 🔔 サインアウト・アカウント切替時の通知一括消去完了を通知するエポック管理
  NotificationCleanupEpochProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationCleanupEpochProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationCleanupEpochHash();

  @$internal
  @override
  NotificationCleanupEpoch create() => NotificationCleanupEpoch();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$notificationCleanupEpochHash() =>
    r'5d8dd3f1942848cd4f5abde7bb93f2f4b89a6963';

/// 🔔 サインアウト・アカウント切替時の通知一括消去完了を通知するエポック管理

abstract class _$NotificationCleanupEpoch extends $Notifier<int> {
  int build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<int, int>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<int, int>,
              int,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

/// 🔔 通知クリーンアップ・リマインダー再同期失敗時のリトライ待機時間

@ProviderFor(notificationRetryDelay)
final notificationRetryDelayProvider = NotificationRetryDelayProvider._();

/// 🔔 通知クリーンアップ・リマインダー再同期失敗時のリトライ待機時間

final class NotificationRetryDelayProvider
    extends $FunctionalProvider<Duration, Duration, Duration>
    with $Provider<Duration> {
  /// 🔔 通知クリーンアップ・リマインダー再同期失敗時のリトライ待機時間
  NotificationRetryDelayProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationRetryDelayProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationRetryDelayHash();

  @$internal
  @override
  $ProviderElement<Duration> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  Duration create(Ref ref) {
    return notificationRetryDelay(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(Duration value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<Duration>(value),
    );
  }
}

String _$notificationRetryDelayHash() =>
    r'e044f684cd3a84a0a03778c6c17ba6f3d527a187';

/// 🔔 通知の状態とアクションを管理する Notifier

@ProviderFor(NotificationNotifier)
final notificationProvider = NotificationNotifierProvider._();

/// 🔔 通知の状態とアクションを管理する Notifier
final class NotificationNotifierProvider
    extends $NotifierProvider<NotificationNotifier, NotificationState> {
  /// 🔔 通知の状態とアクションを管理する Notifier
  NotificationNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'notificationProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$notificationNotifierHash();

  @$internal
  @override
  NotificationNotifier create() => NotificationNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NotificationState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NotificationState>(value),
    );
  }
}

String _$notificationNotifierHash() =>
    r'90be0b2820ebe8a239a19d2406bc6cb337e346f2';

/// 🔔 通知の状態とアクションを管理する Notifier

abstract class _$NotificationNotifier extends $Notifier<NotificationState> {
  NotificationState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NotificationState, NotificationState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NotificationState, NotificationState>,
              NotificationState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
