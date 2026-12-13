import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/notifications/reminders.dart';
import '../../core/settings/settings_controller.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';

/// Reminder settings and the list of upcoming reminders.
class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    final c = context.colors;
    final settings = ref.watch(settingsProvider);
    final controller = ref.read(settingsProvider.notifier);
    final reminders = ref.watch(remindersProvider);

    return AppPage(
      title: t.notifications,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.remindersOn),
          value: settings.remindersOn,
          onChanged: controller.setRemindersOn,
        ),
        SectionHeader(title: t.reminderLead),
        SegmentedButton<int>(
          showSelectedIcon: false,
          segments: [
            ButtonSegment(value: 1, label: Text(t.hourBefore)),
            ButtonSegment(value: 24, label: Text(t.dayBefore)),
            ButtonSegment(value: 72, label: Text(t.threeDaysBefore)),
          ],
          selected: {settings.reminderHours},
          onSelectionChanged: (s) => controller.setReminderHours(s.first),
        ),
        if (reminders.isEmpty) EmptyState(message: t.empty),
        for (final r in reminders)
          AccentCard(
            accent: c.primary,
            title: r.title,
            subtitle: r.body,
            tag: context.shortDate(r.due),
          ),
      ],
    );
  }
}
