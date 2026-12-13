import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../settings/settings_controller.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common.dart';

/// Month (or single week) view: Jalali in Persian, Gregorian in English.
/// Swipe horizontally to change the month or week.
class MonthGrid extends ConsumerWidget {
  const MonthGrid({
    super.key,
    required this.selected,
    required this.markedDays,
    required this.onSelected,
    this.weekOnly = false,
  });

  final bool weekOnly;

  final DateTime selected;
  final List<DateTime> markedDays;
  final ValueChanged<DateTime> onSelected;

  /// First day of the month that is [offset] months away from [selected].
  DateTime _monthStart(BuildContext context, int offset) {
    if (!context.isFa) {
      return DateTime(selected.year, selected.month + offset);
    }
    final j = Jalali.fromDateTime(selected);
    final months = j.year * 12 + j.month - 1 + offset;
    return DateUtils.dateOnly(
      Jalali(months ~/ 12, months % 12 + 1).toDateTime(),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final weekStart = ref.watch(settingsProvider.select((s) => s.weekStart));
    int column(DateTime date) =>
        (persianWeekdayIndex(date) - weekStart + 7) % 7;
    final weekFirst = DateTime(
      selected.year,
      selected.month,
      selected.day - column(selected),
    );
    final first = _monthStart(context, 0);
    final next = _monthStart(context, 1);
    // UTC avoids daylight saving changing the day count.
    final length = DateTime.utc(
      next.year,
      next.month,
      next.day,
    ).difference(DateTime.utc(first.year, first.month, first.day)).inDays;
    final leading = column(first);
    final labels = context.isFa
        ? const ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']
        : const ['Sa', 'Su', 'Mo', 'Tu', 'We', 'Th', 'Fr'];
    final weekdays = [for (var i = 0; i < 7; i++) labels[(i + weekStart) % 7]];
    int dayNumber(DateTime date) =>
        context.isFa ? Jalali.fromDateTime(date).day : date.day;

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity == 0) return;
        // In RTL the next month comes from the left side.
        final forward = context.isFa ? velocity > 0 : velocity < 0;
        final step = forward ? 1 : -1;
        onSelected(
          weekOnly
              ? DateTime(selected.year, selected.month, selected.day + 7 * step)
              : _monthStart(context, step),
        );
      },
      child: AppCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: GridView.count(
          crossAxisCount: 7,
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(),
          children: [
            for (final label in weekdays)
              Center(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: c.onSurfaceVariant,
                  ),
                ),
              ),
            if (weekOnly)
              for (var i = 0; i < 7; i++)
                _day(
                  context,
                  DateTime(weekFirst.year, weekFirst.month, weekFirst.day + i),
                  dayNumber(
                    DateTime(
                      weekFirst.year,
                      weekFirst.month,
                      weekFirst.day + i,
                    ),
                  ),
                )
            else ...[
              for (var i = 0; i < leading; i++) const SizedBox.shrink(),
              for (var i = 0; i < length; i++)
                _day(
                  context,
                  DateTime(first.year, first.month, first.day + i),
                  i + 1,
                ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _day(BuildContext context, DateTime date, int number) {
    final c = context.colors;
    final isSelected = isSameDay(date, selected);
    final isToday = isSameDay(date, DateTime.now());
    final isMarked = markedDays.any((d) => isSameDay(d, date));

    return Padding(
      padding: const EdgeInsets.all(2),
      child: Material(
        color: isSelected ? c.primary : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          side: isToday ? BorderSide(color: c.primary) : BorderSide.none,
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.sm),
          onTap: () => onSelected(date),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                context.digits(number),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? c.onPrimary : c.onSurface,
                ),
              ),
              Icon(
                Icons.circle,
                size: 4,
                color: !isMarked
                    ? Colors.transparent
                    : isSelected
                    ? c.onPrimary
                    : c.primary,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
