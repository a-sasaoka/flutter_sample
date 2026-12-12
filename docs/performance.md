# ⚡️ パフォーマンス最適化・監視ガイド (Performance Optimization & Monitoring)

このドキュメントでは、本プロジェクトにおける **「① 画像キャッシュ戦略」「② Firebase Performance Monitoring」「③ アプリサイズ軽量化」「④ ウィジェット再ビルド最適化」** の4大パフォーマンス施策について、アーキテクチャや仕組み、実装方法を初心者にもわかりやすく解説します。

---

## 🎯 全体像とアーキテクチャ

```mermaid
flowchart TD
    subgraph P1["① 🖼️ 画像キャッシュ戦略 (AppCachedImage)"]
        A["環境別設定 (IMAGE_BASE_URL)"] --> B["メモリ(RAM) & ディスクの自動2層キャッシュ"]
        B --> C["memCacheWidth / memCacheHeight で OOM 防止"]
        C --> D["Shimmer 読み込み & 未設定/エラーフォールバック"]
    end

    subgraph P2["② ⚡️ Firebase Performance Monitoring"]
        E["FirebasePerformanceDioInterceptor"] --> F["HTTP 通信のレイテンシ & ペイロード自動計測"]
        G["PerformanceService.traceExecution"] --> H["非同期処理のカスタムトレース計測"]
        F & H --> I["Firebase コンソールで実環境パフォーマンス監視"]
    end

    subgraph P3["③ 📦 アプリサイズ軽量化 & 分析"]
        J["scripts/analyze_app_size.sh"] --> K["--analyze-size による JSON 生成"]
        K --> L["Flutter DevTools Size Analyzer で視覚的に分析"]
    end

    subgraph P4["④ 🔄 ウィジェット再ビルド最適化 (Rebuild Demo)"]
        M["RebuildDemoScreen (Bad vs Good 比較)"] --> N["select による変更スコープの極小化"]
        M --> O["const コンストラクタによる再生成防止"]
        N & O --> P["RebuildTrackerBadge による再ビルド可視化"]
    end
```

---

## 1. 🖼️ 画像キャッシュ戦略 (Image Caching Strategy)

### 💡 なぜ画像キャッシュが必要なのか？

Flutter アプリでネットワーク画像を毎回そのままダウンロードして描画すると、以下の重大な問題が発生します：

1. **通信量の増大**: 同じ画像を何度もダウンロードするため、ユーザーのギガや通信帯域を圧迫します。
2. **描画の遅延・ちらつき**: 画面を開くたびに画像読み込みが発生し、UIの滑らかさが損なわれます。
3. **メモリ不足（OOM: Out Of Memory）クラッシュ**: 高解像度の画像をそのままメモリ（RAM）に読み込むと、メモリを数十〜数百MB消費してアプリが強制終了します。

本プロジェクトでは、`cached_network_image` と `flutter_cache_manager` をベースに、これらの問題をすべて解決する共通ウィジェット [`AppCachedImage`](../lib/src/core/widgets/app_cached_image.dart) を提供しています。

### 📁 関連ファイル

- [`lib/src/core/widgets/app_cached_image.dart`](../lib/src/core/widgets/app_cached_image.dart): 画像キャッシュ・メモリ最適化・フォールバックを担う共通ウィジェット
- [`lib/src/core/storage/image_cache_service.dart`](../lib/src/core/storage/image_cache_service.dart): メモリおよびディスクの画像キャッシュを一括消去する管理サービス
- [`lib/src/features/dev_tools/presentation/image_cache_demo_screen.dart`](../lib/src/features/dev_tools/presentation/image_cache_demo_screen.dart): 開発者ツール内の画像キャッシュ動作確認デモ画面

### 🚀 主な機能と実装のポイント

#### ① メモリ（RAM）使用量の自動最適化

表示領域（`width` / `height`）と端末の `devicePixelRatio`（ピクセル密度）から、**実際に必要なピクセル数だけをメモリにデコード**（`memCacheWidth` / `memCacheHeight`）します。
4Kなどの巨大な画像（非最適化時のメモリ展開 約33MB）が指定されても、メモリ消費を最小限（150×150px のアイコンなら約90KB程度 = 150×150×4バイト）に抑えられます。

表示領域と画面密度に応じた自動リサイズ（`memCacheWidth` / `memCacheHeight`）の実装は [app_cached_image.dart](../lib/src/core/widgets/app_cached_image.dart) の `AppCachedImage` クラス、円形アバターとしての呼び出し例は [user_list_screen.dart](../lib/src/features/user/presentation/user_list_screen.dart) の `UserListScreen` や [image_cache_demo_screen.dart](../lib/src/features/dev_tools/presentation/image_cache_demo_screen.dart) を参照してください。

#### ② 形状のバリエーション（Dart 3 パターン対応）

- `AppCachedImage(...)`: 通常の四角形
- `AppCachedImage.rounded(...)`: 角丸（`borderRadius` 指定可能）
- `AppCachedImage.circle(...)`: 円形アバター表示（正円クリップ）

#### ③ Shimmer（骨組みアニメーション）と安全なフォールバック

- **読み込み中**: スケルトン（Shimmer）アニメーションを表示（テスト実行時は Golden テストの安定化のため自動で静止表示になります）。
- **未設定（URLが null または空文字）**: 人物アイコンなどのデフォルトアイコンを表示。
- **読み込み失敗時**: 壊れた画像アイコンを表示しつつ、予期せぬ例外を `Talker` 経由で Crashlytics に Non-fatal Error として記録。

#### ④ キャッシュの一括クリア（`ImageCacheService`）

ユーザーがログアウトした際や開発中の動作確認で、メモリ上のキャッシュと端末ストレージ（ディスク）上の画像キャッシュを一括削除できます。

- **手動クリア**: 開発者ツールデモ画面などから任意のタイミングで `clearCache()` を実行可能です。
- **サインアウト・アカウント変更時の自動消去**: [image_cache_service.dart](../lib/src/core/storage/image_cache_service.dart) の `imageCacheServiceProvider` 内で [auth_service.dart](../lib/src/features/auth/application/auth_service.dart) の `currentUserIdProvider` および `isAuthenticatedProvider` をリアクティブに監視（`ref.listen`）しています。ユーザーのサインアウトや別アカウントへの切り替えを検知すると、バックグラウンドで安全に `clearCache()` が自動呼び出しされ、他ユーザーの個人アイコンや画像データが端末内に残存するのを完全に防ぎます。

キャッシュマネージャー（`imageCacheManagerProvider`）をコンストラクタで必須注入（DI）する設計となっており、キャッシュ一括クリア処理の詳細は [image_cache_service.dart](../lib/src/core/storage/image_cache_service.dart) の `ImageCacheService.clearCache` メソッド、デモ画面での呼び出し例は [image_cache_demo_screen.dart](../lib/src/features/dev_tools/presentation/image_cache_demo_screen.dart) を参照してください。

---

## 2. ⚡️ Firebase Performance Monitoring

### 💡 なぜ実環境のパフォーマンス監視が必要なのか？

開発端末（Wi-Fi接続、高性能Mac/スマホ）では快適に動作していても、本番環境のユーザーは低速なモバイル回線や低スペック端末など、多様な環境でアプリを利用します。
`firebase_performance` を導入することで、**実際のユーザー環境での「HTTP 通信の遅延」や「画面表示・処理時間」を自動でリアルタイム収集・可視化**できます。

### 📁 関連ファイル

- [`lib/src/core/performance/firebase_performance_provider.dart`](../lib/src/core/performance/firebase_performance_provider.dart): `FirebasePerformance` インスタンスを提供するプロバイダー（未初期化時の安全な null ガード付き）
- [`lib/src/core/performance/performance_service.dart`](../lib/src/core/performance/performance_service.dart): 任意の非同期処理の実行時間を計測するカスタムトレースヘルパー
- [`lib/src/core/network/firebase_performance_dio_interceptor.dart`](../lib/src/core/network/firebase_performance_dio_interceptor.dart): Dio の全通信を自動計測するインターセプター
- [`lib/src/core/network/dio_provider.dart`](../lib/src/core/network/dio_provider.dart): Dio へのインターセプター自動登録

### 🚀 主な機能と使い方

#### ① Dio 通信の完全自動計測（`HttpMetric`）

すべての Dio リクエストに対して、以下の指標が自動で Firebase Performance に送信されます：

- **URL & HTTP メソッド**（GET, POST, PUT, DELETE, PATCH 等）
- **通信レイテンシ（所要時間）**
- **HTTP レスポンスステータスコード**（200, 404, 500 等）
- **リクエスト / レスポンスのペイロードサイズ（バイト数）**
- **Content-Type**

開発者が個別の API 通信コードに計測処理を書く必要はなく、Dio を使って通信するだけで自動計測されます。

#### ② 任意の非同期処理を測る「カスタムトレース」（`PerformanceService`）

重いデータ処理や初期化処理などの実行時間を計測したい場合、`PerformanceService.traceExecution` で囲むだけで簡単に計測できます。

カスタムトレースによる非同期処理の計測実装は [performance_service.dart](../lib/src/core/performance/performance_service.dart) の `PerformanceService.traceExecution` メソッド、および具体的な引数指定や例外テストの呼び出し例は [performance_service_test.dart](../test/src/core/performance/performance_service_test.dart) を参照してください。

---

## 3. 📦 アプリサイズ軽量化 & 分析 (App Size Optimization)

### 💡 アプリサイズを小さく保つ重要性

- アプリのダウンロードサイズが大きいと、ユーザーのインストール離脱率が急上昇します。
- 携帯キャリアのセルラー通信ダウンロード制限（200MB等）に引っかかるリスクを回避します。

### 🛠️ サイズ分析スクリプトの使い方

プロジェクトルートに配置された [`scripts/analyze_app_size.sh`](../scripts/analyze_app_size.sh) を使用して、ビルドごとの詳細なサイズ分析 JSON ファイルを生成できます。

```bash
# Android (AppBundle / prod環境) のサイズを分析
./scripts/analyze_app_size.sh android prod

# iOS (IPA / prod環境) のサイズを分析
./scripts/analyze_app_size.sh ios prod
```

### 📊 Flutter DevTools Size Analyzer での可視化手順

1. 以下のコマンドで Flutter DevTools を起動します：

   ```bash
   fvm dart devtools
   ```

2. ブラウザで開いた DevTools 画面上部の **「App Size」** タブをクリックします。
3. スクリプト実行によって `build/size_analysis/` フォルダに出力された JSON ファイル（例: `size_analysis_android_prod_20260830_120000.json`、または `~/.flutter-devtools/app-size-analysis-*.json`）をドラッグ＆ドロップで読み込みます。
4. **ツリーマップ（Treemap）表示**により、どのパッケージやアセット（画像・フォント）がアプリ容量の大半を占めているかを視覚的に特定できます。

```mermaid
pie title アプリ容量の内訳例 (DevTools で可視化)
    "Dart コード & ロジック" : 25
    "Flutter エンジン & Skia/Impeller" : 40
    "画像・フォント・アセット" : 20
    "外部ネイティブライブラリ" : 15
```

### 💡 実践的な軽量化のベストプラクティス

1. **不要なパッケージの排除**: 使っていない依存パッケージを定期的に整理する。
2. **画像の WebP 化・SVG 化**: PNG や JPG を高圧縮率な WebP 形式に変換するか、ベクター画像（SVG）を活用する。
3. **フォントサブセット化**: 日本語フォントなどの巨大な TTF ファイルは、使用する文字のみに絞り込む（Subsetting）。
4. **Android App Bundle (`.aab`) の採用**: ユーザーの端末（CPUアーキテクチャ・画面解像度）に最適化された最小限の APK のみを配信する。

---

## 4. 🔄 ウィジェット再ビルドの最適化と特定 (Rebuild Optimization)

### 💡 なぜ不要な再ビルドが問題なのか？

Flutter は高速な描画エンジンを持っていますが、親ウィジェットで広範囲に `ref.watch(provider)` を行うと、関係のない子ウィジェットまで巻き込んで `build()` が再実行されます。
特にリスト項目や複雑なUIツリー全体が毎フレーム再ビルドされると、**フレームレートの低下（Jank / カクつき）** や **CPU・バッテリーの無駄な消費** を引き起こします。

### 📁 関連ファイル

- [`lib/src/features/dev_tools/presentation/rebuild_demo_screen.dart`](../lib/src/features/dev_tools/presentation/rebuild_demo_screen.dart): 再ビルド最適化の比較デモ画面
- [`lib/src/features/dev_tools/application/rebuild_demo_notifier.dart`](../lib/src/features/dev_tools/application/rebuild_demo_notifier.dart): デモ用の状態管理 Notifier
- [`lib/src/features/dev_tools/domain/rebuild_demo_state.dart`](../lib/src/features/dev_tools/domain/rebuild_demo_state.dart): Freezed による状態モデル

### 🚀 主な最適化テクニック（Bad vs Good）

本プロジェクトの開発者ツール「再ビルド最適化検証」画面では、以下の2つのアプローチの違いを実測バッジで比較・体感できます。

| 観点 | ❌ 非効率な実装（Badモード） | ✅ 最適化された実装（Goodモード） |
| :--- | :--- | :--- |
| **監視範囲** | 親画面全体で `ref.watch(rebuildDemoProvider)` を行い、文字入力ごとに全カード・全バッジが再描画 | 必要なプロパティだけを個別に監視、または子ウィジェットに監視を局所化 |
| **Riverpod `select`** | 未使用（状態の一部が変わっただけで全体が再ビルド） | `ref.watch(provider.select((s) => s.xxx))` を使用し、対象の値が変わった時のみ再ビルド |
| **`const` コンストラクタ** | `const` を付けずに毎回新しいウィジェットインスタンスを生成 | 変更のないヘッダーや静的UIに `const` を付与し、Flutter エンジンによる再ビルドのスキップを保証 |
| **ウィジェットの分割** | 1つの巨大な `build` メソッドにすべてを記述 | リスト項目やバナーを小さな別ウィジェットに切り出し、再描画のスコープを最小限に限定 |

### 🛠️ 再ビルドの可視化ツール（RebuildTrackerBadge）

アプリ内の [`RebuildTrackerBadge`](../lib/src/features/dev_tools/presentation/rebuild_demo_screen.dart) は、対象のウィジェットが `build()` された回数を表示し、色分け（緑: 1回、橙: 2〜3回、赤: 4回以上）で過剰な再描画を視覚的に警告する純粋なコンポーネントです。
Badモードでは親画面の再ビルド回数がそのまま各バッジに渡されることで巻き添え再描画が可視化され、Goodモードでは親画面が `const` で保護され、局所監視された検索バーのみが再描画されます。
Flutter DevTools の **「Performance」タブにある「Rebuild stats」**（Track widget build counts）機能と組み合わせることで、不要な再描画の発生箇所を即座に特定できます。

---

## 5. 📜 リストの段階的読み込み（無限スクロール / ページネーション）

大量の一覧データを初期表示時に全件取得すると、通信時間とメモリ使用量が増大し、画面描画の遅延につながります。
ユーザー一覧機能（[user_repository.dart](../lib/src/features/user/data/user_repository.dart) / [user_notifier.dart](../lib/src/features/user/application/user_notifier.dart) / [user_list_screen.dart](../lib/src/features/user/presentation/user_list_screen.dart)）では、20件単位のページネーションと1ページ目限定TTLキャッシュ、二重リクエスト防止・世代管理（`_requestGeneration`）、検索中の自動追加取得停止、および末尾エラー復旧UIを組み合わせることで、初回表示の高速化と通信負荷の最適化を両立しています。

---

## 🔗 関連ドキュメント

- [APIキャッシュと永続化の設計](./cache.md)
- [環境分け (Flavor) の設定と運用](./flavor.md)
- [採用技術スタック一覧](./tech_stack.md)
