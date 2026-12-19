import 'dart:convert';
import 'dart:typed_data';

import 'package:alchemist/alchemist.dart';
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_checks/flutter_checks.dart';
import 'package:flutter_localizations/flutter_localizations.dart'
    hide GlobalCupertinoLocalizations, GlobalMaterialLocalizations;
import 'package:flutter_sample/src/core/config/app_theme.dart';
import 'package:flutter_sample/src/core/services/document_scanner_service.dart';
import 'package:flutter_sample/src/core/utils/connectivity_provider.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/auth/application/auth_service.dart';
import 'package:flutter_sample/src/features/memos/application/memo_filter_notifier.dart';
import 'package:flutter_sample/src/features/memos/data/memo_repository.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_category.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_filter_state.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/memos/presentation/memo_screen.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/ai_document_scan_section.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_calendar_view.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_form_bottom_sheet.dart';
import 'package:flutter_sample/src/features/notification/application/notification_notifier.dart';
import 'package:flutter_sample/src/features/notification/application/notification_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import 'memo_screen_test.dart';

final Uint8List _sampleReceiptPngBytes = base64Decode(
  'iVBORw0KGgoAAAANSUhEUgAAAEAAAABACAYAAACqaXHeAAAAk0lEQVR42u3bMQ2AMBAF0EqoCZ'
  'QVCRhgRhF2mEhYcAAGugFtQ98lf7rtDf+mC9t+Xj0nAAAAILv42wAAAAAAAAAAngMM6ageAAAA'
  'KEEAAAAAAAAAQHmAcVqaDQAAOgAAAAAAXAEAAHQAAAAAALgCAADoAAAAAAAA0BRAXOfPAgAAAC'
  'UIAAAAAAAAvADgcxQAgC5yA7dq8+XxoCXmAAAAAElFTkSuQmCC',
);

class _TestMemoFilterNotifier extends MemoFilterNotifier {
  new(this._initialState);
  final MemoFilterState _initialState;

  @override
  MemoFilterState build() => _initialState;
}

class _GoldenNotificationNotifier extends NotificationNotifier {
  @override
  NotificationState build() => const NotificationState.data(
    authorizationStatus: AuthorizationStatus.authorized,
  );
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
      when(() => mockL10n.localeName).thenReturn('ja');
      when(() => mockL10n.chatCamera).thenReturn('カメラで撮影');
      when(() => mockL10n.chatGallery).thenReturn('写真から選択');
      when(() => mockL10n.memoAiScanButton).thenReturn('AIで写真から自動入力');
      when(() => mockL10n.memoAiScanRescan).thenReturn('別の写真で再スキャン');
      when(() => mockL10n.memoAiScanOfflineHint)
          .thenReturn('オフライン中はAI解析を利用できません');
      when(() => mockL10n.memoAiScanAnalyzing)
          .thenReturn('AIが画像を解析して項目を抽出しています...');
      when(() => mockL10n.memoAiScanPreviewTitle)
          .thenReturn('AI抽出結果（確認・編集できます）');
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
      when(() => mockL10n.memoAiScanErrorParse)
          .thenReturn('画像の解析結果を読み取れませんでした。');
      when(() => mockL10n.memoAiScanErrorEmpty)
          .thenReturn('画像から情報を抽出できませんでした。');
      when(() => mockL10n.memoAiScanErrorPermission)
          .thenReturn('カメラまたは写真へのアクセス権限が許可されていません。');
      when(() => mockL10n.memoAiScanErrorGeneric)
          .thenReturn('AI解析中にエラーが発生しました。');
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

    Widget buildMemoFormForGolden({
      required ThemeMode themeMode,
      required AiScanState initialAiScanState,
      MemoModel? memo,
    }) {
      final baseTheme = themeMode == ThemeMode.dark
          ? AppTheme.dark()
          : AppTheme.light();

      return ProviderScope(
        overrides: [
          currentUserIdProvider.overrideWithValue('test_user_id'),
          isOnlineProvider.overrideWithValue(true),
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 19, 10)),
          loggerProvider.overrideWithValue(MockTalker()),
          notificationProvider.overrideWith(_GoldenNotificationNotifier.new),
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
          home: Scaffold(
            body: MemoFormBottomSheet(
              memo: memo,
              initialAiScanState: initialAiScanState,
            ),
          ),
          debugShowCheckedModeBanner: false,
        ),
      );
    }

    final previewScannedData = ScannedDocumentData(
      title: 'スターバックス領収書',
      summary: '打ち合わせ時のコーヒー購入',
      category: ScannedDocumentCategory.work,
      amount: 1280,
      date: DateTime(2026, 12, 19),
      tags: const ['レシート', '経費'],
    );
    final previewFilledMemo = MemoModel(
      id: 'preview-1',
      userId: 'test_user_id',
      title: 'スターバックス領収書',
      content: '打ち合わせ時のコーヒー購入\n\n金額: 1,280\n日付: 2026-12-19\nタグ: #レシート #経費',
      category: MemoCategory.work,
      createdAt: DateTime(2026, 12, 19, 10),
      updatedAt: DateTime(2026, 12, 19, 10),
    );

    // ignore: discarded_futures, testing framework registers tests synchronously
    goldenTest(
      'MemoFormBottomSheet AI自動入力（解析中/抽出完了プレビュー）の描画 (ライト/ダーク)',
      fileName: 'memo_screen_ai_scan',
      pumpBeforeTest: (tester) async {
        // Shimmer が無限アニメーションのため pumpAndSettle ではなく固定フレームで描画し、
        // Image.memory のPNGバイト列を事前デコードしてサムネイルを確実に描画する
        await tester.pump();
        final imageElements = find.byType(Image).evaluate().toList();
        await tester.runAsync(() async {
          for (final element in imageElements) {
            if (element.widget case Image(:final image)) {
              await precacheImage(image, element);
            }
          }
        });
        await tester.pump(const Duration(milliseconds: 100));
      },
      builder: () => GoldenTestGroup(
        children: [
          GoldenTestScenario(
            name: 'AI Scan Analyzing - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoFormForGolden(
                themeMode: ThemeMode.light,
                initialAiScanState: AiScanState.analyzing(
                  imageBytes: _sampleReceiptPngBytes,
                ),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'AI Scan Analyzing - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoFormForGolden(
                themeMode: ThemeMode.dark,
                initialAiScanState: AiScanState.analyzing(
                  imageBytes: _sampleReceiptPngBytes,
                ),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'AI Scan Preview Completed - Light Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoFormForGolden(
                themeMode: ThemeMode.light,
                memo: previewFilledMemo,
                initialAiScanState: AiScanState.completed(
                  imageBytes: _sampleReceiptPngBytes,
                  data: previewScannedData,
                ),
              ),
            ),
          ),
          GoldenTestScenario(
            name: 'AI Scan Preview Completed - Dark Mode',
            child: SizedBox(
              width: 390,
              height: 844,
              child: buildMemoFormForGolden(
                themeMode: ThemeMode.dark,
                memo: previewFilledMemo,
                initialAiScanState: AiScanState.completed(
                  imageBytes: _sampleReceiptPngBytes,
                  data: previewScannedData,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  });
}
