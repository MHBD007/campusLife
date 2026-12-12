import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';
import '../../core/widgets/forms.dart';
import 'widgets/course_form.dart';

class CoursesScreen extends ConsumerStatefulWidget {
  const CoursesScreen({super.key});

  @override
  ConsumerState<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends ConsumerState<CoursesScreen> {
  String _query = '';

  /// 0 = all, 1 = has a class today, 2 = has a project.
  int _filter = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final courses = ref.watch(coursesProvider);
    final weekday = persianWeekdayIndex(DateTime.now());
    final todayIds = {
      for (final s in ref.watch(sessionsProvider))
        if (s.day == weekday) s.courseId,
    };
    final projectIds = {
      for (final p in ref.watch(projectsProvider)) p.courseId,
    };
    final query = _query.trim().toLowerCase();
    final filtered = courses.where(
      (x) =>
          (_filter != 1 || todayIds.contains(x.id)) &&
          (_filter != 2 || projectIds.contains(x.id)) &&
          '${x.title} ${x.code} ${x.instructor}'.toLowerCase().contains(query),
    );
    final credits = courses.fold(0, (sum, x) => sum + x.credits);

    return AppPage(
      title: t.coursesTitle,
      subtitle:
          '${context.digits(courses.length)} ${t.course} • '
          '${context.digits(credits)} ${t.unit}',
      children: [
        TextField(
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            hintText: t.searchCourse,
            prefixIcon: const Icon(Icons.search, size: 18),
            isDense: true,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(22)),
          ),
        ),

        ChoiceRow(
          labels: [t.all, t.classToday, t.hasProject],
          selected: _filter,
          onSelected: (i) => setState(() => _filter = i),
        ),
        if (filtered.isEmpty) EmptyState(message: t.empty),
        for (final course in filtered)
          AccentCard(
            accent: course.color,
            title: course.title,
            subtitle: course.instructor,
            caption: course.code,
            tag: '${context.digits(course.credits)} ${t.unit}',
            onTap: () => context.go(Routes.course(course.id)),
          ),
        FilledButton.icon(
          onPressed: () => showFormSheet(context, const CourseForm()),
          icon: const Icon(Icons.add),
          label: Text(t.newCourse),
        ),
      ],
    );
  }
}
