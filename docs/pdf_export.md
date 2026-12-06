# 日本語PDFレポート生成・印刷プレビュー・CSV出力機能 (PDF & CSV Export)

## 概要

本機能は、アプリ内に保存されている**メモ一覧**（検索・カテゴリ・未同期絞り込み／全件切替対応）および**売上推移データ**（7日間／14日間の期間切替対応）をもとに、文字化けしない**日本語PDF帳票（A4・複数ページ対応）**および**Excel対応CSVファイル**を動的生成し、アプリ内でのズーム対応プレビュー・OS標準印刷・OS標準共有（ファイル保存を含む）を一貫して行う機能です。

---

## 📁 ディレクトリ構成

```plaintext
lib/src/features/pdf_export/
 ├── domain/
 │    ├── report_export_config.dart      # 出力対象・全件切替・CSV BOM設定の状態モデル (Freezed)
 │    ├── report_labels.dart             # PDF/CSV生成層へ渡す多言語文言モデル (Freezed)
 │    ├── report_preview_data.dart       # PDFバイト列・ページ画像リスト・メタ情報モデル (Freezed)
 │    └── report_source.dart             # 出力データ種別（メモ一覧 / 売上集計）Enum
 ├── data/
 │    ├── csv_report_generator.dart      # RFC 4180準拠CSV生成およびUTF-8 BOM有無切替エンコード
 │    ├── pdf_font_loader.dart           # 日本語TTFフォント読込・メモリキャッシュ・重複読込抑止
 │    ├── pdf_printing_client.dart       # printingプラグイン（layoutPdf / raster）抽象化ラッパー
 │    └── pdf_report_generator.dart      # A4複数ページ対応の日本語PDF帳票（表組み・サマリー）生成
 ├── application/
 │    ├── pdf_export_controller.dart     # 状態管理（全件監視・設定切替・プレビュー生成・印刷/共有）
 │    ├── pdf_export_service.dart        # 帳票生成・ラスタライズ・印刷・共有・Talkerロギング統括
 │    └── report_labels_l10n.dart        # AppLocalizations解決およびReportLabelsマッピング
 └── presentation/
      └── pdf_export_screen.dart         # カスタムプレビュー・条件切替・アクションバーUI
```

---

## 💡 実装のポイントとアーキテクチャ

### 1. 同梱日本語フォントの共有化とメモリキャッシュ戦略

`pdf` パッケージ標準の Helvetica フォントでは日本語がトーフ（文字化け）になるため、プロジェクト共通アセットの `assets/fonts/NotoSansJP-Regular.ttf` を `flutter_gen` 経由で型安全に読み込み、`pw.ThemeData.withFont` のベース・太字・イタリック・フォールバックフォントとして組み込んでいます。

- **テストアセットとの単一ソース管理**: 従来ゴールデンテスト用に `test/` 配下に置いていたフォントファイルを `git mv` で `assets/fonts/` へ統合し、[flutter_test_config.dart](../test/flutter_test_config.dart) とアプリ本体の双方で共用しています。また、SIL Open Font License 1.1 のライセンス本文（`assets/fonts/OFL.txt`）も同ディレクトリに同梱しています。
- **メモリキャッシュと同時実行調停**: [pdf_font_loader.dart](../lib/src/features/pdf_export/data/pdf_font_loader.dart) を `keepAlive: true` で提供し、初回ロード後の `pw.Font` をメモリ保持するとともに、`Future.microtask` によるロード中 `Future` 管理で並列要求を1回に集約し、同期例外発生時を含めて失敗時はキャッシュせず再試行可能にしています。

### 2. A4複数ページPDF帳票と RFC 4180 準拠・UTF-8 BOM 選択式CSV生成

- **日本語PDF帳票生成 ([pdf_report_generator.dart](../lib/src/features/pdf_export/data/pdf_report_generator.dart))**: `pw.MultiPage` と `pw.TableHelper.fromTextArray` を使用してヘッダー・フッター（ページ番号表示）・集計サマリーカード・カテゴリ内訳・改ページを伴う一覧表を出力します。極端に長い本文や改行過多な入力による1ページ溢れを防ぐため、文字数（`maxMemoContentLength` / `maxMemoTitleLength`）と行数（`maxMemoContentLines` / `maxMemoTitleLines`）の双方を制限しています。また、[report_labels_l10n.dart](../lib/src/features/pdf_export/application/report_labels_l10n.dart) 経由のロケール別件数フォーマットにより日英双方で自然な件数表記を実現しています。
- **CSVエクスポート ([csv_report_generator.dart](../lib/src/features/pdf_export/data/csv_report_generator.dart))**: メモのタイトル・本文に対して `neutralizeFormulaValue` による数式インジェクション対策（先頭の `=`・`+`・`-`・`@`・タブ・改行への `'` 付与）を行ったうえで RFC 4180 準拠エスケープと CRLF 改行を適用します（売上数値および負の差額列は対象外）。画面上のスイッチで Excel 文字化け対策の UTF-8 BOM（先頭3バイト）付与を切り替えられます。
  - **設計上の前提と制約（Excel 再保存・再オープン時の注意）**: OWASP CSV Injection ガイドラインで指摘されているとおり、出力された CSV を Excel で開いて編集・CSV 形式で上書き再保存したうえで再度開いた場合は、表計算ソフト側の仕様により接頭辞 `'` 等が取り除かれ数式として評価される可能性があります。本機能はログイン中ユーザー自身の端末内メモデータを閲覧・出力する個人利用を前提としており、元テキスト（例: `-` 始まりの箇条書き等）の欠損を避けるため文字削除ではなく `'` 前置を採用しています（第三者間での CSV 再保存・再配布まで保護する必要がある要件では、Excel 専用形式の採用等へ拡張する方針です）。

### 3. `material_ui` 完全統合の独自プレビュー画面 (`Printing.raster` + `InteractiveViewer`)

`printing` パッケージ標準の `PdfPreview` ウィジェットではなく、[pdf_printing_client.dart](../lib/src/features/pdf_export/data/pdf_printing_client.dart) 経由で `Printing.raster` により生成したページ別PNG画像を、`material_ui` 準拠の [pdf_export_screen.dart](../lib/src/features/pdf_export/presentation/pdf_export_screen.dart) 内で `InteractiveViewer` ＋ `ListView` として描画する設計を採用しています。これにより、既存テーマ（Light/Dark）との完全な統一、ピンチ拡大・スクロール操作、および外部プラットフォームビューに依存しない決定論的テストを両立しています。

### 4. メモ・売上データ連携とアプリロック誤作動抑止・iPadファイル名対応

- **メモ・売上のリアルタイム連携 ([pdf_export_controller.dart](../lib/src/features/pdf_export/application/pdf_export_controller.dart))**: `select` と Record 分解により `source` と `includeAllMemos` だけを監視し、CSV の BOM 切替のみでは PDF 再生成を行わないよう最適化しています。また、非同期ビルドの世代管理により、切替直前の遅い取得完了で CSV 用スナップショットが上書きされないようにしています。メモ一覧では現在の絞り込み結果と全件出力（`MemoNotifier.sortMemos` 順維持）を切り替えられ、売上集計では `salesChartControllerProvider` の 7日間／14日間に追従します。
- **バイナリ展開の抑制とエラー表示保護 ([report_preview_data.dart](../lib/src/features/pdf_export/domain/report_preview_data.dart) / [pdf_export_screen.dart](../lib/src/features/pdf_export/presentation/pdf_export_screen.dart))**: `TalkerRiverpodObserver` によるログ文字列化で巨大な PDF/PNG バイト列が展開されないよう `@Freezed(toStringOverride: false)`＋カスタム `toString` を採用しています。再生成に失敗した際も古いプレビューを残さずエラー＆再試行表示へ切り替え、出力ボタンを安全に無効化します。
- **誤ロック抑止 ([pdf_export_service.dart](../lib/src/features/pdf_export/application/pdf_export_service.dart))**: OS印刷ダイアログ呼び出し（`Printing.layoutPdf`）およびOSシェアシート呼び出しの双方で、Core層の [lock_suppression_handler.dart](../lib/src/core/services/lock_suppression_handler.dart) を経由し、ダイアログ復帰時のアプリロック誤作動を防ぎます。
- **ファイル名保持とiPad対応 ([share_service.dart](../lib/src/features/share/application/share_service.dart))**: メモリバイト列（`XFile.fromData`）共有時にネイティブプラットフォーム側でファイル名が失われないよう `ShareParams` の `fileNameOverrides` に対応し、`context.sharePositionOrigin` によりiPadでのポップオーバー座標も安全に指定しています。
- **画面導線とルーティング ([pdf_export_routes.dart](../lib/src/app/router/routes/pdf_export_routes.dart))**: トップレベルルート `/report-export?source=...` として定義し、[memo_screen.dart](../lib/src/features/memos/presentation/memo_screen.dart) の AppBar、[sales_chart_screen.dart](../lib/src/features/chart/presentation/sales_chart_screen.dart) の AppBar、および [home_screen.dart](../lib/src/features/home/presentation/home_screen.dart) の開発メニュー（非 `prod` 環境）から遷移できます。

---

## 🧪 テスト方針

- **Domain / Data 単体テスト**: `ReportSource` のクエリ解釈とラベル解決、`CsvReportGenerator` の RFC 4180 エスケープ・BOM 有無バイト列検証、`PdfFontLoader` のキャッシュ・並列重複抑止・失敗リトライ検証、`PdfReportGenerator` の実フォント読込・複数ページ分割・0件出力・長文トリミング・売上7日/14日PDFヘッダー検証を実施。
- **Application 単体テスト**: `MockPdfPrintingClient` / `MockShareService` とスパイ関数を用い、`PdfExportService` のファイル名・MIME・`fileNameOverrides`・誤ロック抑止・`sharePositionOrigin` 受け渡しを検証。`PdfExportController` は `container.listen` と完了待機制御を用いて状態切替・未ログイン保護・エラー復旧を検証。
- **Widget & Golden テスト**: [pdf_export_screen_test.dart](../test/src/features/pdf_export/presentation/pdf_export_screen_test.dart) で UI 操作・ローディング/エラー再試行・印刷/共有結果別の SnackBar 表示・例外ハンドリング（`ErrorHandler`）を網羅し、[pdf_export_screen_golden_test.dart](../test/src/features/pdf_export/presentation/pdf_export_screen_golden_test.dart) で `precacheImage` を組み合わせた Alchemist ゴールデンテスト（メモ Light/Dark・売上 Light）を実施（**`lib/src/features/pdf_export/` 関連コードおよび遷移元変更ファイルはカバレッジ 100%**）。

---

## 🔗 関連ドキュメント

- [メモ機能仕様 (memos.md)](memos.md)
- [グラフ表示機能仕様 (chart.md)](chart.md)
- [SNSシェア機能仕様 (share.md)](share.md)
- [ルーティング設計 (routing.md)](routing.md)
- [ゴールデンテスト詳細仕様 (golden_test_details.md)](golden_test_details.md)
