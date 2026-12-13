import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/forms.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import 'event_form.dart';

/// Bottom sheet with the details of an event and its edit/delete actions.
void showEventDetails(BuildContext context, CampusEvent event) {
  showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) => _EventDetails(
      event: event,
      onEdit: () {
        Navigator.pop(sheetContext);
        showFormSheet(context, EventForm(event: event));
      },
    ),
  );
}

class _EventDetails extends ConsumerWidget {
  const _EventDetails({required this.event, required this.onEdit});

  final CampusEvent event;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: [
            Text(
              event.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            if (event.posterPath.isNotEmpty)
              Image.file(
                File(event.posterPath),
                height: 180,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox.shrink(),
              ),
            Text(event.category.label(t)),
            Text(
              '${context.fullDate(event.date)} • '
              '${context.digits(DateFormat.Hm('en').format(event.date))}',
            ),
            Text('${t.location}: ${event.location}'),
            if (event.description.isNotEmpty) Text(event.description),
            if (event.hasReminder) Text('${t.reminder} ✓'),
            Row(
              spacing: AppSpacing.sm,
              children: [
                Expanded(
                  child: FilledButton(onPressed: onEdit, child: Text(t.edit)),
                ),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      ref.read(eventsProvider.notifier).remove(event.id);
                      Navigator.pop(context);
                    },
                    child: Text(t.delete),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
