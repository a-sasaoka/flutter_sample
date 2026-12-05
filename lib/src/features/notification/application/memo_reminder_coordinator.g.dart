// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'memo_reminder_coordinator.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 🔔 ログイン中ユーザーのメモ（未来の reminderAt）と OS 側の予約ローカル通知を同期するコーディネーター

@ProviderFor(MemoReminderCoordinator)
final memoReminderCoordinatorProvider = MemoReminderCoordinatorProvider._();

/// 🔔 ログイン中ユーザーのメモ（未来の reminderAt）と OS 側の予約ローカル通知を同期するコーディネーター
final class MemoReminderCoordinatorProvider
    extends $NotifierProvider<MemoReminderCoordinator, void> {
  /// 🔔 ログイン中ユーザーのメモ（未来の reminderAt）と OS 側の予約ローカル通知を同期するコーディネーター
  MemoReminderCoordinatorProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'memoReminderCoordinatorProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$memoReminderCoordinatorHash();

  @$internal
  @override
  MemoReminderCoordinator create() => MemoReminderCoordinator();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$memoReminderCoordinatorHash() =>
    r'6f626e2e623e69874d10bb9f876a2573ea9afc25';

/// 🔔 ログイン中ユーザーのメモ（未来の reminderAt）と OS 側の予約ローカル通知を同期するコーディネーター

abstract class _$MemoReminderCoordinator extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<void, void>,
              void,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
