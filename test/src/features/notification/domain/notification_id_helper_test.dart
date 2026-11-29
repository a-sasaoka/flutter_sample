import 'package:checks/checks.dart';
import 'package:flutter_sample/src/features/notification/domain/notification_id_helper.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NotificationIdHelper', () {
    test('memoNotificationId は決定的であり予約範囲 (1000..2147483647) に収まること', () {
      const idA = '550e8400-e29b-41d4-a716-446655440000';
      const idB = '6ba7b810-9dad-11d1-80b4-00c04fd430c8';

      final first = NotificationIdHelper.memoNotificationId(idA);
      final second = NotificationIdHelper.memoNotificationId(idA);
      final other = NotificationIdHelper.memoNotificationId(idB);

      check(first).equals(second);
      check(first).not((it) => it.equals(other));
      check(first).isGreaterOrEqual(NotificationIdHelper.minMemoNotificationId);
      check(first).isLessOrEqual(NotificationIdHelper.maxNotificationId);
      check(other).isGreaterOrEqual(NotificationIdHelper.minMemoNotificationId);
      check(other).isLessOrEqual(NotificationIdHelper.maxNotificationId);
    });

    test('isMemoReminderData は正しいメモ通知データのみ true を返すこと', () {
      check(
        NotificationIdHelper.isMemoReminderData({
          NotificationIdHelper.typeKey: NotificationIdHelper.memoReminderType,
          NotificationIdHelper.memoIdKey: 'memo-123',
        }),
      ).isTrue();

      check(
        NotificationIdHelper.isMemoReminderData({
          NotificationIdHelper.typeKey: 'other',
          NotificationIdHelper.memoIdKey: 'memo-123',
        }),
      ).isFalse();

      check(
        NotificationIdHelper.isMemoReminderData({
          NotificationIdHelper.typeKey: NotificationIdHelper.memoReminderType,
          NotificationIdHelper.memoIdKey: '   ',
        }),
      ).isFalse();

      check(
        NotificationIdHelper.isMemoReminderData({
          NotificationIdHelper.typeKey: NotificationIdHelper.memoReminderType,
          NotificationIdHelper.memoIdKey: 123,
        }),
      ).isFalse();
    });

    test('extractMemoIdFromRawPayload は有効なJSONからmemoIdを抽出し無効時はnullを返すこと', () {
      check(
        NotificationIdHelper.extractMemoIdFromRawPayload(
          '{"path":"/memos?memoId=m1","data":{"type":"memo_reminder","memoId":" m1 "}}',
        ),
      ).equals('m1');

      final details = NotificationIdHelper.extractMemoReminderDetails(
        '{"path":"/memos?memoId=m1","data":{"type":"memo_reminder","memoId":"m1","scheduledAt":"2026-11-30T00:00:00.000Z"}}',
      );
      check(details).isNotNull();
      check(details?.memoId).equals('m1');
      check(details?.path).equals('/memos?memoId=m1');
      check(details?.scheduledAt).equals('2026-11-30T00:00:00.000Z');

      check(NotificationIdHelper.extractMemoIdFromRawPayload(null)).isNull();
      check(NotificationIdHelper.extractMemoIdFromRawPayload('/memos'))
          .isNull();
      check(NotificationIdHelper.extractMemoIdFromRawPayload('[1,2]')).isNull();
      check(NotificationIdHelper.extractMemoIdFromRawPayload('{invalid-json'))
          .isNull();
      check(
        NotificationIdHelper.extractMemoIdFromRawPayload(
          '{"path":"/memos","data":{"type":"test_notification"}}',
        ),
      ).isNull();
    });
  });
}
