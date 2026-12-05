import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';

class CoursesScreen extends ConsumerStatefulWidget {
  const CoursesScreen({super.key});

  @override
  ConsumerState<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends ConsumerState<CoursesScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final courses = ref.watch(coursesProvider);
    final filtered = courses.where((x) => x.title.contains(_query.trim()));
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
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(22),
            ),
          ),
        ),
        // TODO: filter chips of the design (all / days / has project).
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
      ],
    );
  }
}
