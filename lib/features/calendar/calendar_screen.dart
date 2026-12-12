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
import '../events/widgets/event_details.dart';
import '../../core/widgets/month_grid.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  DateTime _selected = DateUtils.dateOnly(DateTime.now());

  /// 0 = all, then assignments, exams, events.
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final c = context.colors;
    final assignments = ref.watch(assignmentsProvider);
    final exams = ref.watch(examsProvider);
    final events = ref.watch(eventsProvider);
    final courses = {for (final x in ref.watch(coursesProvider)) x.id: x};

    // Every calendar item points back to its source (course or event).
    final items =
        <({DateTime date, String title, Color color, VoidCallback open})>[
          if (_filter == 0 || _filter == 1)
            for (final a in assignments)
              (
                date: a.deadline,
                title: a.title,
                color: c.warning,
                open: () => context.go(Routes.course(a.courseId)),
              ),
          if (_filter == 0 || _filter == 4)
            for (final p in ref.watch(projectsProvider))
              for (final phase in p.phases)
                (
                  date: phase.deadline,
                  title: '${p.title} - ${phase.title}',
                  color: c.primary,
                  open: () => context.go(Routes.course(p.courseId)),
                ),
          if (_filter == 0 || _filter == 2)
            for (final e in exams)
              (
                date: e.date,
                title: courses[e.courseId]!.title,
                color: c.tertiary,
                open: () => context.go(Routes.course(e.courseId)),
              ),
          if (_filter == 0 || _filter == 3)
            for (final e in events)
              (
                date: e.date,
                title: e.title,
                color: c.secondary,
                open: () => showEventDetails(context, e),
              ),
        ];
    final selectedItems = items.where((x) => isSameDay(x.date, _selected));

    final j = Jalali.fromDateTime(_selected);
    final monthTitle = context.isFa
        ? '${j.formatter.mN} ${context.digits(j.year)}'
        : DateFormat.yMMMM('en').format(_selected);

    // TODO: weekly view and filtering by course.
    return AppPage(
      title: t.universityCalendar,
      subtitle: monthTitle,
      actions: [
        IconButton(
          tooltip: t.today,
          icon: Icon(Icons.today_outlined, color: c.primary),
          onPressed: () =>
              setState(() => _selected = DateUtils.dateOnly(DateTime.now())),
        ),
        IconButton(
          tooltip: t.events,
          icon: Icon(Icons.event_outlined, color: c.primary),
          onPressed: () => context.push(Routes.events),
        ),
      ],
      children: [
        ChoiceRow(
          labels: [t.all, t.assignments, t.exams, t.events, t.projects],
          selected: _filter,
          onSelected: (i) => setState(() => _filter = i),
        ),
        MonthGrid(
          selected: _selected,
          markedDays: [for (final x in items) x.date],
          onSelected: (day) => setState(() => _selected = day),
        ),
        SectionHeader(
          title: '${t.eventsOfDay} ${context.shortDate(_selected)}',
        ),
        if (selectedItems.isEmpty) EmptyState(message: t.empty),
        for (final x in selectedItems)
          AccentCard(
            accent: x.color,
            title: x.title,
            tag: context.digits(DateFormat.Hm('en').format(x.date)),
            onTap: x.open,
          ),
      ],
    );
  }
}
