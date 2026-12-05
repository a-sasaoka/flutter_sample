import 'dart:math' as math;

// table_calendar 内部の InkWell 用に Flutter 標準の Material を参照
// ignore: deprecated_member_use
import 'package:flutter/material.dart'
    as flutter_material
    show Material, MaterialType;
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_sample/src/core/ui/l10n_extension.dart';
import 'package:flutter_sample/src/core/utils/date_time_provider.dart';
import 'package:flutter_sample/src/core/widgets/empty_state_widget.dart';
import 'package:flutter_sample/src/features/memos/domain/memo_model.dart';
import 'package:flutter_sample/src/features/memos/presentation/widgets/memo_card.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:table_calendar/table_calendar.dart';

/// 📅 メモのカレンダー表示ビュー（月／2週間／週切替・マーカー表示・選択日一覧）
class MemoCalendarView extends HookConsumerWidget {
  /// コンストラクタ
  const new({
    required this.memos,
    required this.selectedDate,
    required this.onDateSelected,
    required this.onMemoTap,
    required this.onMemoDismiss,
    super.key,
  });

  /// 表示対象のメモ一覧（検索・フィルタ適用済み）
  final List<MemoModel> memos;

  /// 現在選択中の日付（未選択時は現在日）
  final DateTime? selectedDate;

  /// 日付選択時のコールバック
  final ValueChanged<DateTime> onDateSelected;

  /// メモカードタップ時のコールバック
  final ValueChanged<MemoModel> onMemoTap;

  /// メモ削除時のコールバック
  final Future<bool> Function(MemoModel memo) onMemoDismiss;

  /// カレンダーとリマインダーピッカーで共通利用する選択可能な上限日（現在年+10年の年末、最低2035年）
  static DateTime maxScheduleLocalDate(DateTime reference) {
    final local = reference.toLocal();
    return DateTime(math.max(2035, local.year + 10), 12, 31);
  }

  static DateTime _normalizeUtcDay(DateTime dateTime) {
    final local = dateTime.toLocal();
    return DateTime.utc(local.year, local.month, local.day);
  }

  static DateTime _clampDay(DateTime day, DateTime firstDay, DateTime lastDay) {
    if (day.isBefore(firstDay)) {
      return firstDay;
    }
    if (day.isAfter(lastDay)) {
      return lastDay;
    }
    return day;
  }

  static DateTime _resolveLastUtcDay(
    DateTime reference,
    List<MemoModel> memos,
  ) {
    final maxLocalDate = maxScheduleLocalDate(reference);
    final baseLastDay = DateTime.utc(
      maxLocalDate.year,
      maxLocalDate.month,
      maxLocalDate.day,
    );
    return memos.fold<DateTime>(baseLastDay, (last, memo) {
      final reminderAt = memo.reminderAt;
      if (reminderAt == null) {
        return last;
      }
      final reminderDay = _normalizeUtcDay(reminderAt);
      return reminderDay.isAfter(last) ? reminderDay : last;
    });
  }

  /// 表示範囲に合わせて補正したカレンダー選択日（端末のローカル暦日）を返す
  static DateTime resolveCalendarLocalDate(
    DateTime selected, {
    required DateTime now,
    required List<MemoModel> memos,
  }) {
    final firstDay = DateTime.utc(2020);
    final lastDay = _resolveLastUtcDay(now, memos);
    final clamped = _clampDay(_normalizeUtcDay(selected), firstDay, lastDay);
    return DateTime(clamped.year, clamped.month, clamped.day);
  }

  static String? _resolveCalendarLocale(BuildContext context) {
    final locale = Localizations.maybeLocaleOf(context);
    if (locale == null) {
      return null;
    }
    final languageTag = locale.toLanguageTag();
    if (DateFormat.localeExists(languageTag)) {
      return languageTag;
    }
    if (DateFormat.localeExists(locale.languageCode)) {
      return locale.languageCode;
    }
    return null;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final colorScheme = Theme.of(context).colorScheme;
    final now = ref.watch(clockProvider)();
    final firstDay = DateTime.utc(2020);
    final lastDay = _resolveLastUtcDay(now, memos);
    final currentDay = _normalizeUtcDay(now);
    final effectiveSelectedDay = _clampDay(
      _normalizeUtcDay(selectedDate ?? now),
      firstDay,
      lastDay,
    );
    final focusedDay = useState<DateTime>(effectiveSelectedDay);
    final calendarFormat = useState<CalendarFormat>(CalendarFormat.month);

    final eventsByDay = useMemoized(() {
      final map = <DateTime, List<MemoModel>>{};
      for (final memo in memos) {
        final key = _normalizeUtcDay(memo.reminderAt ?? memo.createdAt);
        (map[key] ??= []).add(memo);
      }
      return map;
    }, [memos]);

    final selectedDayMemos =
        eventsByDay[effectiveSelectedDay] ?? const <MemoModel>[];
    final selectedDayLabel =
        '${effectiveSelectedDay.year}/'
        '${effectiveSelectedDay.month}/'
        '${effectiveSelectedDay.day}';

    return CustomScrollView(
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        SliverToBoxAdapter(
          child: Card(
            margin: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: flutter_material.Material(
                type: flutter_material.MaterialType.transparency,
                textStyle: DefaultTextStyle.of(context).style,
                child: TableCalendar<MemoModel>(
                  firstDay: firstDay,
                  lastDay: lastDay,
                  focusedDay: _clampDay(focusedDay.value, firstDay, lastDay),
                  currentDay: currentDay,
                  calendarFormat: calendarFormat.value,
                  availableCalendarFormats: {
                    CalendarFormat.month: l10n.memoCalendarFormatMonth,
                    CalendarFormat.twoWeeks: l10n.memoCalendarFormatTwoWeeks,
                    CalendarFormat.week: l10n.memoCalendarFormatWeek,
                  },
                  locale: _resolveCalendarLocale(context),
                  selectedDayPredicate: (day) =>
                      isSameDay(effectiveSelectedDay, day),
                  // TableCalendar が渡す UTC 暦日キーをそのまま照合する（.toLocal() で日付がズレるのを防ぐ）
                  eventLoader: (day) =>
                      eventsByDay[DateTime.utc(day.year, day.month, day.day)] ??
                      const [],
                  onDaySelected: (selected, focused) {
                    focusedDay.value = _clampDay(focused, firstDay, lastDay);
                    // 親画面・作成フォーム側で端末の暦日として扱えるようローカル日付として渡す
                    onDateSelected(
                      DateTime(selected.year, selected.month, selected.day),
                    );
                  },
                  onFormatChanged: (format) {
                    calendarFormat.value = format;
                  },
                  onPageChanged: (focused) {
                    focusedDay.value = _clampDay(focused, firstDay, lastDay);
                  },
                  headerStyle: HeaderStyle(
                    titleCentered: true,
                    formatButtonShowsNext: false,
                    titleTextStyle: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface,
                    ),
                    formatButtonTextStyle: TextStyle(
                      fontSize: 13,
                      color: colorScheme.onSurface,
                    ),
                    leftChevronIcon: Icon(
                      Icons.chevron_left,
                      color: colorScheme.onSurface,
                    ),
                    rightChevronIcon: Icon(
                      Icons.chevron_right,
                      color: colorScheme.onSurface,
                    ),
                    formatButtonDecoration: BoxDecoration(
                      border: Border.all(color: colorScheme.outlineVariant),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  daysOfWeekStyle: DaysOfWeekStyle(
                    weekdayStyle: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                    ),
                    weekendStyle: TextStyle(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  calendarStyle: CalendarStyle(
                    defaultTextStyle: TextStyle(color: colorScheme.onSurface),
                    weekendTextStyle: TextStyle(color: colorScheme.onSurface),
                    outsideTextStyle: TextStyle(
                      color: colorScheme.onSurfaceVariant.withValues(
                        alpha: 0.5,
                      ),
                    ),
                    todayDecoration: BoxDecoration(
                      color: colorScheme.primaryContainer,
                      shape: BoxShape.circle,
                    ),
                    todayTextStyle: TextStyle(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                    selectedDecoration: BoxDecoration(
                      color: colorScheme.primary,
                      shape: BoxShape.circle,
                    ),
                    selectedTextStyle: TextStyle(
                      color: colorScheme.onPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  calendarBuilders: CalendarBuilders<MemoModel>(
                    markerBuilder: (context, day, events) {
                      if (events.isEmpty) {
                        return null;
                      }
                      final hasReminder = events.any(
                        (m) => m.reminderAt != null,
                      );
                      final hasRegular = events.any(
                        (m) => m.reminderAt == null,
                      );
                      return Positioned(
                        bottom: 4,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (hasReminder)
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.primary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                            if (hasRegular)
                              Container(
                                width: 6,
                                height: 6,
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                decoration: BoxDecoration(
                                  color: colorScheme.tertiary,
                                  shape: BoxShape.circle,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        SliverToBoxAdapter(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Row(
              children: [
                Text(
                  selectedDayLabel,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    l10n.memoCalendarSelectedDateCount(selectedDayMemos.length),
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (selectedDayMemos.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.only(bottom: 80),
              child: EmptyStateWidget(
                title: l10n.memoCalendarDayEmpty,
                lottieSize: 120,
              ),
            ),
          )
        else
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 80),
            sliver: SliverList.builder(
              itemCount: selectedDayMemos.length,
              itemBuilder: (context, index) {
                final memo = selectedDayMemos[index];
                return MemoCard(
                  key: ValueKey(memo.id),
                  index: index,
                  memo: memo,
                  canReorder: false,
                  showDragHandle: false,
                  onTap: () => onMemoTap(memo),
                  onDismiss: () => onMemoDismiss(memo),
                );
              },
            ),
          ),
      ],
    );
  }
}
