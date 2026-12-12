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
import '../../core/widgets/forms.dart';
import 'session_form.dart';

class TimetableScreen extends ConsumerStatefulWidget {
  const TimetableScreen({super.key});

  @override
  ConsumerState<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends ConsumerState<TimetableScreen> {
  int _day = persianWeekdayIndex(DateTime.now());

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final c = context.colors;
    final days = context.isFa
        ? const ['شنبه', '۱شنبه', '۲شنبه', '۳شنبه', '۴شنبه', '۵شنبه', 'جمعه']
        : const ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];
    final courses = {for (final x in ref.watch(coursesProvider)) x.id: x};
    final sessions =
        ref.watch(sessionsProvider).where((s) => s.day == _day).toList()
          ..sort((a, b) => a.start.compareTo(b.start));

    return AppPage(
      title: t.weeklyPlan,
      children: [
        Row(
          spacing: 6,
          children: [
            for (final (i, label) in days.indexed)
              Expanded(
                child: AppCard(
                  color: i == _day ? c.primary : c.background,
                  borderColor: i == _day ? c.primary : null,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  onTap: () => setState(() => _day = i),
                  child: Text(
                    label,
                    maxLines: 1,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: i == _day ? c.onPrimary : c.onSurfaceVariant,
                    ),
                  ),
                ),
              ),
          ],
        ),
        if (sessions.isEmpty) EmptyState(message: t.empty),
        for (final s in sessions)
          Row(
            children: [
              Expanded(
                child: AccentCard(
                  accent: courses[s.courseId]!.color,
                  title: courses[s.courseId]!.title,
                  subtitle:
                      '${s.classroom} • ${courses[s.courseId]!.instructor}',
                  tag: context.digits('${s.start} - ${s.end}'),
                  onTap: () => context.go(Routes.course(s.courseId)),
                ),
              ),
              IconButton(
                tooltip: t.editClass,
                icon: Icon(Icons.edit_outlined, size: 20, color: c.primary),
                onPressed: () =>
                    showFormSheet(context, SessionForm(day: _day, session: s)),
              ),
            ],
          ),
        if (courses.isNotEmpty)
          FilledButton.icon(
            onPressed: () => showFormSheet(context, SessionForm(day: _day)),
            icon: const Icon(Icons.add),
            label: Text(t.newClass),
          ),
      ],
    );
  }
}
