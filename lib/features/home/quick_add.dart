import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/forms.dart';
import '../../data/providers.dart';
import '../courses/widgets/assignment_forms.dart';
import '../courses/widgets/course_form.dart';
import '../courses/widgets/exam_card.dart';
import '../events/widgets/event_form.dart';

/// Shortcuts to the most common "new item" forms.
class QuickAdd extends ConsumerWidget {
  const QuickAdd({super.key});

  Future<int?> _pickCourse(BuildContext context, WidgetRef ref) {
    return showDialog<int>(
      context: context,
      builder: (context) => SimpleDialog(
        title: Text(context.tr.chooseCourse),
        children: [
          for (final course in ref.read(coursesProvider))
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, course.id),
              child: Text(course.title),
            ),
        ],
      ),
    );
  }

  Future<void> _forCourse(
    BuildContext context,
    WidgetRef ref,
    Widget Function(int courseId) form,
  ) async {
    final courseId = await _pickCourse(context, ref);
    if (courseId == null || !context.mounted) return;
    await showFormSheet(context, form(courseId));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    final hasCourses = ref.watch(coursesProvider).isNotEmpty;

    Widget chip(IconData icon, String label, VoidCallback onPressed) =>
        ActionChip(
          avatar: Icon(icon, size: 16),
          label: Text(label, style: const TextStyle(fontSize: 11)),
          onPressed: onPressed,
        );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.sm,
      children: [
        // Guide for a new user: nothing can be planned without a course.
        if (!hasCourses)
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.sm,
              children: [
                Text(
                  t.welcomeTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(t.welcomeBody, style: const TextStyle(fontSize: 12)),
                FilledButton(
                  onPressed: () => showFormSheet(context, const CourseForm()),
                  child: Text(t.newCourse),
                ),
              ],
            ),
          ),
        SectionHeader(title: t.quickAdd),
        Wrap(
          spacing: AppSpacing.sm,
          children: [
            if (hasCourses) ...[
              chip(
                Icons.assignment_outlined,
                t.newAssignment,
                () => _forCourse(
                  context,
                  ref,
                  (id) => NewAssignmentForm(courseId: id),
                ),
              ),
              chip(
                Icons.quiz_outlined,
                t.newExam,
                () =>
                    _forCourse(context, ref, (id) => NewExamForm(courseId: id)),
              ),
            ],
            chip(
              Icons.event_outlined,
              t.newEvent,
              () => showFormSheet(context, const EventForm()),
            ),
            chip(
              Icons.menu_book_outlined,
              t.newCourse,
              () => showFormSheet(context, const CourseForm()),
            ),
          ],
        ),
      ],
    );
  }
}
