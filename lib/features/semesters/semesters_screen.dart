import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';

/// Template with the sample semesters of the design.
class SemestersScreen extends StatelessWidget {
  const SemestersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final c = context.colors;
    void later() => showSnack(context, t.comingSoon);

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
              const Text(
                'نیم‌سال اول ۱۴۰۵',
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
              ),
              OutlinedButton(onPressed: later, child: Text(t.endSemester)),
            ],
          ),
        ),
        SectionHeader(title: t.pastSemesters),
        for (final (title, info) in const [
          ('نیم‌سال دوم ۱۴۰۴', 'معدل ۱۸.۲۰ • ۲۰ واحد'),
          ('نیم‌سال اول ۱۴۰۴', 'معدل ۱۷.۹۰ • ۱۷ واحد'),
        ])
          AccentCard(accent: c.disabled, title: title, subtitle: info),
        FilledButton.icon(
          onPressed: later,
          icon: const Icon(Icons.add),
          label: Text(t.newSemester),
        ),
      ],
    );
  }
}
