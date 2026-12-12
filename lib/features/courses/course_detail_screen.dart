import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../core/router/app_router.dart';

import 'package:go_router/go_router.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../../core/widgets/forms.dart';
import 'widgets/assignment_card.dart';
import 'widgets/assignment_forms.dart';
import 'widgets/course_form.dart';
import 'widgets/exam_card.dart';
import 'widgets/project_card.dart';
import 'widgets/project_forms.dart';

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
      return AppPage(
        title: t.courses,
        children: [EmptyState(message: t.empty)],
      );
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
          0 => [_overview(course), _courseActions(course)],
          1 => _assignments(),
          2 => _projects(),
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

  Widget _courseActions(Course course) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: FilledButton.tonalIcon(
          onPressed: () => showFormSheet(context, CourseForm(course: course)),
          icon: const Icon(Icons.edit_outlined),
          label: Text(context.tr.edit),
        ),
      ),
      Expanded(
        child: OutlinedButton.icon(
          onPressed: () => _confirmDelete(course),
          icon: const Icon(Icons.delete_outline),
          label: Text(context.tr.delete),
        ),
      ),
    ],
  );

  Future<void> _confirmDelete(Course course) async {
    final t = context.tr;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(t.deleteCourseQuestion),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(t.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(t.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    // Leave the page first so it never shows the missing course.
    final controller = ref.read(coursesProvider.notifier);
    context.go(Routes.courses);
    controller.remove(course.id);
  }

  List<Widget> _assignments() {
    final items = ref
        .watch(assignmentsProvider)
        .where((a) => a.courseId == widget.courseId)
        .toList();
    return [
      if (items.isEmpty) EmptyState(message: context.tr.empty),
      for (final a in items) AssignmentCard(key: ValueKey(a.id), assignment: a),
      FilledButton.tonalIcon(
        onPressed: () => showFormSheet(
          context,
          NewAssignmentForm(courseId: widget.courseId),
        ),
        icon: const Icon(Icons.add),
        label: Text(context.tr.newAssignment),
      ),
    ];
  }

  List<Widget> _projects() {
    final items = ref
        .watch(projectsProvider)
        .where((p) => p.courseId == widget.courseId)
        .toList();
    return [
      if (items.isEmpty) EmptyState(message: context.tr.empty),
      for (final p in items) ProjectCard(key: ValueKey(p.id), project: p),
      FilledButton.tonalIcon(
        onPressed: () =>
            showFormSheet(context, NewProjectForm(courseId: widget.courseId)),
        icon: const Icon(Icons.add),
        label: Text(context.tr.newProject),
      ),
    ];
  }

  List<Widget> _exams() {
    final items =
        ref
            .watch(examsProvider)
            .where((e) => e.courseId == widget.courseId)
            .toList()
          ..sort((a, b) => a.date.compareTo(b.date));
    return [
      if (items.isEmpty) EmptyState(message: context.tr.empty),
      for (final e in items) ExamCard(key: ValueKey(e.id), exam: e),
      FilledButton.tonalIcon(
        onPressed: () =>
            showFormSheet(context, NewExamForm(courseId: widget.courseId)),
        icon: const Icon(Icons.add),
        label: Text(context.tr.newExam),
      ),
    ];
  }
}
