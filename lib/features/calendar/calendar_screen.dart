import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';
import 'widgets/month_grid.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _selected = DateUtils.dateOnly(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final c = context.colors;
    final assignments = ref.watch(assignmentsProvider);
    final exams = ref.watch(examsProvider);
    final events = ref.watch(eventsProvider);
    final courses = {for (final x in ref.watch(coursesProvider)) x.id: x};

    // Every calendar item points back to its source (course or event).
    final items = <({DateTime date, String title, Color color, int? courseId})>[
      for (final a in assignments)
        (date: a.deadline, title: a.title, color: c.warning, courseId: a.courseId),
      for (final e in exams)
        (date: e.date, title: courses[e.courseId]!.title, color: c.tertiary, courseId: e.courseId),
      for (final e in events)
        (date: e.date, title: e.title, color: c.secondary, courseId: null),
    ];
    final selectedItems = items.where((x) => isSameDay(x.date, _selected));

    final j = Jalali.fromDateTime(_selected);
    final monthTitle = context.isFa
        ? '${j.formatter.mN} ${context.digits(j.year)}'
        : DateFormat.yMMMM('en').format(_selected);

    // TODO: weekly view and filtering by course / activity type.
    return AppPage(
      title: t.universityCalendar,
      subtitle: monthTitle,
      actions: [
        IconButton(
          tooltip: t.events,
          icon: Icon(Icons.event_outlined, color: c.primary),
          onPressed: () => context.push(Routes.events),
        ),
      ],
      children: [
        MonthGrid(
          selected: _selected,
          markedDays: [for (final x in items) x.date],
          onSelected: (day) => setState(() => _selected = day),
        ),
        SectionHeader(title: '${t.eventsOfDay} ${context.shortDate(_selected)}'),
        if (selectedItems.isEmpty) EmptyState(message: t.empty),
        for (final x in selectedItems)
          AccentCard(
            accent: x.color,
            title: x.title,
            tag: context.digits(DateFormat.Hm('en').format(x.date)),
            onTap: x.courseId == null
                ? null
                : () => context.go(Routes.course(x.courseId!)),
          ),
      ],
    );
  }
}
