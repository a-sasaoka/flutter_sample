import 'package:alchemist/alchemist.dart';
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_sample/src/core/config/app_theme.dart';
import 'package:flutter_sample/src/core/utils/connectivity_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/memos/application/memo_filter_notifier.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_filter_state.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/memos/presentation/memo_screen.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_calendar_view.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'memo_screen_test.dart';

class _TestMemoFilterNotifier extends MemoFilterNotifier {
  new(this._initialState);
  final MemoFilterState _initialState;

  @override
  MemoFilterState build() => _initialState;
}

void main() {
  group('MemoScreen Golden Tests', () {
    late MockAppLocalizations mockL10n;

    setUp(() {
      mockL10n = MockAppLocalizations();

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
      when(() => mockL10n.memoCategorySelect).thenReturn('カテゴリ選択');
      when(() => mockL10n.memoCategoryAll).thenReturn('すべて');
      when(() => mockL10n.memoCategoryWork).thenReturn('仕事');
      when(() => mockL10n.memoCategoryPersonal).thenReturn('プライベート');
      when(() => mockL10n.memoCategoryIdea).thenReturn('アイデア');
      when(() => mockL10n.memoFilterUnsyncedOnly).thenReturn('未同期のみ');
      when(() => mockL10n.memoSearchEmpty).thenReturn('条件に一致するメモが見つかりません');
      when(() => mockL10n.memoClearFilter).thenReturn('条件をクリア');
      when(() => mockL10n.memoSortCustom).thenReturn('カスタム順');
      when(() => mockL10n.memoDeleted).thenReturn('メモを削除しました');
      when(() => mockL10n.memoUndo).thenReturn('元に戻す');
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
      when(() => mockL10n.memoReminderPastError)
          .thenReturn('現在より後の日時を選択してください');
      when(() => mockL10n.memoReminderExpired).thenReturn('期限切れ');
      when(() => mockL10n.memoReminderPermissionDenied)
          .thenReturn('リマインダー通知を使うには通知の許可が必要です');
      when(() => mockL10n.memoReminderOpenSettings).thenReturn('設定を開く');
      when(() => mockL10n.memoNotFound).thenReturn('対象のメモが見つかりませんでした');
      when(() => mockL10n.memoExportReport).thenReturn('レポート出力');
    });

    Widget buildMemoForGolden({
      required List<MemoModel> memos,
      required ThemeMode themeMode,
      MemoFilterState? initialFilter,
    }) {
      // 💡 各シナリオ間でモックの設定（stub）が競合して上書きされるのを防ぐため、
      // シナリオごとに新しく MockMemoRepository をインスタンス化します。
      final repository = MockMemoRepository();

      when(() => repository.fetchAndMergeRemoteMemos(any()))
          .thenAnswer((_) async {});

      when(() => repository.watchAllMemos(any()))
          .thenAnswer((_) => Stream.value(memos));

      when(
        () => repository.watchFilteredMemos(
          any(),
          query: any(named: 'query'),
          category: any(named: 'category'),
          unsyncedOnly: any(named: 'unsyncedOnly'),
        ),
      ).thenAnswer((_) => Stream.value(memos));

      final baseTheme = themeMode == ThemeMode.dark
          ? AppTheme.dark()
          : AppTheme.light();

      return ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('test_user_id'),
          memoRepositoryProvider.overrideWithValue(repository),
          isOnlineProvider.overrideWithValue(true),
          clockProvider.overrideWithValue(() => DateTime(2026, 6, 15, 10)),
          if (initialFilter != null)
            memoFilterProvider.overrideWith(
              () => _TestMemoFilterNotifier(initialFilter),
            ),
        ],
        child: MaterialApp(
          theme: baseTheme.copyWith(
            textTheme: baseTheme.textTheme.apply(fontFamily: 'NotoSansJP'),
            primaryTextTheme: baseTheme.primaryTextTheme.apply(
              fontFamily: 'NotoSansJP',
            ),
            chipTheme: baseTheme.chipTheme.copyWith(
              labelStyle:
                  baseTheme.chipTheme.labelStyle?.copyWith(
                    fontFamily: 'NotoSansJP',
                  ) ??
                  const TextStyle(fontFamily: 'NotoSansJP'),
              secondaryLabelStyle:
                  baseTheme.chipTheme.secondaryLabelStyle?.copyWith(
                    fontFamily: 'NotoSansJP',
                  ) ??
                  const TextStyle(fontFamily: 'NotoSansJP'),
            ),
          ),
          themeMode: themeMode,
          localizationsDelegates: [
            MockLocalizationsDelegate(mockL10n),
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('ja')],
          locale: const Locale('ja'),
          home: const MemoScreen(),
          debugShowCheckedModeBanner: false,
        ),
      );
    }

    // ignore: discarded_futures, testing framework registers tests synchronously
    goldenTest(
      'MemoScreen の描画 (ライト/ダーク・空/データあり)',
      fileName: 'memo_screen',
      builder: () => GoldenTestGroup(
        children: [
          GoldenTestScenario(
            name: 'Empty State - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoForGolden(memos: [], themeMode: ThemeMode.light),
            ),
          ),
          GoldenTestScenario(
            name: 'Empty State - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoForGolden(memos: [], themeMode: ThemeMode.dark),
            ),
          ),
          GoldenTestScenario(
            name: 'With Memos - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoForGolden(
                memos: [
                  MemoModel(
                    id: '1',
                    userId: 'test_user_id',
                    title: '買物リスト',
                    content: '牛乳、卵、りんごを買う。',
                    category: MemoCategory.personal,
                    createdAt: DateTime(2026, 6, 6, 10),
                    updatedAt: DateTime(2026, 6, 6, 10),
                    isSynced: true,
                  ),
                  MemoModel(
                    id: '2',
                    userId: 'test_user_id',
                    title: 'アイデア',
                    content: 'Flutterのゴールデンテストを導入する。',
                    category: MemoCategory.idea,
                    createdAt: DateTime(2026, 6, 5, 15, 30),
                    updatedAt: DateTime(2026, 6, 5, 15, 30),
                  ),
                ],
                themeMode: ThemeMode.light,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'With Memos - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoForGolden(
                memos: [
                  MemoModel(
                    id: '1',
                    userId: 'test_user_id',
                    title: '買物リスト',
                    content: '牛乳、卵、りんごを買う。',
                    category: MemoCategory.personal,
                    createdAt: DateTime(2026, 6, 6, 10),
                    updatedAt: DateTime(2026, 6, 6, 10),
                    isSynced: true,
                  ),
                  MemoModel(
                    id: '2',
                    userId: 'test_user_id',
                    title: 'アイデア',
                    content: 'Flutterのゴールデンテストを導入する。',
                    category: MemoCategory.idea,
                    createdAt: DateTime(2026, 6, 5, 15, 30),
                    updatedAt: DateTime(2026, 6, 5, 15, 30),
                  ),
                ],
                themeMode: ThemeMode.dark,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'With Memos (Search & Highlight) - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoForGolden(
                memos: [
                  MemoModel(
                    id: '1',
                    userId: 'test_user_id',
                    title: '買物リスト',
                    content: '牛乳、卵、りんごを買う。',
                    category: MemoCategory.personal,
                    createdAt: DateTime(2026, 6, 6, 10),
                    updatedAt: DateTime(2026, 6, 6, 10),
                    isSynced: true,
                  ),
                ],
                themeMode: ThemeMode.light,
                initialFilter: const MemoFilterState(query: '買物'),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'With Memos (Category Filtered) - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoForGolden(
                memos: [
                  MemoModel(
                    id: '2',
                    userId: 'test_user_id',
                    title: 'アイデアメモ',
                    content: 'Flutterのゴールデンテストを導入する。',
                    category: MemoCategory.idea,
                    createdAt: DateTime(2026, 6, 5, 15, 30),
                    updatedAt: DateTime(2026, 6, 5, 15, 30),
                  ),
                ],
                themeMode: ThemeMode.light,
                initialFilter: const MemoFilterState(
                  category: MemoCategory.idea,
                ),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Empty Filtered State - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoForGolden(
                memos: [],
                themeMode: ThemeMode.light,
                initialFilter: const MemoFilterState(query: '存在しないメモ'),
              ),
            ),
          ),
        ],
      ),
    );

    final calendarMemos = [
      MemoModel(
        id: 'cal-1',
        userId: 'test_user_id',
        title: '定例ミーティング',
        content: '進捗資料の共有',
        category: MemoCategory.work,
        createdAt: DateTime(2026, 6, 10, 9),
        updatedAt: DateTime(2026, 6, 10, 9),
        reminderAt: DateTime(2026, 6, 15, 14),
        isSynced: true,
      ),
      MemoModel(
        id: 'cal-2',
        userId: 'test_user_id',
        title: '日用品メモ',
        content: 'コーヒー豆を買う',
        category: MemoCategory.personal,
        createdAt: DateTime(2026, 6, 15, 9),
        updatedAt: DateTime(2026, 6, 15, 9),
      ),
      MemoModel(
        id: 'cal-3',
        userId: 'test_user_id',
        title: '期限切れタスク',
        content: '書類提出の確認',
        category: MemoCategory.work,
        createdAt: DateTime(2026, 6, 11, 9),
        updatedAt: DateTime(2026, 6, 11, 9),
        reminderAt: DateTime(2026, 6, 12, 9),
      ),
    ];

    // ignore: discarded_futures, testing framework registers tests synchronously
    goldenTest(
      'MemoScreen カレンダー表示の描画 (ライト/ダークモード)',
      fileName: 'memo_screen_calendar',
      pumpBeforeTest: (tester) async {
        await tester.pumpAndSettle();
        final buttons = find.byIcon(Icons.calendar_month);
        check(buttons).findsExactly(2);
        for (var i = 0; i < 2; i++) {
          await tester.tap(buttons.at(i));
        }
        await tester.pumpAndSettle();
        check(find.byType(MemoCalendarView)).findsExactly(2);
      },
      builder: () => GoldenTestGroup(
        children: [
          GoldenTestScenario(
            name: 'Calendar View - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoForGolden(
                memos: calendarMemos,
                themeMode: ThemeMode.light,
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'Calendar View - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoForGolden(
                memos: calendarMemos,
                themeMode: ThemeMode.dark,
              ),
            ),
          ),
        ],
      ),
    );
  });
}
