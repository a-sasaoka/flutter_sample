import 'dart:convert';

import 'package:flutter_sample/src/core/exceptions/app_exception.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'ai_extracted_document.freezed.dart';
part 'ai_extracted_document.g.dart';

/// AIが抽出した書類のカテゴリ
enum AiDocumentCategory {
  /// 仕事
  @JsonValue('work')
  work,

  /// 個人・プライベート
  @JsonValue('personal')
  personal,

  /// アイデア
  @JsonValue('idea')
  idea,
}

/// AI構造化出力（Structured Outputs）で画像から抽出した書類データモデル
@freezed
sealed class AiExtractedDocument with _$AiExtractedDocument {
  /// コンストラクタ
  const factory({
    /// 書類・メモのタイトル（必須）
    required String title,

    /// 要約内容（必須）
    required String summary,

    /// カテゴリ（必須）
    required AiDocumentCategory category,

    /// 金額（任意・0以上の整数）
    int? amount,

    /// 日付（任意・ISO YYYY-MM-DD 形式）
    String? date,

    /// タグ一覧（任意・重複除外済み）
    @Default(<String>[]) List<String> tags,
  }) = _AiExtractedDocument;

  const new _();

  /// JSONマップからインスタンスを生成する
  factory fromJson(Map<String, dynamic> json) =>
      _$AiExtractedDocumentFromJson(json);

  /// AIが返した生JSON文字列を厳格に検証して [AiExtractedDocument] に変換する
  ///
  /// 構文エラー・必須項目欠落・型不一致・不正日付などが含まれる場合は
  /// [DataParseException] をスローします。
  factory parseFromRawJson(String rawJson) {
    final Object? decoded;
    try {
      decoded = jsonDecode(rawJson);
    } on FormatException catch (e) {
      throw DataParseException(message: 'Invalid JSON format: ${e.message}');
    }

    if (decoded is! Map<String, dynamic>) {
      throw const DataParseException(
        message: 'Structured document response must be a JSON object.',
      );
    }

    final title = _requireNonEmptyString(decoded, 'title');
    final summary = _requireNonEmptyString(decoded, 'summary');
    final category = _requireCategory(decoded, 'category');
    final amount = _parseOptionalNonNegativeInt(decoded, 'amount');
    final date = _parseOptionalIsoDate(decoded, 'date');
    final tags = _parseOptionalTags(decoded, 'tags');

    return AiExtractedDocument.fromJson({
      'title': title,
      'summary': summary,
      'category': category,
      'amount': amount,
      'date': date,
      'tags': tags,
    });
  }

  static final RegExp _isoDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// ISO形式（YYYY-MM-DD）の文字列を実在するローカル暦日の [DateTime] に変換する
  /// 形式不正または存在しない日付（例: 2026-02-30）の場合は null を返す
  static DateTime? tryParseIsoLocalDate(String value) {
    final match = _isoDatePattern.firstMatch(value);
    if (match == null) {
      return null;
    }
    if (match.groups([1, 2, 3]) case [
      final String yearText,
      final String monthText,
      final String dayText,
    ]) {
      final year = int.parse(yearText);
      final month = int.parse(monthText);
      final day = int.parse(dayText);
      final parsed = DateTime(year, month, day);
      if (parsed.year == year && parsed.month == month && parsed.day == day) {
        return parsed;
      }
    }
    return null;
  }

  /// [date] フィールドをローカル暦日の [DateTime] として返す（未設定時は null）
  DateTime? get parsedDate {
    final rawDate = date;
    if (rawDate == null) {
      return null;
    }
    return tryParseIsoLocalDate(rawDate);
  }

  static String _requireNonEmptyString(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String) {
      throw DataParseException(message: 'Field "$key" must be a string.');
    }
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      throw DataParseException(message: 'Field "$key" must not be empty.');
    }
    return trimmed;
  }

  static String _requireCategory(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value is! String) {
      throw DataParseException(message: 'Field "$key" must be a string.');
    }
    const allowedCategories = {'work', 'personal', 'idea'};
    if (!allowedCategories.contains(value)) {
      throw DataParseException(message: 'Field "$key" has unsupported value.');
    }
    return value;
  }

  static int? _parseOptionalNonNegativeInt(
    Map<String, dynamic> map,
    String key,
  ) {
    final value = map[key];
    if (value == null) {
      return null;
    }
    if (value is! int || value < 0) {
      throw DataParseException(
        message: 'Field "$key" must be a non-negative integer or null.',
      );
    }
    return value;
  }

  static String? _parseOptionalIsoDate(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw DataParseException(
        message: 'Field "$key" must be an ISO date string or null.',
      );
    }
    final trimmed = value.trim();
    if (tryParseIsoLocalDate(trimmed) == null) {
      throw DataParseException(
        message: 'Field "$key" must be a valid YYYY-MM-DD date.',
      );
    }
    return trimmed;
  }

  static List<String> _parseOptionalTags(Map<String, dynamic> map, String key) {
    final value = map[key];
    if (value == null) {
      return const <String>[];
    }
    if (value is! List<dynamic>) {
      throw DataParseException(
        message: 'Field "$key" must be a list of strings.',
      );
    }
    final normalized = <String>[];
    final seen = <String>{};
    for (final item in value) {
      if (item is! String) {
        throw DataParseException(
          message: 'All elements in "$key" must be strings.',
        );
      }
      final trimmed = item.trim();
      if (trimmed.isNotEmpty && seen.add(trimmed)) {
        normalized.add(trimmed);
      }
    }
    return normalized;
  }
}
