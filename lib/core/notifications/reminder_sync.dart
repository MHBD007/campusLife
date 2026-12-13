import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/app_strings.dart';
import '../settings/settings_controller.dart';
import 'notification_service.dart';
import 'reminders.dart';

/// Keeps the scheduled device notifications in step with [remindersProvider].
/// Wrap the app with it once, above `MaterialApp`.
class ReminderSync extends ConsumerStatefulWidget {
  const ReminderSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<ReminderSync> createState() => _ReminderSyncState();
}

class _ReminderSyncState extends ConsumerState<ReminderSync> {
  final _service = NotificationService();

  @override
  void initState() {
    super.initState();
    ref.listenManual(
      remindersProvider,
      (_, reminders) => _sync(reminders),
      fireImmediately: true,
    );
  }

  void _sync(List<Reminder> reminders) {
    final isFa = ref.read(settingsProvider).locale.languageCode == 'fa';
    _service.sync(reminders, channelName: AppStrings(isFa).reminderChannel);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
