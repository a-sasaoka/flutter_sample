import 'dart:async';
import 'dart:ui';

import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/app/actions/app_action_overrides.dart';
import 'package:flutter_sample/src/app/actions/document_scanner_overrides.dart';
import 'package:flutter_sample/src/core/analytics/analytics_event.dart';
import 'package:flutter_sample/src/core/analytics/analytics_service.dart';
import 'package:flutter_sample/src/core/config/app_config_provider.dart';
import 'package:flutter_sample/src/core/config/app_env.dart';
import 'package:flutter_sample/src/core/config/env_config.dart';
import 'package:flutter_sample/src/core/config/firebase_options.dart';
import 'package:flutter_sample/src/core/config/flavor_provider.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/core/utils/package_info_provider.dart';
import 'package:flutter_sample/src/core/utils/scaffold_messenger_key.dart';
import 'package:flutter_sample/src/core/widgets/offline_banner.dart';
import 'package:flutter_sample/src/features/app_lock/data/app_lock_overrides.dart';
import 'package:flutter_sample/src/features/app_lock/presentation/app_lock_wrapper.dart';
import 'package:flutter_sample/src/features/auth/data/auth_overrides.dart';
import 'package:flutter_sample/src/features/home_widget/application/home_widget_sync_coordinator.dart';
import 'package:flutter_sample/src/features/notification/application/memo_reminder_coordinator.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/data/firebase_messaging_background_handler.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart' show Override;
import 'package:talker_flutter/talker_flutter.dart';
import 'package:talker_riverpod_logger/talker_riverpod_logger.dart';

/// 各 Flavor のエントリポイントから呼び出される共通の初期化・起動関数。
Future<void> mainCommon(
  Flavor flavor, {
  List<Override> additionalOverrides = const [],
}) async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting();

  // 1. Flavorの設定
  final isProd = flavor == Flavor.prod;

  // 2. アプリのパッケージ情報を取得
  final packageInfo = await PackageInfo.fromPlatform();

  // 3. Firebaseの初期化（DefaultFirebaseOptionsは環境別の内容を読み込む）
  await Firebase.initializeApp(options: firebaseOptionsWithFlavor(flavor));

  // 🔔 バックグラウンドメッセージハンドラを登録（アプリ起動前の最速タイミングで1度だけ実行）
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // 4. デバッグ用のトークン（秘匿情報のため Envied から取得を維持）
  final myDebugToken = AppEnv.debugToken;

  // 5. App Checkの有効化（デバッグモード）
  await FirebaseAppCheck.instance.activate(
    // Androidのエミュレータ/実機用のデバッグプロバイダ
    providerAndroid: AndroidDebugProvider(debugToken: myDebugToken),
    // iOSのシミュレータ/実機用のデバッグプロバイダ
    providerApple: AppleDebugProvider(debugToken: myDebugToken),
  );

  // 6. コンテナ生成の前に Talker を初期化
  final talker = TalkerFlutter.init(
    settings: TalkerSettings(useConsoleLogs: !isProd, useHistory: !isProd),
    observer: CustomTalkerObserver(
      enableCrashlytics: flavor == Flavor.prod || flavor == Flavor.stg,
      recordError: (error, stack, {required fatal}) async {
        // CustomTalkerObserver 側で指定された fatal フラグ をそのまま渡す
        await FirebaseCrashlytics.instance.recordError(
          error,
          stack,
          fatal: fatal,
        );
      },
    ),
  );

  // 7. ProviderContainer の設定
  final container = ProviderContainer(
    overrides: [
      // プロバイダーにFlavorを設定
      flavorProvider.overrideWithValue(flavor),

      // プロバイダーにPackageInfoを設定
      packageInfoProvider.overrideWithValue(packageInfo),

      // 動的切り替えを含む共通の認証オーバーライド設定を追加
      ...getAuthOverrides().cast(),

      // アプリロックの一時停止ハンドラーを含むオーバーライド設定を追加
      ...getAppLockOverrides().cast(),

      // アプリ機能ディスパッチャーのオーバーライド設定を追加
      ...getAppActionOverrides().cast(),

      // AI書類スキャナーサービスのオーバーライド設定を追加
      ...getDocumentScannerOverrides().cast(),

      // プロバイダーにTalkerを設定
      loggerProvider.overrideWithValue(talker),

      // 外部から追加されたオーバーライドを適用
      ...additionalOverrides,
    ],
    observers: [
      // ObserverにもTalkerを設定
      TalkerRiverpodObserver(talker: talker),
    ],
  );

  // 8. Flutterフレームワークのエラーハンドリング
  FlutterError.onError = (details) {
    talker.error('Flutter Error', details.exception, details.stack);
    unawaited(FirebaseCrashlytics.instance.recordFlutterFatalError(details));
  };

  // 9. Dartの未処理例外ハンドリング
  PlatformDispatcher.instance.onError = (error, stack) {
    talker.error('Uncaught Exception', error, stack);
    unawaited(
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true),
    );
    return true;
  };

  // 10. コンテナから設定を読み込んで起動ログを出力
  final config = container.read(envConfigProvider);
  talker.info(
    '🚀 App Started [${flavor.name}]\n${config.getDebugReport(packageInfo)}',
  );

  // 11. アナリティクスを送信
  final analytics = container.read(analyticsServiceProvider);
  await analytics.logEvent(
    event: AnalyticsEvent.appStarted,
    parameters: {'env': flavor.name},
  );

  // 12. Push通知基盤、メモリマインダー同期、およびホーム画面ウィジェット自動同期の初期化（バックグラウンドで開始）
  container
    ..read(notificationProvider)
    ..read(memoReminderCoordinatorProvider)
    ..read(homeWidgetSyncCoordinatorProvider);

  // 13. コンテナは破棄 (dispose) せず、そのままアプリに渡して起動
  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}

/// アプリ本体のウィジェット
class MyApp extends ConsumerWidget {
  /// コンストラクタ
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // アプリ全体の設定をまとめて取得
    final configAsync = ref.watch(appConfigProvider);

    return switch (configAsync) {
      AsyncData(
        value: (
          :final locale,
          :final themeMode,
          :final lightTheme,
          :final darkTheme,
          :final router,
          :final textScaler,
        ),
      ) =>
        MaterialApp.router(
          scaffoldMessengerKey: scaffoldMessengerKey,
          locale: locale,
          localizationsDelegates: appLocalizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          title: '', // タイトルは _AppTitleWrapper 内で設定するため空文字
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeMode,
          routerConfig: router,
          debugShowCheckedModeBanner: false,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: textScaler),
            child: AppLockWrapper(
              child: _AppTitleWrapper(
                child: Stack(
                  children: [
                    ?child,
                    const Positioned(
                      top: 0,
                      left: 0,
                      right: 0,
                      child: OfflineBanner(),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      AsyncError(:final error) => Directionality(
        // MaterialAppやMaterialApp.routerを使わない
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: Colors.white,
          child: Center(
            child: Text(
              'Fatal Error / A fatal error has occurred.\n$error',
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.black, fontSize: 14),
            ),
          ),
        ),
      ),
      _ => const Directionality(
        // MaterialAppやMaterialApp.routerを使わない
        textDirection: TextDirection.ltr,
        child: ColoredBox(
          color: Colors.white,
          child: Center(child: CircularProgressIndicator()),
        ),
      ),
    };
  }
}

/// アプリのタイトルや共通設定をラップするウィジェット
class _AppTitleWrapper extends StatelessWidget {
  const new({required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (l10n == null || child == null) {
      return child ?? const SizedBox.shrink();
    }

    return Title(
      title: l10n.appTitle,
      color: Theme.of(context).colorScheme.surface,
      child: child!,
    );
  }
}
