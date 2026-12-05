import 'package:checks/checks.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_sample/src/features/notification/data/timezone_initializer.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:mocktail/mocktail.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:timezone/timezone.dart' as tz;

class MockTalker extends Mock implements Talker;

/// `timeZoneOffset` のみを任意値に差し替えられるテスト用 DateTime
class _FixedOffsetDateTime extends DateTime {
  new(this._customOffset) : super.utc(2026, 11, 29, 12);

  final Duration _customOffset;

  @override
  Duration get timeZoneOffset => _customOffset;
}

void main() {
  late MockTalker mockTalker;

  setUp(() {
    mockTalker = MockTalker();
    when(() => mockTalker.debug(any<dynamic>())).thenReturn(null);
    when(() => mockTalker.warning(any<dynamic>())).thenReturn(null);
  });

  group('TimezoneInitializer', () {
    test('端末のIANAタイムゾーンが取得できた場合、そのロケーションが設定されること', () async {
      var fetchCount = 0;
      final initializer = TimezoneInitializer(
        talker: mockTalker,
        clock: () => DateTime(2026, 11, 29, 12),
        fetchLocalTimezone: () async {
          fetchCount++;
          return 'Asia/Tokyo';
        },
      );

      await initializer.initialize();
      check(tz.local.name).equals('Asia/Tokyo');
      check(fetchCount).equals(1);

      // 2回目呼び出しでもエラーなく再設定できること
      await initializer.initialize();
      check(tz.local.name).equals('Asia/Tokyo');
      check(fetchCount).equals(2);
    });

    test('タイムゾーン名が空または不正な場合、オフセット一致のロケーションへフォールバックすること', () async {
      final initializer = TimezoneInitializer(
        talker: mockTalker,
        clock: () => _FixedOffsetDateTime(const Duration(hours: 9)),
        fetchLocalTimezone: () async => 'Invalid/Timezone',
      );

      await initializer.initialize();
      check(tz.local.currentTimeZone.offset).equals(const Duration(hours: 9));
      verify(() => mockTalker.warning(any<dynamic>())).called(1);
    });

    test('タイムゾーン取得が空文字を返しオフセット一致もない場合、UTC へフォールバックすること', () async {
      final initializer = TimezoneInitializer(
        talker: mockTalker,
        clock: () => _FixedOffsetDateTime(const Duration(minutes: 7)),
        fetchLocalTimezone: () async => '   ',
      );

      await initializer.initialize();
      check(tz.local).equals(tz.UTC);
      verify(() => mockTalker.warning(any<dynamic>())).called(1);
    });

    test('タイムゾーン取得で例外が発生した場合、クラッシュせずフォールバックされること', () async {
      final initializer = TimezoneInitializer(
        talker: mockTalker,
        clock: () => _FixedOffsetDateTime(Duration.zero),
        fetchLocalTimezone: () async => throw Exception('Platform error'),
      );

      await initializer.initialize();
      check(tz.local.currentTimeZone.offset).equals(Duration.zero);
      verify(() => mockTalker.warning(any<dynamic>())).called(1);
    });

    test('timezoneInitializerProvider が TimezoneInitializer インスタンスを提供すること', () {
      final container = ProviderContainer(
        overrides: [
          loggerProvider.overrideWithValue(mockTalker),
          clockProvider.overrideWithValue(() => DateTime(2026, 11, 29)),
        ],
      );
      addTearDown(container.dispose);

      final initializer = container.read(timezoneInitializerProvider);
      check(initializer).isA<TimezoneInitializer>();
    });
  });
}
