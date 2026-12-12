import 'package:flutter/material.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common.dart';

/// Month view starting on Saturday: Jalali in Persian, Gregorian in English.
/// Swipe horizontally to change the month.
class MonthGrid extends StatelessWidget {
  const MonthGrid({
    super.key,
    required this.selected,
    required this.markedDays,
    required this.onSelected,
  });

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
  Widget build(BuildContext context) {
    final c = context.colors;
    final first = _monthStart(context, 0);
    final next = _monthStart(context, 1);
    // UTC avoids daylight saving changing the day count.
    final length = DateTime.utc(
      next.year,
      next.month,
      next.day,
    ).difference(DateTime.utc(first.year, first.month, first.day)).inDays;
    final leading = persianWeekdayIndex(first);
    final weekdays = context.isFa
        ? const ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']
        : const ['Sa', 'Su', 'Mo', 'Tu', 'We', 'Th', 'Fr'];

    return GestureDetector(
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity == 0) return;
        // In RTL the next month comes from the left side.
        final forward = context.isFa ? velocity > 0 : velocity < 0;
        onSelected(_monthStart(context, forward ? 1 : -1));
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
            for (var i = 0; i < leading; i++) const SizedBox.shrink(),
            for (var i = 0; i < length; i++)
              _day(
                context,
                DateTime(first.year, first.month, first.day + i),
                i,
              ),
          ],
        ),
      ),
    );
  }

  Widget _day(BuildContext context, DateTime date, int index) {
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
                context.digits(index + 1),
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
