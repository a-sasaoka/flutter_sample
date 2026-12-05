import 'dart:async';

import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/features/dev_tools/presentation/push_notification_demo_screen.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Widget buildTestWidget({
    required NotificationNotifier notifier,
    DateTime Function()? clock,
  }) {
    return ProviderScope(
      overrides: [
        notificationProvider.overrideWith(() => notifier),
        if (clock != null) clockProvider.overrideWithValue(clock),
      ],
      child: const MaterialApp(
        localizationsDelegates: [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: AppLocalizations.supportedLocales,
        locale: Locale('ja'),
        home: PushNotificationDemoScreen(),
      ),
    );
  }

  group('PushNotificationDemoScreen', () {
    test('PushNotificationDemoScreen can be instantiated', () {
      // カバレッジ計測でコンストラクタのコードを確実に実行させてカバーするため、あえて非constでインスタンス化します。
      // ignore: prefer_const_constructors, testing non-const constructor for coverage
      final screen = PushNotificationDemoScreen();
      check(screen).isA<PushNotificationDemoScreen>();
    });

    testWidgets('ローディング状態のときに CircularProgressIndicator が表示されること', (
      tester,
    ) async {
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.loading(),
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));

      check(find.byType(CircularProgressIndicator).evaluate().length).equals(1);
    });

    testWidgets('エラー状態のときにエラーメッセージが表示されること', (tester) async {
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.error(message: 'テストエラーが発生しました'),
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));

      check(find.text('テストエラーが発生しました').evaluate().length).equals(1);
    });

    testWidgets('トークン未取得・権限未設定のときの表示確認', (tester) async {
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(
          authorizationStatus: AuthorizationStatus.notDetermined,
        ),
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));

      check(find.text('トークン未取得（実機またはシミュレータ環境）').evaluate().length).equals(1);

      check(find.textContaining('未設定').evaluate().length).equals(1);
    });

    testWidgets('FCMトークン取得済み・コピーボタンタップで SnackBar が表示されること', (tester) async {
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(
          fcmToken: 'test_fcm_token_12345',
          authorizationStatus: AuthorizationStatus.authorized,
        ),
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));

      check(find.text('test_fcm_token_12345').evaluate().length).equals(1);
      check(find.textContaining('許可').evaluate().length).equals(1);

      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (
            methodCall,
          ) async {
            return null;
          });

      // コピーボタンをタップ
      await tester.tap(find.byIcon(Icons.copy_rounded));
      await tester.pump();
      await tester.pumpAndSettle();

      check(find.textContaining('クリップボードにコピーしました').evaluate().length).equals(1);
    });

    testWidgets('権限リクエストボタンタップで requestPermission が呼ばれること', (tester) async {
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(
          authorizationStatus: AuthorizationStatus.denied,
        ),
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));

      check(find.textContaining('拒否').evaluate().length).equals(1);

      await tester.tap(find.text('通知権限をリクエスト'));
      await tester.pump();

      check(spyNotifier.requestPermissionCallCount).equals(1);
    });

    testWidgets('各テスト通知ボタンタップで sendTestNotification が呼ばれること', (tester) async {
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(
          authorizationStatus: AuthorizationStatus.provisional,
        ),
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));

      check(find.textContaining('仮許可').evaluate().length).equals(1);

      // 1. チャットテスト通知ボタンまでスクロールしてタップ
      final chatTile = find.text('AIチャット通知テスト');
      await tester.dragUntilVisible(
        chatTile,
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();

      final sendButtons = find.byIcon(Icons.send);
      await tester.tap(sendButtons.at(0));
      await tester.pump();

      check(spyNotifier.sentTestNotifications.length).equals(1);
      check(spyNotifier.sentTestNotifications.first.path).equals('/chat');

      // 2. メモテスト通知ボタンまでスクロールしてタップ
      final memoTile = find.text('メモ詳細通知テスト');
      await tester.dragUntilVisible(
        memoTile,
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();

      await tester.tap(sendButtons.at(1));
      await tester.pump();

      check(spyNotifier.sentTestNotifications.length).equals(2);
      check(spyNotifier.sentTestNotifications[1].path).equals('/memos');

      // 3. プロフィールテスト通知ボタンまでスクロールしてタップ
      final profileTile = find.text('プロフィール通知テスト');
      await tester.dragUntilVisible(
        profileTile,
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();

      await tester.tap(sendButtons.at(2));
      await tester.pump();

      check(spyNotifier.sentTestNotifications.length).equals(3);
      check(spyNotifier.sentTestNotifications[2].path)
          .equals('/settings/profile');
    });

    testWidgets('lastReceivedPayload が存在する場合にカードが表示されること', (tester) async {
      const payload = NotificationPayload(
        path: '/chat',
        title: 'Latest Title',
        body: 'Latest Body',
      );

      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(lastReceivedPayload: payload),
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));

      final payloadLabel = find.text('最後に検知した通知ペイロード');
      await tester.dragUntilVisible(
        payloadLabel,
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();

      check(payloadLabel.evaluate().length).equals(1);
      check(find.textContaining('/chat').evaluate().length).equals(1);
    });

    testWidgets(
      '10秒後スケジュール通知テストボタンタップで scheduleTestNotification と予約再取得が呼ばれること',
      (tester) async {
        final fixedNow = DateTime(2026, 6, 15, 10);
        final spyNotifier = _SpyNotificationNotifier(
          const NotificationState.data(),
        );

        await tester.pumpWidget(
          buildTestWidget(notifier: spyNotifier, clock: () => fixedNow),
        );
        await tester.pumpAndSettle();

        final scheduleTile = find.text('10秒後スケジュール通知テスト');
        await tester.dragUntilVisible(
          scheduleTile,
          find.byType(ListView),
          const Offset(0, -100),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byIcon(Icons.alarm_add_rounded));
        await tester.pumpAndSettle();

        check(spyNotifier.scheduledNotifications.length).equals(1);
        check(spyNotifier.scheduledNotifications.first.payload.path)
            .equals('/memos');
        check(spyNotifier.scheduledNotifications.first.scheduledAt)
            .equals(DateTime(2026, 6, 15, 10, 0, 10));
        check(find.text('10秒後の通知を予約しました').evaluate().length).equals(1);
        // 初回表示1回 + 予約後リフレッシュ1回 = 2回以上
        check(spyNotifier.getPendingCallCount >= 2).isTrue();
      },
    );

    testWidgets('10秒後スケジュール通知の予約が false の場合は完了スナックバーが出ないこと', (tester) async {
      final fixedNow = DateTime(2026, 6, 15, 10);
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(),
        scheduleResult: false,
      );

      await tester.pumpWidget(
        buildTestWidget(notifier: spyNotifier, clock: () => fixedNow),
      );
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byIcon(Icons.alarm_add_rounded),
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.alarm_add_rounded));
      await tester.pumpAndSettle();

      check(spyNotifier.scheduledNotifications.length).equals(1);
      check(find.text('10秒後の通知を予約しました').evaluate().length).equals(0);
    });

    testWidgets('予約済み通知一覧の表示・ローディング・更新・個別キャンセル・空表示が動作すること', (tester) async {
      final completer = Completer<List<PendingNotificationRequest>>();
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(),
        pendingNotificationsCompleter: completer,
        pendingNotifications: const [
          PendingNotificationRequest(10, 'リマインダーA', '本文あり', '/memos?memoId=10'),
          PendingNotificationRequest(11, null, '', '/memos'),
        ],
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));
      await tester.pump();

      final pendingTitle = find.text('予約済み通知一覧');
      await tester.dragUntilVisible(
        pendingTitle,
        find.byType(ListView),
        const Offset(0, -100),
      );
      // 読み込み中は ProgressIndicator が表示されること
      check(find.byType(CircularProgressIndicator).evaluate()).isNotEmpty();

      // 一覧取得を完了させる
      completer.complete(spyNotifier.pendingNotifications);
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.text('リマインダーA'),
        find.byType(ListView),
        const Offset(0, -100),
      );
      check(find.text('リマインダーA').evaluate().length).equals(1);
      check(find.text('通知ID: 10 • 本文あり').evaluate().length).equals(1);
      check(find.text('お知らせ').evaluate().length).equals(1);
      check(find.text('通知ID: 11').evaluate().length).equals(1);

      // 更新ボタンで再取得
      final beforeRefreshCount = spyNotifier.getPendingCallCount;
      await tester.dragUntilVisible(
        find.byIcon(Icons.refresh_rounded),
        find.byType(ListView),
        const Offset(0, 100),
      );
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pumpAndSettle();
      check(spyNotifier.getPendingCallCount).equals(beforeRefreshCount + 1);

      // 最初の予約通知をキャンセル
      await tester.dragUntilVisible(
        find.byIcon(Icons.cancel_outlined).first,
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.tap(find.byIcon(Icons.cancel_outlined).first);
      await tester.pumpAndSettle();

      check(spyNotifier.cancelledIds).deepEquals([10]);
      check(find.text('予約通知をキャンセルしました').evaluate().length).equals(1);
      check(find.text('リマインダーA').evaluate().length).equals(0);
    });

    testWidgets('予約済み通知が空の場合は空状態メッセージが表示されること', (tester) async {
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(),
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));
      await tester.pumpAndSettle();

      final emptyText = find.text('予約済みの通知はありません');
      await tester.dragUntilVisible(
        emptyText,
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.pumpAndSettle();

      check(emptyText.evaluate().length).equals(1);
    });

    testWidgets('予約一覧の取得失敗時は既存一覧を保持しつつエラーメッセージを表示すること', (tester) async {
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(),
        pendingNotifications: const [
          PendingNotificationRequest(10, '残存予約', '内容あり', null),
        ],
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));
      await tester.pumpAndSettle();

      // 初回取得成功後、一覧再取得だけ失敗させる
      spyNotifier.throwOnGetPending = true;
      await tester.dragUntilVisible(
        find.byIcon(Icons.refresh_rounded),
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pumpAndSettle();

      check(
        find.text('エラーが発生しました。アプリの再起動や、時間をおいての実行をお試しください。').evaluate().length,
      ).equals(1);
      check(find.text('残存予約').evaluate().length).equals(1);
      check(find.text('予約済みの通知はありません').evaluate().length).equals(0);
    });

    testWidgets('予約キャンセル失敗時は失敗SnackBarを表示し、一覧から削除せず再試行できること', (tester) async {
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(),
        cancelResult: false,
        pendingNotifications: const [
          PendingNotificationRequest(10, 'キャンセル失敗テスト', '本文', null),
        ],
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byIcon(Icons.cancel_outlined),
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.ensureVisible(find.byIcon(Icons.cancel_outlined).first);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.cancel_outlined).first);
      await tester.pumpAndSettle();

      check(find.text('予約通知をキャンセルしました').evaluate().length).equals(0);
      check(
        find.text('エラーが発生しました。アプリの再起動や、時間をおいての実行をお試しください。').evaluate().length,
      ).equals(1);
      check(find.text('キャンセル失敗テスト').evaluate().length).equals(1);
    });

    testWidgets('一覧再取得が逆順で完了しても古い応答で最新一覧を上書きせず、破棄後の更新も無視すること', (tester) async {
      final firstCompleter = Completer<List<PendingNotificationRequest>>();
      final secondCompleter = Completer<List<PendingNotificationRequest>>();
      final spyNotifier = _SpyNotificationNotifier(
        const NotificationState.data(),
        pendingCompleterQueue: [firstCompleter, secondCompleter],
      );

      await tester.pumpWidget(buildTestWidget(notifier: spyNotifier));
      await tester.pump();

      // 1回目の取得待機中に、10秒後予約ボタン経由で2回目の refreshPendingNotifications を開始する
      await tester.dragUntilVisible(
        find.byIcon(Icons.alarm_add_rounded),
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.ensureVisible(find.byIcon(Icons.alarm_add_rounded));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.alarm_add_rounded));
      await tester.pump();
      await tester.pump();

      // 2回目（最新）が先に完了
      secondCompleter.complete(const [
        PendingNotificationRequest(20, '最新予約', null, null),
      ]);
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('最新予約'),
        find.byType(ListView),
        const Offset(0, -100),
      );
      await tester.ensureVisible(find.text('最新予約'));
      await tester.pumpAndSettle();
      check(find.text('最新予約').evaluate().length).equals(1);

      // 1回目（古い応答）が遅れて完了しても上書きされないこと
      firstCompleter.complete(const [
        PendingNotificationRequest(10, '古い予約', null, null),
      ]);
      await tester.pumpAndSettle();
      check(find.text('最新予約').evaluate().length).equals(1);
      check(find.text('古い予約').evaluate().length).equals(0);

      // 予約処理中に画面を閉じても、戻り後の refreshPendingNotifications 入口ガードで安全に終了すること
      final scheduleCompleter = Completer<bool>();
      spyNotifier.scheduleCompleter = scheduleCompleter;
      await tester.dragUntilVisible(
        find.byIcon(Icons.alarm_add_rounded),
        find.byType(ListView),
        const Offset(0, 100),
      );
      await tester.ensureVisible(find.byIcon(Icons.alarm_add_rounded));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.alarm_add_rounded));
      await tester.pump();
      await tester.pumpWidget(const SizedBox.shrink());
      scheduleCompleter.complete(true);
      await tester.pumpAndSettle();
    });
  });
}

class _SpyNotificationNotifier extends NotificationNotifier {
  new(
    this._initialState, {
    this.scheduleResult = true,
    this.cancelResult = true,
    List<PendingNotificationRequest>? pendingNotifications,
    this.pendingNotificationsCompleter,
    List<Completer<List<PendingNotificationRequest>>>? pendingCompleterQueue,
  }) : pendingNotifications = List<PendingNotificationRequest>.from(
         pendingNotifications ?? const [],
       ),
       pendingCompleterQueue =
           List<Completer<List<PendingNotificationRequest>>>.from(
             pendingCompleterQueue ?? const [],
           );

  final NotificationState _initialState;
  final bool scheduleResult;
  final bool cancelResult;
  List<PendingNotificationRequest> pendingNotifications;
  final Completer<List<PendingNotificationRequest>>?
  pendingNotificationsCompleter;
  List<Completer<List<PendingNotificationRequest>>> pendingCompleterQueue;
  Completer<bool>? scheduleCompleter;
  bool throwOnGetPending = false;
  bool _usedInitialCompleter = false;
  int requestPermissionCallCount = 0;
  int getPendingCallCount = 0;
  List<NotificationPayload> sentTestNotifications = const [];
  List<({NotificationPayload payload, DateTime scheduledAt, int id})>
  scheduledNotifications = const [];
  List<int> cancelledIds = const [];

  @override
  NotificationState build() => _initialState;

  @override
  Future<void> requestPermission() async {
    requestPermissionCallCount++;
  }

  @override
  Future<void> sendTestNotification(NotificationPayload payload) async {
    sentTestNotifications = [...sentTestNotifications, payload];
  }

  @override
  Future<bool> scheduleTestNotification(
    NotificationPayload payload, {
    required DateTime scheduledAt,
    int id = 1,
  }) async {
    final pendingSchedule = scheduleCompleter;
    if (pendingSchedule != null) {
      scheduleCompleter = null;
      return await pendingSchedule.future;
    }
    scheduledNotifications = [
      ...scheduledNotifications,
      (payload: payload, scheduledAt: scheduledAt, id: id),
    ];
    return scheduleResult;
  }

  @override
  Future<bool> cancelNotification(int id) async {
    cancelledIds = [...cancelledIds, id];
    if (!cancelResult) {
      return false;
    }
    pendingNotifications = [
      for (final request in pendingNotifications)
        if (request.id != id) request,
    ];
    return true;
  }

  @override
  Future<List<PendingNotificationRequest>> getPendingNotifications() async {
    getPendingCallCount++;
    if (throwOnGetPending) {
      throw Exception('Fetch pending error');
    }
    if (pendingCompleterQueue.isNotEmpty) {
      final nextCompleter = pendingCompleterQueue.first;
      pendingCompleterQueue = pendingCompleterQueue.sublist(1);
      return await nextCompleter.future;
    }
    final completer = pendingNotificationsCompleter;
    if (completer != null && !_usedInitialCompleter) {
      _usedInitialCompleter = true;
      return await completer.future;
    }
    return List<PendingNotificationRequest>.from(pendingNotifications);
  }
}
