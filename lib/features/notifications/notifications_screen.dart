import 'package:flutter/material.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';

/// Template with the sample reminders of the design.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final items = [
      ('کلاس در ۱۵ دقیقه آینده', 'ساختمان داده‌ها • کلاس ۱۰۲', c.primary),
      ('مهلت تحویل فردا ۲۳:۵۹', 'تمرین ۳: درخت AVL', c.warning),
      ('یادآور آزمون میان‌ترم', 'سیستم‌های عامل • تالار ۲', c.tertiary),
    ];

    return AppPage(
      title: context.tr.notifications,
      children: [
        for (final (title, body, color) in items)
          AccentCard(accent: color, title: title, subtitle: body),
      ],
    );
  }
}
