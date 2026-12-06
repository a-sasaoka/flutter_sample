import 'package:flutter_sample/src/features/pdf_export/domain/report_source.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'report_export_config.freezed.dart';

/// レポート出力およびプレビューの設定状態
@freezed
sealed class ReportExportConfig with _$ReportExportConfig {
  /// コンストラクタ
  const factory({
    /// 出力対象データ種別
    @Default(ReportSource.memos) ReportSource source,

    /// メモ出力時に検索・絞り込みを無視して全メモを対象とするかどうか
    @Default(false) bool includeAllMemos,

    /// CSV出力時に Excel 文字化け対策の UTF-8 BOM を付与するかどうか
    @Default(true) bool includeCsvBom,
  }) = _ReportExportConfig;
}
