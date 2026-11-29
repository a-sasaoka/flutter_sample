# データ永続化・ローカルDB（SharedPreferences / Drift / SecureStorage）

本プロジェクトでは、データの性質や用途に合わせて3種類の永続化手法を使い分けています。

1. **SharedPreferencesAsync**: テーマ設定や軽量なAPIキャッシュなど、Key-Value形式の単純なデータの保存。
2. **Drift（SQLite）**: オフライン対応が必要な複雑な構造を持つデータの保存。強力なクエリや型安全なテーブル定義が可能です。
3. **FlutterSecureStorage**: 認証トークンや暗号化PINパスコードなど、よりセキュアに保存したい機密情報向け。

---

## 📁 基盤層のファイル構成

永続化の仕組みは `lib/src/core/` および `lib/src/app/` に集約されています。具体的な機能（メモ帳など）での活用方法は、[メモ機能のドキュメント](./memos.md) を参照してください。

```plaintext
lib/src/app/constants/
 └── storage_keys.dart                 # ストレージキーの一元管理（SecureStorageKeys / SharedPrefKeys）

lib/src/core/storage/
 ├── shared_preferences_provider.dart  # SharedPreferencesAsyncの提供
 ├── cache_manager.dart                # APIレスポンス等のキャッシュ管理
 └── secure_storage_provider.dart      # FlutterSecureStorageの提供

lib/src/features/auth/data/
 └── token_storage.dart                # 認証トークンの管理（SecureStorage利用）

lib/src/features/qr_scanner/data/
 └── qr_scan_histories_dao.dart        # QRスキャン履歴のデータアクセス（Drift DAO）

lib/src/app/database/
 └── app_database.dart                 # Driftデータベース本体（テーブルの統合管理）

lib/src/core/database/
 ├── database_provider.dart            # AppDatabaseの提供とリソース管理
 └── drift_talker_interceptor.dart     # Talkerへのクエリログ出力
```

---

## 💡 ストレージキーの一元管理 (`SecureStorageKeys` / `SharedPrefKeys`)

`SharedPreferences` や `FlutterSecureStorage` で使用するキー文字列が各プロバイダやリポジトリに直書きされるのを防ぐため、`lib/src/app/constants/storage_keys.dart` に定数クラスとして定義・一元管理しています。

- **`SecureStorageKeys`**: `access_token`, `refresh_token`, `custom_user_id`, `custom_user_email`, `app_lock_passcode` 等の暗号化保存用キー
- **`SharedPrefKeys`**: `theme_mode`, `theme_scheme`, `text_scale`, `locale_key`, `onboarding_completed` 等の標準保存用キー

---

## 💡 Drift（SQLite）による本格的なローカルDB

複雑なデータ構造や、オフライン環境でもデータを自由に操作（作成・更新・削除）したい場合は、**Drift** を採用しています。

### 1. 型安全なテーブル定義とDAOの活用

Dartのクラスとしてテーブルを定義でき、`build_runner` によって型安全なクエリコードが自動生成されます。\
本プロジェクトでは、クエリロジックが Repository 層に溢れないよう、機能ごとに **DAO (Data Access Object)** を作成してカプセル化しています。

また、`AppDatabase` クラス自体は「データベースの構造（テーブル定義）」にのみ責任を持ち、具体的な接続方法（スマホのファイルシステムやメモリ等）は一切知りません。  
この設計（疎結合）により、ユニットテストが非常に容易になっています。

### 2. リソース管理とライフサイクル

`database_provider.dart` では、データベース接続（Executor）の作成と DB インスタンスの生成を分離しています。

- **`databaseExecutorProvider`**: データベースの接続そのものを提供（`drift_flutter` を使用）。
- **`appDatabaseProvider`**: 上記の Executor を受け取って `AppDatabase` を初期化します。Riverpod の `ref.onDispose` を利用して、プロバイダーが破棄された際にデータベース接続を確実に閉じる（`db.close()`）よう実装されています。

この構成により、`AppDatabase` のインスタンス化には必ず有効な Executor が必要となり、ロギング（Interceptor）の適用漏れなどを防ぐことができます。

### 3. 統合ロギング（Talker）との連携

`DriftTalkerInterceptor` を通じて、実行されたすべての SQL クエリが `Talker` ログに出力されます。

- **パフォーマンス監視**: 各クエリの実行時間（ミリ秒）が記録され、スロークエリの特定に役立ちます。
- **エラー詳細**: 例外発生時、失敗した SQL 文と引数が詳細にログ出力され、デバッグ効率が向上しています。

### 4. Streamによるリアルタイム同期

DBの値が変更されると、それを監視しているUIが自動的に更新される `watch` 機能を備えています。  
これにより、複雑な状態管理をDB層に委ねることができ、コードがシンプルになります。

### 5. 安全なスキーママイグレーション戦略

テーブル定義の追加やカラム拡張の際、移行元バージョンに応じた適切なマイグレーションを行うため、`AppDatabase.migration` に段階的なマイグレーションステップを定義しています（※マルチユーザー完全分離が導入されたバージョン 3 への移行時はデータ保護のため旧メモの初期化が実行されますが、バージョン 3 から 4 への移行では既存の端末内データが安全に保護されながら新規カラムが追加されます）。実装詳細は [app_database.dart](../lib/src/app/database/app_database.dart) を参照してください。

- **バージョン 1**: 初期リリース（`memos` テーブル）
- **バージョン 2**: `qr_scan_histories` テーブルの新規追加（QRコード履歴機能）
- **バージョン 3**: `memos` テーブルへの `userId` カラム追加（マルチユーザー完全分離）
- **バージョン 4**: `memos` テーブルへの `category` カラム（Nullable TextColumn）追加（カテゴリ別タグ絞り込み機能）
- **バージョン 5**: `memos` テーブルへの `sortOrder` カラム（NOT NULL、デフォルト 0）追加（ドラッグ＆ドロップ並び替え機能）
- **バージョン 6**: `memos` テーブルへの `updated_at_micros` カラム（Nullable IntColumn）追加（同秒内のリモート更新比較・未同期保護用）
- **バージョン 7**: `memos` テーブルへの `reminder_at` カラム（Nullable DateTimeColumn）追加（端末ローカル専用のリマインダー通知日時管理、`mergeRemoteMemos` 時の設定保持）

### 6. オフラインファースト設計の実装例

具体的な実装パターン（同期ロジック等）については、[メモ機能の実装詳細](./memos.md) や [QRコードリーダーの実装詳細](./qr_scanner.md) を参照してください。

### 6. スキーママイグレーションと冪等性の担保 (schemaVersion = 3: Issue #314)

アプリの機能拡張に伴うローカルテーブル構造の変更は、[app_database.dart](../lib/src/app/database/app_database.dart) の `migration.onUpgrade` で安全に管理されます。
スキーマバージョン 2 から 3 への引き上げでは、`Memos` テーブルへ `userId` カラムを追加し、旧データをクリアしてマルチユーザー環境へクリーン移行します。
マイグレーション処理内では SQLite の `PRAGMA table_info` を実行してカラムの有無を事前に判定することで、再実行時や開発中のリビルド時にもエラーにならない**冪等性（Idempotency）**を徹底しています。

---

## 💡 SharedPreferencesAsync 採用のメリットと設計

これまでの Flutter 開発では、`SharedPreferences.getInstance()` の読み込みを待つために `main.dart` の処理をブロックしたり、Riverpod で `UnimplementedError` を投げてオーバーライドするといった複雑な初期化処理が「定石」とされてきました。

本プロジェクトでは `SharedPreferencesAsync` を用いることで、これらの複雑なハックを完全に排除しています。

### 1. シンプルで安全なプロバイダ定義

`SharedPreferencesAsync` はコンストラクタで I/O を行わないため、Riverpod の `@Riverpod(keepAlive: true)` を用いて同期的に安全にインスタンスを提供できます。実装詳細は [shared_preferences_provider.dart](../lib/src/core/storage/shared_preferences_provider.dart) を参照してください。

### 2. コンストラクタ注入（DI）の徹底

`CacheManager` は、コンストラクタで直接 `SharedPreferencesAsync` を受け取ります。  
`TokenStorage` は、コンストラクタで直接 `FlutterSecureStorage` を受け取ります。  
これにより、Riverpod の `Ref` に依存せず、純粋な Dart クラスとして動作します。実装詳細は [cache_manager.dart](../lib/src/core/storage/cache_manager.dart) や [token_storage.dart](../lib/src/features/auth/data/token_storage.dart) を参照してください。

### 3. 非同期前提のアーキテクチャ

データの読み書き自体（`getString`, `setString` 等）は非同期のため、UI層からは Riverpod の `AsyncValue`（`ref.watch(xxxProvider).when(...)`）などを活用し、「データ取得中はローディングを出す」といった、Flutter本来の宣言的なUI構築に自然にフィットする作りになっています。

---

## 📦 各ラッパークラスの役割

生の `SharedPreferencesAsync` に直接アクセスさせず、目的に特化したクラスを経由させることで、キー名のタイポを防ぎ、ロジックを安全に保っています。

### CacheManager (`cache_manager.dart`)

APIのレスポンスなどを一時的に保存するクラスです。
単なる保存だけでなく、**保存日時を付与し、有効期限（TTL）を過ぎたデータは非同期で破棄する**という実用的なキャッシュロジックが組み込まれています。

### TokenStorage (`token_storage.dart`)

アクセストークンやリフレッシュトークン、および独自認証のユーザー識別情報（`customUserId` / `customUserEmail`）を `FlutterSecureStorage` を用いてセキュアに暗号化保存します。  
`saveTokens()` 時にアクセストークン（JWT）から `jwt_utils.dart` を用いて `sub` / `email` クレーム（未設定時は呼び出し元から渡された識別情報）を抽出し、暗号化キーストアに安全に保持します。なお、`saveTokens()` の書き込み途中失敗時はログイン経路では書き込んだキーを削除し、リフレッシュ経路（`preserveExistingOnFailure: true`、[auth_repository.dart](../lib/src/features/auth/data/auth_repository.dart)）では書き込み前の既存の有効な資格情報を復元して保持します。
DioのInterceptor（通信割り込み）と連携し、APIリクエスト時に自動でトークンをヘッダーに付与すると共に、`currentUserIdProvider` を通じて各機能へユーザーIDを提供します。

---

## 🧪 テスト時の永続化のモック

永続化層はすべて Riverpod で抽象化されているため、テスト時にインメモリデータベースやモックへ差し替えることが容易です。

- **Drift**: `NativeDatabase.memory()` を使うことで、高速なインメモリテストが可能です。テスト実装例は [app_database_test.dart](../test/src/app/database/app_database_test.dart) を参照してください。
- **SharedPreferences**: `mocktail` を用いて `MockSharedPreferencesAsync` を作成し、`sharedPreferencesProvider.overrideWithValue(mockPrefs)` で注入することで、柔軟で高速なモックテストが可能です。テスト実装例は [shared_preferences_provider_test.dart](../test/src/features/dev_tools/application/shared_preferences_provider_test.dart) を参照してください。

この構成により、実際のデバイスストレージに依存しない、高速でクリーンなテスト環境を実現しています。

---
