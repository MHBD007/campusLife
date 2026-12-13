import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/forms.dart';
import '../../data/providers.dart';
import 'semester_form.dart';

/// Active semester, archive and the start of a new one.
class SemestersScreen extends ConsumerWidget {
  const SemestersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    final c = context.colors;
    final semesters = ref.watch(semestersProvider);
    String name(int year, int term) =>
        t.semesterName(year, context.digits(year), term);
    void openForm() => showFormSheet(context, const SemesterForm());

    return AppPage(
      title: t.semesters,
      children: [
        AppCard(
          color: c.primaryContainer,
          borderColor: c.primary,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              PillBadge(label: t.currentSemester, color: c.primary),
              Text(
                name(semesters.active.year, semesters.active.term),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              OutlinedButton(onPressed: openForm, child: Text(t.endSemester)),
            ],
          ),
        ),
        SectionHeader(title: t.pastSemesters),
        for (final s in semesters.past)
          AccentCard(
            accent: c.disabled,
            title: name(s.year, s.term),
            subtitle: [
              if (s.gpa != null)
                '${t.gpa} ${context.digits(s.gpa!.toStringAsFixed(2))}',
              '${context.digits(s.credits)} ${t.unit}',
            ].join(' • '),
            caption: s.courseTitles.isEmpty
                ? null
                : s.courseTitles.join(context.tr.listSeparator),
          ),
        FilledButton.icon(
          onPressed: openForm,
          icon: const Icon(Icons.add),
          label: Text(t.newSemester),
        ),
      ],
    );
  }
}
