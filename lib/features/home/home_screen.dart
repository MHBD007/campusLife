import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';
import 'quick_add.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    final c = context.colors;
    final now = DateTime.now();
    final student = ref.watch(studentProvider);
    final courses = {for (final x in ref.watch(coursesProvider)) x.id: x};
    final assignments = ref
        .watch(assignmentsProvider)
        .where((a) => !a.isCompleted)
        .toList();
    final today = ref
        .watch(sessionsProvider)
        .where((s) => s.day == persianWeekdayIndex(now))
        .toList();
    final credits = courses.values.fold(0, (sum, x) => sum + x.credits);

    final semester = ref.watch(activeSemesterProvider);
    final startOfToday = DateUtils.dateOnly(now);
    final events =
        ref
            .watch(eventsProvider)
            .where((e) => !e.date.isBefore(startOfToday))
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    final exams =
        ref
            .watch(examsProvider)
            .where((e) => !e.date.isBefore(startOfToday))
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));

    return AppPage(
      title: '${t.hello}${t.listSeparator}${student.name}',
      subtitle: context.fullDate(now),
      actions: [
        IconButton(
          tooltip: t.search,
          icon: Icon(Icons.search, color: c.primary),
          onPressed: () => context.push(Routes.search),
        ),
        IconButton(
          tooltip: t.notifications,
          icon: Icon(Icons.notifications_none, color: c.primary),
          onPressed: () => context.push(Routes.notifications),
        ),
      ],
      children: [
        AppCard(
          onTap: () => context.push(Routes.semesters),
          child: Row(
            spacing: 8,
            children: [
              Icon(Icons.school_outlined, size: 20, color: c.primary),
              Expanded(
                child: Text(
                  '${t.activeSemester}: '
                  '${t.semesterName(semester.year, context.digits(semester.year), semester.term)}',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${context.digits(courses.length)} ${t.course}',
                style: TextStyle(fontSize: 11, color: c.onSurfaceVariant),
              ),
            ],
          ),
        ),
        Row(
          spacing: 8,
          children: [
            _Kpi(
              t.activeAssignments,
              context.digits(assignments.length),
              c.tertiary,
            ),
            _Kpi(t.currentUnits, context.digits(credits), c.secondary),
            _Kpi(t.gpa, context.digits(student.gpa), c.primary),
          ],
        ),
        const QuickAdd(),
        SectionHeader(
          title: t.todayClasses,
          action: t.seeSchedule,
          onAction: () => context.go(Routes.timetable),
        ),
        if (today.isEmpty) EmptyState(message: t.noClasses),
        for (final s in today)
          AccentCard(
            accent: courses[s.courseId]!.color,
            title: courses[s.courseId]!.title,
            subtitle: '${s.classroom} • ${courses[s.courseId]!.instructor}',
            tag: context.digits(s.start),
            onTap: () => context.go(Routes.course(s.courseId)),
          ),
        SectionHeader(
          title: t.deadlines,
          action: t.allAssignments,
          onAction: () => context.go(Routes.courses),
        ),
        for (final a in assignments)
          AppCard(
            onTap: () => context.go(Routes.course(a.courseId)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        a.title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    PillBadge(
                      label: context.shortDate(a.deadline),
                      color: a.extendedDeadline == null ? c.primary : c.warning,
                    ),
                  ],
                ),
                Text(
                  '${courses[a.courseId]!.title} • '
                  '${context.digits('${a.doneCount}/${a.checklist.length}')}',
                  style: TextStyle(fontSize: 11, color: c.onSurfaceVariant),
                ),
                LinearProgressIndicator(
                  value: a.progress,
                  minHeight: 5,
                  borderRadius: BorderRadius.circular(3),
                  backgroundColor: c.outlineVariant,
                ),
              ],
            ),
          ),
        if (exams.isNotEmpty) SectionHeader(title: t.upcomingExams),
        for (final e in exams)
          AppCard(
            onTap: () => context.go(Routes.course(e.courseId)),
            color: c.tertiary.withValues(alpha: 0.08),
            borderColor: c.tertiary,
            child: Row(
              spacing: 12,
              children: [
                Icon(Icons.assignment_late_outlined, color: c.tertiary),
                Expanded(
                  child: Text(
                    '${courses[e.courseId]!.title}\n'
                    '${context.shortDate(e.date)} • ${e.classroom}',
                    style: TextStyle(fontSize: 12, color: c.tertiary),
                  ),
                ),
              ],
            ),
          ),
        SectionHeader(
          title: t.upcomingEvents,
          action: t.allEvents,
          onAction: () => context.push(Routes.events),
        ),
        if (events.isEmpty) EmptyState(message: t.empty),
        for (final e in events.take(3))
          AccentCard(
            accent: c.secondary,
            title: e.title,
            subtitle: e.location,
            tag: context.shortDate(e.date),
            onTap: () => context.push(Routes.events),
          ),
      ],
    );
  }
}

class _Kpi extends StatelessWidget {
  const _Kpi(this.label, this.value, this.color);

  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: AppCard(
        padding: const EdgeInsets.all(10),
        child: Column(
          spacing: 3,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11,
                color: context.colors.onSurfaceVariant,
              ),
            ),
            Text(
              value,
              style: TextStyle(
                fontSize: 15,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
