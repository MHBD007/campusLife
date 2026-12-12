import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import '../../../core/widgets/forms.dart';
import 'assignment_forms.dart';

/// Full assignment card: status, deadlines, checklist and extension button.
class AssignmentCard extends ConsumerWidget {
  const AssignmentCard({super.key, required this.assignment});

  final Assignment assignment;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    final c = context.colors;
    final a = assignment;
    final extended = a.extendedDeadline;
    final (statusLabel, statusColor) = switch (a.statusAt(DateTime.now())) {
      AssignmentStatus.notStarted => (t.notStarted, c.onSurfaceVariant),
      AssignmentStatus.inProgress => (t.inProgress, c.primary),
      AssignmentStatus.completed => (t.completed, c.success),
      AssignmentStatus.overdue => (t.overdue, c.error),
      AssignmentStatus.extended => (t.extended, c.warning),
    };

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  a.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                tooltip: t.delete,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.delete_outline, size: 20, color: c.disabled),
                onPressed: () =>
                    ref.read(assignmentsProvider.notifier).remove(a.id),
              ),
            ],
          ),
          if (a.description.isNotEmpty)
            Text(a.description, style: const TextStyle(fontSize: 12)),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              PillBadge(label: statusLabel, color: statusColor),
              if (extended != null)
                PillBadge(
                  label: '${t.extendedTo} ${context.shortDate(extended)}',
                  color: c.warning,
                ),
              Text(
                '${t.deadline}: ${context.shortDate(a.originalDeadline)}',
                style: TextStyle(fontSize: 11, color: c.onSurfaceVariant),
              ),
            ],
          ),
          Text(
            '${t.checklist} '
            '(${context.digits('${a.doneCount}/${a.checklist.length}')})',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          for (final (i, item) in a.checklist.indexed)
            InkWell(
              onTap: () =>
                  ref.read(assignmentsProvider.notifier).toggleItem(a.id, i),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  spacing: AppSpacing.sm,
                  children: [
                    Icon(
                      item.isDone
                          ? Icons.check_circle
                          : Icons.radio_button_unchecked,
                      size: 20,
                      color: item.isDone ? c.success : c.disabled,
                    ),
                    Expanded(
                      child: Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 11,
                          color: item.isDone ? c.onSurface : c.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (a.extensions.isNotEmpty) ...[
            Text(
              t.history,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
            for (final e in a.extensions)
              Text(
                '${context.shortDate(e.deadline)}'
                '${e.reason.isEmpty ? '' : ' • ${e.reason}'}',
                style: TextStyle(fontSize: 11, color: c.onSurfaceVariant),
              ),
          ],
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => ref
                      .read(assignmentsProvider.notifier)
                      .toggleCompleted(a.id),
                  child: Text(a.isCompleted ? t.reopen : t.markDone),
                ),
              ),
              if (!a.isCompleted)
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => showFormSheet(
                      context,
                      ExtendDeadlineForm(assignment: a),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: c.warning,
                      backgroundColor: c.warningContainer,
                      side: BorderSide(color: c.warning.withValues(alpha: 0.4)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                    ),
                    child: Text(t.extendDeadline),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
