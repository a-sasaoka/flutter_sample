import 'dart:ui';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/config/locale_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/data/push_notification_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'push_notification_service_provider.g.dart';

// coverage:ignore-start
/// [FlutterLocalNotificationsPlugin] を提供するプロバイダー
@Riverpod(keepAlive: true)
FlutterLocalNotificationsPlugin flutterLocalNotificationsPlugin(Ref ref) {
  return FlutterLocalNotificationsPlugin();
}
// coverage:ignore-end

AppLocalizations _resolveAppLocalizations(Locale? preferredLocale) {
  final targetLocale = preferredLocale ?? PlatformDispatcher.instance.locale;
  final matchedLocale = AppLocalizations.supportedLocales.firstWhere(
    (supported) => supported.languageCode == targetLocale.languageCode,
    orElse: () => AppLocalizations.supportedLocales.first,
  );
  return lookupAppLocalizations(matchedLocale);
}

/// 🔔 [PushNotificationService] を提供するプロバイダー
@Riverpod(keepAlive: true)
PushNotificationService pushNotificationService(Ref ref) {
  final talker = ref.watch(loggerProvider);
  final container = ref.container;

  // 1. 初期ロケール（未設定・読み込み中の場合は端末のロケール）から多言語テキストを解決
  //    ※ ref.watch(localeProvider) を使うと非同期ロード完了時や言語変更時にサービスが
  //       再生成されて古い Ref が破棄され、ネイティブ登録済みタップコールバック内で
  //       UnmountedRefException が起きるため、初回は read + 変化は listen で反映する
  final initialL10n = _resolveAppLocalizations(ref.read(localeProvider).value);

  // 2. Firebase 初期化状態を安全に判定
  // coverage:ignore-start
  final messaging = Firebase.apps.isNotEmpty
      ? FirebaseMessaging.instance
      : null;
  // coverage:ignore-end

  // 3. 多言語化されたテキストと通知タップハンドラを注入してサービスを生成
  //    MethodChannel 等のコールバックが長寿命になるため ref ではなく container 経由で参照する
  final service = PushNotificationService(
    talker: talker,
    messaging: messaging,
    localNotifications: ref.watch(flutterLocalNotificationsPluginProvider),
    channelName: initialL10n.notificationChannelHighImportanceName,
    channelDescription:
        initialL10n.notificationChannelHighImportanceDescription,
    defaultTitle: initialL10n.notificationDefaultTitle,
    clock: ref.watch(clockProvider),
    onNotificationTap: (payload) {
      container
          .read(notificationProvider.notifier)
          .handleNotificationTap(payload);
    },
  );

  // 4. 非同期ロード完了時や言語設定変更時はインスタンスを作り直さず文言のみ更新する
  ref.listen(localeProvider, (_, next) {
    final l10n = _resolveAppLocalizations(next.value);
    service.updateLocalization(
      channelName: l10n.notificationChannelHighImportanceName,
      channelDescription: l10n.notificationChannelHighImportanceDescription,
      defaultTitle: l10n.notificationDefaultTitle,
    );
  });

  return service;
}
