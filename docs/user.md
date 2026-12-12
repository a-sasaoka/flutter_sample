# ユーザー管理機能 (User Feature)

## 概要

本機能は、[ローカルモックサーバー](./mock_server.md)（`http://localhost:3000/users`）からユーザー一覧を取得し、リスト表示するデモ機能です。\
API 通信、キャッシュ管理、エラーハンドリング、およびモダンなリスト UI の実装パターンを示しています。

---

## 📁 ディレクトリ構成

```plaintext
user/
 ├── domain/
 │    ├── user_model.dart           # ユーザーのデータモデル (Freezed)
 │    ├── address.dart              # 住所のサブモデル
 │    ├── user_page.dart            # APIページレスポンスモデル (Freezed)
 │    └── user_pagination_state.dart # ページネーション状態モデル (Freezed)
 ├── data/
 │    ├── user_repository.dart      # API通信（ページング）と1ページ目キャッシュ統合管理
 │    └── user_repository.g.dart    # 生成されたProvider
 ├── application/
 │    ├── user_notifier.dart        # 状態管理（AsyncNotifier / 無限スクロール制御）
 │    └── user_search_query.dart    # 検索クエリと絞り込み一覧の管理 (Notifier & Provider)
 └── presentation/
      └── user_list_screen.dart     # ユーザー一覧画面（Card UI・検索・末尾フッター復旧UI）
```

---

## 💡 実装のポイント

### 1. キャッシュと通信のハイブリッド管理＆ページネーション

`UserRepository`（[user_repository.dart](../lib/src/features/user/data/user_repository.dart)）および `UserNotifier`（[user_notifier.dart](../lib/src/features/user/application/user_notifier.dart)）は、取得したデータを 20件単位のページネーション（`UserPage` / `UserPaginationState`）と `CacheManager` による TTL キャッシュで統合管理します。

- **初回取得（1ページ目キャッシュ優先）**: `page == 1` かつ強制更新でない場合、既存の `'users'` キーのキャッシュ（メタデータ付きページレスポンス）があれば即座に表示し、なければ `GET /users?page=1&limit=20` から取得して保存します。旧配列形式などの非互換キャッシュが残っていた場合は自動クリアして API 取得へフォールバックします。
- **無限スクロール（2ページ目以降）**: 2ページ目以降はキャッシュに保存せず API から直接取得し、既存の `items` および同一ページ内データの重複 ID を除外しながら連結します。レスポンス本文が `null` などの非オブジェクトだった場合は全件完了と誤認せず `AppException.dataParse()` をスローしてエラー復旧導線へつなぎます。
- **強制更新（Pull-to-Refresh）**: 「引っ張って更新」により `forceRefresh: true` で最新の1ページ目からリセット再取得します。リフレッシュ開始時に `isLoadingNextPage` をリセットした上で世代カウンター（`_requestGeneration`）を進めるため、2ページ目通信中の割り込みリフレッシュや失敗時でもローディング表示が残留せず、古い応答を安全に破棄できます。
- **オフライン・エラー時のフォールバック**: リフレッシュ時や2ページ目以降の追加読み込みに失敗しても、すでに取得済みのリストデータは消去せずそのまま表示し続けます。追加読み込みエラー時は `Talker`（Crashlytics Non-fatal 送信）へ記録したうえで自動再取得を停止し、リスト末尾の再試行ボタン（`fetchNextPage(isRetry: true)`）または Pull-to-Refresh でのみ復旧します。

### 2. コンストラクタ注入による DI

`UserRepository` は、`ApiClient`, `CacheManager`, `Talker` をコンストラクタで受け取る純粋な Dart クラスです。  
これによって、単体テストにおいてモックへの差し替えが容易になっています。

### 3. Material 3 基準の Card UI と 400ms デバウンス検索

`UserListScreen` では、情報の視認性と操作性を高めるために以下の工夫を行っています。実装詳細は [user_list_screen.dart](../lib/src/features/user/presentation/user_list_screen.dart) および [user_search_query.dart](../lib/src/features/user/application/user_search_query.dart) を参照してください。

- **400ms デバウンス検索バー**: Core層の [debouncer.dart](../lib/src/core/utils/debouncer.dart) を活用し、ユーザーの入力停止から400ms後に名前またはメールアドレスの部分一致絞り込みを実行。クリア（×）ボタンで即座にリセット可能。
- **一致キーワードのハイライト表示**: Core層の [highlighted_text.dart](../lib/src/core/widgets/highlighted_text.dart) を使用し、カード内の氏名およびメールアドレスに含まれる検索クエリと一致する文字をハイライト表示。
- **0件時の検索条件クリアボタン**: 検索結果が0件の際、専用の [EmptyStateWidget](../lib/src/core/widgets/empty_state_widget.dart) に「Clear filter」ボタンを表示し、1タップで検索窓をリセット。
- **画面外タップでのキーボード非表示**: 画面の余白タップ時に `FocusScope.of(context).unfocus()` を呼び出し、入力完了時にキーボードをスマートに閉じられます。
- **情報の整理**: 氏名、メールアドレス、住所、Webサイトをアイコンと共に Card 内に配置。
- **最終取得日時の表示**: AppBar のサブタイトルに、データが最後に API から取得された日時（YYYY/MM/DD HH:mm）を表示し、情報の鮮度をユーザーに提示します。
- **テーマ連動**: `ColorScheme` を活用し、ダークモード時も最適な配色で表示されます。
- **円形アバターの画像キャッシュ表示**: 各ユーザーカードに `AppCachedImage.circle` を適用し、Picsum等から取得した画像をメモリ最適化（RAM節約）＆ディスクキャッシュして滑らかに表示します（詳細は [パフォーマンス最適化ガイド](./performance.md) を参照）。
- **堅牢な状態表示**: ローディング中、データ空（Empty）、およびデータがない状態でのエラー時に、分かりやすい視覚的フィードバックを提供します。
- **無限スクロール＆末尾エラー復旧フッター**: [user_list_screen.dart](../lib/src/features/user/presentation/user_list_screen.dart) の `NotificationListener<ScrollNotification>` で縦スクロール下端 200px 以内（`extentAfter <= 200` かつ `maxScrollExtent > 0`）を検知して次ページを自動リクエストします。検索キーワード入力中は読み込み済みデータ内の絞り込みに専念するため、自動追加読み込みと末尾フッターを一時停止します。リスト末尾には状況に応じて「さらに読み込み中...（`CircularProgressIndicator`）」「追加の読み込みに失敗しました [再試行]（ボタン被り防止のため SnackBar 抑止）」「すべてのデータを表示しました」を表示します。

---

## テスト

本機能は、モデルのシリアライズから UI の全アクションまで、**100% のテストカバレッジ**を実現しています。

- **Unit Test**:
  - `UserModel` / `Address` / `UserPage` / `UserPaginationState`: JSON 変換（from/to）、デフォルト値・`copyWith`・等価性の正確性（`user_model_test.dart` / `user_page_test.dart`）。
  - `UserRepository`: 1ページ目キャッシュ優先取得・旧配列キャッシュ互換クリア、2ページ目以降の非キャッシュ取得、API 取得失敗・`null`/メタデータ不正時の挙動、正常空ページ受理、引数境界、CRUD 操作の整合性（`user_repository_test.dart`）。
  - `UserNotifier`: 状態遷移（Loading → Data / Error）、`fetchNextPage()` 連結・ID重複排除・二重リクエスト防止ガード・末尾エラー保持と `isRetry: true` 復旧・世代競合と `refresh()` リセットおよび `ref.mounted` 検証（`user_notifier_test.dart`）。
  - `UserSearchQuery`: 検索クエリの更新・クリア、および大文字小文字を区別しない部分一致（名前・メール）絞り込みとページネーション情報維持の検証（`user_search_query_test.dart`）。
- **Widget Test**:
  - `UserListScreen`: 一覧描画、Empty 状態の表示、初回再試行ボタンの動作、Pull-to-Refresh による1ページ目リセット、大量リストのスクロール（`dragUntilVisible`）と画面外カードタップ検証、末尾到達時の次ページ発火・ローディング/全件完了フッター、2ページ目失敗時の既存リスト維持＆SnackBar抑止＆末尾リトライ復旧、検索中の追加読み込み・フッター一時停止（`user_list_screen_test.dart`）。
- **Golden Test**:
  - `UserListScreen`: ユーザー一覧画面（データあり/空/検索キーワード一致ハイライト/検索結果0件/追加読み込み中/追加読み込みエラー/全件取得完了）のライトモード/ダークモードでの表示確認（`user_list_screen_golden_test.dart`）。

---

## 関連ドキュメント

- [API通信とエラーハンドリングの基盤設計](./api_and_error_handling.md)
- [キャッシュ管理（SharedPreferencesAsync）](./cache.md)
- [ローカルモックサーバー (json-server)](./mock_server.md)
