# モックサーバー (json-server)

## 概要

このプロジェクトでは、バックエンドAPIが未完成の場合や、通信制限のある環境でも開発を止めないために、**`json-server`** を使ったローカルモックサーバー環境を導入しています。

アプリのソースコード（Dart）を一切書き換えることなく、接続先の設定（Flavor）を切り替えるだけで、手元のパソコン内で動作する擬似的なAPIと通信できます。

---

## 🛠 技術スタック

- **ツール**: [json-server](https://github.com/typicode/json-server) (安定版 0.17.4 を推奨)
- **データ形式**: JSON

---

## 📁 ディレクトリ構成

モックサーバーに関連するファイルは、プロジェクトルートの `mock/` ディレクトリに集約されています。

```plaintext
mock/
 ├── db.json          # データの「倉庫」。APIが返す実データ（users, memos, me等）を定義
 ├── routes.json      # パスの「案内図」。カスタムURL（/users/me等）のルーティング設定
 ├── middleware.js    # 動的処理・プロキシモック・エラースイッチハンドラー
 ├── error_on.sh      # 擬似エラーON用スクリプト（fail ファイル作成）
 ├── error_off.sh     # 擬似エラーOFF用スクリプト（fail ファイル削除）
 └── start.sh         # json-server 起動用スクリプト
```

---

## 🚀 使い方

### 1. サーバーの起動

ターミナルで以下のコマンドを実行します。

```bash
./mock/start.sh
```

成功すると、`http://localhost:3000` でモックサーバーが起動します。

### 2. アプリの起動

Flutterアプリを **`local` フレーバー** で起動してください。  
`config/flavor_local.json` の `BASE_URL` が `http://localhost:3000` に設定されているため、自動的にモックサーバーへ接続されます。

---

## 📡 サポートされているモック API 一覧

| カテゴリ | メソッド / パス | 動作概要 |
| :--- | :--- | :--- |
| **ユーザー管理** | `GET /users`（`?page=&limit=` 対応）<br>`POST /users`<br>`PATCH /users/:id`<br>`DELETE /users/:id` | ユーザー一覧取得（クエリ指定時はページングオブジェクト返却、未指定時は全件配列）、新規追加、編集、削除（`db.json` に永続化。計45件テストデータ収録） |
| **プロフィール** | `GET /users/me`<br>`PUT /users/me`<br>`DELETE /users/me` | ログインユーザー本人のプロフィール取得・更新・退会時サーバーデータ削除モック（`db.json` 非破壊で `200 OK` 返却） |
| **認証** | `POST /auth/login`<br>`POST /auth/refresh`<br>`POST /auth/reauthenticate`<br>`DELETE /auth/account` | 有効なJWT形式（`sub` クレーム含む）のダミートークン発行、アクセストークン更新、再認証・アカウント削除モック（[mock/middleware.js](../mock/middleware.js)） |
| **メモ管理** | `GET /memos`<br>`POST /memos`<br>`PUT /memos/:id`<br>`DELETE /memos/:id` | メモ一覧取得、新規作成、編集、論理/物理削除（`db.json` に永続化） |
| **ルート検索** | `POST /computeRoutesProxy` | 出発地・目的地の座標補間ポリライン自動生成、移動手段ごとの所要時間・距離計算 |
| **場所検索** | `POST /placesSearchProxy` | 東京駅・東京タワーなど主要スポット検索、入力キーワードに応じた動的候補生成 |

---

## ✨ このモックサーバーでできること

単に固定値を返すだけでなく、**実際のAPIに近い「振る舞い」** をシミュレートできます。

### 1. データの永続化 (CRUD対応)

- **GET**: データの取得
- **POST**: 新しいデータの追加
- **PATCH / PUT**: 既存データの更新
- **DELETE**: データの削除

例えば、アプリから「ユーザー追加（POST）」を実行すると、`mock/db.json` の中身が自動的に書き換えられ、次回の取得（GET）時には追加されたデータが含まれるようになります。

### 2. 高度な動的モック処理 (`mock/middleware.js`)

- **ユーザー一覧ページネーション (`GET /users?page=1&limit=20`)**: [mock/middleware.js](../mock/middleware.js) により、`page` または `limit` クエリパラメータが指定された場合は `json-server` 本体のページング・ソート処理（`_page` / `_limit` / `_sort=id` / `_order=asc`）へ委譲して実行中の内部状態から取得し、`X-Total-Count` ヘッダーを基に `items`・`page`・`limit`・`totalCount`・`hasMore` を含むメタデータ付きオブジェクト形式で返却します（[mock/db.json](../mock/db.json) に全45件収録、`page < 1` や `limit` が `1..100` 範囲外などの不正値には `400` を返却、クエリ未指定時は後方互換のため `json-server` 標準の全件配列を返却）。これにより、1ページ目（20件）→ 2ページ目（20件）→ 3ページ目（5件）の無限スクロールや、`./mock/error_on.sh` による2ページ目以降のエラー復旧テストを100%無料で再現できます。
- **ルート検索プロキシ (`/computeRoutesProxy`)**: アプリから指定された出発地と目的地の緯度経度から、Google Encoded Polyline を自動エンコードして返却します。
- **場所検索プロキシ (`/placesSearchProxy`)**: 部分一致による主要スポット検索に加え、自由入力されたキーワードに応じたダミー候補を動的に返却します。
- **再認証・退会モック (`/auth/reauthenticate`, `/auth/account`, `DELETE /users/me`)**: [mock/middleware.js](../mock/middleware.js) により、`POST /auth/reauthenticate` では `password` 未入力・空文字または `'wrong-password'` に対して `401` を返却し、`DELETE /auth/account` では `Authorization: Bearer` ヘッダーの有無を検証します。また `DELETE /users/me`（リライト後パス `/me` を含む）では `mock/db.json` のデータ構造を破壊せず Git 差分を発生させないまま `200 OK` を返却します。

---

## 🚨 エラー発生のシミュレーション（ファイルスイッチ方式）

「サーバーがダウンした」「通信に失敗した」といった異常系のテストを、コードを書き換えずに実行できます。

### エラーを発生させる

ターミナルで以下のコマンドを実行します。

```bash
./mock/error_on.sh
```

これにより `mock/fail` というファイルが作成され、これ以降の **すべてのAPIリクエストに対して 500 Internal Server Error が返る** ようになります。

### 通常状態に戻す

ターミナルで以下のコマンドを実行します。

```bash
./mock/error_off.sh
```

`mock/fail` ファイルが削除され、通常の正常なレスポンスに戻ります。

---

## 💡 開発のヒント

- **データの初期化**: `db.json` を直接編集することで、いつでもテスト用データを準備・リセットできます。
- **Androidエミュレータでの注意**: Androidエミュレータから接続する場合、自身のパソコン（localhost）を指すIPアドレスは `10.0.2.2` になります。必要に応じて `config/flavor_local.json` を調整してください。
- **意図的な遅延**: 起動コマンドに `--delay 2000` を追加することで、わざと2秒の遅延を発生させ、ローディング画面のテストなどが可能です。

---
