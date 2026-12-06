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

- **テストアセットとの単一ソース管理**: 従来ゴールデンテスト用に `test/` 配下に置いていたフォントファイルを `git mv` で `assets/fonts/` へ統合し、[flutter_test_config.dart](../test/flutter_test_config.dart) とアプリ本体の双方で共用しています。
- **メモリキャッシュと同時実行調停**: [pdf_font_loader.dart](../lib/src/features/pdf_export/data/pdf_font_loader.dart) を `keepAlive: true` で提供し、初回ロード後の `pw.Font` をメモリ保持するとともに、ロード中の並列要求を `_inFlightLoad` で1回に集約（エラー時はキャッシュせず再試行可能）しています。

### 2. A4複数ページPDF帳票と RFC 4180 準拠・UTF-8 BOM 選択式CSV生成

- **日本語PDF帳票生成 ([pdf_report_generator.dart](../lib/src/features/pdf_export/data/pdf_report_generator.dart))**: `pw.MultiPage` と `pw.TableHelper.fromTextArray` を使用してヘッダー・フッター（ページ番号表示）・集計サマリーカード・カテゴリ内訳・改ページを伴う一覧表を出力します。極端に長いメモ本文による単一行オーバーフローを防ぐため、セル本文の上限文字数制御（`maxMemoContentLength`）を行っています。
- **CSVエクスポート ([csv_report_generator.dart](../lib/src/features/pdf_export/data/csv_report_generator.dart))**: カンマ・ダブルクォート・改行を含む項目を RFC 4180 に準拠してエスケープし、改行コードは CRLF で出力します。また、画面上のスイッチにより Excel 文字化け対策の UTF-8 BOM（先頭3バイト）付与を切り替えられます。

### 3. `material_ui` 完全統合の独自プレビュー画面 (`Printing.raster` + `InteractiveViewer`)

`printing` パッケージ標準の `PdfPreview` ウィジェットではなく、[pdf_printing_client.dart](../lib/src/features/pdf_export/data/pdf_printing_client.dart) 経由で `Printing.raster` により生成したページ別PNG画像を、`material_ui` 準拠の [pdf_export_screen.dart](../lib/src/features/pdf_export/presentation/pdf_export_screen.dart) 内で `InteractiveViewer` ＋ `ListView` として描画する設計を採用しています。これにより、既存テーマ（Light/Dark）との完全な統一、ピンチ拡大・スクロール操作、および外部プラットフォームビューに依存しない決定論的テストを両立しています。

### 4. メモ・売上データ連携とアプリロック誤作動抑止・iPadファイル名対応

- **メモ・売上のリアルタイム連携 ([pdf_export_controller.dart](../lib/src/features/pdf_export/application/pdf_export_controller.dart))**: メモ一覧では現在の検索・絞り込み状態（`memoFilterProvider`）を反映するモードと、絞り込みを解除して `MemoNotifier.sortMemos` の順で全件出力するモードを切り替えられます。売上集計では `salesChartControllerProvider` と連動し、7日間／14日間の切り替えに追従します。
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
