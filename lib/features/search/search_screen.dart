import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/router/app_router.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';

/// Searches courses and assignments by title.
class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final q = _query.trim().toLowerCase();
    final courses = ref.watch(coursesProvider);
    bool matches(String title) =>
        q.isNotEmpty && title.toLowerCase().contains(q);

    final results = [
      for (final x in courses)
        if (matches(x.title)) (x.title, t.courses, x.color, x.id),
      for (final a in ref.watch(assignmentsProvider))
        if (matches(a.title))
          (
            a.title,
            t.assignments,
            courses.firstWhere((x) => x.id == a.courseId).color,
            a.courseId,
          ),
    ];

    return AppPage(
      title: t.search,
      children: [
        TextField(
          autofocus: true,
          onChanged: (value) => setState(() => _query = value),
          decoration: InputDecoration(
            prefixIcon: const Icon(Icons.search),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(24)),
          ),
        ),
        if (q.isNotEmpty && results.isEmpty) EmptyState(message: t.empty),
        for (final (title, type, color, courseId) in results)
          AccentCard(
            accent: color,
            title: title,
            tag: type,
            onTap: () => context.go(Routes.course(courseId)),
          ),
      ],
    );
  }
}
