import 'dart:convert';

import 'package:flutter_sample/src/features/notification/domain/notification_payload.dart';

/// 🔔 メモのリマインダー通知IDおよびペイロード判定のユーティリティ
abstract final class NotificationIdHelper {
  /// メモ通知用IDの最小値（0〜999は開発者テスト通知等との衝突回避のため予約）
  static const int minMemoNotificationId = 1000;

  /// 32bit符号付き整数の最大値
  static const int maxNotificationId = 2147483647;

  /// 通知ペイロードの種別キー
  static const String typeKey = 'type';

  /// 通知ペイロードのメモIDキー
  static const String memoIdKey = 'memoId';

  /// メモリマインダー通知を表す種別値
  static const String memoReminderType = 'memo_reminder';

  /// 通知ペイロードの予定日時キー
  static const String scheduledAtKey = 'scheduledAt';

  /// メモID（UUID等）から決定的かつ衝突しにくい通知ID（1000〜2147483647）を生成する
  ///
  /// Dart の `String.hashCode` はプロセス再起動ごとに変わる可能性があるため、
  /// アプリ再起動後も同じIDで予約・キャンセルできるよう FNV-1a 32bit ハッシュを使用します。
  static int memoNotificationId(String memoId) {
    var hash = 0x811c9dc5;
    for (final byte in utf8.encode(memoId)) {
      hash ^= byte;
      hash = (hash * 0x01000193) & 0x7fffffff;
    }
    const range = maxNotificationId - minMemoNotificationId + 1;
    return minMemoNotificationId + (hash % range);
  }

  /// ペイロードの `data` マップがメモリマインダー通知を表しているか判定する
  static bool isMemoReminderData(Map<String, dynamic> data) {
    final type = data[typeKey];
    final memoId = data[memoIdKey];
    return type == memoReminderType &&
        memoId is String &&
        memoId.trim().isNotEmpty;
  }

  /// 予約通知に保存された JSON ペイロード文字列からメモリマインダー情報を抽出する
  ///
  /// メモリマインダー以外の通知（テスト通知等）または不正なJSONの場合は `null` を返します。
  static ({String memoId, String? path, String? scheduledAt})?
  extractMemoReminderDetails(String? rawPayload) {
    if (rawPayload == null || !rawPayload.trimLeft().startsWith('{')) {
      return null;
    }
    try {
      final decoded = jsonDecode(rawPayload);
      if (decoded is! Map<String, dynamic>) {
        return null;
      }
      final payload = NotificationPayload.fromJson(decoded);
      if (!isMemoReminderData(payload.data)) {
        return null;
      }
      final scheduledAt = payload.data[scheduledAtKey];
      return (
        memoId: (payload.data[memoIdKey] as String).trim(),
        path: payload.path,
        scheduledAt: scheduledAt is String ? scheduledAt : null,
      );
    } on Object {
      return null;
    }
  }

  /// 予約通知に保存された JSON ペイロード文字列から `memoId` を抽出する
  ///
  /// メモリマインダー以外の通知（テスト通知等）または不正なJSONの場合は `null` を返します。
  static String? extractMemoIdFromRawPayload(String? rawPayload) {
    return extractMemoReminderDetails(rawPayload)?.memoId;
  }
}
