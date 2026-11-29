import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/utils/logger_provider.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:talker_flutter/talker_flutter.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

part 'timezone_initializer.g.dart';

/// 端末のローカルタイムゾーン名（IANA識別子）を取得する関数型
typedef LocalTimezoneFetcher = Future<String> Function();

// coverage:ignore-start
Future<String> _defaultLocalTimezoneFetcher() async {
  final timezoneInfo = await FlutterTimezone.getLocalTimezone();
  return timezoneInfo.identifier;
}
// coverage:ignore-end

/// 🕒 `timezone` パッケージのデータベース初期化と端末ローカルタイムゾーン設定を行うクラス
class TimezoneInitializer {
  /// コンストラクタ
  new({
    required this._talker,
    required this._clock,
    LocalTimezoneFetcher? fetchLocalTimezone,
  }) : _fetchLocalTimezone = fetchLocalTimezone ?? _defaultLocalTimezoneFetcher;

  final Talker _talker;
  final DateTime Function() _clock;
  final LocalTimezoneFetcher _fetchLocalTimezone;
  bool _isDatabaseInitialized = false;

  /// タイムゾーンデータベースを初期化し、`tz.local` を端末のローカルタイムゾーンに設定する
  Future<void> initialize() async {
    if (!_isDatabaseInitialized) {
      tz_data.initializeTimeZones();
      _isDatabaseInitialized = true;
    }

    try {
      final identifier = (await _fetchLocalTimezone()).trim();
      if (identifier.isEmpty) {
        throw const FormatException('Empty timezone identifier');
      }
      final location = tz.getLocation(identifier);
      tz.setLocalLocation(location);
      _talker.debug('🕒 タイムゾーンを設定しました: $identifier');
    } on Object catch (e) {
      _talker.warning('🕒 端末のタイムゾーン取得に失敗したためフォールバックを使用します: $e');
      _applyOffsetFallbackLocation();
    }
  }

  void _applyOffsetFallbackLocation() {
    final offset = _clock().timeZoneOffset;
    for (final location in tz.timeZoneDatabase.locations.values) {
      if (location.currentTimeZone.offset == offset) {
        tz.setLocalLocation(location);
        _talker.debug('🕒 オフセットからフォールバックタイムゾーンを設定しました: ${location.name}');
        return;
      }
    }
    tz.setLocalLocation(tz.UTC);
    _talker.debug('🕒 フォールバックとして UTC を設定しました');
  }
}

/// 🕒 [TimezoneInitializer] を提供するプロバイダー
@Riverpod(keepAlive: true)
TimezoneInitializer timezoneInitializer(Ref ref) {
  return TimezoneInitializer(
    talker: ref.watch(loggerProvider),
    clock: ref.watch(clockProvider),
  );
}
