import 'package:alchemist/alchemist.dart';
import 'package:flutter_sample/src/features/user/application/user_notifier.dart';
import 'package:flutter_sample/src/features/user/application/user_search_query.dart';
import 'package:flutter_sample/src/features/user/domain/user_model.dart';
import 'package:flutter_sample/src/features/user/domain/user_pagination_state.dart';
import 'package:flutter_sample/src/features/user/presentation/user_list_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../golden_test_helper.dart';
import '../../../core/widgets/widgets_test_helper.dart';

class _TestUserSearchQuery extends UserSearchQuery {
  new(this._initialState);
  final String _initialState;

  @override
  String build() => _initialState;
}

class _TestUserNotifier extends UserNotifier {
  new(this._initialState);
  final UserPaginationState _initialState;

  @override
  Future<UserPaginationState> build() async => _initialState;
}

void main() {
  group('UserListScreen Golden Tests', () {
    late MockAppLocalizations mockL10n;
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
    });

    // テスト用のダミーのユーザーモデルを作成する関数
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

    // ユーザー一覧画面をテスト用に構築する関数
    Widget buildUserListForGolden({
      required ThemeMode themeMode,
      bool isEmpty = false,
      String? initialQuery,
      bool hasMore = true,
      bool isLoadingNextPage = false,
      Object? nextPageError,
    }) {
      final dummyUsers = isEmpty
          ? <UserModel>[]
          : [createDummyUser(1), createDummyUser(2)];

      final state = UserPaginationState(
        items: dummyUsers,
        lastFetchedAt: dummyTimestamp,
        hasMore: hasMore,
        isLoadingNextPage: isLoadingNextPage,
        nextPageError: nextPageError,
      );

      return ProviderScope(
        overrides: [
          userProvider.overrideWith(() => _TestUserNotifier(state)),
          if (initialQuery != null)
            userSearchQueryProvider.overrideWith(
              () => _TestUserSearchQuery(initialQuery),
            ),
        ],
        child: buildGoldenTestApp(
          themeMode: themeMode,
          additionalDelegates: [MockLocalizationsDelegate(mockL10n)],
          home: const UserListScreen(),
        ),
      );
    }

    // ignore: discarded_futures, テストフレームワークが同期的にテストを登録するための警告回避
    goldenTest(
      'UserListScreen の描画 (ライト/ダークモード/空データ・検索・0件・ページネーション各状態)',
      fileName: 'user_list_screen',
      // 追加読み込み中の CircularProgressIndicator で pumpAndSettle がタイムアウトしないよう、
      // 有限回のフレーム描画で非同期Providerとアセット描画を完了させます
      pumpBeforeTest: (tester) async {
        for (var i = 0; i < 7; i++) {
          await tester.pump(const Duration(milliseconds: 100));
        }
      },
      builder: () => GoldenTestGroup(
        children: [
          GoldenTestScenario(
            name: 'With Users - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(themeMode: ThemeMode.light),
            ),
          ),
          GoldenTestScenario(
            name: 'With Users - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(themeMode: ThemeMode.dark),
            ),
          ),
          GoldenTestScenario(
            name: 'Empty State - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.light,
                isEmpty: true,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Empty State - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.dark,
                isEmpty: true,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'With Users (Search & Highlight) - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.light,
                initialQuery: 'User 1',
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'With Users (Search & Highlight) - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.dark,
                initialQuery: 'User 1',
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Empty Search State - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.light,
                initialQuery: 'Unknown',
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Empty Search State - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.dark,
                initialQuery: 'Unknown',
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Loading Next Page - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.light,
                isLoadingNextPage: true,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Loading Next Page - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.dark,
                isLoadingNextPage: true,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Next Page Error - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.light,
                nextPageError: Exception('Page 2 failed'),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Next Page Error - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.dark,
                nextPageError: Exception('Page 2 failed'),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'All Loaded - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.light,
                hasMore: false,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'All Loaded - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildUserListForGolden(
                themeMode: ThemeMode.dark,
                hasMore: false,
              ),
            ),
          ),
        ],
      ),
    );
  });
}
