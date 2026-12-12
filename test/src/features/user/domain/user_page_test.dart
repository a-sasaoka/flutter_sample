import 'package:checks/checks.dart';
import 'package:flutter_sample/src/features/user/domain/user_model.dart';
import 'package:flutter_sample/src/features/user/domain/user_page.dart';
import 'package:flutter_sample/src/features/user/domain/user_pagination_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final dummyUser = UserModel.fromJson(const {
    'id': 1,
    'name': 'Test User',
    'email': 'test@example.com',
    'phone': '123-456-7890',
    'website': 'example.com',
    'address': {'city': 'Tokyo', 'street': 'Test Street', 'suite': 'Suite 1'},
  });

  group('UserPage', () {
    test('プロパティを保持し、copyWith と等価性が正しく動作すること', () {
      final page1 = UserPage(
        items: [dummyUser],
        page: 1,
        limit: 20,
        totalCount: 45,
        hasMore: true,
      );
      final samePage = UserPage(
        items: [dummyUser],
        page: 1,
        limit: 20,
        totalCount: 45,
        hasMore: true,
      );
      final page2 = page1.copyWith(page: 2, hasMore: false);

      check(page1.items).deepEquals([dummyUser]);
      check(page1.page).equals(1);
      check(page1.limit).equals(20);
      check(page1.totalCount).equals(45);
      check(page1.hasMore).equals(true);
      check(page1).equals(samePage);
      check(page1.hashCode).equals(samePage.hashCode);
      check(page2.page).equals(2);
      check(page2.hasMore).equals(false);
    });
  });

  group('UserPaginationState', () {
    test('デフォルト値と copyWith・等価性が正しく動作すること', () {
      final fetchedAt = DateTime(2026, 5, 17, 10);
      final state1 = UserPaginationState(
        items: [dummyUser],
        lastFetchedAt: fetchedAt,
      );
      final sameState = UserPaginationState(
        items: [dummyUser],
        lastFetchedAt: fetchedAt,
      );
      final loadingState = state1.copyWith(
        currentPage: 2,
        hasMore: true,
        isLoadingNextPage: true,
      );
      final error = Exception('Pagination error');
      final errorState = loadingState.copyWith(
        isLoadingNextPage: false,
        nextPageError: error,
      );

      check(state1.items).deepEquals([dummyUser]);
      check(state1.lastFetchedAt).equals(fetchedAt);
      check(state1.currentPage).equals(1);
      check(state1.hasMore).equals(false);
      check(state1.isLoadingNextPage).equals(false);
      check(state1.nextPageError).isNull();
      check(state1).equals(sameState);
      check(state1.hashCode).equals(sameState.hashCode);

      check(loadingState.currentPage).equals(2);
      check(loadingState.hasMore).equals(true);
      check(loadingState.isLoadingNextPage).equals(true);

      check(errorState.isLoadingNextPage).equals(false);
      check(errorState.nextPageError).equals(error);
    });
  });
}
