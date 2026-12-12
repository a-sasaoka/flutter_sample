import 'dart:async';

import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/core/widgets/empty_state_widget.dart';
import 'package:flutter_sample/src/features/user/data/user_repository.dart';
import 'package:flutter_sample/src/features/user/domain/user_model.dart';
import 'package:flutter_sample/src/features/user/domain/user_page.dart';
import 'package:flutter_sample/src/features/user/presentation/user_list_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';

import '../../../core/widgets/widgets_test_helper.dart';

class _MockTalker extends Mock implements Talker;

void main() {
  setUpAll(() {
    registerFallbackValue(StackTrace.current);
  });

  late MockAppLocalizations mockL10n;
  late MockUserRepository mockRepository;
  late _MockTalker mockTalker;
  final dummyTimestamp = DateTime(2026, 5, 17, 10, 30);

  setUp(() {
    mockL10n = MockAppLocalizations();
    when(() => mockL10n.userListTitle).thenReturn('User List');
    when(() => mockL10n.userListLastFetched(any()))
        .thenReturn('Last fetched: 2026/05/17 10:30');
    when(() => mockL10n.userListEmpty).thenReturn('No users found.');
    when(() => mockL10n.errorUnknown).thenReturn('Error Occurred');
    when(() => mockL10n.userListFetchError).thenReturn('Pull to refresh');
    when(() => mockL10n.userListLoadingMore)
        .thenReturn('Loading more users...');
    when(() => mockL10n.userListNextPageError)
        .thenReturn('Failed to load more users.');
    when(() => mockL10n.userListAllLoaded).thenReturn('All users loaded');
    when(() => mockL10n.retry).thenReturn('Retry');
    when(() => mockL10n.close).thenReturn('Close');
    when(() => mockL10n.userSearchHint).thenReturn('Search users...');
    when(() => mockL10n.userSearchEmpty).thenReturn('No matching users.');
    when(() => mockL10n.userClearFilter).thenReturn('Clear filter');

    mockRepository = MockUserRepository();
    mockTalker = _MockTalker();
    when(
      () =>
          mockTalker.handle(any<Object>(), any<StackTrace?>(), any<dynamic>()),
    ).thenReturn(null);
  });

  UserModel createDummyUser(int id) {
    return UserModel.fromJson({
      'id': id,
      'name': 'Test User $id',
      'email': 'test$id@example.com',
      'phone': '123-456-7890',
      'website': 'https://example.com',
      'address': {
        'street': 'Test Street',
        'suite': 'Suite $id',
        'city': 'Tokyo',
        'zipcode': '100-0000',
        'geo': {'lat': '35.6895', 'lng': '139.6917'},
      },
    });
  }

  UserPage createDummyPage({
    required List<UserModel> items,
    int page = 1,
    int limit = 20,
    int? totalCount,
    bool hasMore = false,
  }) {
    return UserPage(
      items: items,
      page: page,
      limit: limit,
      totalCount: totalCount ?? items.length,
      hasMore: hasMore,
    );
  }

  Future<void> pumpUserListScreen(WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userRepositoryProvider.overrideWithValue(mockRepository),
          loggerProvider.overrideWithValue(mockTalker),
        ],
        child: MaterialApp(
          localizationsDelegates: [
            MockLocalizationsDelegate(mockL10n),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: const UserListScreen(),
        ),
      ),
    );
  }

  group('UserListScreen Test', () {
    test('コンストラクタのテスト', () {
      // カバレッジ計測でコンストラクタのコードを確実に実行させてカバーするため、あえて非constでインスタンス化します。
      // ignore: prefer_const_constructors
      final screen = UserListScreen(key: const ValueKey<String>('test'));
      check(screen.key).isA<ValueKey<String>>();
      check(screen).isA<UserListScreen>();
    });

    testWidgets('【状態系】Loading状態の時にインジケータが表示されること', (tester) async {
      final completer = Completer<(UserPage, DateTime)>();
      when(() => mockRepository.fetchUsers())
          .thenAnswer((_) => completer.future);

      await pumpUserListScreen(tester);
      await tester.pump();

      check(find.byType(CircularProgressIndicator)).findsOne();
    });

    testWidgets('【正常系】Data状態でユーザー一覧が正しく表示され、カードをタップできること', (tester) async {
      final dummyUsers = [createDummyUser(1), createDummyUser(2)];
      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (createDummyPage(items: dummyUsers), dummyTimestamp),
      );

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      check(find.text('User List')).findsOne();
      check(find.text('Last fetched: 2026/05/17 10:30')).findsOne();
      check(find.text('Test User 1')).findsOne();
      check(find.text('test1@example.com')).findsOne();
      check(find.text('Test User 2')).findsOne();
      check(find.text('All users loaded')).findsOne();
      check(find.byType(Card)).findsExactly(2);

      await tester.tap(find.text('Test User 1'));
      await tester.pumpAndSettle();
    });

    testWidgets('【UIテスト】大量リストのスクロールと画面外のカードタップ検証', (tester) async {
      // 1. ダミーデータを100件用意（全件取得済み）
      final dummyUsers = List.generate(100, createDummyUser);
      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (createDummyPage(items: dummyUsers), dummyTimestamp),
      );

      // 2. 画面を描画
      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      check(find.text('Test User 0')).findsOne();
      check(find.text('Test User 1')).findsOne();

      // 画面外にある「Test User 50」を探して自動スクロール
      final targetCard = find.text('Test User 50');
      await tester.dragUntilVisible(
        targetCard,
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      check(targetCard).findsOne();

      final cardRect = tester.getRect(targetCard);
      check(cardRect.top).isGreaterOrEqual(0);
      check(cardRect.bottom).isLessOrEqual(1920);

      await tester.tap(targetCard);
      await tester.pumpAndSettle();
    });

    testWidgets('【正常系】データが空の場合、専用の表示がされること', (tester) async {
      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (createDummyPage(items: const []), dummyTimestamp),
      );

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      check(find.text('No users found.')).findsOne();
      check(find.byType(EmptyStateWidget)).findsOne();
    });

    testWidgets('【正常系】引っ張って更新（Pull-to-Refresh）で1ページ目からデータが再取得されること', (
      tester,
    ) async {
      final page1Users = List.generate(20, (i) => createDummyUser(i + 1));
      final page2Users = [createDummyUser(21)];
      final refreshedUsers = [createDummyUser(101)];

      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (
          createDummyPage(items: page1Users, hasMore: true, totalCount: 21),
          dummyTimestamp,
        ),
      );
      when(() => mockRepository.fetchUsers(page: 2)).thenAnswer(
        (_) async => (
          createDummyPage(items: page2Users, page: 2, totalCount: 21),
          dummyTimestamp,
        ),
      );
      when(() => mockRepository.fetchUsers(forceRefresh: true)).thenAnswer(
        (_) async => (createDummyPage(items: refreshedUsers), dummyTimestamp),
      );

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      // 下端までスクロールして2ページ目を追加取得
      await tester.dragUntilVisible(
        find.text('Test User 20'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      check(find.text('Test User 21')).findsOne();

      // 先頭まで確実に戻してから Pull-to-Refresh を実行
      await tester.fling(find.byType(ListView), const Offset(0, 3000), 2000);
      await tester.pumpAndSettle();

      clearInteractions(mockRepository);

      await tester.drag(find.byType(ListView), const Offset(0, 500));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      verify(() => mockRepository.fetchUsers(forceRefresh: true)).called(1);
      check(find.text('Test User 101')).findsOne();
      check(find.text('Test User 21')).findsNothing();
    });

    testWidgets('【異常系】Error状態でエラー文とSnackBarが表示され、再試行ボタンが動作すること', (
      tester,
    ) async {
      final exception = Exception('API Error');
      when(() => mockRepository.fetchUsers())
          .thenAnswer((_) async => throw exception);

      when(() => mockRepository.fetchUsers(forceRefresh: true)).thenAnswer(
        (_) async => (createDummyPage(items: const []), dummyTimestamp),
      );

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      check(find.text('Error Occurred')).findsExactly(2);
      check(find.text('Pull to refresh')).findsOne();

      ScaffoldMessenger.of(tester.element(find.byType(UserListScreen)))
          .removeCurrentSnackBar();
      await tester.pump();

      await tester.tap(find.widgetWithText(FilledButton, 'Retry'));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      verify(() => mockRepository.fetchUsers(forceRefresh: true)).called(1);
      check(
        find.descendant(
          of: find.byType(RefreshIndicator),
          matching: find.byIcon(Icons.error_outline),
        ),
      ).findsNothing();
      check(find.text('No users found.')).findsOne();
    });

    testWidgets('【正常系】データ保持時にエラーが発生した場合でも、以前のリストが表示され続けること', (tester) async {
      final dummyUsers = [createDummyUser(1)];
      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (createDummyPage(items: dummyUsers), dummyTimestamp),
      );

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      check(find.text('Test User 1')).findsOne();

      when(() => mockRepository.fetchUsers(forceRefresh: true))
          .thenAnswer((_) async => throw Exception('Network Error'));

      await tester.drag(find.byType(ListView), const Offset(0, 500));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      await tester.pumpAndSettle();

      check(find.text('Test User 1')).findsOne();
      check(
        find.descendant(
          of: find.byType(RefreshIndicator),
          matching: find.byIcon(Icons.error_outline),
        ),
      ).findsNothing();
      check(find.byType(SnackBar)).findsNothing();
    });

    testWidgets('【ページネーション】スクロール末尾到達で次ページが取得され、追加読み込み中と全件完了フッターが表示されること', (
      tester,
    ) async {
      final page1Users = List.generate(20, (i) => createDummyUser(i + 1));
      final page2Users = List.generate(5, (i) => createDummyUser(i + 21));
      final page2Completer = Completer<(UserPage, DateTime)>();

      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (
          createDummyPage(items: page1Users, hasMore: true, totalCount: 25),
          dummyTimestamp,
        ),
      );
      when(() => mockRepository.fetchUsers(page: 2))
          .thenAnswer((_) => page2Completer.future);

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      // 1ページ目表示時点では末尾フッターは表示されない
      check(find.text('All users loaded')).findsNothing();
      check(find.text('Loading more users...')).findsNothing();

      // 下端までスクロールして次ページ発火
      await tester.dragUntilVisible(
        find.text('Test User 20'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pump();

      verify(() => mockRepository.fetchUsers(page: 2)).called(1);

      // 追加読み込み中フッターが見える位置までスクロール
      await tester.dragUntilVisible(
        find.text('Loading more users...'),
        find.byType(ListView),
        const Offset(0, -200),
      );
      await tester.pump();

      check(find.text('Loading more users...')).findsOne();
      check(find.byType(CircularProgressIndicator)).findsOne();

      // 2ページ目応答を完了させる
      page2Completer.complete((
        createDummyPage(items: page2Users, page: 2, totalCount: 25),
        dummyTimestamp,
      ));
      await tester.pumpAndSettle();

      // 2ページ目データが表示され、全件完了フッターに切り替わる
      await tester.dragUntilVisible(
        find.text('All users loaded'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      check(find.text('Test User 21')).findsOne();
      check(find.text('Test User 25')).findsOne();
      check(find.text('Loading more users...')).findsNothing();
      check(find.text('All users loaded')).findsOne();
    });

    testWidgets('【ページネーション】追加読み込み失敗時は既存リストを維持し、SnackBarは出さず末尾の再試行ボタンで復旧できること', (
      tester,
    ) async {
      final page1Users = List.generate(20, (i) => createDummyUser(i + 1));
      final page2Users = [createDummyUser(21), createDummyUser(22)];

      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (
          createDummyPage(items: page1Users, hasMore: true, totalCount: 22),
          dummyTimestamp,
        ),
      );
      when(() => mockRepository.fetchUsers(page: 2))
          .thenAnswer((_) async => throw Exception('Page 2 error'));

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      // スクロールして2ページ目失敗を発火
      await tester.dragUntilVisible(
        find.text('Test User 20'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      // 既存リストは残ったまま SnackBar は出ず、末尾エラーフッターが表示される
      check(find.text('Test User 20')).findsOne();
      check(find.byType(SnackBar)).findsNothing();

      await tester.dragUntilVisible(
        find.text('Failed to load more users.'),
        find.byType(ListView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();

      check(find.text('Failed to load more users.')).findsOne();
      final retryButton = find.widgetWithText(FilledButton, 'Retry');
      check(retryButton).findsOne();

      // エラー状態でさらにスクロールしても自動再リクエストされないこと
      await tester.drag(find.byType(ListView), const Offset(0, -100));
      await tester.pumpAndSettle();
      verify(() => mockRepository.fetchUsers(page: 2)).called(1);

      // 2ページ目が成功するよう差し替えて再試行ボタンをタップ
      when(() => mockRepository.fetchUsers(page: 2)).thenAnswer(
        (_) async => (
          createDummyPage(items: page2Users, page: 2, totalCount: 22),
          dummyTimestamp,
        ),
      );

      await tester.tap(retryButton);
      await tester.pumpAndSettle();

      verify(() => mockRepository.fetchUsers(page: 2)).called(1);
      await tester.dragUntilVisible(
        find.text('All users loaded'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();

      check(find.text('Test User 21')).findsOne();
      check(find.text('Failed to load more users.')).findsNothing();
      check(find.text('All users loaded')).findsOne();
    });

    testWidgets('【ページネーション×検索】検索キーワード入力中は追加読み込みと末尾フッターを一時停止し、クリア後に再開すること', (
      tester,
    ) async {
      final page1Users = List.generate(20, (i) => createDummyUser(i + 1));
      final page2Users = [createDummyUser(21)];

      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (
          createDummyPage(items: page1Users, hasMore: true, totalCount: 21),
          dummyTimestamp,
        ),
      );
      when(() => mockRepository.fetchUsers(page: 2)).thenAnswer(
        (_) async => (
          createDummyPage(items: page2Users, page: 2, totalCount: 21),
          dummyTimestamp,
        ),
      );

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      // 検索入力（20件一致し、検索後もスクロール可能な条件でデバウンス発火）
      await tester.enterText(find.byType(TextField), 'User');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      // 検索中に下端までスクロールしても追加読み込みは発火しない
      await tester.dragUntilVisible(
        find.text('Test User 20'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      verifyNever(() => mockRepository.fetchUsers(page: 2));

      // 検索をクリアすると無限スクロールが再開され、下端スクロールで2ページ目＋完了フッターが表示される
      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();

      // Test User 20 が既に見えている状態からさらに下端方向へスクロール操作して次ページ発火
      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pumpAndSettle();

      verify(() => mockRepository.fetchUsers(page: 2)).called(1);

      await tester.dragUntilVisible(
        find.text('All users loaded'),
        find.byType(ListView),
        const Offset(0, -200),
      );
      await tester.pumpAndSettle();
      check(find.text('All users loaded')).findsOne();

      // 全件ロード完了後でも、検索入力中は末尾フッターが非表示になる
      await tester.enterText(find.byType(TextField), 'User');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();
      await tester.dragUntilVisible(
        find.text('Test User 21'),
        find.byType(ListView),
        const Offset(0, -300),
      );
      await tester.pumpAndSettle();
      check(find.text('All users loaded')).findsNothing();
    });

    testWidgets('【検索機能】400ms デバウンス検索およびクリアボタンが正しく動作すること', (tester) async {
      final dummyUsers = [createDummyUser(1), createDummyUser(2)];
      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (createDummyPage(items: dummyUsers), dummyTimestamp),
      );

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      check(find.text('Test User 1')).findsOne();
      check(find.text('Test User 2')).findsOne();

      await tester.enterText(find.byType(TextField), 'User 2');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      check(find.text('Test User 1')).findsOne();

      await tester.pump(const Duration(milliseconds: 150));
      await tester.pumpAndSettle();
      check(find.text('Test User 1')).findsNothing();
      check(find.text('Test User 2')).findsOne();

      await tester.tap(find.byIcon(Icons.clear));
      await tester.pumpAndSettle();
      check(find.text('Test User 1')).findsOne();
      check(find.text('Test User 2')).findsOne();
    });

    testWidgets('【検索機能】検索結果が0件のときクリアボタンが表示され、タップでクリアされること', (tester) async {
      final dummyUsers = [createDummyUser(1)];
      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (createDummyPage(items: dummyUsers), dummyTimestamp),
      );

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Unknown User');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      check(find.text('No matching users.')).findsOne();
      check(find.widgetWithText(FilledButton, 'Clear filter')).findsOne();

      await tester.tap(find.widgetWithText(FilledButton, 'Clear filter'));
      await tester.pumpAndSettle();

      check(find.text('Test User 1')).findsOne();

      await tester.enterText(find.byType(TextField), 'Unknown User');
      await tester.pump(const Duration(milliseconds: 450));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'Another Query');
      await tester.pump();
      await tester.tap(find.widgetWithText(FilledButton, 'Clear filter'));
      await tester.pumpAndSettle();

      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      check(find.text('Test User 1')).findsOne();
    });

    testWidgets('【UIテスト】画面外タップでキーボードのフォーカスが外れること', (tester) async {
      final dummyUsers = [createDummyUser(1)];
      when(() => mockRepository.fetchUsers()).thenAnswer(
        (_) async => (createDummyPage(items: dummyUsers), dummyTimestamp),
      );

      await pumpUserListScreen(tester);
      await tester.pumpAndSettle();

      await tester.tap(find.byType(TextField));
      await tester.pump();
      final focusNode = tester
          .widget<EditableText>(find.byType(EditableText))
          .focusNode;
      check(focusNode.hasFocus).equals(true);

      await tester.tapAt(const Offset(10, 300));
      await tester.pump();
      check(focusNode.hasFocus).equals(false);
    });
  });
}
