import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../data/models.dart';
import '../../data/providers.dart';
import 'widgets/assignment_card.dart';

class CourseDetailScreen extends ConsumerStatefulWidget {
  const CourseDetailScreen({super.key, required this.courseId});

  final int courseId;

  @override
  ConsumerState<CourseDetailScreen> createState() => _CourseDetailScreenState();
}

class _CourseDetailScreenState extends ConsumerState<CourseDetailScreen> {
  int _tab = 1; // The design opens on "assignments".

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final course = ref.watch(courseByIdProvider(widget.courseId));
    if (course == null) {
      return AppPage(title: t.courses, children: [EmptyState(message: t.empty)]);
    }

    return AppPage(
      title: course.title,
      subtitle: '${course.code} • ${course.instructor}',
      children: [
        ChoiceRow(
          labels: [t.overview, t.assignments, t.projects, t.exams],
          selected: _tab,
          onSelected: (i) => setState(() => _tab = i),
        ),
        ...switch (_tab) {
          0 => [_overview(course)],
          1 => _assignments(),
          2 => [EmptyState(message: t.comingSoon)],
          _ => _exams(),
        },
      ],
    );
  }

  Widget _overview(Course course) => AccentCard(
    accent: course.color,
    title: course.title,
    subtitle: course.instructor,
    caption: course.code,
    tag: '${context.digits(course.credits)} ${context.tr.unit}',
  );

  List<Widget> _assignments() {
    final items = ref
        .watch(assignmentsProvider)
        .where((a) => a.courseId == widget.courseId)
        .toList();
    if (items.isEmpty) return [EmptyState(message: context.tr.empty)];
    return [for (final a in items) AssignmentCard(assignment: a)];
  }

  List<Widget> _exams() {
    final items = ref
        .watch(examsProvider)
        .where((e) => e.courseId == widget.courseId)
        .toList();
    if (items.isEmpty) return [EmptyState(message: context.tr.empty)];
    return [
      for (final e in items)
        AppCard(
          child: ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.event_note, color: context.colors.tertiary),
            title: Text(context.fullDate(e.date)),
            subtitle: Text(e.classroom),
          ),
        ),
    ];
  }
}
