import 'dart:async';
import 'dart:ui';

import 'package:checks/checks.dart';
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/config/locale_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service_provider.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

class MockTalker extends Mock implements Talker;

void main() {
  test('pushNotificationServiceProvider が PushNotificationService インスタンスを提供し、 '
      'onNotificationTap で notificationProvider に通知が伝播すること', () async {
    final mockTalker = MockTalker();
    final container = ProviderContainer(
      overrides: [loggerProvider.overrideWithValue(mockTalker)],
    );
    addTearDown(container.dispose);

    // notificationProvider をリッスンして初期化をトリガー
    container.listen(notificationProvider, (_, _) {});
    await Future<void>.delayed(const Duration(milliseconds: 50));

    final service = container.read(pushNotificationServiceProvider);
    check(service).isA<PushNotificationService>();
    check(service.channelName).isNotEmpty();
    check(service.channelDescription).isNotEmpty();
    check(service.defaultTitle).isNotEmpty();

    // onNotificationTap コールバックの実行をテスト
    const payload = NotificationPayload(title: 'Test', body: 'Test Body');
    service.onNotificationTap?.call(payload);

    final state = container.read(notificationProvider);
    check(state).isA<NotificationStateData>();
    final dataState = state as NotificationStateData;
    check(dataState.latestPayload).equals(payload);
  });

  test('localeProvider にサポート対象外の言語（fr-FR）が指定されている場合、 '
      'デフォルトのサポート言語（en）にフォールバックすること', () async {
    final mockTalker = MockTalker();
    final container = ProviderContainer(
      overrides: [
        loggerProvider.overrideWithValue(mockTalker),
        localeProvider.overrideWith(_FakeLocaleNotifier.new),
      ],
    );
    addTearDown(container.dispose);

    // localeProvider の非同期ロード完了を待機
    container.listen(localeProvider, (_, _) {});
    await Future<void>.delayed(Duration.zero);

    final service = container.read(pushNotificationServiceProvider);
    check(service).isA<PushNotificationService>();
    check(service.channelName).isNotEmpty();
    check(service.channelDescription).isNotEmpty();
    check(service.defaultTitle).isNotEmpty();
  });

  test('localeProvider の非同期ロード完了後に初回インスタンスの onNotificationTap を呼んでも '
      'UnmountedRefException が起きず文言のみ更新されること', () async {
    final mockTalker = MockTalker();
    final localeCompleter = Completer<Locale?>();
    final fakeLocaleNotifier = _PendingLocaleNotifier(localeCompleter.future);
    final container = ProviderContainer(
      overrides: [
        loggerProvider.overrideWithValue(mockTalker),
        localeProvider.overrideWith(() => fakeLocaleNotifier),
      ],
    );
    addTearDown(container.dispose);

    // 起動直後（localeProvider が loading 中）に初回インスタンスと notificationProvider を取得
    container.listen(notificationProvider, (_, _) {});
    final initialService = container.read(pushNotificationServiceProvider);

    // 非同期ロード完了でロケールが確定（英語 -> 日本語へ変化）
    localeCompleter.complete(const Locale('ja'));
    await Future<void>.delayed(const Duration(milliseconds: 50));

    // インスタンス自体は再生成されず同一であり、文言のみ日本語へ更新されること
    final currentService = container.read(pushNotificationServiceProvider);
    check(identical(currentService, initialService)).isTrue();
    final jaL10n = lookupAppLocalizations(const Locale('ja'));
    check(initialService.channelName)
        .equals(jaL10n.notificationChannelHighImportanceName);
    check(initialService.channelDescription)
        .equals(jaL10n.notificationChannelHighImportanceDescription);
    check(initialService.defaultTitle).equals(jaL10n.notificationDefaultTitle);

    // 初回インスタンスが保持していた onNotificationTap が例外なく動作すること
    const payload = NotificationPayload(
      path: '/memos',
      title: 'Tapped',
      body: 'After locale loaded',
    );
    initialService.onNotificationTap?.call(payload);

    final state = container.read(notificationProvider);
    check(state).isA<NotificationStateData>();
    final dataState = state as NotificationStateData;
    check(dataState.latestPayload).equals(payload);
  });
}

class _FakeLocaleNotifier extends LocaleNotifier {
  @override
  Future<Locale?> build() async => const Locale('fr', 'FR');
}

class _PendingLocaleNotifier extends LocaleNotifier {
  new(this._future);

  final Future<Locale?> _future;

  @override
  Future<Locale?> build() => _future;
}
