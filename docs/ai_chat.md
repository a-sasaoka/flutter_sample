# AIチャット機能 (Firebase AI Logic)

## 概要

本機能は、Googleの最新の生成AIモデル（Gemini）を活用し、アプリ内でユーザーと自然言語による対話を行うチャットアシスタント機能です。  
バックエンドとして「Firebase AI Logic」を利用し、高速かつコンテキスト（会話履歴）を保持したストリーミング応答を実現しています。

## 技術スタック

- **AI SDK**: `firebase_ai` パッケージ（Firebase AI Logic）
- **モデル**: 公開設定ファイル (`config/flavor_*.json`) に定義された `AI_MODEL` （例: `gemini-3.5-flash-lite`）を `envConfigProvider` で読み込み
- **プロバイダー**: `USE_AGENT_PLATFORM` フラグにより、エンタープライズ版 (`FirebaseAI.agentPlatform()`) とデベロッパー標準版 (`FirebaseAI.googleAI()`) を環境設定経由で動的切り替え
- **状態管理**: Riverpod (`@riverpod`), Freezed
- **UI制御**: Flutter Hooks (`flutter_hooks`)
- **セキュリティ**: Firebase App Check

## 📁 ディレクトリ構成

本プロジェクトのフィーチャー駆動設計（Feature-Driven Architecture）に基づき、`lib/src/features/chat/` 配下に各層を配置し、さらにデータ層では**インターフェースの分離**を行っています。

```plaintext
chat/
 ├── domain/
 │    ├── chat_message.dart           # メッセージのドメインモデル (Sealed class)
 │    ├── chat_action_type.dart       # ツール種別 (Enum)
 │    ├── chat_action_constants.dart  # ツール名・引数・戻り値キーの定数定義
 │    ├── chat_stream_event.dart      # AIストリーミングイベント (Sealed class)
 │    └── ai_extracted_document.dart  # 構造化出力ドメインモデル・厳格JSONパーサー (Freezed)
 ├── data/
 │    ├── chat_api_client.dart        # AI通信のインターフェース定義（抽象）
 │    ├── gemini_api_client.dart      # Firebase AI Logic を用いた実処理（構造化スキーマ含む）
 │    ├── chat_repository.dart        # クライアントを利用し、エラーハンドリング等をラップする層
 │    └── chat_provider.dart          # 各クラスの依存関係を解決するProvider定義（専用ステートレスモデル含む）
 ├── application/
 │    └── chat_notifier.dart          # UI状態の管理とストリーミング処理 (Notifier)
 └── presentation/
      ├── chat_bubble_shimmer.dart    # チャットの返答待ち骨組み（Shimmer）表示
      └── chat_screen.dart            # チャット画面のUI
```

## 💡 実装のコアコンセプトとポイント

### 1. インターフェース分離と強力なテスト容易性 (Data層)

FirebaseのSDKに直接依存するのではなく、`ChatApiClient` というインターフェースを定義し、実装（`GeminiApiClient`）をRiverpodのDIで注入しています。  
これにより、テスト時にはモックのクライアントに差し替えるだけで、実際にAPI通信を発生させることなく、ストリーミングのUI描画やエラー処理のテストが100%安全かつ高速に行えます。

### 2. Sealed Class による安全な状態モデリング (Domain層)

チャットメッセージのモデル（`ChatMessage`）には Dart 3 の `sealed class` と Freezed の Union 型を採用しています。  
フラグ（`bool isUser`, `bool isLoading` 等）による曖昧な状態管理を排除し、以下の5つの状態をコンパイラレベルで厳密に区別しています。

- `ChatMessage.user`: ユーザーの送信メッセージ（テキスト、添付画像）
- `ChatMessage.ai`: AIの返答メッセージ
- `ChatMessage.loading`: AIの考え中（ストリーミング開始前）
- `ChatMessage.action`: アプリ機能（ツール）の実行履歴・結果チップ
- `ChatMessage.error`: 通信エラー等

### 3. ストリーミング API を用いたリアルタイム応答 (Application層)

ユーザーを待たせないUXを実現するため、AIからの返答は一括で受け取るのではなく、チャンク（断片）ごとに受け取るストリーミング方式を採用しています。

- **Repository**: クライアントから受け取ったテキストの Stream を返却。
- **Notifier**: `await for` ループを用いてチャンクを受信するたびに State を更新し、文字がタイピングされるようなリアルタイムなUI描画を実現。

### 4. 会話履歴（コンテキスト）の保持と安全なセッション破棄

AIが文脈を理解した対話を行えるよう、クライアント内で `ChatSession` クラスを利用しています。  
本プロジェクトでは `keepAlive: true` を設定した `ChatRepository` および `ChatNotifier` により、**「画面を閉じたりホームに戻ったりしても、会話の履歴をアプリ内で保持し続ける」** という、モダンなチャットアプリの挙動を実現しています。

- **明示的なリセット**: ユーザーが会話を新しくやり直したい場合は、画面上部の「履歴をすべて削除」ボタンからいつでもコンテキストをリセットできます。
- **サインアウト・アカウント切り替え時の自動破棄**: 同一端末でのプライバシー保護と情報漏えい防止のため、[chat_notifier.dart](../lib/src/features/chat/application/chat_notifier.dart) は [auth_service.dart](../lib/src/features/auth/application/auth_service.dart) の認証状態（`currentUserIdProvider` および `isAuthenticatedProvider`）をリアクティブに監視しています。独自認証環境でもJWTの `sub` クレームから取得した `customUserId` が提供されるため、Firebase認証と同様にアカウント変更が確実に検知されます（Issue #314）。ユーザーIDの変更やログアウト（未ログインへの遷移）を検知すると、画面上の履歴クリア（`clearHistory()`）と同時に [chat_provider.dart](../lib/src/features/chat/data/chat_provider.dart) の `chatRepositoryProvider` を自動で無効化（`invalidate`）し、Geminiモデル内部の会話セッションも含めて安全に破棄・再生成します。
- **進行中リクエストの遮断（Fencing）**: メッセージ送信中（ストリーミング含む）にログアウトやアカウント切り替えが発生した場合でも、旧アカウントの通信結果が新しいアカウントの画面状態に混入しないよう、世代管理カウンターによる厳格なコールバック遮断（Fencing）を実施しています。
- **入力欄（UIローカル状態）の下書き破棄とFencing**: 会話履歴だけでなく、チャット入力欄（[chat_screen.dart](../lib/src/features/chat/presentation/chat_screen.dart)）で送信前に選択されていた添付画像（下書き画像）や入力中のテキストについても、認証状態の変更（サインアウトや別ユーザーへの切り替え）を検知して自動的にクリアし、別ユーザーへの入力内容の残留・漏えいを防止しています。また、画像選択中にアカウントが切り替わった場合も、UI層の世代管理カウンターによるFencingにより、非同期で遅延完了した画像データを破棄して新画面への混入を確実に遮断します。

### 5. OS タイムゾーン情報を含めた日時コンテキスト制御

AI が世界各地の正確な現地日付・時刻を認識できるよう、`systemInstruction` および送信メッセージに端末 OS から動的取得したタイムゾーン情報（時差オフセットおよび時差名）を付与しています。

- **フォーマット拡張**: `DateTime` の拡張メソッド `toFormattedStringWithTimezone()` （例: `2026-08-11 07:30 (Timezone: +09:00, JST)`）を使用し、時差指定なしの日時を AI が UTC（世界協定時）と誤認識して現地日付の解答がずれるリスクを低減・防止しています。

### 6. UI とエラーのローカライズ (Presentation層)

- **テーマ連動**: メッセージの吹き出し（Bubble）は、アプリ全体の `ColorScheme` に完全に連動します。ユーザーは `primaryContainer`、AI は `surfaceContainerHighest` を使用し、視覚的な一貫性を保っています。
- **リッチな表現**: AI からの返答には `flutter_markdown_plus` を採用し、コードブロックや強調表示などを美しくレンダリングします。
- **オフライン制御**: デバイスがオフラインの際、送信ボタンを自動的に非活性化（タップ不可・グレーアウト）し、無効なリクエストを防止します。テキスト入力自体は継続可能とし、オンライン復帰後にスムーズに送信できるUXに配慮しています。
- **エラーハンドリング**: 通信エラー発生時は `errorContainer` の配色でメッセージを表示し、エラー内容の多言語翻訳は、`BuildContext` を持つ UI 層で行うという責務の分離を徹底しています。

### 7. マルチモーダル対応（画像認識・写真付き対話）

テキストによる対話だけでなく、カメラ撮影やフォトライブラリから選択した画像を添付して AI に質問・解析できるマルチモーダル機能を備えています。

- **共通基盤の活用**: アプリ全体の共通サービスクラスである [image_picker_service.dart](../lib/src/core/services/image_picker_service.dart) を利用し、カメラ撮影やアルバムからの写真取得を行います。外部画面（カメラ/ギャラリー）起動時の誤ロック防止処理（`lockSuppressionRunner`）も共通サービス側で一括制御されます。
- **ドメインモデルの拡張**: [chat_message.dart](../lib/src/features/chat/domain/chat_message.dart) の `ChatMessage.user` に画像バイトデータ（`Uint8List? imageBytes`）を保持し、端末の一時ファイル削除に影響されない安全なメモリ内保持と高いテスト容易性を実現しています。
- **データ送信と InlineDataPart**: [gemini_api_client.dart](../lib/src/features/chat/data/gemini_api_client.dart) において、画像データが添付されている場合は `Content.multi([TextPart(prompt), InlineDataPart('image/jpeg', imageBytes)])` を構築して Gemini API へ送信します。
- **UI/UX の最適化**: [chat_screen.dart](../lib/src/features/chat/presentation/chat_screen.dart) では、写真選択時に入力欄上部へサムネイルプレビューと削除ボタンを表示します。テキストが未入力で写真のみ送信された場合でも、自動的にデフォルトプロンプトとして送信され、送信後のチャット履歴吹き出し内には角丸の画像サムネイルが綺麗にレイアウトされます。

### 8. AI Function Calling（ツール呼び出し）によるアプリ操作エージェント機能

ユーザーの自然言語による指示（例:「牛乳と卵を買うとメモして」「登録されているメモを検索して」「ダークモードに切り替えて」など）から、Gemini が自律的に意図を判断し、アプリ内の機能を自動実行するエージェント機能を備えています。

- **Feature-Driven Architecture と依存性逆転（DIP）**:
  - 共通基盤である Core 層が個別 Feature に依存しないよう、Core 層の [app_action_dispatcher.dart](../lib/src/core/actions/app_action_dispatcher.dart) に抽象インターフェースと Provider を定義しています。
  - アプリ結合層（Composition Root）である App 層の [app_action_dispatcher_impl.dart](../lib/src/app/actions/app_action_dispatcher_impl.dart) で具体的な機能呼び出し（メモ作成・検索やテーマ変更）を実装し、[app_action_overrides.dart](../lib/src/app/actions/app_action_overrides.dart) 経由で [main.dart](../lib/main.dart) に注入しています。
  - Chat 層（[chat_notifier.dart](../lib/src/features/chat/application/chat_notifier.dart)）は Core 層の抽象のみを参照してツールを実行するため、Feature 同士の密結合を完全に防止しています。
- **双方向ストリーミングと多段階対話ループ**:
  - [gemini_api_client.dart](../lib/src/features/chat/data/gemini_api_client.dart) において、Gemini SDK の `Tool` / `FunctionDeclaration` を宣言し、AI からのストリーミング応答を [chat_stream_event.dart](../lib/src/features/chat/domain/chat_stream_event.dart)（`ChatStreamEvent.text` / `ChatStreamEvent.functionCall`）へマッピングしています。
  - [chat_notifier.dart](../lib/src/features/chat/application/chat_notifier.dart) が `functionCall` を受信すると、Dispatcher 経由でアクションを実行し、タイムラインに [chat_message.dart](../lib/src/features/chat/domain/chat_message.dart) の `ChatMessage.action`（[chat_action_type.dart](../lib/src/features/chat/domain/chat_action_type.dart)）を挿入します。
  - [chat_repository.dart](../lib/src/features/chat/data/chat_repository.dart) の `sendFunctionResponseStream` を通じてツールの実行結果を AI に返却し、AI からの後続ストリーム（最終回答テキスト）を受信して描画します。無限ループを防止するため、最大ターン数制限（安全装置）を備えています。
- **定数管理による堅牢性**:
  - AI との通信に用いるツール名や入出力キー文字列は [chat_action_constants.dart](../lib/src/features/chat/domain/chat_action_constants.dart) に定数定義し、マジックストリングを排除しています。
- **多言語化（Localization）**:
  - アクションチップの表示文言は、[chat_screen.dart](../lib/src/features/chat/presentation/chat_screen.dart) で `AppLocalizations` を参照して動的に生成し、多言語環境に完全対応しています。
- **世代管理（Fencing）によるセキュリティ保護**:
  - ツール実行の非同期処理中や結果返送ストリーム中にアカウント切り替えやログアウトが発生した場合でも、旧アカウントの実行結果が新しいアカウントの画面状態に反映されないよう、世代管理カウンターによる厳格なコールバック遮断（Fencing）を適用しています。
- **Web検索ツール（Wikipedia連携）による情報補完**:
  - メモ操作やテーマ変更などのアプリ操作に加え、Wikipedia API を利用した Web 検索ツール（`searchWeb`）を独自に組み込んでいます。
  - Core 層の [web_search_service.dart](../lib/src/core/services/web_search_service.dart) が Dio を用いてキーワード検索および記事要約・URL を取得し、AI に返却することで、最新の一般知識や解説を対話の中で提供します。
  - これにより、一部の AI プラットフォーム（Vertex AI Agent Platform など）において Google 検索ツール（Grounding）とカスタム関数（Function Calling）を同一リクエストで併用できない制約（400エラー）を回避し、すべての環境で安定した検索とツール実行の両立を実現しています。

### 9. AI構造化出力（Structured Outputs）による写真からの書類・レシート解析 (Issue #328)

レシート・名刺・手書きメモ・書類の画像を解析し、自由文ではなく厳格な JSON 構造（タイトル・要約・カテゴリ・金額・日付・タグ）として抽出する構造化出力機能を備えています。

- **ステートレス `GenerativeModel` の分離**: 会話履歴を保持し Function Calling ツールを持つチャット用 `ChatSession` とは別に、[chat_provider.dart](../lib/src/features/chat/data/chat_provider.dart) で構造化出力専用のステートレス `GenerativeModel` を生成しています。`gemini-3.5` 系でも `temperature` は指定せず、`responseMimeType`（`application/json`）と `responseSchema` のみを設定します。
- **スキーマ定義と既存MIME判別の再利用**: [gemini_api_client.dart](../lib/src/features/chat/data/gemini_api_client.dart) の `aiDocumentResponseSchema` で必須項目（タイトル・要約・カテゴリ）および任意項目（0以上の整数金額・日付・タグ配列）の型・制約を指定します。日付はスキーマ説明で ISO `YYYY-MM-DD` 形式を要求し、実際の形式と実在暦日の妥当性検証は [ai_extracted_document.dart](../lib/src/features/chat/domain/ai_extracted_document.dart) の `AiExtractedDocument.parseFromRawJson` が担います。画像形式の判別には既存の `buildContent` / `detectImageMimeType` を再利用して PNG / JPEG / WebP 以外の未対応画像を弾きます。
- **厳格なドメイン検証（不正JSON防御）**: [ai_extracted_document.dart](../lib/src/features/chat/domain/ai_extracted_document.dart) の `AiExtractedDocument.parseFromRawJson` と [chat_repository.dart](../lib/src/features/chat/data/chat_repository.dart) の `extractDocument` により、空応答は `ChatEmptyResponseException`、構文エラー・必須欠落・空白のみ・未定義カテゴリ・小数/bool/文字列/負数の金額・存在しない暦日（例: 2月30日）・非文字列タグ混入は `DataParseException` として確実に遮断します。
- **Feature間の疎結合連携（DIP）**: Core 層の [document_scanner_service.dart](../lib/src/core/services/document_scanner_service.dart) に抽象インターフェース・DTO・例外を定義し、App 結合層の [document_scanner_service_impl.dart](../lib/src/app/actions/document_scanner_service_impl.dart) と [document_scanner_overrides.dart](../lib/src/app/actions/document_scanner_overrides.dart) を通じて [main.dart](../lib/main.dart) で注入しています。これによりメモ機能との直接依存を完全に排除しています。

## 🛡️ セキュリティ (Firebase App Check)

本機能のAPI呼び出しは、不正なクライアントからのアクセスを防ぐため **Firebase App Check** によって保護されています。

- **開発環境（デバッグ時）**: `main.dart` にて `AndroidDebugProvider` および `AppleDebugProvider` を有効化し、秘匿情報として管理されているデバッグトークン（`.env` の `DEBUG_TOKEN`）から注入して通信を許可しています。
- **本番環境**: リリース時には Play Integrity (Android) や DeviceCheck (iOS) を用いた強力な端末認証が適用されます。

---
