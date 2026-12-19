// ignore_for_file: prefer_const_constructors, document_ignores
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:drift/drift.dart' hide Column;
import 'package:drift/native.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/services.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_sample/l10n/app_localizations.dart';
import 'package:flutter_sample/src/app/database/app_database.dart';
import 'package:flutter_sample/src/core/database/database_provider.dart';
import 'package:flutter_sample/src/core/services/app_lock_state_provider.dart';
import 'package:flutter_sample/src/core/services/document_scanner_service.dart';
import 'package:flutter_sample/src/core/services/image_picker_service.dart';
import 'package:flutter_sample/src/core/utils/connectivity_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/core/widgets/app_lottie_widget.dart';
import 'package:flutter_sample/src/core/widgets/empty_state_widget.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/memos/application/memo_notifier.dart';
import 'package:flutter_sample/src/features/memos/data/memo_remote_service.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/memos/presentation/memo_list_shimmer.dart';
import 'package:flutter_sample/src/features/memos/presentation/memo_screen.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/ai_document_scan_section.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_calendar_view.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_card.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_form_bottom_sheet.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:talker_flutter/talker_flutter.dart';

class _MockMemoRemoteService extends Mock implements MemoRemoteService;

class _MockImagePickerService extends Mock implements ImagePickerService;

class _MockDocumentScannerService extends Mock
    implements DocumentScannerService;

final Uint8List _sampleReceiptPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAAk0lEQVR42u3bMQ2AMBAF0EqoCZ'
  'QVCRhgRhF2mEhYcAAGugFtQ98lf7rtDf+mC9t+Xj0nAAAAILv42wAAAAAAAAAAngMM6ageAAAA'
  'KEEAAAAAAAAAQHmAcVqaDQAAOgAAAAAAXAEAAHQAAAAAALgCAADoAAAAAAAA0BRAXOfPAgAAAC'
  'UIAAAAAAAAvADgcxQAgC5yA7dq8+XxoCXmAAAAAElFTkSuQmCC',
);

// --- モッククラスの定義 ---

class MockMemoRepository extends Mock implements MemoRepository;

class MockAppLocalizations extends Mock implements AppLocalizations;

class MockTalker extends Mock implements Talker;

class MockLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const new(this.mock);
  final MockAppLocalizations mock;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<AppLocalizations> load(Locale locale) async => mock;

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

class _TestNotificationNotifier extends NotificationNotifier {
  new(
    this._initialState, {
    this.statusAfterRequest = AuthorizationStatus.authorized,
    this.statusAfterRefresh,
  });

  final NotificationState _initialState;
  final AuthorizationStatus statusAfterRequest;
  final AuthorizationStatus? statusAfterRefresh;
  int requestPermissionCallCount = 0;
  int refreshPermissionCallCount = 0;

  @override
  NotificationState build() => _initialState;

  void setAuthorizationStatus(AuthorizationStatus status) {
    state = NotificationState.data(authorizationStatus: status);
  }

  @override
  Future<void> requestPermission() async {
    requestPermissionCallCount++;
    state = NotificationState.data(authorizationStatus: statusAfterRequest);
  }

  @override
  Future<void> refreshPermissionStatus() async {
    refreshPermissionCallCount++;
    if (statusAfterRefresh case final AuthorizationStatus nextStatus) {
      state = NotificationState.data(authorizationStatus: nextStatus);
    }
  }
}

class _TestUnlockedNotifier extends Notifier<bool> {
  new([this._initial = false]);
  final bool _initial;

  @override
  bool build() => _initial;

  void lock() => state = false;
  void unlock() => state = true;
}

class _TestUserIdNotifier extends Notifier<String?> {
  new([this._initial = 'test_user_id']);
  final String? _initial;

  @override
  String? build() => _initial;

  String? get userId => state;
  set userId(String? value) => state = value;
}

class _TestIsOnlineNotifier extends Notifier<bool> {
  @override
  bool build() => true;

  bool get isOnline => state;
  set isOnline(bool value) => state = value;
}

void setFixedCalendarViewport(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 1.0;
  addTearDown(() {
    tester.view.resetPhysicalSize();
    tester.view.resetDevicePixelRatio();
  });
}

void main() {
  late MockMemoRepository mockMemoRepository;
  late MockAppLocalizations mockL10n;
  late MockTalker mockTalker;

  setUpAll(() {
    registerFallbackValue(const Value<MemoCategory?>.absent());
    registerFallbackValue(const Value<DateTime?>.absent());
    registerFallbackValue(ImagePickSource.gallery);
    registerFallbackValue(Uint8List(0));
  });

  setUp(() {
    mockMemoRepository = MockMemoRepository();
    mockL10n = MockAppLocalizations();
    mockTalker = MockTalker();

    // L10nのスタブ設定
    when(() => mockL10n.memoTitle).thenReturn('メモ');
    when(() => mockL10n.memoEmpty).thenReturn('メモがありません');
    when(() => mockL10n.errorUnknown).thenReturn('エラーが発生しました');
    when(() => mockL10n.memoInputTitleHint).thenReturn('タイトル');
    when(() => mockL10n.memoInputContentHint).thenReturn('内容');
    when(() => mockL10n.memoAdd).thenReturn('メモを追加');
    when(() => mockL10n.memoSave).thenReturn('保存');
    when(() => mockL10n.memoSyncing).thenReturn('同期中');
    when(() => mockL10n.memoSynced).thenReturn('同期済み');
    when(() => mockL10n.memoUnsynced).thenReturn('未同期');
    when(() => mockL10n.memoDeleteConfirm).thenReturn('削除しますか？');
    when(() => mockL10n.close).thenReturn('閉じる');
    when(() => mockL10n.delete).thenReturn('削除');
    when(() => mockL10n.memoSearchHint).thenReturn('検索...');
    when(() => mockL10n.memoSortCreatedAtDesc).thenReturn('作成：新しい順');
    when(() => mockL10n.memoSortCreatedAtAsc).thenReturn('作成：古い順');
    when(() => mockL10n.memoSortUpdatedAtDesc).thenReturn('更新：新しい順');
    when(() => mockL10n.memoSortUpdatedAtAsc).thenReturn('更新：古い順');
    when(() => mockL10n.memoSortTitleAsc).thenReturn('タイトル：昇順');
    when(() => mockL10n.memoSortTitleDesc).thenReturn('タイトル：降順');
    when(() => mockL10n.memoCategoryAll).thenReturn('すべて');
    when(() => mockL10n.memoCategoryWork).thenReturn('仕事');
    when(() => mockL10n.memoCategoryPersonal).thenReturn('個人');
    when(() => mockL10n.memoCategoryIdea).thenReturn('アイデア');
    when(() => mockL10n.memoCategorySelect).thenReturn('カテゴリ');
    when(() => mockL10n.memoFilterUnsyncedOnly).thenReturn('未同期のみ');
    when(() => mockL10n.memoSearchEmpty).thenReturn('一致するメモがありません');
    when(() => mockL10n.memoClearFilter).thenReturn('条件をクリア');
    when(() => mockL10n.memoSortCustom).thenReturn('カスタム順');
    when(() => mockL10n.memoDeleted).thenReturn('メモを削除しました');
    when(() => mockL10n.memoUndo).thenReturn('元に戻す');
    when(() => mockL10n.retry).thenReturn('再試行');
    when(() => mockL10n.memoEdit).thenReturn('メモを編集');
    when(() => mockL10n.memoViewList).thenReturn('リスト表示');
    when(() => mockL10n.memoViewCalendar).thenReturn('カレンダー表示');
    when(() => mockL10n.memoCalendarFormatMonth).thenReturn('月');
    when(() => mockL10n.memoCalendarFormatTwoWeeks).thenReturn('2週間');
    when(() => mockL10n.memoCalendarFormatWeek).thenReturn('週');
    when(() => mockL10n.memoCalendarSelectedDateCount(any()))
        .thenAnswer((inv) => '${inv.positionalArguments[0]}件のメモ');
    when(() => mockL10n.memoCalendarDayEmpty).thenReturn('この日のメモはありません');
    when(() => mockL10n.memoReminderSection).thenReturn('リマインダー');
    when(() => mockL10n.memoReminderEnable).thenReturn('指定日時に通知する');
    when(() => mockL10n.memoReminderDateLabel).thenReturn('日付');
    when(() => mockL10n.memoReminderTimeLabel).thenReturn('時刻');
    when(() => mockL10n.memoReminderClear).thenReturn('解除');
    when(() => mockL10n.memoReminderPastError).thenReturn('現在より後の日時を選択してください');
    when(() => mockL10n.memoReminderExpired).thenReturn('期限切れ');
    when(() => mockL10n.memoReminderPermissionDenied)
        .thenReturn('リマインダー通知を使うには通知の許可が必要です');
    when(() => mockL10n.memoReminderOpenSettings).thenReturn('設定を開く');
    when(() => mockL10n.memoNotFound).thenReturn('対象のメモが見つかりませんでした');
    when(() => mockL10n.memoExportReport).thenReturn('レポート出力');
    when(() => mockL10n.localeName).thenReturn('ja');
    when(() => mockL10n.chatCamera).thenReturn('カメラで撮影');
    when(() => mockL10n.chatGallery).thenReturn('写真から選択');
    when(() => mockL10n.memoAiScanButton).thenReturn('AIで写真から自動入力');
    when(() => mockL10n.memoAiScanRescan).thenReturn('別の写真で再スキャン');
    when(() => mockL10n.memoAiScanOfflineHint)
        .thenReturn('オフライン中はAI解析を利用できません');
    when(() => mockL10n.memoAiScanAnalyzing)
        .thenReturn('AIが画像を解析して項目を抽出しています...');
    when(() => mockL10n.memoAiScanPreviewTitle).thenReturn('AI抽出結果（確認・編集できます）');
    when(() => mockL10n.memoAiScanPrompt).thenReturn('テスト抽出プロンプト');
    when(() => mockL10n.memoAiScanFieldAmount(any()))
        .thenAnswer((inv) => '金額: ${inv.positionalArguments[0]}');
    when(() => mockL10n.memoAiScanFieldDate(any()))
        .thenAnswer((inv) => '日付: ${inv.positionalArguments[0]}');
    when(() => mockL10n.memoAiScanFieldTags(any()))
        .thenAnswer((inv) => 'タグ: ${inv.positionalArguments[0]}');
    when(() => mockL10n.memoAiScanConfirmTitle).thenReturn('入力中の内容に反映しますか？');
    when(() => mockL10n.memoAiScanConfirmMessage)
        .thenReturn('上書きするか、末尾に追記するかを選択してください。');
    when(() => mockL10n.memoAiScanOverwrite).thenReturn('上書き');
    when(() => mockL10n.memoAiScanAppend).thenReturn('末尾に追記');
    when(() => mockL10n.memoAiScanErrorUnsupportedImage)
        .thenReturn('対応していない画像形式です（PNG / JPEG / WebP）');
    when(() => mockL10n.memoAiScanErrorParse).thenReturn('画像の解析結果を読み取れませんでした。');
    when(() => mockL10n.memoAiScanErrorEmpty).thenReturn('画像から情報を抽出できませんでした。');
    when(() => mockL10n.memoAiScanErrorPermission)
        .thenReturn('カメラまたは写真へのアクセス権限が許可されていません。');
    when(() => mockL10n.memoAiScanErrorGeneric).thenReturn('AI解析中にエラーが発生しました。');
    when(() => mockTalker.warning(any<String>())).thenAnswer((_) {});

    // デフォルトのスタブ設定
    when(() => mockMemoRepository.fetchAndMergeRemoteMemos(any()))
        .thenAnswer((_) async {});
    when(
      () =>
          mockTalker.handle(any<Object>(), any<StackTrace?>(), any<String?>()),
    ).thenAnswer((_) {});
    when(() => mockMemoRepository.watchAllMemos(any()))
        .thenAnswer((_) => Stream.value([]));
    when(() => mockMemoRepository.getLocalMemos(any()))
        .thenAnswer((_) async => []);
    when(
      () => mockMemoRepository.watchFilteredMemos(
        any(),
        query: any(named: 'query'),
        category: any(named: 'category'),
        unsyncedOnly: any(named: 'unsyncedOnly'),
      ),
    ).thenAnswer((_) => Stream.value([]));
  });

  /// テスト環境のセットアップヘルパー
  Future<void> setupWidget(WidgetTester tester, {bool isOnline = true}) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('test_user_id'),
          memoRepositoryProvider.overrideWithValue(mockMemoRepository),
          isOnlineProvider.overrideWithValue(isOnline),
          loggerProvider.overrideWithValue(mockTalker),
          isAppUnlockedProvider.overrideWithValue(true),
        ],
        child: MaterialApp(
          localizationsDelegates: [
            MockLocalizationsDelegate(mockL10n),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: MemoScreen(),
        ),
      ),
    );
    await tester.pump();
  }

  /// StatefulShellRoute によるタブ切り替え構成のセットアップヘルパー
  Future<void> setupShellWidget(
    WidgetTester tester, {
    List<dynamic>? overrides,
    List<LocalizationsDelegate<dynamic>>? localizationsDelegates,
    Locale? locale,
  }) async {
    final router = GoRouter(
      initialLocation: '/memos',
      routes: [
        StatefulShellRoute.indexedStack(
          builder: (context, state, navigationShell) {
            return Scaffold(
              body: navigationShell,
              bottomNavigationBar: NavigationBar(
                selectedIndex: navigationShell.currentIndex,
                onDestinationSelected: (index) {
                  navigationShell.goBranch(index);
                },
                destinations: const [
                  NavigationDestination(
                    icon: Icon(Icons.edit_note),
                    label: 'メモ',
                  ),
                  NavigationDestination(icon: Icon(Icons.home), label: 'ホーム'),
                ],
              ),
            );
          },
          branches: [
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/memos',
                  builder: (context, state) => const MemoScreen(),
                ),
              ],
            ),
            StatefulShellBranch(
              routes: [
                GoRoute(
                  path: '/home',
                  builder: (context, state) =>
                      const Scaffold(body: Text('ホーム画面')),
                ),
              ],
            ),
          ],
        ),
      ],
    );
    addTearDown(router.dispose);

    await tester.pumpWidget(
      ProviderScope(
        overrides:
            (overrides ??
                    [
                      currentUserIdProvider.overrideWithValue('test_user_id'),
                      memoRepositoryProvider.overrideWithValue(
                        mockMemoRepository,
                      ),
                      isOnlineProvider.overrideWithValue(true),
                      loggerProvider.overrideWithValue(mockTalker),
                      isAppUnlockedProvider.overrideWithValue(true),
                    ])
                .cast(),
        child: MaterialApp.router(
          routerConfig: router,
          localizationsDelegates:
              localizationsDelegates ??
              [
                MockLocalizationsDelegate(mockL10n),
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: locale,
        ),
      ),
    );
    await tester.pump();
  }

  group('MemoScreen', () {
    testWidgets('ローディング状態が正しく表示されること', (tester) async {
      final completer = Completer<List<MemoModel>>();
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => completer.future.asStream());

      await setupWidget(tester);

      check(find.byType(MemoListShimmer)).findsOne();
    });

    testWidgets('エラー状態が正しく表示されること', (tester) async {
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.error(Exception('Test Error')));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      check(find.text('エラーが発生しました')).findsOne();
    });

    testWidgets('データが空の場合、空の状態が表示されること', (tester) async {
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      check(find.text('メモがありません')).findsOne();
      check(find.byType(EmptyStateWidget)).findsOne();
    });

    testWidgets('データが存在する場合、カードリストとして表示されること', (tester) async {
      final now = DateTime(2026, 5, 10, 10, 30);
      final memoList = [
        MemoModel(
          id: '1',
          userId: 'test_user_id',
          title: 'タイトル1',
          content: '内容1',
          createdAt: now,
          updatedAt: now,
          isSynced: true,
        ),
      ];
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value(memoList));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      check(find.text('タイトル1')).findsOne();
      check(find.text('内容1')).findsOne();
      check(find.text('同期済み')).findsOne();
      check(find.byIcon(Icons.cloud_done)).findsOne();
    });

    testWidgets('FABを押すとボトムシートが開き、メモを追加できること', (tester) async {
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));
      when(() => mockMemoRepository.addMemo(any(), any(), any()))
          .thenAnswer((_) async {});

      await setupWidget(tester);
      await tester.pumpAndSettle();

      // FABをタップ
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // ボトムシートが表示されていることを確認（検索バー + タイトル + 内容の3つ）
      check(find.byType(TextField)).findsExactly(3);

      await tester.enterText(find.widgetWithText(TextField, 'タイトル'), '新タイトル');
      await tester.enterText(find.widgetWithText(TextField, '内容'), '新内容');

      // 保存ボタンをタップ
      await tester.tap(find.byIcon(Icons.save));
      await tester.pumpAndSettle();

      verify(() => mockMemoRepository.addMemo('新タイトル', '新内容', 'test_user_id'))
          .called(1);
      // ボトムシートが閉じていることを確認（検索バーだけが残っている）
      check(find.byType(TextField)).findsOne();
    });

    testWidgets('メモカードを右から左へ横スワイプすると削除処理が呼ばれ、Undoアクション付きSnackBarが表示されること', (
      tester,
    ) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: '消すメモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      // 📱 削除・復元に応じて複数の一覧を流せる StreamController を用意
      final streamController = StreamController<List<MemoModel>>();
      addTearDown(streamController.close);

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => streamController.stream);

      // 削除処理が呼ばれた際、対象メモが除外された一覧（空リスト）を流す
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        streamController.add(<MemoModel>[]);
      });

      // 復元処理が呼ばれた際、メモが再追加された一覧を流す
      when(
        () => mockMemoRepository.restoreMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        streamController.add([memo]);
      });

      // 初期一覧を流して画面を表示
      streamController.add([memo]);

      await setupWidget(tester);
      await tester.pumpAndSettle();

      check(find.text('消すメモ')).findsOne();

      // 右から左へスワイプ（Dismissible）
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();

      // deleteMemo が呼ばれたことを確認
      verify(
        () => mockMemoRepository.deleteMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);

      // 削除によって対象カードが画面から消失していること（空状態になっていること）
      check(find.text('消すメモ')).findsNothing();
      check(find.byType(EmptyStateWidget)).findsOne();

      // SnackBar が表示されていることを確認
      check(find.text('メモを削除しました')).findsOne();
      check(find.text('元に戻す')).findsOne();

      // 「元に戻す」をタップ
      await tester.tap(find.text('元に戻す'));
      await tester.pumpAndSettle();

      // restoreMemo が呼ばれたことを確認
      verify(
        () => mockMemoRepository.restoreMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);

      // 復元後の一覧でカードが画面に再表示されること
      check(find.text('消すメモ')).findsOne();
      check(find.byType(Card)).findsOne();
    });

    testWidgets('キーボードフォーカスで削除ボタンを実行すると既存の削除とUndo処理が行われること', (tester) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: 'キーボード削除メモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      final streamController = StreamController<List<MemoModel>>();
      addTearDown(streamController.close);

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => streamController.stream);
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        streamController.add(<MemoModel>[]);
      });
      when(
        () => mockMemoRepository.restoreMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        streamController.add([memo]);
      });

      streamController.add([memo]);

      await setupWidget(tester);
      await tester.pumpAndSettle();

      check(find.text('キーボード削除メモ')).findsOne();

      // Tabキーで削除ボタンへフォーカスを移動し、Enterキーで削除を実行
      final deleteIconFinder = find.byIcon(Icons.delete_outline);
      check(deleteIconFinder).findsOne();
      final deleteFocusNode = Focus.of(tester.element(deleteIconFinder));
      for (var i = 0; i < 30 && !deleteFocusNode.hasPrimaryFocus; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pump();
      }
      check(deleteFocusNode.hasPrimaryFocus).isTrue();

      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.pumpAndSettle();

      verify(
        () => mockMemoRepository.deleteMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);
      check(find.text('キーボード削除メモ')).findsNothing();
      check(find.text('メモを削除しました')).findsOne();
      check(find.text('元に戻す')).findsOne();

      // 「元に戻す」で復元できること
      await tester.tap(find.text('元に戻す'));
      await tester.pumpAndSettle();

      verify(
        () => mockMemoRepository.restoreMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);
      check(find.text('キーボード削除メモ')).findsOne();
    });

    testWidgets('Undo操作の復元に失敗した場合、エラー通知と再試行アクションが表示され、再試行で同じメモが復元されること', (
      tester,
    ) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: '復元失敗メモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      final streamController = StreamController<List<MemoModel>>();
      addTearDown(streamController.close);

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => streamController.stream);
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        streamController.add(<MemoModel>[]);
      });

      var restoreCallCount = 0;
      when(
        () => mockMemoRepository.restoreMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        restoreCallCount++;
        if (restoreCallCount == 1) {
          throw Exception('復元失敗');
        }
        streamController.add([memo]);
      });

      streamController.add([memo]);

      await setupWidget(tester);
      await tester.pumpAndSettle();

      check(find.text('復元失敗メモ')).findsOne();

      // 右から左へスワイプ（Dismissible）
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();

      check(find.text('メモを削除しました')).findsOne();
      check(find.text('元に戻す')).findsOne();

      // 1回目の「元に戻す」タップは失敗する
      await tester.tap(find.text('元に戻す'));
      await tester.pumpAndSettle();

      verify(
        () => mockMemoRepository.restoreMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);
      verify(() => mockTalker.handle(any(), any(), 'メモの復元中にエラーが発生しました'))
          .called(1);

      // エラーメッセージと再試行アクション付きのSnackBarが表示されること
      check(find.byType(SnackBar)).findsOne();
      check(find.text('エラーが発生しました')).findsOne();
      check(find.text('再試行')).findsOne();
      check(find.text('復元失敗メモ')).findsNothing();

      // 「再試行」をタップして同じメモの復元が成功すること
      await tester.tap(find.text('再試行'));
      await tester.pumpAndSettle();

      verify(
        () => mockMemoRepository.restoreMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);
      check(find.text('復元失敗メモ')).findsOne();
      check(find.byType(Card)).findsOne();
      check(find.text('エラーが発生しました')).findsNothing();
    });

    testWidgets('Undo操作の復元失敗前に画面遷移した場合、エラーログのみ記録され再試行SnackBarは表示されないこと', (
      tester,
    ) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: '遷移中メモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      final restoreCompleter = Completer<void>();

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([memo]));
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {});
      when(
        () => mockMemoRepository.restoreMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) => restoreCompleter.future);

      await setupWidget(tester);
      await tester.pumpAndSettle();

      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();

      await tester.tap(find.text('元に戻す'));
      await tester.pumpAndSettle();

      // 復元処理の完了前に別画面へ遷移（MemoScreen を破棄）
      Navigator.of(tester.element(find.byType(MemoScreen))).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('別画面')),
        ),
      );
      await tester.pumpAndSettle();
      check(find.text('別画面')).findsOne();

      // 画面遷移後に復元が失敗
      restoreCompleter.completeError(Exception('復元失敗'));
      await tester.pumpAndSettle();

      // Non-fatalエラーは記録されるが、別画面上に再試行SnackBarは表示されないこと
      verify(() => mockTalker.handle(any(), any(), 'メモの復元中にエラーが発生しました'))
          .called(1);
      check(find.byType(SnackBar)).findsNothing();
      check(find.text('エラーが発生しました')).findsNothing();
      check(find.text('再試行')).findsNothing();
    });

    testWidgets('スワイプ削除に失敗した場合、エラー通知が表示されカードが維持されること', (tester) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: '削除失敗メモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([memo]));
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenThrow(Exception('削除エラー'));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      check(find.text('削除失敗メモ')).findsOne();

      // 右から左へスワイプ（Dismissible）
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();

      // エラー通知が表示されること
      check(find.byType(SnackBar)).findsOne();
      check(find.text('エラーが発生しました')).findsOne();

      // カードが削除されず画面上に残っていること（再操作可能）
      check(find.text('削除失敗メモ')).findsOne();
      check(find.byType(Card)).findsOne();
    });

    testWidgets('最後のメモをスワイプ削除時、遅延する削除処理とストリーム更新でカードが破棄されてもUndoが表示されること', (
      tester,
    ) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: '最後のメモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      final streamController = StreamController<List<MemoModel>>();
      addTearDown(streamController.close);

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => streamController.stream);

      final deleteCompleter = Completer<void>();
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) {
        // DB更新によりストリームから空リストが流れる（カードが破棄される）
        streamController.add(<MemoModel>[]);
        // ローカル削除処理の完了に時間がかかっている状態をシミュレート
        return deleteCompleter.future;
      });
      when(
        () => mockMemoRepository.restoreMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {});

      // 初期データを流す
      streamController.add([memo]);

      await setupWidget(tester);
      await tester.pumpAndSettle();

      check(find.text('最後のメモ')).findsOne();

      // スワイプ削除を実行
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      // スワイプ消去アニメーションを完了させて confirmDismiss を呼び出す
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verify(
        () => mockMemoRepository.deleteMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);

      // カードが破棄され、空状態（EmptyStateWidget）が表示されていること
      check(find.text('最後のメモ')).findsNothing();
      check(find.byType(EmptyStateWidget)).findsOne();

      // まだローカル削除処理が完了していないため、Undo通知は表示されていないこと
      check(find.text('メモを削除しました')).findsNothing();

      // 削除処理が完了
      deleteCompleter.complete();
      await tester.pumpAndSettle();

      // カード破棄後でも Undo SnackBar が表示されていること
      check(find.text('メモを削除しました')).findsOne();
      check(find.text('元に戻す')).findsOne();

      // 「元に戻す」をタップして復元処理が呼ばれること
      await tester.tap(find.text('元に戻す'));
      await tester.pumpAndSettle();

      verify(
        () => mockMemoRepository.restoreMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);
    });

    testWidgets('削除処理の完了前に画面遷移した場合、Undo通知が表示されないこと', (tester) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: '削除中メモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([memo]));

      final deleteCompleter = Completer<void>();
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) => deleteCompleter.future);

      // 同一 MaterialApp 内で画面遷移をシミュレートする ValueNotifier
      final screenNotifier = ValueNotifier<Widget>(const MemoScreen());
      addTearDown(screenNotifier.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: ValueListenableBuilder<Widget>(
              valueListenable: screenNotifier,
              builder: (_, currentScreen, _) => currentScreen,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      check(find.text('削除中メモ')).findsOne();

      // スワイプ削除を開始
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verify(
        () => mockMemoRepository.deleteMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);

      // 削除処理の完了前に画面遷移（MemoScreenがアンマウントされ、別画面に切り替わる）
      screenNotifier.value = const Scaffold(body: Text('別画面'));
      await tester.pumpAndSettle();

      check(find.text('別画面')).findsOne();
      check(find.text('削除中メモ')).findsNothing();

      // 削除処理が完了
      deleteCompleter.complete();
      await tester.pumpAndSettle();

      // 別画面で Undo 通知が表示されないこと
      check(find.text('メモを削除しました')).findsNothing();
      check(find.text('元に戻す')).findsNothing();
    });

    testWidgets('削除処理の待機中にStatefulShellRouteでタブを切り替えた場合、Undo通知が表示されないこと', (
      tester,
    ) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: '削除中メモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([memo]));

      final deleteCompleter = Completer<void>();
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) => deleteCompleter.future);

      // StatefulShellRoute を使った実際のタブ切り替え構成
      await setupShellWidget(tester);
      await tester.pumpAndSettle();

      check(find.text('削除中メモ')).findsOne();
      check(find.byType(MemoScreen)).findsOne();

      // スワイプ削除を開始
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      verify(
        () => mockMemoRepository.deleteMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);

      // 削除処理の完了前に「ホーム」タブをタップして切り替える
      // （StatefulShellRoute により MemoScreen はアンマウントされずに裏で保持される）
      await tester.tap(find.text('ホーム'));
      await tester.pumpAndSettle();

      check(find.text('ホーム画面')).findsOne();

      // 削除処理が完了
      deleteCompleter.complete();
      await tester.pumpAndSettle();

      // ホーム画面で Undo 通知が表示されないこと
      check(find.text('メモを削除しました')).findsNothing();
      check(find.text('元に戻す')).findsNothing();
    });

    testWidgets('Undo通知表示中にタブ切り替えすると別タブでは閉じられ、メモタブ復帰で再表示・復元できること', (
      tester,
    ) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: '削除対象メモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      final streamController = StreamController<List<MemoModel>>.broadcast();
      addTearDown(streamController.close);

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => streamController.stream);
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        streamController.add(<MemoModel>[]);
      });
      when(
        () => mockMemoRepository.restoreMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        streamController.add([memo]);
      });

      await setupShellWidget(tester);
      streamController.add([memo]);
      await tester.pumpAndSettle();

      check(find.text('削除対象メモ')).findsOne();

      // スワイプ削除を実行して Undo 通知を表示させる
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();

      check(find.text('メモを削除しました')).findsOne();
      check(find.text('元に戻す')).findsOne();

      // 「ホーム」タブへ切り替えると、別タブでは Undo 通知が閉じられること
      await tester.tap(find.text('ホーム'));
      await tester.pumpAndSettle();

      check(find.text('ホーム画面')).findsOne();
      check(find.text('メモを削除しました')).findsNothing();
      check(find.text('元に戻す')).findsNothing();

      // 「メモ」タブへ戻ると Undo 通知が再表示され、タップで復元できること
      await tester.tap(find.text('メモ'));
      await tester.pumpAndSettle();

      check(find.text('メモを削除しました')).findsOne();
      check(find.text('元に戻す')).findsOne();

      await tester.tap(find.text('元に戻す'));
      await tester.pumpAndSettle();

      verify(
        () => mockMemoRepository.restoreMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);
      check(find.text('削除対象メモ')).findsOne();
    });

    testWidgets(
      '削除通信中にStatefulShellRouteでタブを切り替えて復帰した場合もUndoを再表示し、削除・復元の順序を保って復元できること',
      (tester) async {
        registerFallbackValue(DateTime(2026));
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        const userId = 'test_user_id';
        final now = DateTime(2026, 4, 1, 10);
        await db.memosDao.insertMemo(
          MemosCompanion.insert(
            id: 'memo-1',
            userId: userId,
            title: '通信中タブ切替メモ',
            content: '本文',
            createdAt: now,
            updatedAt: now,
            isSynced: const Value(true),
          ),
        );

        final mockRemoteService = _MockMemoRemoteService();
        when(
          () => mockRemoteService.fetchMemos(
            expectedUserId: any(named: 'expectedUserId'),
            cancelToken: any(named: 'cancelToken'),
          ),
        ).thenAnswer((_) async => []);
        final deleteRemoteCompleter = Completer<void>();
        final uploadOrder = <bool>[];
        var currentTime = now;

        when(
          () => mockRemoteService.uploadMemo(
            id: 'memo-1',
            title: any(named: 'title'),
            content: any(named: 'content'),
            createdAt: any(named: 'createdAt'),
            updatedAt: any(named: 'updatedAt'),
            isDeleted: any(named: 'isDeleted'),
            expectedUserId: any(named: 'expectedUserId'),
          ),
        ).thenAnswer((invocation) async {
          final isDeleted = invocation.namedArguments[#isDeleted] as bool;
          uploadOrder.add(isDeleted);
          if (isDeleted) {
            await deleteRemoteCompleter.future;
          }
          return null;
        });

        final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));

        await setupShellWidget(
          tester,
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            currentUserIdProvider.overrideWithValue(userId),
            isOnlineProvider.overrideWithValue(true),
            isAppUnlockedProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(talker),
            clockProvider.overrideWithValue(
              () => currentTime = currentTime.add(const Duration(seconds: 1)),
            ),
          ],
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          locale: const Locale('ja'),
        );
        await tester.pumpAndSettle();

        check(find.text('通信中タブ切替メモ')).findsOne();

        // 左スワイプで削除（リモート削除通信は未完了のままローカル削除完了）
        await tester.drag(find.text('通信中タブ切替メモ'), const Offset(-500, 0));
        await tester.pumpAndSettle();

        check(deleteRemoteCompleter.isCompleted).isFalse();
        check(uploadOrder).deepEquals([true]);
        check(find.text('メモを削除しました')).findsOne();
        check(find.text('元に戻す')).findsOne();

        // 削除通信の待機中に「ホーム」タブへ切り替え（別タブ上では通知が閉じられる）
        await tester.tap(find.text('ホーム'));
        await tester.pumpAndSettle();

        check(find.text('ホーム画面')).findsOne();
        check(find.text('メモを削除しました')).findsNothing();
        check(find.text('元に戻す')).findsNothing();
        check(deleteRemoteCompleter.isCompleted).isFalse();

        // 「メモ」タブへ戻ると Undo 通知が再表示され、復元を実行できる
        await tester.tap(find.text('メモ'));
        await tester.pumpAndSettle();

        check(find.text('メモを削除しました')).findsOne();
        check(find.text('元に戻す')).findsOne();

        await tester.tap(find.text('元に戻す'));
        await tester.pump();

        // 復元通信は先行する削除通信の完了を待ってから順番に実行される
        check(uploadOrder).deepEquals([true]);

        deleteRemoteCompleter.complete();
        await tester.pumpAndSettle();

        check(uploadOrder).deepEquals([true, false]);
        check(find.text('通信中タブ切替メモ')).findsOne();

        final restoredMemo = await db.memosDao.getMemoById('memo-1', userId);
        check(restoredMemo.isDeleted).isFalse();
        check(restoredMemo.isSynced).isTrue();

        // Drift の StreamQueryStore クローズ用ゼロ秒タイマーをテスト終了前に消化させる
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(milliseconds: 1));
      },
    );

    testWidgets('Undo通知をスワイプで閉じた後にタブを切り替えて復帰しても再表示されないこと', (tester) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: '閉じられるメモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      final streamController = StreamController<List<MemoModel>>.broadcast();
      addTearDown(streamController.close);

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => streamController.stream);
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        streamController.add(<MemoModel>[]);
      });

      await setupShellWidget(tester);
      streamController.add([memo]);
      await tester.pumpAndSettle();

      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();

      check(find.text('メモを削除しました')).findsOne();
      check(find.text('元に戻す')).findsOne();

      // ユーザーが Undo 通知をスワイプで閉じる
      await tester.fling(find.byType(SnackBar), const Offset(0, 200), 1000);
      await tester.pumpAndSettle();

      check(find.text('メモを削除しました')).findsNothing();
      check(find.text('元に戻す')).findsNothing();

      // タブを切り替えて戻っても再表示されないこと
      await tester.tap(find.text('ホーム'));
      await tester.pumpAndSettle();
      check(find.text('ホーム画面')).findsOne();

      await tester.tap(find.text('メモ'));
      await tester.pumpAndSettle();

      check(find.text('メモを削除しました')).findsNothing();
      check(find.text('元に戻す')).findsNothing();
    });

    testWidgets('Undo閉鎖アニメーション完了前にタブを往復しても保持され、メモタブ復帰で復元できること', (tester) async {
      final now = DateTime.now();
      final memo = MemoModel(
        id: '1',
        userId: 'test_user_id',
        title: '高速往復メモ',
        content: '内容',
        createdAt: now,
        updatedAt: now,
      );
      final streamController = StreamController<List<MemoModel>>.broadcast();
      addTearDown(streamController.close);

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => streamController.stream);
      when(
        () => mockMemoRepository.deleteMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        streamController.add(<MemoModel>[]);
      });
      when(
        () => mockMemoRepository.restoreMemo(
          any(),
          any(),
          waitForRemoteSync: any(named: 'waitForRemoteSync'),
        ),
      ).thenAnswer((_) async {
        streamController.add([memo]);
      });

      await setupShellWidget(tester);
      streamController.add([memo]);
      await tester.pumpAndSettle();

      // スワイプ削除して Undo 通知を表示
      await tester.drag(find.byType(Dismissible), const Offset(-500, 0));
      await tester.pumpAndSettle();
      check(find.text('メモを削除しました')).findsOne();

      // 別タブへ切り替え（閉鎖アニメーション完了前の 50ms 時点で止める）
      await tester.tap(find.text('ホーム'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // 閉鎖完了を待たずにメモタブへ戻る（再び 50ms のみ経過）
      await tester.tap(find.text('メモ'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));

      // 再び別タブへ切り替え、今度は全アニメーション完了まで待機
      await tester.tap(find.text('ホーム'));
      await tester.pumpAndSettle();
      check(find.text('ホーム画面')).findsOne();
      check(find.text('メモを削除しました')).findsNothing();
      check(find.text('元に戻す')).findsNothing();

      // メモタブへ戻った際、Undo 通知が失われずに再表示され復元できること
      await tester.tap(find.text('メモ'));
      await tester.pumpAndSettle();

      check(find.text('メモを削除しました')).findsOne();
      check(find.text('元に戻す')).findsOne();

      await tester.tap(find.text('元に戻す'));
      await tester.pumpAndSettle();

      verify(
        () => mockMemoRepository.restoreMemo(
          '1',
          'test_user_id',
          waitForRemoteSync: false,
        ),
      ).called(1);
      check(find.text('高速往復メモ')).findsOne();
    });

    testWidgets('リモート削除の完了前でもローカル削除成功時点でUndoでき、画面遷移後も削除・復元の順序が保たれること', (
      tester,
    ) async {
      registerFallbackValue(DateTime(2026));
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      const userId = 'test_user_id';
      final now = DateTime(2026, 4, 1, 10);
      await db.memosDao.insertMemo(
        MemosCompanion.insert(
          id: 'memo-1',
          userId: userId,
          title: 'テストメモ',
          content: '本文',
          createdAt: now,
          updatedAt: now,
          isSynced: const Value(true),
        ),
      );

      final mockRemoteService = _MockMemoRemoteService();
      when(
        () => mockRemoteService.fetchMemos(
          expectedUserId: any(named: 'expectedUserId'),
          cancelToken: any(named: 'cancelToken'),
        ),
      ).thenAnswer((_) async => []);
      final deleteRemoteCompleter = Completer<void>();
      final uploadOrder = <bool>[];
      var currentTime = now;

      when(
        () => mockRemoteService.uploadMemo(
          id: 'memo-1',
          title: any(named: 'title'),
          content: any(named: 'content'),
          createdAt: any(named: 'createdAt'),
          updatedAt: any(named: 'updatedAt'),
          isDeleted: any(named: 'isDeleted'),
          expectedUserId: any(named: 'expectedUserId'),
        ),
      ).thenAnswer((invocation) async {
        final isDeleted = invocation.namedArguments[#isDeleted] as bool;
        uploadOrder.add(isDeleted);
        if (isDeleted) {
          await deleteRemoteCompleter.future;
        }
        return null;
      });

      final talker = Talker(settings: TalkerSettings(useConsoleLogs: false));
      final screenNotifier = ValueNotifier<Widget>(const MemoScreen());
      addTearDown(screenNotifier.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            memoRemoteServiceProvider.overrideWithValue(mockRemoteService),
            currentUserIdProvider.overrideWithValue(userId),
            isOnlineProvider.overrideWithValue(true),
            isAppUnlockedProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(talker),
            clockProvider.overrideWithValue(
              () => currentTime = currentTime.add(const Duration(seconds: 1)),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            locale: const Locale('ja'),
            home: ValueListenableBuilder<Widget>(
              valueListenable: screenNotifier,
              builder: (context, child, _) => child,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // メモが表示されていることを確認
      check(find.text('テストメモ')).findsOne();

      // 左スワイプして削除を実行
      await tester.drag(find.text('テストメモ'), const Offset(-500, 0));
      await tester.pumpAndSettle();

      // リモート削除通信は完了していないが、ローカル削除成功により即座に Undo 通知が表示される
      check(deleteRemoteCompleter.isCompleted).isFalse();
      check(uploadOrder).deepEquals([true]);
      check(find.text('メモを削除しました')).findsOne();
      check(find.text('元に戻す')).findsOne();

      // 通信完了を待つ間に別画面へ遷移しても、復元手段（SnackBarとProvider状態）が保たれる
      screenNotifier.value = const Scaffold(body: Text('別画面'));
      await tester.pumpAndSettle();
      check(find.text('別画面')).findsOne();
      check(find.text('元に戻す')).findsOne();

      // 別画面上で「元に戻す」をタップして復元を実行
      await tester.tap(find.text('元に戻す'));
      await tester.pump();

      // 復元用の通信は削除通信の完了を待ってから順番に送信される
      check(uploadOrder).deepEquals([true]);

      // 先行の削除通信が完了したあと、復元通信が続いて実行される
      deleteRemoteCompleter.complete();
      await tester.pumpAndSettle();

      check(uploadOrder).deepEquals([true, false]);

      final restoredMemo = await db.memosDao.getMemoById('memo-1', userId);
      check(restoredMemo.isDeleted).isFalse();
      check(restoredMemo.isSynced).isTrue();
    });

    testWidgets('同期ボタンを押すと同期処理が呼ばれること', (tester) async {
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.sync));
      await tester.pumpAndSettle();

      // build時に1回、同期ボタンタップ時に1回で合計2回
      verify(() => mockMemoRepository.fetchAndMergeRemoteMemos('test_user_id'))
          .called(2);
    });

    testWidgets('同期ボタンを押してエラーが発生した場合、エラー通知が表示されること', (tester) async {
      var callCount = 0;
      final syncException = Exception('同期エラー');
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));
      when(() => mockMemoRepository.fetchAndMergeRemoteMemos(any()))
          .thenAnswer((_) async {
            if (callCount++ == 0) {
              // build時の自動同期は成功
              return;
            } else {
              // ボタンタップ時はエラー
              throw syncException;
            }
          });

      await setupWidget(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.sync));
      await tester.pumpAndSettle();

      check(find.byType(SnackBar)).findsOne();
      check(find.text('エラーが発生しました')).findsOne();
      verify(
        () => mockTalker.handle(
          syncException,
          any(that: isA<StackTrace>()),
          '手動同期中にエラーが発生しました',
        ),
      ).called(1);
    });

    testWidgets('引っ張って更新（Pull to Refresh）が動作すること', (tester) async {
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      // リストを下に引っ張る
      await tester.fling(find.byType(ListView), const Offset(0, 300), 1000);
      await tester.pump(); // インジケータ表示開始
      await tester.pump(const Duration(seconds: 1)); // 完了待ち
      await tester.pumpAndSettle();

      // リロードのために fetchAndMergeRemoteMemos が再度呼ばれることを確認
      // (初回 build 時に 1 回、onRefresh 時に 1 回で合計 2 回)
      verify(() => mockMemoRepository.fetchAndMergeRemoteMemos('test_user_id'))
          .called(2);
    });

    testWidgets('検索キーワードを入力した際、部分一致するメモだけが表示されること（インクリメンタルサーチ）', (
      tester,
    ) async {
      final now = DateTime(2026, 5, 10, 10, 30);
      final memoList = [
        MemoModel(
          id: '1',
          userId: 'test_user_id',
          title: 'りんごのメモ',
          content: '赤くて甘い果物',
          createdAt: now,
          updatedAt: now,
        ),
        MemoModel(
          id: '2',
          userId: 'test_user_id',
          title: 'バナナのメモ',
          content: '黄色くて長い果物',
          createdAt: now,
          updatedAt: now,
        ),
      ];
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value(memoList));
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((invocation) {
        final query = invocation.namedArguments[#query] as String?;
        if (query == null || query.isEmpty) {
          return Stream.value(memoList);
        }
        return Stream.value(
          memoList.where((m) => m.title.contains(query)).toList(),
        );
      });

      await setupWidget(tester);
      await tester.pumpAndSettle();

      // 初期状態では両方表示されている
      check(find.text('りんごのメモ')).findsOne();
      check(find.text('バナナのメモ')).findsOne();

      // 検索バーに「りんご」を入力
      await tester.enterText(find.byType(TextField).first, 'りんご');
      await tester.pump();

      // 400ms 経過前の 399ms 時点ではデバウンス発火前のため「バナナのメモ」もまだ表示されている
      await tester.pump(const Duration(milliseconds: 399));
      check(find.text('バナナのメモ')).findsOne();

      // 残り 1ms 進めて 400ms に達するとデバウンスが発火し絞り込まれる
      await tester.pump(const Duration(milliseconds: 1));
      await tester.pumpAndSettle();

      // 「りんご」のみ表示され、「バナナ」は非表示になる
      check(find.text('りんごのメモ')).findsOne();
      check(find.text('バナナのメモ')).findsNothing();

      // クリアボタンをタップして検索をリセット
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();

      // 再び両方表示される
      check(find.text('りんごのメモ')).findsOne();
      check(find.text('バナナのメモ')).findsOne();
    });

    testWidgets('ソート順を切り替えた際、指定したルールに従ってリストが並び替わること', (tester) async {
      final t1 = DateTime(2026, 5, 10, 10);
      final t2 = DateTime(2026, 5, 10, 11);
      final memoList = [
        MemoModel(
          id: '1',
          userId: 'test_user_id',
          title: 'B_Memo',
          content: 'content B',
          createdAt: t1,
          updatedAt: t2,
        ),
        MemoModel(
          id: '2',
          userId: 'test_user_id',
          title: 'A_Memo',
          content: 'content A',
          createdAt: t2,
          updatedAt: t1,
        ),
      ];
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value(memoList));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      // デフォルトは「作成日時：新しい順」(A_Memoの方がt2で新しいので上に来るはず)
      var posA = tester.getTopLeft(find.text('A_Memo')).dy;
      var posB = tester.getTopLeft(find.text('B_Memo')).dy;
      check(posA < posB).equals(true); // A_Memo の方が Y 座標が小さく、上にある

      // ソートボタン（PopupMenuButton）をタップ
      await tester.tap(find.byIcon(Icons.sort));
      await tester.pumpAndSettle();

      // 「作成日時：古い順」を選択
      await tester.tap(find.text('作成：古い順'));
      await tester.pumpAndSettle();

      // B_Memo (t1) の方が古いので上に来るはず
      posA = tester.getTopLeft(find.text('A_Memo')).dy;
      posB = tester.getTopLeft(find.text('B_Memo')).dy;
      check(posB < posA).equals(true); // B_Memo の方が上にある
    });

    testWidgets('画面外タップでキーボードが閉じること(一覧画面および追加ボトムシート)', (tester) async {
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));
      await setupWidget(tester);
      await tester.pumpAndSettle();

      // 1. 一覧画面でのテスト: 検索窓をタップしてフォーカスを当てる
      final searchField = find.byType(TextField).first;
      await tester.tap(searchField);
      await tester.pumpAndSettle();

      var context = tester.element(searchField);
      check(FocusScope.of(context).focusedChild).isNotNull();

      // 2. AppBar(画面外)をタップしてフォーカスが外れるか確認
      await tester.tap(find.byType(AppBar));
      await tester.pumpAndSettle();
      check(FocusScope.of(context).focusedChild).isNull();

      // 3. 追加ボトムシートでのテスト: FABをタップしてボトムシートを開く
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // ボトムシート内の最初の入力欄(タイトルTextField)
      final titleField = find.widgetWithText(TextField, 'タイトル');
      await tester.tap(titleField);
      await tester.pumpAndSettle();

      context = tester.element(titleField);
      check(FocusScope.of(context).focusedChild).isNotNull();

      // 4. ボトムシート内の余白部分(GestureDetector)をタップしてフォーカスが外れるか確認
      // GestureDetectorを特定するためにボトムシートの要素をタップします
      await tester.tap(find.text('メモを追加').last);
      await tester.pumpAndSettle();
      check(FocusScope.of(context).focusedChild).isNull();
    });

    testWidgets('外部から検索クエリが変更された場合に入力欄の文字が同期して更新されること', (tester) async {
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));

      // Riverpodのコンテナに直接アクセスして状態を操作できるようにするため、
      // setupWidget ではなくここで個別にProviderScopeを準備します。
      final container = ProviderContainer(
        overrides: [
          currentUserIdProvider.overrideWithValue('test_user_id'),
          memoRepositoryProvider.overrideWithValue(mockMemoRepository),
        ],
      );
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: MemoScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 最初は入力欄は空
      final searchField = find.byType(TextField).first;
      check(tester.widget<TextField>(searchField).controller?.text).equals('');

      // 外部(プロバイダー)から検索キーワードを「外部変更キーワード」に変更する
      container.read(memoSearchQueryProvider.notifier).setQuery('外部変更キーワード');
      await tester.pumpAndSettle();

      // 入力欄の文字が「外部変更キーワード」に自動で切り替わっていることを確認
      check(tester.widget<TextField>(searchField).controller?.text)
          .equals('外部変更キーワード');

      container.dispose();
    });

    testWidgets('action=create かつ ロック解除状態の場合、自動的に新規追加ダイアログが表示されること', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: '/memos?action=create',
        routes: [
          GoRoute(
            path: '/memos',
            builder: (context, state) =>
                MemoScreen(action: state.uri.queryParameters['action']),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
          ],
          child: MaterialApp.router(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // ボトムシート内の「保存」ボタンが表示されていることを確認
      check(find.text('保存')).findsOne();
    });

    testWidgets('action=create かつ ロック中の場合、新規追加ダイアログは自動表示されないこと', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: '/memos?action=create',
        routes: [
          GoRoute(
            path: '/memos',
            builder: (context, state) =>
                MemoScreen(action: state.uri.queryParameters['action']),
          ),
        ],
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(false),
          ],
          child: MaterialApp.router(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // ボトムシート内の「保存」ボタンは表示されていないことを確認
      check(find.text('保存')).findsNothing();
    });

    testWidgets('FilterChip によるカテゴリ絞り込みおよび未同期絞り込みが動作すること', (tester) async {
      final now = DateTime(2026, 10, 25);
      final memoList = [
        MemoModel(
          id: '1',
          userId: 'test_user_id',
          title: '仕事のメモ',
          content: '仕事内容',
          createdAt: now,
          updatedAt: now,
          category: MemoCategory.work,
          isSynced: true,
        ),
        MemoModel(
          id: '2',
          userId: 'test_user_id',
          title: '個人のメモ',
          content: '個人内容',
          createdAt: now,
          updatedAt: now,
          category: MemoCategory.personal,
        ),
      ];

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value(memoList));
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((invocation) {
        final category = invocation.namedArguments[#category] as MemoCategory?;
        final unsyncedOnly = invocation.namedArguments[#unsyncedOnly] as bool?;
        var result = memoList;
        if (category != null) {
          result = result.where((m) => m.category == category).toList();
        }
        if (unsyncedOnly == true) {
          result = result.where((m) => !m.isSynced).toList();
        }
        return Stream.value(result);
      });

      await setupWidget(tester);
      await tester.pumpAndSettle();

      // 初期状態（全件）
      check(find.text('仕事のメモ')).findsOne();
      check(find.text('個人のメモ')).findsOne();

      // 「仕事」FilterChipをタップ
      await tester.tap(find.widgetWithText(FilterChip, '仕事'));
      await tester.pumpAndSettle();

      check(find.text('仕事のメモ')).findsOne();
      check(find.text('個人のメモ')).findsNothing();

      // 「すべて」FilterChipをタップしてリセット
      await tester.tap(find.widgetWithText(FilterChip, 'すべて'));
      await tester.pumpAndSettle();

      check(find.text('仕事のメモ')).findsOne();
      check(find.text('個人のメモ')).findsOne();

      // 「未同期のみ」FilterChipをタップ
      await tester.tap(find.widgetWithText(FilterChip, '未同期のみ'));
      await tester.pumpAndSettle();

      check(find.text('仕事のメモ')).findsNothing();
      check(find.text('個人のメモ')).findsOne();
    });

    testWidgets('検索条件に一致するメモが0件のとき「条件をクリア」ボタンが表示され、タップでクリアされること', (
      tester,
    ) async {
      when(() => mockMemoRepository.watchAllMemos(any())).thenAnswer(
        (_) => Stream.value([
          MemoModel(
            id: '1',
            userId: 'test_user_id',
            title: '既存メモ',
            content: '内容',
            createdAt: DateTime(2026, 10, 25),
            updatedAt: DateTime(2026, 10, 25),
          ),
        ]),
      );
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value([]));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      // 存在しないキーワードで検索
      await tester.enterText(find.byType(TextField).first, '存在しないキーワード');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      // 0件メッセージと「条件をクリア」ボタンが表示される
      check(find.text('一致するメモがありません')).findsOne();
      check(find.text('条件をクリア')).findsOne();

      // 「条件をクリア」ボタンをタップ
      await tester.tap(find.text('条件をクリア'));
      await tester.pumpAndSettle();

      // 既存メモが再表示される
      check(find.text('既存メモ')).findsOne();

      // 【再入力直後のクリア検証】0件状態で再入力し、400ms待たずにクリアボタンを押しても遅延発火しないこと
      await tester.enterText(find.byType(TextField).first, '存在しないキーワード');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pumpAndSettle();

      // 0件状態で新しい文字を入力
      await tester.enterText(find.byType(TextField).first, '再入力キーワード');
      await tester.pump();
      // 400ms待たずに「条件をクリア」をタップ
      await tester.tap(find.text('条件をクリア'));
      await tester.pumpAndSettle();

      // 400ms以上経過しても保留中だった「再入力キーワード」で上書きされず全件表示が維持されること
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      check(find.text('既存メモ')).findsOne();
    });

    testWidgets('カテゴリ選択中に検索語を入力し、400ms以内に「すべて」チップを押した場合に保留中検索が取り消されること', (
      tester,
    ) async {
      when(() => mockMemoRepository.watchAllMemos(any())).thenAnswer(
        (_) => Stream.value([
          MemoModel(
            id: '1',
            userId: 'test_user_id',
            title: '仕事のメモ',
            content: '内容1',
            category: MemoCategory.work,
            createdAt: DateTime(2026, 10, 25),
            updatedAt: DateTime(2026, 10, 25),
          ),
          MemoModel(
            id: '2',
            userId: 'test_user_id',
            title: 'アイデアのメモ',
            content: '内容2',
            category: MemoCategory.idea,
            createdAt: DateTime(2026, 10, 25),
            updatedAt: DateTime(2026, 10, 25),
          ),
        ]),
      );
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value([]));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      // 1. 「仕事」チップをタップしてカテゴリを絞り込み
      await tester.tap(find.widgetWithText(FilterChip, '仕事'));
      await tester.pumpAndSettle();

      // 2. 検索バーに文字を入力（400ms待機中）
      await tester.enterText(find.byType(TextField).first, '未適用の検索語');
      await tester.pump();

      // 3. 400ms待たずに「すべて」チップをタップして全解除
      await tester.tap(find.widgetWithText(FilterChip, 'すべて'));
      await tester.pumpAndSettle();

      // 4. 検索バーの文字がクリアされていること
      check(find.text('未適用の検索語')).findsNothing();

      // 5. 500ms経過しても検索が遅延発火せず、全件表示が維持されること
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      check(find.text('仕事のメモ')).findsOne();
      check(find.text('アイデアのメモ')).findsOne();
    });

    testWidgets('フィルター未適用状態で検索語を入力し、400ms以内に「すべて」チップを押した場合に保留中検索が取り消されること', (
      tester,
    ) async {
      when(() => mockMemoRepository.watchAllMemos(any())).thenAnswer(
        (_) => Stream.value([
          MemoModel(
            id: '1',
            userId: 'test_user_id',
            title: '仕事のメモ',
            content: '内容1',
            category: MemoCategory.work,
            createdAt: DateTime(2026, 10, 25),
            updatedAt: DateTime(2026, 10, 25),
          ),
          MemoModel(
            id: '2',
            userId: 'test_user_id',
            title: 'アイデアのメモ',
            content: '内容2',
            category: MemoCategory.idea,
            createdAt: DateTime(2026, 10, 25),
            updatedAt: DateTime(2026, 10, 25),
          ),
        ]),
      );
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value([]));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      // 1. カテゴリ等のフィルターが何もない状態で検索バーに文字を入力（400ms待機中）
      await tester.enterText(find.byType(TextField).first, '未適用の検索語');
      await tester.pump();

      // 2. 400ms待たずに「すべて」チップをタップ
      await tester.tap(find.widgetWithText(FilterChip, 'すべて'));
      await tester.pumpAndSettle();

      // 3. 検索バーの文字がクリアされていること
      check(find.text('未適用の検索語')).findsNothing();

      // 4. 500ms経過しても検索が遅延発火せず、全件表示が維持されること
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      check(find.text('仕事のメモ')).findsOne();
      check(find.text('アイデアのメモ')).findsOne();
    });

    testWidgets(
      'カテゴリ選択中に検索語を入力し、400ms以内に同一カテゴリチップを押して個別解除した場合、検索語が保持され検索が発火すること',
      (tester) async {
        when(() => mockMemoRepository.watchAllMemos(any())).thenAnswer(
          (_) => Stream.value([
            MemoModel(
              id: '1',
              userId: 'test_user_id',
              title: '仕事のメモ',
              content: '内容1',
              category: MemoCategory.work,
              createdAt: DateTime(2026, 10, 25),
              updatedAt: DateTime(2026, 10, 25),
            ),
            MemoModel(
              id: '2',
              userId: 'test_user_id',
              title: 'アイデアのメモ',
              content: '内容2',
              category: MemoCategory.idea,
              createdAt: DateTime(2026, 10, 25),
              updatedAt: DateTime(2026, 10, 25),
            ),
          ]),
        );
        when(
          () => mockMemoRepository.watchFilteredMemos(
            any(),
            query: any(named: 'query'),
            category: any(named: 'category'),
            unsyncedOnly: any(named: 'unsyncedOnly'),
          ),
        ).thenAnswer((invocation) {
          final query = invocation.namedArguments[#query] as String? ?? '';
          final category =
              invocation.namedArguments[#category] as MemoCategory?;
          if (query == 'ひらめき' && category == null) {
            return Stream.value([
              MemoModel(
                id: '2',
                userId: 'test_user_id',
                title: 'ひらめきのメモ',
                content: '内容2',
                category: MemoCategory.idea,
                createdAt: DateTime(2026, 10, 25),
                updatedAt: DateTime(2026, 10, 25),
              ),
            ]);
          }
          return Stream.value([]);
        });

        await setupWidget(tester);
        await tester.pumpAndSettle();

        // 1. 「仕事」チップをタップしてカテゴリ絞り込み
        await tester.tap(find.widgetWithText(FilterChip, '仕事'));
        await tester.pumpAndSettle();

        // 2. 検索バーに文字を入力（400ms待機中）
        await tester.enterText(find.byType(TextField).first, 'ひらめき');
        await tester.pump();

        // 3. 400ms待たずに「仕事」チップをもう一度タップしてカテゴリ選択のみ解除
        await tester.tap(find.widgetWithText(FilterChip, '仕事'));
        await tester.pumpAndSettle();

        // 4. 個別解除では検索バーの入力文字が消えずに残っていること
        check(find.text('ひらめき')).findsOne();

        // 5. 400ms経過後にデバウンス検索が実行され、「ひらめきのメモ」のみが表示されること
        await tester.pump(const Duration(milliseconds: 500));
        await tester.pumpAndSettle();
        check(find.text('ひらめきのメモ')).findsOne();
        check(find.text('仕事のメモ')).findsNothing();
      },
    );

    testWidgets('新規メモ追加ダイアログでカテゴリを選択して保存できること', (tester) async {
      when(
        () => mockMemoRepository.addMemo(
          any(),
          any(),
          any(),
          category: any(named: 'category'),
        ),
      ).thenAnswer((_) async {});

      await setupWidget(tester);
      await tester.pumpAndSettle();

      // FABをタップしてボトムシートを開く
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // タイトルと内容を入力
      await tester.enterText(find.widgetWithText(TextField, 'タイトル'), 'アイデアメモ');
      await tester.enterText(find.widgetWithText(TextField, '内容'), '閃いたアイデア');

      // 「アイデア」カテゴリを選択
      await tester.tap(find.widgetWithText(ChoiceChip, 'アイデア'));
      await tester.pumpAndSettle();

      // 「保存」ボタンをタップ
      await tester.tap(find.text('保存'));
      await tester.pumpAndSettle();

      // addMemo が MemoCategory.idea を伴って呼ばれたことを確認
      verify(
        () => mockMemoRepository.addMemo(
          'アイデアメモ',
          '閃いたアイデア',
          'test_user_id',
          category: MemoCategory.idea,
        ),
      ).called(1);
    });

    testWidgets('ドラッグハンドルの表示およびカスタムソート選択テスト', (tester) async {
      final now = DateTime.now();
      final memoList = [
        MemoModel(
          id: '1',
          userId: 'test_user_id',
          title: 'メモ1',
          content: '内容1',
          createdAt: now,
          updatedAt: now,
        ),
        MemoModel(
          id: '2',
          userId: 'test_user_id',
          title: 'メモ2',
          content: '内容2',
          createdAt: now.add(const Duration(minutes: 1)),
          updatedAt: now.add(const Duration(minutes: 1)),
          sortOrder: 1,
        ),
      ];
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value(memoList));
      when(() => mockMemoRepository.updateSortOrders(any(), any()))
          .thenAnswer((_) async {});

      await setupWidget(tester);
      await tester.pumpAndSettle();

      // 初期状態（フィルタなし）では ReorderableDragStartListener が2つ存在する
      check(find.byType(ReorderableDragStartListener)).findsExactly(2);

      // onReorderItem が呼ばれた際に reorderMemos が実行されること
      final reorderableListView = tester.widget<ReorderableListView>(
        find.byType(ReorderableListView),
      );
      reorderableListView.onReorderItem!(0, 1);
      await tester.pumpAndSettle();
      verify(() => mockMemoRepository.updateSortOrders(any(), any())).called(1);

      // ソートメニューから「カスタム順」を選択できること
      await tester.tap(find.byIcon(Icons.sort));
      await tester.pumpAndSettle();
      check(find.text('カスタム順')).findsOne();
      await tester.tap(find.text('カスタム順'));
      await tester.pumpAndSettle();

      // 検索時に一致するメモを返すようにモックを設定
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer(
        (_) => Stream.value([
          MemoModel(
            id: '1',
            userId: 'test_user_id',
            title: '検索結果メモ',
            content: '内容1',
            createdAt: now,
            updatedAt: now,
          ),
        ]),
      );

      // 検索窓に文字を入力するとフィルタがアクティブになり、
      // 検索結果カードが表示されるが、ドラッグハンドルは無効（ReorderableDragStartListenerが0）になること
      await tester.enterText(find.byType(TextField).first, '検索');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      // 検索結果カードが表示されていること
      check(find.text('検索結果メモ')).findsOne();
      // カードが表示されている状態でも、ドラッグハンドルが存在しないこと
      check(find.byType(ReorderableDragStartListener)).findsNothing();
    });

    testWidgets('並び替え保存に失敗した場合にエラーSnackBarが表示されること', (tester) async {
      final memoList = [
        MemoModel(
          id: '1',
          userId: 'test_user_id',
          title: 'メモ1',
          content: '内容1',
          createdAt: DateTime(2026, 10, 25),
          updatedAt: DateTime(2026, 10, 25),
        ),
        MemoModel(
          id: '2',
          userId: 'test_user_id',
          title: 'メモ2',
          content: '内容2',
          createdAt: DateTime(2026, 10, 25),
          updatedAt: DateTime(2026, 10, 25),
          sortOrder: 1,
        ),
      ];
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value(memoList));
      when(() => mockMemoRepository.getLocalMemos(any()))
          .thenAnswer((_) async => memoList);
      when(() => mockMemoRepository.updateSortOrders(any(), any()))
          .thenThrow(Exception('並び替え保存失敗'));

      await setupWidget(tester);
      await tester.pumpAndSettle();

      final reorderableListView = tester.widget<ReorderableListView>(
        find.byType(ReorderableListView),
      );
      reorderableListView.onReorderItem!(0, 1);
      await tester.pumpAndSettle();

      // 保存失敗のエラーSnackBarが表示されること
      check(find.byType(SnackBar)).findsOne();
      check(find.text('エラーが発生しました')).findsOne();
    });

    testWidgets('並び替え保存の待機中にタブを切り替えた場合、失敗してもエラーSnackBarが表示されないこと', (
      tester,
    ) async {
      final memoList = [
        MemoModel(
          id: '1',
          userId: 'test_user_id',
          title: 'メモ1',
          content: '内容1',
          createdAt: DateTime(2026, 10, 25),
          updatedAt: DateTime(2026, 10, 25),
        ),
        MemoModel(
          id: '2',
          userId: 'test_user_id',
          title: 'メモ2',
          content: '内容2',
          createdAt: DateTime(2026, 10, 25),
          updatedAt: DateTime(2026, 10, 25),
          sortOrder: 1,
        ),
      ];
      final reorderCompleter = Completer<void>();
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value(memoList));
      when(() => mockMemoRepository.getLocalMemos(any()))
          .thenAnswer((_) async => memoList);
      when(() => mockMemoRepository.updateSortOrders(any(), any()))
          .thenAnswer((_) => reorderCompleter.future);

      await setupShellWidget(tester);
      await tester.pumpAndSettle();

      final reorderableListView = tester.widget<ReorderableListView>(
        find.byType(ReorderableListView),
      );
      reorderableListView.onReorderItem!(0, 1);
      await tester.pump();

      // 保存完了前に別タブへ切り替える
      await tester.tap(find.text('ホーム'));
      await tester.pumpAndSettle();
      check(find.text('ホーム画面')).findsOne();

      // 別タブ表示中に並び替え保存が失敗
      reorderCompleter.completeError(Exception('並び替え保存失敗'));
      await tester.pumpAndSettle();

      // 別タブ上にエラーSnackBarが表示されないこと
      check(find.byType(SnackBar)).findsNothing();
      check(find.text('エラーが発生しました')).findsNothing();
    });

    testWidgets('カレンダー表示切替・日付選択・フォーマット切替・ページ移動・期限切れバッジが動作すること', (tester) async {
      setFixedCalendarViewport(tester);
      final fixedNow = DateTime(2026, 6, 15, 10);
      final memoTodayRegular = MemoModel(
        id: 'm1',
        userId: 'test_user_id',
        title: '通常メモ15日',
        content: '通常内容',
        createdAt: DateTime(2026, 6, 15, 9),
        updatedAt: DateTime(2026, 6, 15, 9),
      );
      final memoTodayReminder = MemoModel(
        id: 'm2',
        userId: 'test_user_id',
        title: 'リマインダー15日',
        content: '午後の予定',
        createdAt: DateTime(2026, 6, 10, 9),
        updatedAt: DateTime(2026, 6, 10, 9),
        reminderAt: DateTime(2026, 6, 15, 14),
      );
      final memoPastReminder = MemoModel(
        id: 'm3',
        userId: 'test_user_id',
        title: '期限切れ12日',
        content: '期限切れ内容',
        createdAt: DateTime(2026, 6, 11, 9),
        updatedAt: DateTime(2026, 6, 11, 9),
        reminderAt: DateTime(2026, 6, 12, 8),
      );

      when(() => mockMemoRepository.watchAllMemos(any())).thenAnswer(
        (_) => Stream.value([
          memoTodayRegular,
          memoTodayReminder,
          memoPastReminder,
        ]),
      );
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer(
        (_) => Stream.value([
          memoTodayRegular,
          memoTodayReminder,
          memoPastReminder,
        ]),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
            clockProvider.overrideWithValue(() => fixedNow),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            locale: const Locale('ja'),
            home: MemoScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // リスト表示でアクティブと期限切れのリマインダーバッジが表示されていること
      check(find.text('2026/6/15 14:00')).findsOne();
      check(find.text('2026/6/12 08:00 (期限切れ)')).findsOne();

      // カレンダー表示へ切り替え
      await tester.tap(find.byIcon(Icons.calendar_month));
      await tester.pumpAndSettle();

      check(find.byIcon(Icons.view_list)).findsOne();
      check(find.byType(MemoCalendarView)).findsOne();
      check(find.text('2026/6/15')).findsOne();
      check(find.text('2件のメモ')).findsOne();
      check(find.text('通常メモ15日')).findsOne();
      await tester.dragUntilVisible(
        find.text('リマインダー15日'),
        find.byType(CustomScrollView),
        const Offset(0, -100),
      );
      check(find.text('リマインダー15日')).findsOne();
      check(find.text('期限切れ12日')).findsNothing();

      // カレンダー表示中のメモカードタップで編集シートが開くことを確認
      await tester.tap(find.text('リマインダー15日'));
      await tester.pumpAndSettle();
      check(find.text('メモを編集')).findsOne();
      Navigator.of(tester.element(find.text('メモを編集'))).pop();
      await tester.pumpAndSettle();

      // カレンダー先頭が見える位置まで戻してから12日をタップして選択日を更新
      await tester.dragUntilVisible(
        find.byIcon(Icons.chevron_right),
        find.byType(CustomScrollView),
        const Offset(0, 100),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('12').first);
      await tester.pumpAndSettle();
      check(find.text('2026/6/12')).findsOne();
      check(find.text('1件のメモ')).findsOne();
      await tester.dragUntilVisible(
        find.text('期限切れ12日'),
        find.byType(CustomScrollView),
        const Offset(0, -100),
      );
      check(find.text('期限切れ12日')).findsOne();

      // メモがない20日をタップして空表示を確認
      await tester.dragUntilVisible(
        find.text('20').first,
        find.byType(CustomScrollView),
        const Offset(0, 100),
      );
      await tester.tap(find.text('20').first);
      await tester.pumpAndSettle();
      check(find.text('0件のメモ')).findsOne();
      await tester.dragUntilVisible(
        find.text('この日のメモはありません'),
        find.byType(CustomScrollView),
        const Offset(0, -100),
      );
      check(find.text('この日のメモはありません')).findsOne();

      // フォーマット切替（月 -> 2週間 -> 週）
      await tester.dragUntilVisible(
        find.text('月'),
        find.byType(CustomScrollView),
        const Offset(0, 100),
      );
      await tester.tap(find.text('月'));
      await tester.pumpAndSettle();
      check(find.text('2週間')).findsOne();

      await tester.tap(find.text('2週間'));
      await tester.pumpAndSettle();
      check(find.text('週')).findsOne();

      // ページ切り替え（onPageChanged）
      await tester.tap(find.byIcon(Icons.chevron_right));
      await tester.pumpAndSettle();

      // リスト表示へ戻る
      await tester.tap(find.byIcon(Icons.view_list));
      await tester.pumpAndSettle();
      check(find.byType(MemoCalendarView)).findsNothing();
      check(find.byType(ReorderableListView)).findsOne();
    });

    testWidgets('カレンダー上の範囲外日付クランプ・地域コードフォールバック・カードタップと削除が動作すること', (
      tester,
    ) async {
      final memo1 = MemoModel(
        id: 'cal-1',
        userId: 'test_user_id',
        title: 'カレンダーメモ',
        content: '内容',
        createdAt: DateTime(2019, 12, 31, 9),
        updatedAt: DateTime(2019, 12, 31, 9),
      );
      final dismissedIds = <String>[];
      MemoModel? tappedMemo;

      // 1. 2020年未満の日付クランプ + locale の言語コードフォールバック (en_ZZ -> en)
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clockProvider.overrideWithValue(() => DateTime(2019, 12, 31, 10)),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('en', 'ZZ'), Locale('en', 'US')],
            locale: const Locale('en', 'ZZ'),
            home: Scaffold(
              body: MemoCalendarView(
                memos: [memo1],
                selectedDate: DateTime(2019, 12, 31),
                onDateSelected: (_) {},
                onMemoTap: (m) => tappedMemo = m,
                onMemoDismiss: (m) async {
                  dismissedIds.add(m.id);
                  return true;
                },
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      check(
        Localizations.localeOf(tester.element(find.byType(MemoCalendarView))),
      ).equals(const Locale('en', 'ZZ'));
      final enFallbackCalendar = tester.widget<TableCalendar<MemoModel>>(
        find.byType(TableCalendar<MemoModel>),
      );
      check(enFallbackCalendar.locale).equals('en');

      // 2. 2046年超過の日付クランプ + currentDay + 未対応ロケール時の null フォールバック + タップ/削除操作
      final futureMemo = MemoModel(
        id: 'cal-2',
        userId: 'test_user_id',
        title: '未来メモ',
        content: '未来内容',
        createdAt: DateTime(2046, 12, 31, 9),
        updatedAt: DateTime(2046, 12, 31, 9),
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clockProvider.overrideWithValue(() => DateTime(2036, 1, 5, 10)),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Builder(
              builder: (context) => Localizations.override(
                context: context,
                locale: const Locale('zz'),
                child: Scaffold(
                  body: MemoCalendarView(
                    memos: [futureMemo],
                    selectedDate: DateTime(2047, 1, 5),
                    onDateSelected: (_) {},
                    onMemoTap: (m) => tappedMemo = m,
                    onMemoDismiss: (m) async {
                      dismissedIds.add(m.id);
                      return true;
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final zzCalendar = tester.widget<TableCalendar<MemoModel>>(
        find.byType(TableCalendar<MemoModel>),
      );
      check(zzCalendar.locale).isNull();
      check(zzCalendar.currentDay).equals(DateTime.utc(2036, 1, 5));

      // カードが画面内に見えるまでスクロールしてからタップ・削除
      final cardFinder = find.text('未来メモ');
      await tester.dragUntilVisible(
        cardFinder,
        find.byType(CustomScrollView),
        const Offset(0, -100),
      );
      await tester.tap(cardFinder);
      await tester.pumpAndSettle();
      check(tappedMemo?.id).equals('cal-2');

      final deleteIcon = find.byIcon(Icons.delete_outline).first;
      await tester.dragUntilVisible(
        deleteIcon,
        find.byType(CustomScrollView),
        const Offset(0, -100),
      );
      await tester.tap(deleteIcon);
      await tester.pumpAndSettle();
      check(dismissedIds).deepEquals(['cal-2']);

      // 2.5 共通上限より先のリマインダー日時が保存済みの場合はカレンダー上限が自動拡張されること
      final beyondLimitMemo = MemoModel(
        id: 'cal-beyond',
        userId: 'test_user_id',
        title: '上限超過リマインダーメモ',
        content: '2050年の予定',
        createdAt: DateTime(2026, 6, 15, 9),
        updatedAt: DateTime(2026, 6, 15, 9),
        reminderAt: DateTime(2050, 3, 15, 9),
      );
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('calendar-beyond-limit'),
          overrides: [
            clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 10)),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: MemoCalendarView(
                memos: [beyondLimitMemo],
                selectedDate: DateTime(2050, 3, 15),
                onDateSelected: (_) {},
                onMemoTap: (_) {},
                onMemoDismiss: (_) async => true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final extendedCalendar = tester.widget<TableCalendar<MemoModel>>(
        find.byType(TableCalendar<MemoModel>),
      );
      check(extendedCalendar.lastDay).equals(DateTime.utc(2050, 3, 15));
      check(find.text('上限超過リマインダーメモ')).findsOne();

      // 3. eventLoader は UTC 日キーを .toLocal() でズラさず参照し、onDateSelected は端末暦日を返すこと
      final june10Memo = MemoModel(
        id: 'cal-10',
        userId: 'test_user_id',
        title: '6月10日メモ',
        content: '内容10',
        createdAt: DateTime(2026, 6, 10, 9),
        updatedAt: DateTime(2026, 6, 10, 9),
        reminderAt: DateTime(2026, 6, 10, 14),
      );
      final selectedDates = <DateTime>[];
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 10)),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            locale: const Locale('ja'),
            home: Scaffold(
              body: MemoCalendarView(
                memos: [june10Memo],
                selectedDate: DateTime(2026, 6, 15),
                onDateSelected: selectedDates.add,
                onMemoTap: (_) {},
                onMemoDismiss: (_) async => true,
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final calendar = tester.widget<TableCalendar<MemoModel>>(
        find.byType(TableCalendar<MemoModel>),
      );
      // .toLocal() が掛かると JST では翌日にズレる 20:00Z を渡しても 6月10日のキーで引けること
      final utcDay = DateTime.utc(2026, 6, 10, 20);
      final expectedLocalDay = Platform.environment['TZ'] == 'Asia/Tokyo'
          ? DateTime(2026, 6, 11, 5)
          : utcDay.toLocal();
      check(utcDay.toLocal()).equals(expectedLocalDay);
      final loadedMemos = calendar.eventLoader?.call(utcDay);
      check(loadedMemos)
          .isNotNull()
          .has((memos) => memos.map((memo) => memo.id).toList(), 'メモIDリスト')
          .deepEquals(['cal-10']);

      await tester.tap(find.text('10').first);
      await tester.pumpAndSettle();
      check(selectedDates.length).equals(1);
      check(selectedDates.single.isUtc).isFalse();
      check(selectedDates.single).equals(DateTime(2026, 6, 10));
    });

    testWidgets('ボトムシートでリマインダー新規設定（日付/時刻ピッカー、クリア、初期日付候補、保存）ができること', (
      tester,
    ) async {
      final fixedNow = DateTime(2026, 6, 15, 10);
      final fakeNotifier = _TestNotificationNotifier(
        const NotificationState.data(
          authorizationStatus: AuthorizationStatus.authorized,
        ),
      );

      when(
        () => mockMemoRepository.addMemo(
          any(),
          any(),
          any(),
          category: any(named: 'category'),
          reminderAt: any(named: 'reminderAt'),
        ),
      ).thenAnswer((_) async {});
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value([]));

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
            clockProvider.overrideWithValue(() => fixedNow),
            notificationProvider.overrideWith(() => fakeNotifier),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: MemoScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // カレンダー表示に切り替えて20日を選択してからFABを押す（initialReminderDate = 6/20 の 9:00 候補）
      await tester.tap(find.byIcon(Icons.calendar_month));
      await tester.pumpAndSettle();
      await tester.tap(find.text('20').first);
      await tester.pumpAndSettle();
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();

      // タイトル未入力で保存しても addMemo は呼ばれないこと
      final saveButton = find.text('保存');
      await tester.dragUntilVisible(
        saveButton,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -100),
      );
      await tester.tap(saveButton);
      await tester.pumpAndSettle();
      verifyNever(
        () => mockMemoRepository.addMemo(
          any(),
          any(),
          any(),
          category: any(named: 'category'),
          reminderAt: any(named: 'reminderAt'),
        ),
      );

      // タイトルと内容を入力
      final titleField = find.widgetWithText(TextField, 'タイトル');
      await tester.dragUntilVisible(
        titleField,
        find.byType(SingleChildScrollView).last,
        const Offset(0, 100),
      );
      await tester.enterText(titleField, 'リマインダー付き新規');
      await tester.enterText(find.widgetWithText(TextField, '内容'), '予約内容');

      // リマインダーを有効化 -> カレンダー選択日 2026/06/20 09:00 が設定されること
      final reminderSwitch = find.byType(SwitchListTile);
      await tester.dragUntilVisible(
        reminderSwitch,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -100),
      );
      await tester.tap(reminderSwitch);
      await tester.pumpAndSettle();
      check(find.text('日付: 2026/06/20')).findsOne();
      check(find.text('時刻: 09:00')).findsOne();
      check(fakeNotifier.requestPermissionCallCount).equals(0);

      // 解除ボタンで一度クリアできること
      final clearButton = find.text('解除');
      await tester.dragUntilVisible(
        clearButton,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -100),
      );
      await tester.tap(clearButton);
      await tester.pumpAndSettle();
      check(find.text('日付: 2026/06/20')).findsNothing();

      // 再度有効化し、日付ピッカーと時刻ピッカーを開く
      await tester.dragUntilVisible(
        reminderSwitch,
        find.byType(SingleChildScrollView).last,
        const Offset(0, 100),
      );
      await tester.tap(reminderSwitch);
      await tester.pumpAndSettle();

      final dateButton = find.textContaining('日付:');
      await tester.dragUntilVisible(
        dateButton,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -100),
      );
      await tester.tap(dateButton);
      await tester.pumpAndSettle();
      await tester.tap(
        find.descendant(
          of: find.byType(DatePickerDialog),
          matching: find.text('22'),
        ),
      );
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      check(find.text('日付: 2026/06/22')).findsOne();

      final timeButton = find.textContaining('時刻:');
      await tester.dragUntilVisible(
        timeButton,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -100),
      );
      await tester.tap(timeButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final timeFields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(timeFields.at(0), '10');
      await tester.enterText(timeFields.at(1), '30');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      check(find.text('時刻: 10:30')).findsOne();

      // 保存実行で reminderAt 付きで addMemo が呼ばれること
      await tester.dragUntilVisible(
        saveButton,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -100),
      );
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      final captured = verify(
        () => mockMemoRepository.addMemo(
          'リマインダー付き新規',
          '予約内容',
          'test_user_id',
          reminderAt: captureAny(named: 'reminderAt'),
        ),
      ).captured;
      check(captured.single).equals(DateTime(2026, 6, 22, 10, 30));
    });

    testWidgets('既存メモ編集時に過去日時バリデーション・ピッカー下限補正・更新保存が動作すること', (tester) async {
      final fixedNow = DateTime(2026, 6, 15, 10);
      final expiredMemo = MemoModel(
        id: 'edit-1',
        userId: 'test_user_id',
        title: '既存メモ',
        content: '古い内容',
        category: MemoCategory.work,
        createdAt: DateTime(2026, 6, 10, 9),
        updatedAt: DateTime(2026, 6, 10, 9),
        reminderAt: DateTime(2026, 6, 14, 9),
      );

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([expiredMemo]));
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value([expiredMemo]));
      when(
        () => mockMemoRepository.updateMemo(
          any(),
          any(),
          any(),
          any(),
          category: any(named: 'category'),
          reminderAt: any(named: 'reminderAt'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
            clockProvider.overrideWithValue(() => fixedNow),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: MemoScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // メモカードをタップして編集シートを開く
      await tester.tap(find.text('既存メモ'));
      await tester.pumpAndSettle();
      check(find.text('メモを編集')).findsOne();

      // 1. 既存の期限切れリマインダーを変えずにタイトルだけ編集したときは保存できること
      final titleField = find.widgetWithText(TextField, 'タイトル');
      await tester.enterText(titleField, 'タイトルのみ更新');
      final saveButton = find.text('保存');
      await tester.dragUntilVisible(
        saveButton,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -150),
      );
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      verify(
        () => mockMemoRepository.updateMemo(
          'edit-1',
          'タイトルのみ更新',
          '古い内容',
          'test_user_id',
          category: const Value(MemoCategory.work),
          reminderAt: Value<DateTime?>(DateTime(2026, 6, 14, 9)),
        ),
      ).called(1);
      clearInteractions(mockMemoRepository);

      // 2. 再度編集を開き、リマインダー時刻を別の過去時刻へ変更して保存するとエラーになり更新されないこと
      await tester.tap(find.text('既存メモ'));
      await tester.pumpAndSettle();
      final timeButton = find.textContaining('時刻:');
      await tester.dragUntilVisible(
        timeButton,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -100),
      );
      await tester.tap(timeButton);
      await tester.pumpAndSettle();
      await tester.tap(find.byIcon(Icons.keyboard_outlined));
      await tester.pumpAndSettle();
      final timeFields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextFormField),
      );
      await tester.enterText(timeFields.at(0), '08');
      await tester.enterText(timeFields.at(1), '30');
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        saveButton,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -150),
      );
      await tester.tap(saveButton);
      await tester.pumpAndSettle();
      check(find.text('現在より後の日時を選択してください')).findsOne();
      verifyNever(
        () => mockMemoRepository.updateMemo(
          any(),
          any(),
          any(),
          any(),
          category: any(named: 'category'),
          reminderAt: any(named: 'reminderAt'),
        ),
      );

      // 3. 過去日時でも日付ピッカーが安全に今日以降に補正されて開き、未来日に変えると更新保存できること
      final dateButton = find.textContaining('日付:');
      await tester.dragUntilVisible(
        dateButton,
        find.byType(SingleChildScrollView).last,
        const Offset(0, 100),
      );
      await tester.tap(dateButton);
      await tester.pumpAndSettle();
      await tester.tap(find.text('16'));
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        titleField,
        find.byType(SingleChildScrollView).last,
        const Offset(0, 150),
      );
      await tester.enterText(titleField, '更新後タイトル');

      await tester.dragUntilVisible(
        saveButton,
        find.byType(SingleChildScrollView).last,
        const Offset(0, -150),
      );
      await tester.tap(saveButton);
      await tester.pumpAndSettle();

      verify(
        () => mockMemoRepository.updateMemo(
          'edit-1',
          '更新後タイトル',
          '古い内容',
          'test_user_id',
          category: const Value(MemoCategory.work),
          reminderAt: Value<DateTime?>(DateTime(2026, 6, 16, 8, 30)),
        ),
      ).called(1);
    });

    testWidgets('リマインダー有効時の通知権限リクエスト・拒否時バナー・設定アプリ遷移・初期候補計算が動作すること', (
      tester,
    ) async {
      final methodCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel('com.spencerccf.app_settings/methods'),
            (methodCall) async {
              methodCalls.add(methodCall);
              return null;
            },
          );
      addTearDown(() {
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(
              const MethodChannel('com.spencerccf.app_settings/methods'),
              null,
            );
      });

      // 1. notDetermined -> requestPermission後にdenied -> 設定を開くボタンタップ
      final requestToDeniedNotifier = _TestNotificationNotifier(
        const NotificationState.data(
          authorizationStatus: AuthorizationStatus.notDetermined,
        ),
        statusAfterRequest: AuthorizationStatus.denied,
      );
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 14)),
            notificationProvider.overrideWith(() => requestToDeniedNotifier),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: MemoFormBottomSheet(
                initialReminderDate: DateTime(2026, 6, 15),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byType(SwitchListTile),
        find.byType(SingleChildScrollView),
        const Offset(0, -100),
      );
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();

      check(requestToDeniedNotifier.requestPermissionCallCount).equals(1);
      // 当日14時でinitialReminderDateが同日の場合、15:00(+1時間)が選ばれること
      check(find.text('時刻: 15:00')).findsOne();
      check(find.text('リマインダー通知を使うには通知の許可が必要です')).findsOne();

      final openSettingsButton = find.text('設定を開く');
      await tester.dragUntilVisible(
        openSettingsButton,
        find.byType(SingleChildScrollView),
        const Offset(0, -100),
      );
      await tester.tap(openSettingsButton);
      await tester.pumpAndSettle();
      check(methodCalls.isNotEmpty).isTrue();

      // 2. 既に denied 状態の場合は requestPermission を再呼び出しせず警告表示、OFFにすると消える
      final alreadyDeniedNotifier = _TestNotificationNotifier(
        const NotificationState.data(
          authorizationStatus: AuthorizationStatus.denied,
        ),
      );
      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('already-denied-scope'),
          overrides: [
            clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 14)),
            notificationProvider.overrideWith(() => alreadyDeniedNotifier),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: MemoFormBottomSheet(
                key: const ValueKey('denied-sheet'),
                initialReminderDate: DateTime(2026, 6, 10),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.dragUntilVisible(
        find.byType(SwitchListTile),
        find.byType(SingleChildScrollView),
        const Offset(0, -100),
      );
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      check(alreadyDeniedNotifier.requestPermissionCallCount).equals(0);
      check(find.text('リマインダー通知を使うには通知の許可が必要です')).findsOne();

      // 権限状態が許可へ更新された場合は即座に拒否バナーが消えること
      alreadyDeniedNotifier.setAuthorizationStatus(
        AuthorizationStatus.authorized,
      );
      await tester.pumpAndSettle();
      check(find.text('リマインダー通知を使うには通知の許可が必要です')).findsNothing();

      // スイッチOFFでスイッチ自体の値が false になること
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      check(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value)
          .isFalse();
      check(find.text('リマインダー通知を使うには通知の許可が必要です')).findsNothing();
    });

    testWidgets('memoId ディープリンク: ロック解除後に編集シートが開き、絞り込み外検索と未存在エラーも動作すること', (
      tester,
    ) async {
      final memo1 = MemoModel(
        id: 'deep-1',
        userId: 'test_user_id',
        title: 'ディープリンクメモ',
        content: '詳細テキスト',
        createdAt: DateTime(2026, 6, 15, 9),
        updatedAt: DateTime(2026, 6, 15, 9),
      );
      final unlockedProvider = NotifierProvider<_TestUnlockedNotifier, bool>(
        _TestUnlockedNotifier.new,
      );

      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([memo1]));
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value([memo1]));

      final router1 = GoRouter(
        initialLocation: '/memos?memoId=deep-1',
        routes: [
          GoRoute(
            path: '/memos',
            builder: (context, state) =>
                MemoScreen(initialMemoId: state.uri.queryParameters['memoId']),
          ),
        ],
      );
      addTearDown(router1.dispose);

      late WidgetRef capturedRef;
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWith(
              (ref) => ref.watch(unlockedProvider),
            ),
          ],
          child: Consumer(
            builder: (context, ref, child) {
              capturedRef = ref;
              return MaterialApp.router(
                localizationsDelegates: [
                  MockLocalizationsDelegate(mockL10n),
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate,
                  GlobalCupertinoLocalizations.delegate,
                ],
                routerConfig: router1,
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      // ロック中は編集シートが開かないこと
      check(find.text('メモを編集')).findsNothing();

      // ロック解除後に対象メモの編集シートが開くこと
      capturedRef.read(unlockedProvider.notifier).unlock();
      await tester.pumpAndSettle();
      check(find.text('メモを編集')).findsOne();
      check(find.text('ディープリンクメモ')).findsAny();

      // 2. フィルター結果に含まれないがローカルDBには存在する場合のフォールバック取得
      final hiddenMemo = MemoModel(
        id: 'hidden-2',
        userId: 'test_user_id',
        title: '隠しメモ',
        content: 'ローカル検索ヒット',
        createdAt: DateTime(2026, 6, 15, 9),
        updatedAt: DateTime(2026, 6, 15, 9),
      );
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value([]));
      when(() => mockMemoRepository.getLocalMemos('test_user_id'))
          .thenAnswer((_) async => [hiddenMemo]);

      final router2 = GoRouter(
        initialLocation: '/memos?memoId=hidden-2',
        routes: [
          GoRoute(
            path: '/memos',
            builder: (context, state) =>
                MemoScreen(initialMemoId: state.uri.queryParameters['memoId']),
          ),
        ],
      );
      addTearDown(router2.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
          ],
          child: MaterialApp.router(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: router2,
          ),
        ),
      );
      await tester.pumpAndSettle();
      check(find.text('メモを編集')).findsOne();
      check(find.text('隠しメモ')).findsOne();

      // 3. 存在しない memoId の場合はエラーSnackBarを表示すること
      when(() => mockMemoRepository.getLocalMemos('test_user_id'))
          .thenAnswer((_) async => []);
      final router3 = GoRouter(
        initialLocation: '/memos?memoId=missing-999',
        routes: [
          GoRoute(
            path: '/memos',
            builder: (context, state) =>
                MemoScreen(initialMemoId: state.uri.queryParameters['memoId']),
          ),
        ],
      );
      addTearDown(router3.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
          ],
          child: MaterialApp.router(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: router3,
          ),
        ),
      );
      await tester.pumpAndSettle();
      check(find.text('メモを編集')).findsNothing();
      check(find.text('対象のメモが見つかりませんでした')).findsOne();
    });

    testWidgets('memoId ディープリンク: 同一メモの再通知タップ、getLocalMemos 失敗時の再試行、 '
        'および取得中のユーザー切替抑止が動作すること', (tester) async {
      final targetMemo = MemoModel(
        id: 'deep-reuse',
        userId: 'test_user_id',
        title: '再タップ対象メモ',
        content: '再通知本文',
        createdAt: DateTime(2026, 6, 10, 9),
        updatedAt: DateTime(2026, 6, 10, 9),
      );
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value([]));

      var getLocalCallCount = 0;
      when(() => mockMemoRepository.getLocalMemos('test_user_id'))
          .thenAnswer((_) async {
            getLocalCallCount++;
            if (getLocalCallCount == 1) {
              throw Exception('DB read failed');
            }
            return [targetMemo];
          });

      final router = GoRouter(
        initialLocation: '/memos?memoId=deep-reuse',
        routes: [
          GoRoute(
            path: '/memos',
            builder: (context, state) =>
                MemoScreen(initialMemoId: state.uri.queryParameters['memoId']),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
          ],
          child: MaterialApp.router(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();

      // 1. getLocalMemos 失敗時はエラー SnackBar + 再試行ボタンが表示され、再試行で編集シートが開くこと
      check(find.text('メモを編集')).findsNothing();
      check(find.text('エラーが発生しました')).findsOne();
      verify(
        () => mockTalker.handle(
          any<Object>(),
          any<StackTrace?>(),
          '通知対象メモのローカル取得に失敗しました',
        ),
      ).called(1);

      await tester.tap(find.text('再試行'));
      await tester.pumpAndSettle();
      check(find.text('メモを編集')).findsOne();
      Navigator.of(tester.element(find.text('メモを編集'))).pop();
      await tester.pumpAndSettle();

      // 2. クエリが消えた状態で同一 memoId を再遷移しても handledMemoIdRef がリセットされ再び開けること
      router.go('/memos?memoId=deep-reuse');
      await tester.pumpAndSettle();
      check(find.text('メモを編集')).findsOne();
      Navigator.of(tester.element(find.text('メモを編集'))).pop();
      await tester.pumpAndSettle();

      // 3. getLocalMemos 待機中に別ユーザーへ切り替わったら編集シートを開かないこと
      clearInteractions(mockMemoRepository);
      final slowCompleter = Completer<List<MemoModel>>();
      when(() => mockMemoRepository.getLocalMemos('test_user_id'))
          .thenAnswer((_) => slowCompleter.future);
      final container = ProviderScope.containerOf(
        tester.element(find.byType(MemoScreen)),
      );
      router.go('/memos?memoId=deep-reuse');
      await tester.pumpAndSettle();
      verify(() => mockMemoRepository.getLocalMemos('test_user_id')).called(1);

      container.read(_testUserIdProvider.notifier).userId = 'other_user';
      slowCompleter.complete([targetMemo]);
      await tester.pumpAndSettle();
      check(find.text('メモを編集')).findsNothing();

      // 4. 通知Aの取得待機中に通知Bが来た場合、通知Aのシートが通知Bの上に後から開かないこと
      container.read(_testUserIdProvider.notifier).userId = 'test_user_id';
      await tester.pumpAndSettle();
      final memoA = MemoModel(
        id: 'deep-a',
        userId: 'test_user_id',
        title: '通知メモA',
        content: '本文A',
        createdAt: DateTime(2026, 6, 10, 9),
        updatedAt: DateTime(2026, 6, 10, 9),
      );
      final memoB = MemoModel(
        id: 'deep-b',
        userId: 'test_user_id',
        title: '通知メモB',
        content: '本文B',
        createdAt: DateTime(2026, 6, 10, 10),
        updatedAt: DateTime(2026, 6, 10, 10),
      );
      final completerA = Completer<List<MemoModel>>();
      var multiCallCount = 0;
      when(() => mockMemoRepository.getLocalMemos('test_user_id')).thenAnswer((
        _,
      ) {
        multiCallCount++;
        return multiCallCount == 1 ? completerA.future : Future.value([memoB]);
      });

      router.go('/memos?memoId=deep-a');
      await tester.pumpAndSettle();
      verify(() => mockMemoRepository.getLocalMemos('test_user_id')).called(1);

      router.go('/memos?memoId=deep-b');
      await tester.pumpAndSettle();
      check(find.text('通知メモB')).findsOne();

      completerA.complete([memoA]);
      await tester.pumpAndSettle();
      check(find.text('通知メモA')).findsNothing();
      check(find.text('通知メモB')).findsOne();
      check(find.byType(MemoFormBottomSheet)).findsOne();

      // 5. 通知Aの取得中に一覧が読み込み状態（AsyncLoading）のまま通知Bへ遷移した場合でもAで開かないこと
      Navigator.of(tester.element(find.text('通知メモB'))).pop();
      await tester.pumpAndSettle();

      final completerA2 = Completer<List<MemoModel>>();
      final loadingMemosController = StreamController<List<MemoModel>>();
      addTearDown(loadingMemosController.close);
      when(() => mockMemoRepository.getLocalMemos('test_user_id'))
          .thenAnswer((_) {
            return completerA2.future;
          });
      clearInteractions(mockMemoRepository);
      router.go('/memos?memoId=deep-a');
      await tester.pumpAndSettle();
      verify(() => mockMemoRepository.getLocalMemos('test_user_id')).called(1);

      // 一覧を AsyncLoading へ切り替えた状態で通知Bを受信し、完了した通知Aは無視され、ロード完了後にBが開くこと
      when(() => mockMemoRepository.watchAllMemos('test_user_id'))
          .thenAnswer((_) => loadingMemosController.stream);
      container.invalidate(memoProvider);
      await tester.pump();

      router.go('/memos?memoId=deep-b');
      await tester.pump();

      completerA2.complete([memoA]);
      await tester.pump();
      check(find.text('通知メモA')).findsNothing();
      check(find.byType(MemoFormBottomSheet)).findsNothing();

      loadingMemosController.add([memoB]);
      await tester.pumpAndSettle();
      check(find.byType(MemoFormBottomSheet)).findsOne();
      final sheetTitleField = tester.widget<TextField>(
        find.descendant(
          of: find.byType(MemoFormBottomSheet),
          matching: find.widgetWithText(TextField, 'タイトル'),
        ),
      );
      check(sheetTitleField.controller?.text).equals('通知メモB');
    });

    testWidgets('取得中の再ロック後再開・失敗後のユーザー切替時再試行抑止・カレンダー絞り込み後のFAB候補日補正が動作すること', (
      tester,
    ) async {
      setFixedCalendarViewport(tester);

      // 1. getLocalMemos 待機中に再ロックされた場合は保留し、再解除後に編集シートを開くこと（別ユーザーへ切替済みなら開かないこと）
      final unlockNotifier = _TestUnlockedNotifier(true);
      final unlockProvider = NotifierProvider<_TestUnlockedNotifier, bool>(
        () => unlockNotifier,
      );
      final lockMemo = MemoModel(
        id: 'lock-target',
        userId: 'test_user_id',
        title: 'ロック復帰メモ',
        content: '復帰後本文',
        createdAt: DateTime(2026, 6, 10, 9),
        updatedAt: DateTime(2026, 6, 10, 9),
      );
      final lockCompleter1 = Completer<List<MemoModel>>();
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([]));
      when(() => mockMemoRepository.getLocalMemos('test_user_id'))
          .thenAnswer((_) => lockCompleter1.future);

      final router = GoRouter(
        initialLocation: '/memos?memoId=lock-target',
        routes: [
          GoRoute(
            path: '/memos',
            builder: (context, state) =>
                MemoScreen(initialMemoId: state.uri.queryParameters['memoId']),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            ),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWith(
              (ref) => ref.watch(unlockProvider),
            ),
          ],
          child: MaterialApp.router(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            routerConfig: router,
          ),
        ),
      );
      await tester.pumpAndSettle();
      verify(() => mockMemoRepository.getLocalMemos('test_user_id')).called(1);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(MemoScreen)),
      );
      container.read(unlockProvider.notifier).lock();
      await tester.pump();
      lockCompleter1.complete([lockMemo]);
      await tester.pumpAndSettle();
      // 再ロック中は編集シートが開かないこと
      check(find.byType(MemoFormBottomSheet)).findsNothing();

      // ロック解除した瞬間に保留されていた編集シートが開くこと
      container.read(unlockProvider.notifier).unlock();
      await tester.pumpAndSettle();
      check(find.byType(MemoFormBottomSheet)).findsOne();
      check(find.text('ロック復帰メモ')).findsOne();
      Navigator.of(tester.element(find.text('ロック復帰メモ'))).pop();
      await tester.pumpAndSettle();

      // 再ロック中に別ユーザーへ切り替わってから再解除した場合は開かないこと
      final lockCompleter2 = Completer<List<MemoModel>>();
      when(() => mockMemoRepository.getLocalMemos('test_user_id'))
          .thenAnswer((_) => lockCompleter2.future);
      clearInteractions(mockMemoRepository);
      router.go('/memos?memoId=lock-target');
      await tester.pumpAndSettle();
      verify(() => mockMemoRepository.getLocalMemos('test_user_id')).called(1);

      container.read(unlockProvider.notifier).lock();
      await tester.pump();
      lockCompleter2.complete([lockMemo]);
      await tester.pumpAndSettle();
      container.read(_testUserIdProvider.notifier).userId = 'other_user';
      await tester.pump();
      container.read(unlockProvider.notifier).unlock();
      await tester.pumpAndSettle();
      check(find.byType(MemoFormBottomSheet)).findsNothing();

      // 解除直後からポストフレーム実行前までに再ロックされた場合も保留を維持し、次の解除で開くこと
      container.read(_testUserIdProvider.notifier).userId = 'test_user_id';
      await tester.pumpAndSettle();
      final lockCompleter3 = Completer<List<MemoModel>>();
      when(() => mockMemoRepository.getLocalMemos('test_user_id'))
          .thenAnswer((_) => lockCompleter3.future);
      clearInteractions(mockMemoRepository);
      router.go('/memos?memoId=lock-target');
      await tester.pumpAndSettle();
      verify(() => mockMemoRepository.getLocalMemos('test_user_id')).called(1);

      container.read(unlockProvider.notifier).lock();
      await tester.pump();
      lockCompleter3.complete([lockMemo]);
      await tester.pumpAndSettle();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        container.read(unlockProvider.notifier).lock();
      });
      container.read(unlockProvider.notifier).unlock();
      await tester.pumpAndSettle();
      check(find.byType(MemoFormBottomSheet)).findsNothing();

      container.read(unlockProvider.notifier).unlock();
      await tester.pumpAndSettle();
      check(find.byType(MemoFormBottomSheet)).findsOne();
      check(find.text('ロック復帰メモ')).findsOne();
      Navigator.of(tester.element(find.text('ロック復帰メモ'))).pop();
      await tester.pumpAndSettle();

      // 解除直後からポストフレーム実行前までに別ユーザーへ切り替わった場合は古い保留のみ破棄されること
      final lockCompleter4 = Completer<List<MemoModel>>();
      when(() => mockMemoRepository.getLocalMemos('test_user_id'))
          .thenAnswer((_) => lockCompleter4.future);
      clearInteractions(mockMemoRepository);
      router.go('/memos?memoId=lock-target');
      await tester.pumpAndSettle();
      verify(() => mockMemoRepository.getLocalMemos('test_user_id')).called(1);

      container.read(unlockProvider.notifier).lock();
      await tester.pump();
      lockCompleter4.complete([lockMemo]);
      await tester.pumpAndSettle();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        container.read(_testUserIdProvider.notifier).userId = 'other_user';
      });
      container.read(unlockProvider.notifier).unlock();
      await tester.pumpAndSettle();
      check(find.byType(MemoFormBottomSheet)).findsNothing();

      container.read(_testUserIdProvider.notifier).userId = 'test_user_id';
      container.read(unlockProvider.notifier).lock();
      await tester.pump();
      container.read(unlockProvider.notifier).unlock();
      await tester.pumpAndSettle();
      check(find.byType(MemoFormBottomSheet)).findsNothing();

      // 2. 取得失敗後に別ユーザーへ切り替えた状態で「再試行」を押しても、旧ユーザーの再取得を実行しないこと
      container.read(_testUserIdProvider.notifier).userId = 'test_user_id';
      await tester.pumpAndSettle();
      clearInteractions(mockMemoRepository);
      when(() => mockMemoRepository.getLocalMemos('test_user_id'))
          .thenThrow(Exception('temporary local error'));
      router.go('/memos?memoId=retry-guard');
      await tester.pumpAndSettle();
      check(find.text('再試行')).findsOne();

      container.read(_testUserIdProvider.notifier).userId = 'other_user';
      await tester.pump();
      check(find.text('再試行').hitTestable()).findsOne();
      await tester.tap(find.text('再試行'));
      await tester.pumpAndSettle();
      verifyNever(() => mockMemoRepository.getLocalMemos('other_user'));
      verify(() => mockMemoRepository.getLocalMemos('test_user_id')).called(1);

      // 3. カレンダーで2050年を選択後に検索でそのメモが除外された場合、FABの初期候補日が2036/12/31に補正されること
      final calendarFutureMemo = MemoModel(
        id: 'cal-2050',
        userId: 'test_user_id',
        title: '遠い予定メモ',
        content: '内容',
        createdAt: DateTime(2026, 6, 15, 9),
        updatedAt: DateTime(2026, 6, 15, 9),
        reminderAt: DateTime(2050, 3, 15, 9),
      );
      when(() => mockMemoRepository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value([calendarFutureMemo]));
      when(
        () => mockMemoRepository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value([]));

      await tester.pumpWidget(
        ProviderScope(
          key: const ValueKey('calendar-fab-clamp'),
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
            clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 10)),
            notificationProvider.overrideWith(
              () => _TestNotificationNotifier(
                const NotificationState.data(
                  authorizationStatus: AuthorizationStatus.authorized,
                ),
              ),
            ),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: const [Locale('ja')],
            locale: const Locale('ja'),
            home: MemoScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.calendar_month));
      await tester.pumpAndSettle();
      final futureCalendar = tester.widget<TableCalendar<MemoModel>>(
        find.byType(TableCalendar<MemoModel>),
      );
      check(futureCalendar.lastDay).equals(DateTime.utc(2050, 3, 15));
      futureCalendar.onDaySelected?.call(
        DateTime.utc(2050, 3, 15),
        DateTime.utc(2050, 3, 15),
      );
      await tester.pumpAndSettle();
      check(find.text('2050/3/15')).findsOne();

      // 検索で遠い予定メモを除外し、カレンダー上限が基準上限（2036/12/31）に戻った状態でFABをタップ
      await tester.enterText(find.widgetWithText(TextField, '検索...'), '存在しない');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();

      await tester.tap(find.text('メモを追加'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      check(find.text('日付: 2036/12/31')).findsOne();
    });

    testWidgets(
      'ボトムシート: 既存リマインダー時の権限拒否警告、年末/上限日付補正、保存失敗表示、外タップ退場時の誤pop防止が動作すること',
      (tester) async {
        setFixedCalendarViewport(tester);

        // 1. 既存リマインダー付きメモで既に denied ならスイッチ操作前から警告が表示され、日付上限もクランプされる
        final farFutureMemo = MemoModel(
          id: 'far-1',
          userId: 'test_user_id',
          title: '遠未来メモ',
          content: '内容',
          createdAt: DateTime(2026, 6, 15, 9),
          updatedAt: DateTime(2026, 6, 15, 9),
          reminderAt: DateTime(2050, 1, 1, 9),
        );
        final deniedNotifier = _TestNotificationNotifier(
          const NotificationState.data(
            authorizationStatus: AuthorizationStatus.denied,
          ),
          statusAfterRefresh: AuthorizationStatus.authorized,
        );

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('sheet-denied'),
            overrides: [
              clockProvider.overrideWithValue(
                () => DateTime(2035, 12, 31, 23, 30),
              ),
              notificationProvider.overrideWith(() => deniedNotifier),
            ],
            child: MaterialApp(
              localizationsDelegates: [
                MockLocalizationsDelegate(mockL10n),
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('ja')],
              locale: const Locale('ja'),
              home: Scaffold(body: MemoFormBottomSheet(memo: farFutureMemo)),
            ),
          ),
        );
        await tester.pumpAndSettle();

        check(find.text('リマインダー通知を使うには通知の許可が必要です')).findsOne();
        check(deniedNotifier.requestPermissionCallCount).equals(0);

        // 既存の上限超えリマインダー日（2050/01/01）は保持され、ピッカーを開いてOKしても上書きされないこと
        await tester.tap(find.textContaining('日付:'));
        await tester.pumpAndSettle();
        final preservedDialog = tester.widget<DatePickerDialog>(
          find.byType(DatePickerDialog),
        );
        check(preservedDialog.initialDate).equals(DateTime(2050));
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        check(find.text('日付: 2050/01/01')).findsOne();
        check(find.text('時刻: 09:00')).findsOne();

        // アプリ復帰（設定で通知許可後）に権限再取得が走り、拒否バナーが消えること
        for (final lifecycleState in const [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
        ]) {
          tester.binding.handleAppLifecycleStateChanged(lifecycleState);
          await tester.pump();
        }
        await tester.pumpAndSettle();
        check(deniedNotifier.refreshPermissionCallCount).equals(0);

        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        check(deniedNotifier.refreshPermissionCallCount).equals(1);
        check(find.text('リマインダー通知を使うには通知の許可が必要です')).findsNothing();

        // カレンダーから引き継いだ上限超え候補日（2050/01/01）は新規ピッカーでも保持され、候補日なしの新規作成時は共通上限日（2045/12/31）になること
        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('sheet-new-calendar-future'),
            overrides: [
              clockProvider.overrideWithValue(
                () => DateTime(2035, 12, 31, 23, 30),
              ),
              notificationProvider.overrideWith(
                () => _TestNotificationNotifier(
                  const NotificationState.data(
                    authorizationStatus: AuthorizationStatus.authorized,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: [
                MockLocalizationsDelegate(mockL10n),
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('ja')],
              locale: const Locale('ja'),
              home: Scaffold(
                body: MemoFormBottomSheet(initialReminderDate: DateTime(2050)),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(SwitchListTile));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('日付:'));
        await tester.pumpAndSettle();
        final calendarFutureDialog = tester.widget<DatePickerDialog>(
          find.byType(DatePickerDialog),
        );
        check(calendarFutureDialog.initialDate).equals(DateTime(2050));
        check(calendarFutureDialog.lastDate).equals(DateTime(2050));
        await tester.tap(find.text('OK'));
        await tester.pumpAndSettle();
        check(find.text('日付: 2050/01/01')).findsOne();

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('sheet-new-default-limit'),
            overrides: [
              clockProvider.overrideWithValue(
                () => DateTime(2035, 12, 31, 23, 30),
              ),
              notificationProvider.overrideWith(
                () => _TestNotificationNotifier(
                  const NotificationState.data(
                    authorizationStatus: AuthorizationStatus.authorized,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: [
                MockLocalizationsDelegate(mockL10n),
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              supportedLocales: const [Locale('ja')],
              locale: const Locale('ja'),
              home: Scaffold(body: MemoFormBottomSheet()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byType(SwitchListTile));
        await tester.pumpAndSettle();
        await tester.tap(find.textContaining('日付:'));
        await tester.pumpAndSettle();
        final newDefaultDialog = tester.widget<DatePickerDialog>(
          find.byType(DatePickerDialog),
        );
        check(newDefaultDialog.initialDate).equals(DateTime(2036));
        check(newDefaultDialog.lastDate).equals(DateTime(2045, 12, 31));
        await tester.tap(find.text('キャンセル'));
        await tester.pumpAndSettle();

        // 2. 保存例外時は入力を保持したままフォーム内にエラーを表示し閉じないこと
        when(
          () => mockMemoRepository.addMemo(
            any(),
            any(),
            any(),
            category: any(named: 'category'),
            reminderAt: any(named: 'reminderAt'),
          ),
        ).thenThrow(Exception('Save DB failed'));

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('sheet-error'),
            overrides: [
              currentUserIdProvider.overrideWithValue('test_user_id'),
              memoRepositoryProvider.overrideWithValue(mockMemoRepository),
              loggerProvider.overrideWithValue(mockTalker),
              clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 10)),
              notificationProvider.overrideWith(
                () => _TestNotificationNotifier(
                  const NotificationState.data(
                    authorizationStatus: AuthorizationStatus.authorized,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: [
                MockLocalizationsDelegate(mockL10n),
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: Scaffold(body: MemoFormBottomSheet()),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.widgetWithText(TextField, 'タイトル'), '残る入力');
        await tester.tap(find.text('保存'));
        await tester.pumpAndSettle();

        check(find.text('エラーが発生しました')).findsOne();
        check(find.text('残る入力')).findsOne();
        verify(
          () => mockTalker.handle(
            any<Object>(),
            any<StackTrace?>(),
            'メモの保存に失敗しました',
          ),
        ).called(1);

        // 3. 保存待機中にモーダル外タップでシートを閉じた場合、完了時に下のルートを誤って pop しないこと
        final saveCompleter = Completer<void>();
        when(
          () => mockMemoRepository.addMemo(
            any(),
            any(),
            any(),
            category: any(named: 'category'),
            reminderAt: any(named: 'reminderAt'),
          ),
        ).thenAnswer((_) => saveCompleter.future);

        await tester.pumpWidget(
          ProviderScope(
            key: const ValueKey('sheet-pop'),
            overrides: [
              currentUserIdProvider.overrideWithValue('test_user_id'),
              memoRepositoryProvider.overrideWithValue(mockMemoRepository),
              loggerProvider.overrideWithValue(mockTalker),
              clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 10)),
              notificationProvider.overrideWith(
                () => _TestNotificationNotifier(
                  const NotificationState.data(
                    authorizationStatus: AuthorizationStatus.authorized,
                  ),
                ),
              ),
            ],
            child: MaterialApp(
              localizationsDelegates: [
                MockLocalizationsDelegate(mockL10n),
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: Scaffold(
                body: Builder(
                  builder: (context) => Column(
                    children: [
                      const Text('下層画面タイトル'),
                      ElevatedButton(
                        onPressed: () =>
                            unawaited(showMemoFormBottomSheet(context)),
                        child: const Text('開く'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.text('開く'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.widgetWithText(TextField, 'タイトル'),
          '非同期保存テスト',
        );
        await tester.tap(find.text('保存'));
        await tester.pump();
        verify(() => mockMemoRepository.addMemo('非同期保存テスト', '', 'test_user_id'))
            .called(1);

        // 保存中にシートをポップさせてから保存完了させる
        Navigator.of(tester.element(find.byType(MemoFormBottomSheet))).pop();
        await tester.pump();
        saveCompleter.complete();
        await tester.pumpAndSettle();

        check(find.text('下層画面タイトル')).findsOne();
      },
    );

    testWidgets('MemoCard: 期限到達時のタイマー再描画およびアプリ復帰時に期限切れ表示へ更新されること', (
      tester,
    ) async {
      // 1. タイマー到達前の早期発火時は残り時間で再設定され、期限到来時に自動更新されること
      var currentNow = DateTime(2026, 6, 15, 10);
      final timerMemo = MemoModel(
        id: 'timer-card',
        userId: 'test_user_id',
        title: 'タイマー更新カード',
        content: '本文',
        createdAt: DateTime(2026, 6, 15, 9),
        updatedAt: DateTime(2026, 6, 15, 9),
        reminderAt: DateTime(2026, 6, 15, 10, 0, 5),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [clockProvider.overrideWithValue(() => currentNow)],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: MemoCard(
                index: 0,
                memo: timerMemo,
                canReorder: false,
                onDismiss: () async => true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      check(find.text('2026/6/15 10:00')).findsOne();

      // 初回タイマー発火時点でもまだ期限前（10:00:03）なら残り時間で再設定されること
      currentNow = DateTime(2026, 6, 15, 10, 0, 3);
      await tester.pump(const Duration(seconds: 6));
      check(find.text('2026/6/15 10:00')).findsOne();
      check(find.text('2026/6/15 10:00 (期限切れ)')).findsNothing();

      currentNow = DateTime(2026, 6, 15, 10, 0, 6);
      await tester.pump(const Duration(seconds: 3));
      check(find.text('2026/6/15 10:00 (期限切れ)')).findsOne();

      // 2. バックグラウンドからの復帰（AppLifecycleState.resumed）で再判定されること
      var lifecycleNow = DateTime(2026, 6, 15, 10);
      final resumeMemo = MemoModel(
        id: 'resume-card',
        userId: 'test_user_id',
        title: '復帰更新カード',
        content: '本文',
        createdAt: DateTime(2026, 6, 15, 9),
        updatedAt: DateTime(2026, 6, 15, 9),
        reminderAt: DateTime(2026, 6, 15, 12),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [clockProvider.overrideWithValue(() => lifecycleNow)],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: MemoCard(
                index: 0,
                memo: resumeMemo,
                canReorder: false,
                onDismiss: () async => true,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      check(find.text('2026/6/15 12:00')).findsOne();

      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      lifecycleNow = DateTime(2026, 6, 15, 12, 5);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();

      check(find.text('2026/6/15 12:00 (期限切れ)')).findsOne();
    });

    testWidgets('AppBarのレポート出力ボタンをタップすると/report-exportへ遷移すること', (tester) async {
      setFixedCalendarViewport(tester);
      String? pushedLocation;
      final router = GoRouter(
        initialLocation: '/memos',
        routes: [
          GoRoute(
            path: '/memos',
            builder: (context, state) => const MemoScreen(),
          ),
          GoRoute(
            path: '/report-export',
            builder: (context, state) {
              pushedLocation = state.uri.toString();
              return const Scaffold(body: Text('PdfExport Destination'));
            },
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
          ],
          child: MaterialApp.router(
            routerConfig: router,
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.byKey(const Key('memo_export_report_button')));
      await tester.pumpAndSettle();

      check(find.text('PdfExport Destination')).findsOne();
      check(pushedLocation).equals('/report-export?source=memos');
    });
  });

  group('MemoFormBottomSheet AI構造化出力スキャン', () {
    late _MockImagePickerService mockImagePicker;
    late _MockDocumentScannerService mockScanner;

    setUp(() {
      mockImagePicker = _MockImagePickerService();
      mockScanner = _MockDocumentScannerService();
    });

    Future<ProviderContainer> pumpAiScanForm(
      WidgetTester tester, {
      MemoModel? memo,
      bool isOnline = true,
      bool useMutableUserId = false,
      bool useMutableOnline = false,
      AiScanState? initialAiScanState,
    }) async {
      setFixedCalendarViewport(tester);
      final container = ProviderContainer(
        overrides: [
          if (useMutableUserId)
            currentUserIdProvider.overrideWith(
              (ref) => ref.watch(_testUserIdProvider),
            )
          else
            currentUserIdProvider.overrideWithValue('test_user_id'),
          memoRepositoryProvider.overrideWithValue(mockMemoRepository),
          if (useMutableOnline)
            isOnlineProvider.overrideWith(
              (ref) => ref.watch(_testIsOnlineProvider),
            )
          else
            isOnlineProvider.overrideWithValue(isOnline),
          loggerProvider.overrideWithValue(mockTalker),
          isAppUnlockedProvider.overrideWithValue(true),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 10)),
          imagePickerServiceProvider.overrideWithValue(mockImagePicker),
          documentScannerServiceProvider.overrideWithValue(mockScanner),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: MemoFormBottomSheet(
                memo: memo,
                initialAiScanState: initialAiScanState,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      return container;
    }

    final sampleScanned = ScannedDocumentData(
      title: 'スターバックス領収書',
      summary: '打ち合わせ時のコーヒー購入',
      category: ScannedDocumentCategory.work,
      amount: 1280,
      date: DateTime(2026, 12, 19),
      tags: const ['レシート', '経費'],
    );

    testWidgets(
      '新規作成で写真選択→解析中Shimmer/Lottie→プレビュー＆自動反映→reminderAt未設定で保存できること',
      (tester) async {
        final scanCompleter = Completer<ScannedDocumentData>();
        final pickedFile = XFile.fromData(
          _sampleReceiptPngBytes,
          name: 'receipt.png',
          mimeType: 'image/png',
        );
        when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
            .thenAnswer((_) async => pickedFile);
        when(
          () => mockScanner.scanDocument(
            imageBytes: any(named: 'imageBytes'),
            prompt: 'テスト抽出プロンプト',
          ),
        ).thenAnswer((_) => scanCompleter.future);
        when(
          () => mockMemoRepository.addMemo(
            any(),
            any(),
            any(),
            category: any(named: 'category'),
            reminderAt: any(named: 'reminderAt'),
          ),
        ).thenAnswer((_) async {});

        await pumpAiScanForm(tester);

        await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.text('写真から選択'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        // 解析中カードが表示され、保存ボタンが無効化されること
        check(find.byKey(const Key('memo_ai_scan_analyzing_card'))).findsOne();
        final saveDuringAnalysis = tester.widget<FilledButton>(
          find.widgetWithText(FilledButton, '保存'),
        );
        check(saveDuringAnalysis.onPressed).isNull();

        // 解析完了
        scanCompleter.complete(sampleScanned);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 100));

        check(find.byKey(const Key('memo_ai_scan_preview_card'))).findsOne();
        check(find.text('1,280')).findsOne();
        check(find.text('2026-12-19')).findsOne();
        check(find.text('レシート')).findsOne();
        check(find.text('経費')).findsOne();

        final fields = tester.widgetList<TextField>(find.byType(TextField));
        check(fields.elementAt(0).controller)
            .isNotNull()
            .has((controller) => controller.text, 'text')
            .equals('スターバックス領収書');
        check(fields.elementAt(1).controller)
            .isNotNull()
            .has((controller) => controller.text, 'text')
            .equals(
              '打ち合わせ時のコーヒー購入\n\n金額: 1,280\n日付: 2026-12-19\nタグ: #レシート #経費',
            );

        // reminderAt が自動ONになっていないこと
        final reminderSwitch = tester.widget<SwitchListTile>(
          find.byType(SwitchListTile),
        );
        check(reminderSwitch.value).isFalse();

        // 保存すると抽出値が渡り、reminderAt は null であること
        await tester.tap(find.widgetWithText(FilledButton, '保存'));
        await tester.pump();
        verify(
          () => mockMemoRepository.addMemo(
            'スターバックス領収書',
            '打ち合わせ時のコーヒー購入\n\n金額: 1,280\n日付: 2026-12-19\nタグ: #レシート #経費',
            'test_user_id',
            category: MemoCategory.work,
          ),
        ).called(1);
      },
    );

    testWidgets('既存入力ありのとき上書き／末尾に追記／キャンセルの確認ダイアログが正しく機能すること', (tester) async {
      final existingMemo = MemoModel(
        id: 'edit-1',
        userId: 'test_user_id',
        title: '既存タイトル',
        content: '既存本文',
        category: MemoCategory.personal,
        createdAt: DateTime(2026, 6),
        updatedAt: DateTime(2026, 6),
      );
      final pickedFile = XFile.fromData(
        _sampleReceiptPngBytes,
        name: 'receipt.png',
      );
      when(() => mockImagePicker.pickImage(source: ImagePickSource.camera))
          .thenAnswer((_) async => pickedFile);
      when(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      ).thenAnswer((_) async => sampleScanned);

      await pumpAiScanForm(tester, memo: existingMemo);

      // 1. キャンセル -> 既存値を維持し idle に戻る
      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('カメラで撮影'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      check(find.text('入力中の内容に反映しますか？')).findsOne();
      await tester.tap(find.text('閉じる'));
      await tester.pumpAndSettle();

      var fields = tester.widgetList<TextField>(find.byType(TextField));
      check(fields.elementAt(0).controller)
          .isNotNull()
          .has((controller) => controller.text, 'text')
          .equals('既存タイトル');
      check(fields.elementAt(1).controller)
          .isNotNull()
          .has((controller) => controller.text, 'text')
          .equals('既存本文');
      check(find.byKey(const Key('memo_ai_scan_button'))).findsOne();

      // 2. 末尾に追記 -> 既存タイトルを保持し本文末尾へ追記
      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('カメラで撮影'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('末尾に追記'));
      await tester.pumpAndSettle();

      fields = tester.widgetList<TextField>(find.byType(TextField));
      check(fields.elementAt(0).controller)
          .isNotNull()
          .has((controller) => controller.text, 'text')
          .equals('既存タイトル');
      check(fields.elementAt(1).controller)
          .isNotNull()
          .has((controller) => controller.text, 'text')
          .equals(
            '既存本文\n\n打ち合わせ時のコーヒー購入\n\n金額: 1,280\n日付: 2026-12-19\nタグ: #レシート #経費',
          );

      // 3. 上書き -> 全項目置換
      await tester.tap(find.byKey(const Key('memo_ai_rescan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('カメラで撮影'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.tap(find.text('上書き'));
      await tester.pumpAndSettle();

      fields = tester.widgetList<TextField>(find.byType(TextField));
      check(fields.elementAt(0).controller)
          .isNotNull()
          .has((controller) => controller.text, 'text')
          .equals('スターバックス領収書');
      check(fields.elementAt(1).controller)
          .isNotNull()
          .has((controller) => controller.text, 'text')
          .equals('打ち合わせ時のコーヒー購入\n\n金額: 1,280\n日付: 2026-12-19\nタグ: #レシート #経費');
    });

    testWidgets('オフライン時はAIボタンが非活性で案内文言が表示され、手動入力・保存はできること', (tester) async {
      when(
        () => mockMemoRepository.addMemo(
          any(),
          any(),
          any(),
          category: any(named: 'category'),
          reminderAt: any(named: 'reminderAt'),
        ),
      ).thenAnswer((_) async {});

      await pumpAiScanForm(tester, isOnline: false);

      final scanButton = tester.widget<OutlinedButton>(
        find.byKey(const Key('memo_ai_scan_button')),
      );
      check(scanButton.onPressed).isNull();
      check(find.text('オフライン中はAI解析を利用できません')).findsOne();

      final fields = tester.widgetList<TextField>(find.byType(TextField));
      await tester.enterText(find.byWidget(fields.elementAt(0)), 'オフラインメモ');
      await tester.tap(find.widgetWithText(FilledButton, '保存'));
      await tester.pump();
      verify(() => mockMemoRepository.addMemo('オフラインメモ', '', 'test_user_id'))
          .called(1);
    });

    testWidgets('完了プレビュー状態がオフラインになった場合も再スキャン非活性＆案内が表示されること', (tester) async {
      await pumpAiScanForm(
        tester,
        isOnline: false,
        initialAiScanState: AiScanState.completed(
          imageBytes: _sampleReceiptPngBytes,
          data: sampleScanned,
        ),
      );

      final rescanButton = tester.widget<TextButton>(
        find.byKey(const Key('memo_ai_rescan_button')),
      );
      check(rescanButton.onPressed).isNull();
      check(find.text('オフライン中はAI解析を利用できません')).findsOne();
    });

    testWidgets('画像選択キャンセル・取得元シートキャンセル時はエラーにならないこと', (tester) async {
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenAnswer((_) async => null);

      await pumpAiScanForm(tester);

      // 取得元シートを外側タップで閉じる
      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      verifyNever(
        () => mockImagePicker.pickImage(source: any(named: 'source')),
      );

      // 画像選択キャンセル
      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pumpAndSettle();
      check(find.byKey(const Key('memo_ai_scan_button'))).findsOne();
      verifyNever(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      );
    });

    testWidgets('権限拒否・画像取得失敗・未対応画像形式のエラーハンドリングとCrashlytics送信区分', (
      tester,
    ) async {
      // 1. 権限拒否 -> warningのみ、handleは呼ばない
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenThrow(
            const ImagePermissionDeniedException(permission: Permission.photos),
          );
      await pumpAiScanForm(tester);

      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pumpAndSettle();

      check(find.text('カメラまたは写真へのアクセス権限が許可されていません。')).findsOne();
      verify(() => mockTalker.warning(any<String>())).called(1);
      verifyNever(
        () => mockTalker.handle(
          any<Object>(),
          any<StackTrace?>(),
          any<String?>(),
        ),
      );

      // 閉じるボタンで idle へ復帰
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      check(find.byKey(const Key('memo_ai_scan_button'))).findsOne();

      // 2. 画像取得の予期せぬ失敗 -> handleを呼ぶ
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenThrow(StateError('picker crash'));
      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pumpAndSettle();
      check(find.text('AI解析中にエラーが発生しました。')).findsOne();
      verify(
        () => mockTalker.handle(
          any<Object>(),
          any<StackTrace?>(),
          any<String?>(),
        ),
      ).called(1);

      // 3. 未対応画像形式 -> warningのみ、handleは増えない
      clearInteractions(mockTalker);
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenAnswer(
            (_) async => XFile.fromData(_sampleReceiptPngBytes, name: 'x.gif'),
          );
      when(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      ).thenThrow(const DocumentScanUnsupportedImageException());
      await tester.tap(find.byKey(const Key('memo_ai_scan_retry_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pumpAndSettle();
      check(find.text('対応していない画像形式です（PNG / JPEG / WebP）')).findsOne();
      verify(() => mockTalker.warning(any<String>())).called(1);
      verifyNever(
        () => mockTalker.handle(
          any<Object>(),
          any<StackTrace?>(),
          any<String?>(),
        ),
      );
    });

    testWidgets('空応答・不正JSON・予期せぬAIエラー時に handle が呼ばれ、再試行できること', (tester) async {
      final pickedFile = XFile.fromData(
        _sampleReceiptPngBytes,
        name: 'receipt.png',
      );
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenAnswer((_) async => pickedFile);

      await pumpAiScanForm(tester);

      // 1. 空応答
      when(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      ).thenThrow(const DocumentScanEmptyResponseException());
      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pumpAndSettle();
      check(find.text('画像から情報を抽出できませんでした。')).findsOne();
      verify(
        () => mockTalker.handle(
          any<Object>(),
          any<StackTrace?>(),
          any<String?>(),
        ),
      ).called(1);

      // 2. パースエラー（ログと例外の両方から抽出値を除外すること）
      clearInteractions(mockTalker);
      when(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      ).thenThrow(const DocumentScanParseException(message: 'sensitive-value'));
      await tester.tap(find.byKey(const Key('memo_ai_scan_retry_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pumpAndSettle();
      check(find.text('画像の解析結果を読み取れませんでした。')).findsOne();
      final captured = verify(
        () => mockTalker.handle(
          captureAny<Object>(),
          any<StackTrace?>(),
          captureAny<String?>(),
        ),
      ).captured;
      check(captured[0])
          .isA<DocumentScanParseException>()
          .has((err) => err.message, 'message')
          .isNull();
      check(captured[1]).equals('AI書類解析結果のパースに失敗しました');

      // 3. 予期せぬ例外
      clearInteractions(mockTalker);
      when(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      ).thenThrow(StateError('server error'));
      await tester.tap(find.byKey(const Key('memo_ai_scan_retry_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pumpAndSettle();
      check(find.text('AI解析中にエラーが発生しました。')).findsOne();
      verify(
        () => mockTalker.handle(
          any<Object>(),
          any<StackTrace?>(),
          any<String?>(),
        ),
      ).called(1);

      // 4. 再試行成功
      when(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      ).thenAnswer((_) async => sampleScanned);
      await tester.tap(find.byKey(const Key('memo_ai_scan_retry_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pumpAndSettle();
      check(find.byKey(const Key('memo_ai_scan_preview_card'))).findsOne();
    });

    testWidgets('AI解析中のアカウント切り替えで古い結果が破棄されidleにリセットされること', (tester) async {
      final scanCompleter = Completer<ScannedDocumentData>();
      final pickedFile = XFile.fromData(
        _sampleReceiptPngBytes,
        name: 'receipt.png',
      );
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenAnswer((_) async => pickedFile);
      when(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      ).thenAnswer((_) => scanCompleter.future);

      final container = await pumpAiScanForm(tester, useMutableUserId: true);

      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      check(find.byKey(const Key('memo_ai_scan_analyzing_card'))).findsOne();

      // 解析完了前にアカウントを切り替え
      container.read(_testUserIdProvider.notifier).userId = 'other_user';
      await tester.pump();
      check(find.byKey(const Key('memo_ai_scan_button'))).findsOne();

      // 旧アカウントの解析結果が遅れて返っても反映されないこと
      scanCompleter.complete(sampleScanned);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      final fields = tester.widgetList<TextField>(find.byType(TextField));
      check(fields.elementAt(0).controller)
          .isNotNull()
          .has((controller) => controller.text, 'text')
          .equals('');
      check(find.byKey(const Key('memo_ai_scan_preview_card'))).findsNothing();
      check(find.byKey(const Key('memo_ai_scan_button'))).findsOne();
    });

    testWidgets('animateCheck: true 指定時に完了チェックアニメーションが 0.0 → 1.0 へ再生されること', (
      tester,
    ) async {
      setFixedCalendarViewport(tester);
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [
            MockLocalizationsDelegate(mockL10n),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: AiDocumentScanSection(
              state: AiScanState.completed(
                imageBytes: _sampleReceiptPngBytes,
                data: sampleScanned,
              ),
              isOnline: true,
              isBusy: false,
              animateCheck: true,
              onScanPressed: () {},
              onDismissError: () {},
            ),
          ),
        ),
      );

      // MockLocalizationsDelegate のロード完了を反映させる
      await tester.pump();
      final lottie = tester.widget<AppLottieWidget>(
        find.byType(AppLottieWidget),
      );
      check(lottie.controller)
          .isNotNull()
          .has((controller) => controller.value, 'value')
          .equals(0);

      await tester.pump(const Duration(milliseconds: 700));
      check(lottie.controller)
          .isNotNull()
          .has((controller) => controller.value, 'value')
          .equals(1);
    });

    testWidgets('画像選択中にオフラインへ変化した場合、scanDocument を呼ばずエラー案内を表示すること', (
      tester,
    ) async {
      final pickCompleter = Completer<XFile?>();
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenAnswer((_) => pickCompleter.future);

      final container = await pumpAiScanForm(tester, useMutableOnline: true);

      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pump();

      // 画像選択中にオフラインへ変化
      container.read(_testIsOnlineProvider.notifier).isOnline = false;
      pickCompleter.complete(
        XFile.fromData(_sampleReceiptPngBytes, name: 'receipt.png'),
      );
      await tester.pumpAndSettle();

      check(find.byKey(const Key('memo_ai_scan_error_banner'))).findsOne();
      check(find.text('オフライン中はAI解析を利用できません')).findsOne();
      verifyNever(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      );
    });

    testWidgets('80文字の長いタグでもプレビューチップ幅内で折り返されオーバーフローしないこと', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      final longTag = List.filled(80, '長').join();
      await tester.pumpWidget(
        MaterialApp(
          localizationsDelegates: [
            MockLocalizationsDelegate(mockL10n),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Scaffold(
            body: Padding(
              padding: const EdgeInsets.all(24),
              child: AiDocumentScanSection(
                state: AiScanState.completed(
                  imageBytes: _sampleReceiptPngBytes,
                  data: ScannedDocumentData(
                    title: '長いタグテスト',
                    summary: '要約',
                    category: ScannedDocumentCategory.work,
                    tags: [longTag],
                  ),
                ),
                isOnline: true,
                isBusy: false,
                onScanPressed: () {},
                onDismissError: () {},
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      check(find.text(longTag)).findsOne();
      check(tester.takeException()).isNull();
    });

    testWidgets('画像読込待機中は再スキャン・保存が非活性になり、アカウント切替後の旧終了が新スキャンを解除しないこと', (
      tester,
    ) async {
      final firstPick = Completer<XFile?>();
      final secondPick = Completer<XFile?>();
      var callCount = 0;
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenAnswer((_) {
            callCount++;
            return callCount == 1 ? firstPick.future : secondPick.future;
          });

      final container = await pumpAiScanForm(tester, useMutableUserId: true);

      // 1回目の画像読込開始
      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pump();

      // 待機中はスキャンボタン・保存ボタンともに非活性であること
      check(
        tester
            .widget<OutlinedButton>(
              find.byKey(const Key('memo_ai_scan_button')),
            )
            .onPressed,
      ).isNull();
      check(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, '保存'))
            .onPressed,
      ).isNull();

      // アカウント切替で isScanning がリセットされ、新アカウントで再スキャンを開始できること
      container.read(_testUserIdProvider.notifier).userId = 'other_user';
      await tester.pump();
      check(
        tester
            .widget<OutlinedButton>(
              find.byKey(const Key('memo_ai_scan_button')),
            )
            .onPressed,
      ).isNotNull();

      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pump();

      // 旧アカウントの待機が遅延完了しても、新アカウントの待機中状態（非活性）は解除されないこと
      firstPick.complete(null);
      await tester.pump();
      check(
        tester
            .widget<OutlinedButton>(
              find.byKey(const Key('memo_ai_scan_button')),
            )
            .onPressed,
      ).isNull();

      // 新アカウントの待機がキャンセル完了したら再び活性に戻ること
      secondPick.complete(null);
      await tester.pump();
      check(
        tester
            .widget<OutlinedButton>(
              find.byKey(const Key('memo_ai_scan_button')),
            )
            .onPressed,
      ).isNotNull();
    });

    testWidgets('同一フレーム内で onScanPressed が連続呼び出しされても取得元シートは1回だけ開くこと', (
      tester,
    ) async {
      await pumpAiScanForm(tester);

      final section = tester.widget<AiDocumentScanSection>(
        find.byType(AiDocumentScanSection),
      );
      // 再描画を挟まず同一フレームで2回呼び出す
      section.onScanPressed();
      section.onScanPressed();
      await tester.pumpAndSettle();

      // 取得元シートが二重に開いていないこと（1回閉じれば元画面へ戻る）
      check(find.text('写真から選択')).findsOne();
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      check(find.text('写真から選択')).findsNothing();
    });

    testWidgets('エラーバナーから再試行中にエラーを閉じた後、反映をキャンセルしてもエラーが再表示されないこと', (
      tester,
    ) async {
      final pickCompleter = Completer<XFile?>();
      final existingMemo = MemoModel(
        id: 'err-cancel-1',
        userId: 'test_user_id',
        title: '既存タイトル',
        content: '既存本文',
        category: MemoCategory.personal,
        createdAt: DateTime(2026, 6),
        updatedAt: DateTime(2026, 6),
      );
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenAnswer((_) => pickCompleter.future);
      when(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      ).thenAnswer((_) async => sampleScanned);

      await pumpAiScanForm(
        tester,
        memo: existingMemo,
        initialAiScanState: const AiScanState.error(
          message: '前回のエラー',
          canRetry: true,
        ),
      );

      // エラーバナーの再試行から画像選択を開始し、選択待機中にエラーバナーを閉じる
      await tester.tap(find.byKey(const Key('memo_ai_scan_retry_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pump();
      await tester.tap(find.byIcon(Icons.close));
      await tester.pump();
      check(find.byKey(const Key('memo_ai_scan_error_banner'))).findsNothing();

      // 画像選択完了 -> 解析成功 -> 上書き確認をキャンセルしても閉じたエラーは再表示されないこと
      pickCompleter.complete(
        XFile.fromData(_sampleReceiptPngBytes, name: 'receipt.png'),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      check(find.text('入力中の内容に反映しますか？')).findsOne();
      await tester.tap(find.text('閉じる'));
      await tester.pumpAndSettle();

      check(find.byKey(const Key('memo_ai_scan_error_banner'))).findsNothing();
      check(find.byKey(const Key('memo_ai_scan_button'))).findsOne();
    });

    testWidgets('解析完了前にフォームシートを閉じた場合、退出中に確認ダイアログが表示されないこと', (tester) async {
      setFixedCalendarViewport(tester);
      final scanCompleter = Completer<ScannedDocumentData>();
      final existingMemo = MemoModel(
        id: 'pop-1',
        userId: 'test_user_id',
        title: '既存タイトル',
        content: '既存本文',
        category: MemoCategory.personal,
        createdAt: DateTime(2026, 6),
        updatedAt: DateTime(2026, 6),
      );
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenAnswer(
            (_) async =>
                XFile.fromData(_sampleReceiptPngBytes, name: 'receipt.png'),
          );
      when(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      ).thenAnswer((_) => scanCompleter.future);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            currentUserIdProvider.overrideWithValue('test_user_id'),
            memoRepositoryProvider.overrideWithValue(mockMemoRepository),
            isOnlineProvider.overrideWithValue(true),
            loggerProvider.overrideWithValue(mockTalker),
            isAppUnlockedProvider.overrideWithValue(true),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 10)),
            imagePickerServiceProvider.overrideWithValue(mockImagePicker),
            documentScannerServiceProvider.overrideWithValue(mockScanner),
          ],
          child: MaterialApp(
            localizationsDelegates: [
              MockLocalizationsDelegate(mockL10n),
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () => unawaited(
                    showMemoFormBottomSheet(context, memo: existingMemo),
                  ),
                  child: const Text('開く'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.pump();
      await tester.tap(find.text('開く'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pump();

      // 退出アニメーション中に解析が完了しても確認ダイアログが開かないこと
      Navigator.of(tester.element(find.byType(MemoFormBottomSheet))).pop();
      await tester.pump(const Duration(milliseconds: 10));
      scanCompleter.complete(sampleScanned);
      await tester.pump();
      check(find.text('入力中の内容に反映しますか？')).findsNothing();
      await tester.pumpAndSettle();
      check(find.text('入力中の内容に反映しますか？')).findsNothing();
    });

    testWidgets('アカウント切替時にフォームのタイトル・本文・カテゴリ・リマインダーも初期化されること', (tester) async {
      final existingMemo = MemoModel(
        id: 'switch-1',
        userId: 'test_user_id',
        title: '旧ユーザーのタイトル',
        content: '旧ユーザーの本文',
        category: MemoCategory.work,
        reminderAt: DateTime(2026, 12, 25, 9),
        createdAt: DateTime(2026, 6),
        updatedAt: DateTime(2026, 6),
      );

      final container = await pumpAiScanForm(
        tester,
        memo: existingMemo,
        useMutableUserId: true,
      );

      container.read(_testUserIdProvider.notifier).userId = 'new_user';
      await tester.pump();

      final fields = tester.widgetList<TextField>(find.byType(TextField));
      check(fields.elementAt(0).controller)
          .isNotNull()
          .has((controller) => controller.text, 'text')
          .equals('');
      check(fields.elementAt(1).controller)
          .isNotNull()
          .has((controller) => controller.text, 'text')
          .equals('');
      check(tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value)
          .isFalse();
      final workChip = tester.widget<ChoiceChip>(
        find.widgetWithText(ChoiceChip, '仕事'),
      );
      check(workChip.selected).isFalse();
    });

    testWidgets('別ルートの下に保持された状態で解析が完了しても、復帰後に操作可能な状態へ戻ること', (tester) async {
      final scanCompleter = Completer<ScannedDocumentData>();
      when(() => mockImagePicker.pickImage(source: ImagePickSource.gallery))
          .thenAnswer(
            (_) async =>
                XFile.fromData(_sampleReceiptPngBytes, name: 'receipt.png'),
          );
      when(
        () => mockScanner.scanDocument(
          imageBytes: any(named: 'imageBytes'),
          prompt: any(named: 'prompt'),
        ),
      ).thenAnswer((_) => scanCompleter.future);

      await pumpAiScanForm(tester);

      await tester.tap(find.byKey(const Key('memo_ai_scan_button')));
      await tester.pumpAndSettle();
      await tester.tap(find.text('写真から選択'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      check(find.byKey(const Key('memo_ai_scan_analyzing_card'))).findsOne();

      // 解析中に別ルートを上に重ねた状態で解析を完了させる
      final navigator =
          Navigator.of(tester.element(find.byType(MemoFormBottomSheet)))
            ..push<void>(
              MaterialPageRoute<void>(
                builder: (_) => const Scaffold(body: Text('別ルート')),
              ),
            );
      await tester.pumpAndSettle();
      check(find.text('別ルート')).findsOne();

      scanCompleter.complete(sampleScanned);
      await tester.pump();

      // 上のルートを閉じて復帰したとき、analyzing のまま固まらず操作可能であること
      navigator.pop();
      await tester.pumpAndSettle();
      check(find.byKey(const Key('memo_ai_scan_button'))).findsOne();
      check(
        tester
            .widget<OutlinedButton>(
              find.byKey(const Key('memo_ai_scan_button')),
            )
            .onPressed,
      ).isNotNull();
      check(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, '保存'))
            .onPressed,
      ).isNotNull();
    });
  });
}

final _testUserIdProvider = NotifierProvider<_TestUserIdNotifier, String?>(
  _TestUserIdNotifier.new,
);

final _testIsOnlineProvider = NotifierProvider<_TestIsOnlineNotifier, bool>(
  _TestIsOnlineNotifier.new,
);
