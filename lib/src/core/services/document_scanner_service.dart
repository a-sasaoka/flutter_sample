import 'dart:typed_data';

import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'document_scanner_service.freezed.dart';
part 'document_scanner_service.g.dart';

/// 構造化抽出された書類のカテゴリ
enum ScannedDocumentCategory {
  /// 仕事
  work,

  /// 個人・プライベート
  personal,

  /// アイデア
  idea,
}

/// 画像から抽出された書類データ（Feature間で共有する疎結合DTO）
@freezed
sealed class ScannedDocumentData with _$ScannedDocumentData {
  /// コンストラクタ
  const factory({
    /// 書類・メモのタイトル
    required String title,

    /// 要約本文
    required String summary,

    /// 推定カテゴリ
    required ScannedDocumentCategory category,

    /// 金額（整数・通貨記号なし。未検出時は null）
    int? amount,

    /// 書類の日付（ローカル暦日。未検出時は null）
    DateTime? date,

    /// タグ一覧（書類種別やキーワード）
    @Default(<String>[]) List<String> tags,
  }) = _ScannedDocumentData;
}

/// AI書類スキャン処理で発生する例外の共通基底クラス
sealed class DocumentScanException implements Exception {
  /// コンストラクタ
  const new();
}

/// サポートされていない画像形式が選択された場合の例外
class DocumentScanUnsupportedImageException extends DocumentScanException {
  /// コンストラクタ
  const new();
}

/// AIからの応答が空だった場合の例外
class DocumentScanEmptyResponseException extends DocumentScanException {
  /// コンストラクタ
  const new();
}

/// AI応答のJSON構文やスキーマが不正だった場合の例外
class DocumentScanParseException extends DocumentScanException {
  /// コンストラクタ
  const new({this.message});

  /// 詳細メッセージ（ログ・デバッグ用）
  final String? message;
}

/// 画像から構造化書類データを抽出する共通サービスのインターフェース
abstract class DocumentScannerService {
  /// 指定された画像バイト列を解析し、構造化データを返す
  Future<ScannedDocumentData> scanDocument({
    required Uint8List imageBytes,
    required String prompt,
  });
}

/// [DocumentScannerService] を提供するプロバイダー
///
/// Core層が個別Featureに依存しないよう、デフォルトは未設定（UnimplementedError）とし、
/// アプリ起動時（`main.dart`）やテスト時に具体的な実装でオーバーライドします。
@Riverpod(keepAlive: true)
DocumentScannerService documentScannerService(Ref ref) {
  throw UnimplementedError('documentScannerServiceProvider must be overridden');
}
