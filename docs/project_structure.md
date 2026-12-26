# ディレクトリ構成

以下はプロジェクトの主要ディレクトリとファイルの構成です。
それぞれの役割をコメントで補足しています。
自動生成ファイルは原則除外しています。

```plaintext
flutter_sample
├── .env*                                                       # 秘匿情報・個人設定ファイル（Git管理外。env.example参照）
├── .github/                                                    # GitHub ActionsによるCI/CDワークフロー設定
├── assets/                                                     # アプリで使用する画像やアプリアイコンなどのアセット
│   ├── animations/                                             # Lottie アニメーションJSONファイル
│   ├── fonts/                                                  # PDF出力・テスト共用の日本語フォント (NotoSansJP / OFL.txt)
│   ├── icons/                                                 # 各環境（Flavor）用の元アプリアイコン画像
│   └── markdown/                                              # 利用規約・プライバシーポリシーのMarkdown文書
├── android/
│   └── app/src/
│       ├── main/res/layout/                                    # Android AppWidget レイアウトXML等
│       └── {flavor}/                                           # Android用の環境別Firebase設定等を格納
├── config/                                                     # 環境毎の公開設定ファイル（JSON形式。Git管理対象）
│   ├── flavor_local.json
│   ├── flavor_dev.json
│   ├── flavor_stg.json
│   └── flavor_prod.json
├── docs/                                                       # プロジェクトの詳細な仕様・ドキュメント群
├── functions/                                                  # Firebase Cloud Functions (自作API) のソースコード (TypeScript)
│   ├── src/                                                   # API実装コード (index.ts)
│   ├── package.json                                           # Node.js依存パッケージとビルド定義
├── mock/                                                       # ローカル開発用モックサーバー（json-server / middleware）
│   ├── db.json                                                # モックデータ
│   ├── routes.json                                            # ルーティング設定
│   ├── middleware.js                                          # 動的APIモック処理・エラースイッチ
│   ├── error_on.sh / error_off.sh                             # 擬似エラー切り替えスクリプト
│   └── start.sh                                               # サーバー起動スクリプト
├── firebase.json                                               # Firebaseエミュレータ/Hostingの設定ファイル
├── firestore.rules                                             # Firestoreのセキュリティルール設定
├── firestore.indexes.json                                      # Firestoreのインデックス設定
├── ios/
│   ├── MemoWidget/                                             # iOS WidgetKit (SwiftUI) ウィジェットターゲット
│   └── Runner/
│       └── Firebase/                                           # iOS用の環境別Firebase設定を格納
├── maestro/                                                    # Maestro による E2E テストシナリオ（YAML）を格納
├── scripts/                                                    # ビルドサイズ分析などの各種運用スクリプト
│   └── analyze_app_size.sh                                     # アプリサイズ分析・DevToolsスナップショット生成
├── test/                                                       # テストコード（lib配下と完全に1対1のディレクトリ構成）
├── tool/                                                       # 開発補助スクリプト・ツール
│   ├── apns/                                                   # iOSシミュレーター用 APNs ペイロード＆プッシュ通知送信スクリプト
│   └── hooks/                                                  # Git Pre-commit フック等
└── lib
    ├── firebase_options_*.dart                                 # 各環境別のFirebase設定ファイル（Git管理外）
    ├── main.dart                                               # 共通のアプリ起動ロジック（各main_*.dartから呼び出される）
    ├── main_local.dart                                         # ローカル環境用エントリポイント
    ├── main_e2e.dart                                           # E2Eテスト用エントリポイント
    ├── main_dev.dart                                           # 開発環境用エントリポイント
    ├── main_stg.dart                                           # ステージング環境用エントリポイント
    ├── main_prod.dart                                          # 本番環境用エントリポイント
    ├── gen                                                     # flutter_gen による自動生成アセットコード
    │   └── assets.gen.dart                                     # 型安全なアセット参照クラス (Assets.*)
    ├── l10n                                                    # 多言語対応用のARBファイルを格納するディレクトリ
    │   ├── app_en.arb                                          # 英語翻訳ファイル
    │   └── app_ja.arb                                          # 日本語翻訳ファイル
    └── src
        ├── app                                                 # アプリケーション全体の構成要素
        │   ├── constants                                       # アプリ全体共通の定数（ストレージキー定義 SecureStorageKeys / SharedPrefKeys 等）
        │   ├── database                                        # Driftデータベース本体（テーブル統合管理）
        │   └── router                                          # ルーティング（GoRouter）関連・認証ガード
        │       └── routes/                                     # 各機能・タブごとに分割されたルート定義（part of）
        ├── core                                                # アプリ全体で共通的に利用される基盤コード
        │   ├── analytics                                       # イベント計測関連、カスタムObserver
        │   ├── config                                          # 環境設定（EnvConfig, AppEnv）、テーマ、リモート設定・フィーチャーフラグ等
        │   ├── database                                        # データベースインスタンスの提供、Talker連携
        │   ├── exceptions                                      # 共通の例外クラス定義
        │   ├── network                                         # APIクライアント、Interceptor（自動リトライ・べき等性・パフォーマンス自動計測含む）
        │   ├── performance                                     # パフォーマンス計測基盤（Firebase Performance）
        │   ├── services                                        # 共通サービス（画像選択・URL起動・誤ロック抑止ハンドラー等）
        │   ├── storage                                         # 永続化・キャッシュ（SharedPreferences・SecureStorage・画像キャッシュ）
        │   ├── ui                                              # 共通UI関連（エラーハンドリングなど）
        │   ├── utils                                           # 共通ユーティリティ（ロギング・通信状態・ライフサイクル・フォーム検証等）
        │   └── widgets                                         # 汎用UI部品（ダイアログや画像キャッシュウィジェット、共通画面）
        └── features                                            # 各機能ごとのモジュール（Layered Architecture）
            ├── app_lock                                        # アプリロック機能（PINパスコード / 生体認証）
            ├── auth                                            # 認証機能
            ├── chart                                           # グラフ表示機能（fl_chart）
            ├── chat                                            # AIチャット機能
            ├── dev_tools                                       # 開発者ツール機能（ストレージ確認・編集、再ビルド最適化検証等）
            ├── home                                            # ホーム画面（動的お知らせバナー、ハブナビゲーション）
            ├── home_widget                                     # ホーム画面ウィジェット連携（WidgetKit/AppWidget・メモ自動同期）
            ├── legal                                           # 法的情報・Markdown閲覧機能（利用規約・プライバシーポリシー）
            ├── map                                             # 地図・現在地表示・住所ランドマーク検索・2点間ルート案内機能
            ├── memos                                           # メモ一覧・オフライン操作機能
            ├── notification                                    # Push通知・ローカル通知・ディープリンク機能
            ├── onboarding                                      # オンボーディング機能
            ├── pdf_export                                      # 日本語PDFレポート生成・印刷プレビュー・CSV出力機能
            ├── profile                                         # プロフィール登録・変更機能
            ├── qr_scanner                                      # QRコードリーダー機能（カメラ・画像解析・スキャン履歴）
            ├── settings                                        # 設定画面
            ├── share                                           # SNSシェア機能（OS標準共有・特定SNS連携・画像動的生成）
            ├── splash                                          # スプラッシュ画面
            ├── subscription                                    # サブスクリプション＆ペイウォール機能（モック課金エンジン・ProFeatureGate・DevTools連動）
            ├── ui_effects                                      # UI演出・アニメーション機能（Lottie事前キャッシュ、状態連動Lottieボタン等）
            └── user                                            # ユーザー管理機能
                ├── application                                 # 状態管理・ビジネスロジック (Notifier)
                ├── data                                        # データ取得処理 (Repository / API)
                ├── domain                                      # ドメインモデル・エンティティ定義 (Model)
                └── presentation                                # 画面(UI)層 (Screen / Widget)
```

---
