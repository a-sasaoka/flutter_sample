# メモ機能 (Memos Feature)

## 概要

本機能は、Drift (SQLite) を活用したオフラインファーストなメモ帳機能です。\
インターネット接続がない状態でもメモの作成・編集・削除が可能で、オンライン復帰時に自動または手動でサーバーと同期する仕組みを備えています。

---

## 📁 ディレクトリ構成

```plaintext
memos/
 ├── domain/
 │    ├── memo_category.dart       # メモのカテゴリ分類（仕事/プライベート/アイデア）(Enum)
 │    ├── memo_filter_state.dart   # 複合検索・絞り込み条件の状態モデル (Freezed)
 │    ├── memo_model.dart          # メモのデータモデル (Freezed)
 │    └── memo_sort_order.dart     # メモの並び替え（ソート）順の定義 (Enum)
 ├── data/
 │    ├── memo_table.dart          # Drift のテーブル定義（category・reminderAtカラム含む）
 │    ├── memos_dao.dart           # データベース操作（DAO: カテゴリ絞り込み・ローカル設定保持）
 │    ├── memo_remote_service.dart # 擬似的なリモートAPI通信
 │    └── memo_repository.dart     # 同期ロジックの統合（プロバイダー定義も含む）
 ├── application/
 │    ├── ai_document_formatter.dart # AI抽出結果の本文整形・カテゴリ変換・マージロジック
 │    ├── memo_filter_notifier.dart  # 検索・カテゴリ・未同期タグ絞り込みの状態管理 (Notifier)
 │    └── memo_notifier.dart         # 一覧の状態管理と操作 (StreamNotifier)
 └── presentation/
      ├── widgets/
      │    ├── ai_document_scan_section.dart # AI写真スキャン操作・Shimmer/Lottie解析演出・抽出プレビュー
      │    ├── memo_calendar_view.dart       # TableCalendarによる月/2週/週切替・マーカー表示ビュー
      │    ├── memo_card.dart                # リスト・カレンダー共通メモカード（リマインダーバッジ付き）
      │    └── memo_form_bottom_sheet.dart   # 作成・編集・AI自動入力・リマインダー日時ピッカー共通ボトムシート
      ├── memo_list_shimmer.dart    # メモ一覧の読み込み中骨組み（Shimmer）表示
      └── memo_screen.dart          # メモ一覧画面（表示切替・検索・FilterChip・ディープリンク受付）
```

---

## 💡 実装のポイント

### 1. オフラインファーストな同期設計

`MemoRepository` がデータの「番人」となり、以下のロジックで整合性を保ちます。

- **保存**: 常にローカル DB へ即座に書き込み、オンラインならバックグラウンドでリモートへ送信。送信成功時にローカル内容と一致していれば `isSynced` を更新し、API から返却されたサーバー採番の `createdAt` / `updatedAt`（および `updatedAtMicros`）へローカル時刻も揃えます。
- **取得**: リモートから最新データを取得し、同期済みレコードに対して `updatedAt`（最終更新日時）およびサブ秒情報（`updatedAtMicros`）を比較して、より新しいデータをローカルへマージ。未同期（`isSynced == false`）のローカル変更（Undo復元など）は、遅延到達した削除に対するサーバー採番時刻がローカル時刻より新しい場合でも上書きせず再送対象として保持します。また、取得待機中にローカルで同一時刻の更新・同期完了が発生した場合は変更シーケンス比較により古い取得結果での上書きを防止します。
- **論理削除**: データを物理的に消さず `isDeleted` フラグで管理することで、マルチデバイス間の削除同期を確実に行います。

### 2. コンストラクタ注入による DI の徹底

`MemoRepository` は Riverpod の `Ref` に依存せず、必要な機能（DB, API, Logger, Clock, Connectivity）をすべてコンストラクタで受け取ります。\
これにより、特定のライブラリや状態管理フレームワークに縛られない、純粋なビジネスロジックとしてのテストが可能です。

### 3. 洗練された UI/UX

- **作成・編集共通フロー**: FAB や既存カードタップ、通知ディープリンクから共通の `MemoFormBottomSheet` を開き、タイトル・内容・カテゴリに加えてリマインダー日時を一覧を隠さず入力・編集できます。
- **リスト／カレンダー表示切替**: AppBar の切替アイコンからリスト表示（並び替え可能）と `table_calendar` によるカレンダー表示（月・2週間・週切替、リマインダー有無のドットマーカー色分け、選択日のメモ一覧表示）を切り替えられ、検索キーワードやタグ絞り込み条件もそのまま引き継がれます。
- **ドラッグ＆ドロップ並び替え**: カード右端のドラッグハンドルアイコンから直感的にメモの表示順を入れ替え可能です。
- **スワイプ / 削除ボタン & Undo復元**: メモカードを右から左へ横スワイプ、またはカード上の削除ボタン（キーボードフォーカス実行に対応）から安全に削除でき、直後に表示される SnackBar の「元に戻す（Undo）」ボタンから即座に元の位置・元のIDのまま復元できます。
- **同期状態の可視化**: 各メモカードに「同期済み（雲チェック）」「未同期（雲オフ）」のアイコンを表示。
- **手動同期**: 通信環境が回復した際、AppBar の同期ボタンから一括送信が可能です。
- **Pull-to-Refresh**: リストを下に引っ張ることで、強制的にリモートとの同期（マージ）を実行します。
- **触覚フィードバック（Haptic Feedback）**: 同期、追加、保存、スワイプ削除、並び替えといった主要な操作に対して、操作の重要度に応じた振動フィードバックを提供し、直感的な操作感をサポートします。

### 4. Drift + StreamNotifier によるリアクティブ UI

`MemoRepository` が提供する `Stream<List<MemoModel>>` を、`MemoNotifier` (`StreamNotifier`) で購読（`watch`）します。  
これにより、メモの追加や削除などによってローカルデータベース (Drift) のデータが書き換わると、手動で状態の再評価（`ref.invalidateSelf()`）を呼び出すことなく、変更が自動的に検知されてリアルタイムでUIへ反映されます。

### 5. 検索・タグ絞り込み機能（400msデバウンス検索 & FilterChip）

オフライン同期やデータベースクエリに悪影響を与えないよう、状態管理層（`memo_filter_notifier.dart`）とUI層で責務を分離して安全に処理しています。実装詳細は [memo_filter_notifier.dart](../lib/src/features/memos/application/memo_filter_notifier.dart) および [memo_screen.dart](../lib/src/features/memos/presentation/memo_screen.dart) を参照してください。

- **400ms デバウンス検索**: 入力途中の連続再描画や無駄な検索処理を防ぐため、Core層の [debouncer.dart](../lib/src/core/utils/debouncer.dart) を活用し、最後の文字入力から 400ms 経過後に自動検索が実行されます。クリア（×）ボタン押下時はデバウンサーを即時キャンセルし、即座に全件表示へ復帰します。
- **複数タグ（FilterChip）によるカテゴリ・未同期絞り込み**: 検索窓の下部に横スクロール可能な FilterChip バー（すべて / 仕事 / プライベート / アイデア / 未同期のみ）を配置。ワンタップでカテゴリや未同期メモのみを複合的に絞り込めます。
- **一致キーワードのハイライト表示**: Core層の [highlighted_text.dart](../lib/src/core/widgets/highlighted_text.dart) を使用し、メモカードのタイトルや内容に含まれる検索クエリと一致する文字を背景色付きで視覚的に強調します。
- **0件時の検索条件クリアボタン**: 絞り込み条件（キーワードやタグ）に合致するメモが0件の場合、専用の EmptyStateWidget に「条件をクリア」アクションボタンを表示し、1タップで条件をリセットできます。
- **多様なソート条件**: 作成日時（新旧）、更新日時（新旧）、タイトル（昇順・降順）、および手動ドラッグ＆ドロップによるカスタム順の計7つの並び替え順を、状態管理 (StreamNotifier) 層でリストをコピーしつつ適用し、安全なデータ操作を保証します。ドラッグ並び替え時は自動でカスタム順へ切り替わります。
- **新規メモ作成時のカテゴリ選択**: 追加ダイアログ（ModalBottomSheet）内にもカテゴリ選択チップを搭載し、メモ登録時にカテゴリ（仕事/プライベート/アイデア/指定なし）を直感的に設定できます。

### 6. ホーム画面ウィジェット連携（最新メモの自動同期）

メモ一覧データの変更（追加・更新・削除）は、[home_widget_sync_coordinator.dart](../lib/src/features/home_widget/application/home_widget_sync_coordinator.dart) によって自動的に検知されます。
最新の有効メモ（削除済みを除く更新日時の最も新しいメモ）およびメモ件数が、OSの共有領域（iOS App Groups / Android SharedPreferences）を介してホーム画面ウィジェットへ即座に反映されます。
ウィジェットのメモ本体タップ時はメモ一覧（`/memos`）へ直接遷移し、追加ボタン（「＋」）タップ時はディープリンク（`sampleapp://memos/create` 経由の `?action=create`）を検知して新規作成ボトムシートが自動オープンします（Core層の [app_lock_state_provider.dart](../lib/src/core/services/app_lock_state_provider.dart) の `isAppUnlockedProvider` と連携し、アプリロック解除を安全に待機します）。詳細は [ホーム画面ウィジェット連携 (home_widget.md)](home_widget.md) を参照してください。

### 7. マルチユーザー対応と完全データ分離 (Issue #314 & #322)

同一端末で複数アカウントが利用されるシナリオにおいて、ユーザー間のメモ混同やプライバシー漏洩を根本防止するため、データベースからUI層まで完全なマルチユーザー分離を実現しています。

- **テーブル定義とマイグレーション**: [memo_table.dart](../lib/src/features/memos/data/memo_table.dart) に `userId` カラム（NOT NULL）を追加（v3）、さらに `category` カラム（Nullable TextColumn）を追加（v4）、並び順永続化用の `sortOrder` カラム（integer、デフォルト 0）を追加（v5）、同秒内更新比較・保護用の `updatedAtMicros` カラム（Nullable IntColumn）を追加（v6）、端末ローカル専用のリマインダー通知日時用の `reminderAt` カラム（Nullable DateTimeColumn）を追加（v7）。[app_database.dart](../lib/src/app/database/app_database.dart) のスキーマバージョンを段階的に安全にアップデートしています。
- **DAO & Repository のユーザー制限**: [memos_dao.dart](../lib/src/features/memos/data/memos_dao.dart) および [memo_repository.dart](../lib/src/features/memos/data/memo_repository.dart) のすべてのクエリ（一覧取得・カテゴリ絞り込み・作成・更新・削除・並び順更新・未同期メモ抽出）に `userId` を必須指定とし、他ユーザーのメモを一切参照・変更できない構造を担保。リモート同期（`mergeRemoteMemos`）時も端末ローカル専用の `category`・`sortOrder`・`reminderAt` は安全に保持されます。また、`MemoRepository.updateMemo` はタイトル・本文に変更がなくローカル専用列のみ更新する場合、サーバー共有用の `updatedAt` や `isSynced` を変えずリモート再送信も行いません。
- **Notifier の認証連動**: [memo_notifier.dart](../lib/src/features/memos/application/memo_notifier.dart) は [auth_service.dart](../lib/src/features/auth/application/auth_service.dart) の `currentUserIdProvider` をリアクティブに監視。未ログイン時は即座に空リスト（`[]`）を返却し、ログイン（またはアカウント切り替え）時に現在ログインしているユーザーのメモのみを即時提供します。
- **退会時の一括物理削除 (Issue #324)**: [memos_dao.dart](../lib/src/features/memos/data/memos_dao.dart) の `deleteAllMemosByUser(String userId)` および [memo_repository.dart](../lib/src/features/memos/data/memo_repository.dart) の `MemoSyncQueue`（`clearUserTokens` / `cancelUserFetches`）・`deleteAllMemosByUser(String userId)` により、退会対象ユーザーのメモ（論理削除済みを含む）のみを他ユーザーデータへ影響を与えずに物理削除します。さらにユーザー単位の削除世代と `CancelToken` による進行中 `/memos` 取得の中止・応答破棄を行い、削除前に開始した取得結果の遅延マージによる再挿入を防ぎます。

### 8. AIチャット機能（Function Calling）との連携

AIチャット画面からの自然言語指示に基づき、AIエージェントがメモの新規作成（`createMemo`）や保存済みメモの検索・一覧取得（`listMemos`）を自律的に呼び出す連携機能を備えています。

- **依存性逆転（DIP）による疎結合**: メモ機能層（`features/memos`）は AIチャット機能層（`features/chat`）を一切参照していません。結合層である [app_action_dispatcher_impl.dart](../lib/src/app/actions/app_action_dispatcher_impl.dart) が Core層の抽象インターフェース [app_action_dispatcher.dart](../lib/src/core/actions/app_action_dispatcher.dart) を実装し、[memo_repository.dart](../lib/src/features/memos/data/memo_repository.dart) を呼び出すため、各機能の独立性とテスト容易性が完全に保たれています。
- **マルチユーザー保護とウィジェット連携の維持**: AI経由で作成されたメモも、現在ログインしているユーザーの `currentUserIdProvider` から取得したユーザーIDに厳格に紐付けてローカルDB（Drift）へ保存されます。作成後は既存の [home_widget_sync_coordinator.dart](../lib/src/features/home_widget/application/home_widget_sync_coordinator.dart) を通じてホーム画面ウィジェットへも即座に同期されます。

### 9. ドラッグ＆ドロップ並び替え（Optimistic UI）とスワイプ削除（Undo復元）

学習ニーズと実務での検索需要が高いリストUI操作を、堅牢なアーキテクチャと最適なユーザー体験で両立しています。実装詳細は [memo_notifier.dart](../lib/src/features/memos/application/memo_notifier.dart) および [memo_screen.dart](../lib/src/features/memos/presentation/memo_screen.dart) を参照してください。

- **Optimistic UI（即時反映）による画面チラつき防止**: Drift の Stream を直接監視している場合、ドラッグ完了から DB 更新・Stream 再発行までのラグによってアイテムが一瞬元の位置に戻るチラつきが発生します。`MemoNotifier.reorderMemos` 内でローカルの `state` を即座に並び替えて同期的に描画更新し、バックグラウンドで `memosDao.updateSortOrders` トランザクションを実行します。万一の DB 保存エラー時は元のリストへ安全にロールバックします。
- **誤操作を防ぐ明瞭な操作UX**: アイテム長押しドラッグと横スワイプ削除の誤爆を防ぐため、`buildDefaultDragHandles: false` を設定し、カード右端に配置した専用のドラッグハンドルアイコン（`ReorderableDragStartListener`）でのみ並び替えを開始できるようにしています。また、検索中やタグ絞り込み中などのフィルタ適用時はドラッグハンドルを非活性化し、意図しない順序破壊を未然に防ぎます。
- **右から左スワイプ / 削除ボタン & SnackBar による Undo 復元**: `Dismissible`（`DismissDirection.endToStart`）とキーボードフォーカス対応の削除ボタンを備え、論理削除（`isDeleted: true`）直後に画面下部に表示される SnackBar の「元に戻す（Undo）」ボタンをタップすると、元の `sortOrder`・元のIDのまま即座に `isDeleted: false` に更新され、元の位置へ完全に復活します。

### 10. カレンダー表示とローカル通知リマインダー連携 (Issue #325)

メモ単位でのリマインダー通知予約と、カレンダー上でのスケジュール俯瞰に対応しています。

- **ローカル完結の `reminderAt` 管理とカードバッジ**: [memo_model.dart](../lib/src/features/memos/domain/memo_model.dart) の `reminderAt` は端末ローカル専用属性として保存され、カレンダー（[memo_calendar_view.dart](../lib/src/features/memos/presentation/widgets/memo_calendar_view.dart)）上では `reminderAt ?? createdAt` の日付へマッピングされます。カレンダーのセル照合では `TableCalendar` の UTC 暦日キーをそのまま参照しつつ現在日（`currentDay`）にも `clockProvider` を渡し、上限を超えた保存済みリマインダー日も自動包含し、日付選択時は端末のローカル暦日として親画面へ渡します。[memo_card.dart](../lib/src/features/memos/presentation/widgets/memo_card.dart) では未来日時のリマインダーと期限切れリマインダーを視覚的に区別できるバッジを表示し、Core 層の [app_lifecycle_provider.dart](../lib/src/core/utils/app_lifecycle_provider.dart) によるアプリ復帰時再判定と期限到来タイマー（期限前の早期発火時は残り時間で自動再設定）により表示中の期限切れ切替を自動更新します。
- **共通フォーム・バリデーション・通知権限案内**: [memo_form_bottom_sheet.dart](../lib/src/features/memos/presentation/widgets/memo_form_bottom_sheet.dart) でカレンダーと共通の上限日（既存の上限超過リマインダー編集時やカレンダーから引き継いだ上限超過候補日がある場合はその日付まで拡張して保持）・日付/時刻ピッカー・クリア・新規設定および日時変更時の過去日時バリデーションを提供し（既存の期限切れリマインダーを変更せずにタイトル・本文・カテゴリだけ更新する保存は許可）、`notificationProvider` の状態および [app_lifecycle_provider.dart](../lib/src/core/utils/app_lifecycle_provider.dart)（アプリ復帰時の `refreshPermissionStatus` 再取得）に連動して設定案内バナーを表示・解除します。保存時はモーダル状態（`isCurrent`）確認による誤 `pop` 防止、ローカル保存失敗時の事前取得ロガー利用とフォーム内エラー表示を備え、カレンダー表示中にFABから作成すると表示中の選択日（表示範囲クランプ済み）がリマインダー候補日として引き継がれます。
- **フィルタ非依存の自動スケジュール調停**: [memo_reminder_coordinator.dart](../lib/src/features/notification/application/memo_reminder_coordinator.dart) が `memoRepository.watchAllMemos(userId)` を監視するため、UI上で検索やタグ絞り込みを行っても他メモの予約通知が誤キャンセルされません。サインアウト／アカウント切替時は `notificationCleanupEpochProvider` の完了を待ってから再予約を行います。詳細は [通知仕様書 (notification.md)](./notification.md) を参照してください。
- **通知タップによる対象メモ編集ディープリンク**: 予約通知タップ時のペイロード `/memos?memoId=<id>` を [memos_tab_routes.dart](../lib/src/app/router/routes/memos_tab_routes.dart) で受け取り、[memo_screen.dart](../lib/src/features/memos/presentation/memo_screen.dart) にて `isAppUnlockedProvider` の解除を待ってから対象メモの編集ボトムシートを自動で開きます（絞り込み外のメモも `getLocalMemos` でフォールバック検索し、一覧読み込み中の後発着信を含むリクエスト連番管理による先発通知の遅延上書き抑止、取得中の再ロック保持と再解除後の再開、取得後の `context.mounted` / ユーザー一致確認、取得失敗表示・再試行の開始ユーザー限定、削除済み等の未存在通知、同一 `memoId` 再タップリセットに対応）。

### 11. 日本語PDFレポート＆CSVエクスポート連携 (Issue #326)

[memo_screen.dart](../lib/src/features/memos/presentation/memo_screen.dart) の AppBar にレポート出力アイコンボタンを配置しており、`/report-export?source=memos`（[pdf_export_routes.dart](../lib/src/app/router/routes/pdf_export_routes.dart)）へ直接遷移できます。出力画面では現在適用中の検索・カテゴリ・未同期フィルタおよびソート順（[MemoNotifier.sortMemos](../lib/src/features/memos/application/memo_notifier.dart)）を引き継いだままA4日本語PDFのプレビュー・印刷・PDF/CSV共有を行えるほか、絞り込みを解除して全メモを出力する切り替えにも対応しています。詳細は [日本語PDFレポート＆CSV出力仕様書 (pdf_export.md)](./pdf_export.md) を参照してください。

### 12. AI構造化出力による写真自動入力連携 (Issue #328)

[memo_form_bottom_sheet.dart](../lib/src/features/memos/presentation/widgets/memo_form_bottom_sheet.dart) の上部に「AIで写真から自動入力」アクションを備え、レシート・名刺・手書きメモ・書類の写真からフォーム項目を自動入力できます。Drift DB スキーマは v7 のまま変更せず、抽出された金額・日付・タグは本文へ整形して反映します。

- **疎結合アーキテクチャ（DIP）**: `features/memos` は `features/chat` を直接参照せず、Core 層の [document_scanner_service.dart](../lib/src/core/services/document_scanner_service.dart) のみを参照します。画像取得には既存の [image_picker_service.dart](../lib/src/core/services/image_picker_service.dart)（`lockSuppressionRunner` による誤ロック抑止付き）を再利用しています。AI 側の仕様は [AIチャット機能 (ai_chat.md)](./ai_chat.md) を参照してください。
- **Human-in-the-Loop UI・演出**: [ai_document_scan_section.dart](../lib/src/features/memos/presentation/widgets/ai_document_scan_section.dart) で `idle` / `analyzing`（`Shimmer` ＋ 既存 `onboarding_chat.json`）/ `completed`（サムネイル ＋ 既存 `success_check.json` ＋ カテゴリ・金額・日付・タグのプレビューチップ）/ `error`（エラーバナー）の4状態を sealed class で型安全に描画します。本文入力欄は抽出された複数行を確認・微修正しやすいよう 3〜6 行で伸縮表示します。
- **本文整形・カテゴリ対応・リマインダー非自動設定**: [ai_document_formatter.dart](../lib/src/features/memos/application/ai_document_formatter.dart) が整数金額の3桁区切り（通貨記号なし）、`YYYY-MM-DD` 日付、`#タグ` 形式への整形と `MemoCategory`（仕事／個人／アイデア）への1対1変換を担当します。書類の日付は本文表示のみとし、`reminderAt` は自動設定しません。
- **上書き保護・オフライン制御・認証Fencing**: タイトルまたは本文に既に入力がある状態で解析が完了した場合のみ「上書き／末尾に追記／キャンセル」の3択確認ダイアログを表示します。オフライン時はAIボタンを非活性化して案内文言を表示しつつ手動保存を継続可能にし、画像選択中・解析中の認証ユーザー変化時は世代カウンター（Fencing）により遅延結果を破棄して `idle` にリセットします。
- **エラー・Crashlytics区分**: キャンセル・権限拒否・未対応画像形式はユーザー操作起因として Crashlytics へ送信せず警告ログとUI案内のみとし、空応答・パースエラー・予期せぬAPI障害のみ `talker.handle` 経由で Non-fatal Error として収集します。

---

## テスト

本機能は、データ層から UI 層まで徹底したユニット・ウィジェット・ゴールデンテストで品質を担保しています。

- **Unit Test**:
  - `AppDatabase`: スキーマバージョン 3, 4, 5, 6, および 7 への安全な冪等マイグレーション検証（[app_database_test.dart](../test/src/app/database/app_database_test.dart)）。
  - `MemosDao`: カテゴリ・未同期絞り込み、新規追加時の順序シフト（`shiftSortOrders`）、一括並び替え（`updateSortOrders`）、削除復元（`restoreMemo`）、`reminderAt` のローカル保存・マージ時保持、特定ユーザーの全メモ物理削除（`deleteAllMemosByUser`）・削除世代による古いリモートマージ拒否の正確性検証（[memos_dao_test.dart](../test/src/features/memos/data/memos_dao_test.dart)）。
  - `MemoRepository`: オフライン保存、エラー時のリトライフラグ、リモートデータとのマージロジック、新規メモ先頭採番、`updateMemo`（`reminderAt`・`category` のローカル専用更新時の再送信抑止・解除含む）や並び替え一括保存、Undo復元、未完了同期トークン無効化・進行中取得のキャンセル・削除世代／認証再確認による遅延応答破棄・退会時一括物理削除、および複数ユーザー間での完全データ分離の検証（[memo_repository_test.dart](../test/src/features/memos/data/memo_repository_test.dart)）。
  - `MemoFilterNotifier`: 検索クエリ、カテゴリ選択、未同期フラグ、カスタム順を含むソート順の更新・リセットおよびアクティブフィルタ判定の検証（[memo_filter_notifier_test.dart](../test/src/features/memos/application/memo_filter_notifier_test.dart)）。
  - `MemoNotifier`: 追加・更新・削除・同期命令後の状態更新、未ログイン時の空配列返却、ログイン時のユーザー別メモ読み込み、Optimistic UI 並び替えとロールバック、Undo復元の検証（[memo_notifier_test.dart](../test/src/features/memos/application/memo_notifier_test.dart)）。
  - `MemoReminderCoordinator`: リマインダー通知予約・再予約・削除/過去日時時の差分キャンセル、連続アカウント切替とサインアウト完了待ち協調・競合取り消し・失敗時自動再同期の検証（[memo_reminder_coordinator_test.dart](../test/src/features/notification/application/memo_reminder_coordinator_test.dart)）。
  - `DocumentScannerService` / `AiExtractedDocument` / `DocumentScannerServiceImpl` / `ai_document_formatter`: 未オーバーライド時の例外検証、不正JSON・必須欠落・型不正・不正暦日防御、DTO/例外変換、`getDocumentScannerOverrides` 注入、金額3桁区切り・タグ重複防止・`overwrite`/`append` マージの検証（[document_scanner_service_test.dart](../test/src/core/services/document_scanner_service_test.dart)、[ai_extracted_document_test.dart](../test/src/features/chat/domain/ai_extracted_document_test.dart)、[gemini_api_client_test.dart](../test/src/features/chat/data/gemini_api_client_test.dart)、[chat_repository_test.dart](../test/src/features/chat/data/chat_repository_test.dart)、[document_scanner_service_impl_test.dart](../test/src/app/actions/document_scanner_service_impl_test.dart)、[ai_document_formatter_test.dart](../test/src/features/memos/application/ai_document_formatter_test.dart)）。
- **Widget Test**:
  - `MemoScreen`: 空状態の表示、ボトムシートでの新規作成・更新入力、同期ボタンの動作、および AppBar レポート出力ボタンからの `/report-export` 遷移。
  - `MemoScreen (検索・タグ絞り込み・ソート)`: 400ms デバウンス検索、FilterChip によるカテゴリおよび未同期絞り込み、一致ハイライト表示、検索結果0件時の条件クリアボタンの動作、新規作成ダイアログでのカテゴリ保存の検証。
  - `MemoScreen (カレンダー・リマインダー・ディープリンク・MemoCard)`: リスト⇄カレンダー表示切替、UTC日キー照合・端末暦日選択・フォーマット切替・ページ送・`clockProvider` 連動＆共通上限クランプ（超過保存日対応＆絞り込み後FAB候補日一致含む）・地域フォールバック、日時ピッカー（時刻変更・新規上限検証・カレンダー超過候補日＆既存超過日＋時刻保持）・変更時過去日時バリデーション（未変更期限切れ維持保存含む）・権限許可復帰タイミング連動＆エラー保持＆誤pop防止・早期再設定付きタイマーおよび復帰時の期限切れバッジ更新、`memoId` ディープリンク（ロック解除待機・再ロック後再開・再タップ・フォールバック検索・取得エラー再試行＆ユーザー保護・先発取得抑止・ユーザー切替抑止）の検証。
  - `MemoFormBottomSheet (AI構造化出力スキャン)`: 新規作成での写真選択・解析中Shimmer/Lottie・完了プレビュー＆フォーム自動反映（`reminderAt` 未設定保存）、既存入力時の上書き／末尾追記／キャンセル、オフライン時のボタン非活性＆手動保存継続、キャンセル動作、権限拒否・未対応画像形式・空応答・不正JSON・通信エラーのハンドリングおよび Crashlytics 送信区分、解析中アカウント切り替えによる Fencing の検証。
  - `MemoScreen (並び替え・削除・Undo)`: ドラッグハンドルの活性/非活性切り替え、カスタムソートメニュー選択、右から左スワイプおよびキーボードフォーカスの削除ボタンによる削除、SnackBar の「元に戻す」タップによる復元およびエラー時再試行・タブ切り替え復帰動作の検証（[memo_screen_test.dart](../test/src/features/memos/presentation/memo_screen_test.dart)）。
- **Golden Test**:
  - `MemoScreen`: メモ一覧画面（データあり/空/検索キーワード一致ハイライト/カテゴリタグ絞り込み/検索結果0件）、カレンダー表示（ライト/ダーク・マーカー色分け・リマインダーバッジ）、および `MemoFormBottomSheet` のAI自動入力（解析中／抽出完了プレビュー、ライト/ダーク）の表示確認（[memo_screen_golden_test.dart](../test/src/features/memos/presentation/memo_screen_golden_test.dart)）。

---

## 関連ドキュメント

- [データ永続化の詳細（Drift / SharedPreferences）](./persistence.md)
- [Push通知・ローカル予約通知 & ディープリンク連携（リマインダー設定）](./notification.md)
- [ホーム画面ウィジェット連携 (home_widget.md)](home_widget.md)
- [日本語PDFレポート＆CSV出力 (pdf_export.md)](pdf_export.md)
