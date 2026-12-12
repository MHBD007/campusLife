import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/forms.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';
import 'project_forms.dart';

/// A project with its phases, their tasks and the overall progress.
class ProjectCard extends ConsumerWidget {
  const ProjectCard({super.key, required this.project});

  final Project project;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    final c = context.colors;
    final p = project;
    final controller = ref.read(projectsProvider.notifier);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  p.title,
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
                onPressed: () => controller.remove(p.id),
              ),
            ],
          ),
          if (p.description.isNotEmpty)
            Text(p.description, style: const TextStyle(fontSize: 12)),
          Text(
            '${t.progress}: ${context.digits((p.progress * 100).round())}%',
            style: TextStyle(fontSize: 11, color: c.onSurfaceVariant),
          ),
          LinearProgressIndicator(
            value: p.progress,
            minHeight: 5,
            borderRadius: BorderRadius.circular(3),
            backgroundColor: c.outlineVariant,
          ),
          for (final phase in p.phases) ...[
            const Divider(height: 1),
            _CheckRow(
              title: '${phase.title} • ${context.shortDate(phase.deadline)}',
              done: phase.isCompleted,
              bold: true,
              onTap: () => controller.togglePhase(p.id, phase.id),
            ),
            for (final (i, task) in phase.tasks.indexed)
              Padding(
                padding: const EdgeInsetsDirectional.only(start: 24),
                child: _CheckRow(
                  title: task.title,
                  done: task.isDone,
                  onTap: () => controller.toggleTask(p.id, phase.id, i),
                ),
              ),
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () => showFormSheet(
                  context,
                  NewTaskForm(projectId: p.id, phaseId: phase.id),
                ),
                icon: const Icon(Icons.add, size: 16),
                label: Text(t.newTask, style: const TextStyle(fontSize: 11)),
              ),
            ),
          ],
          OutlinedButton.icon(
            onPressed: () =>
                showFormSheet(context, NewPhaseForm(projectId: p.id)),
            icon: const Icon(Icons.add),
            label: Text(t.newPhase),
          ),
        ],
      ),
    );
  }
}

class _CheckRow extends StatelessWidget {
  const _CheckRow({
    required this.title,
    required this.done,
    required this.onTap,
    this.bold = false,
  });

  final String title;
  final bool done;
  final bool bold;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          spacing: AppSpacing.sm,
          children: [
            Icon(
              done ? Icons.check_circle : Icons.radio_button_unchecked,
              size: 20,
              color: done ? c.success : c.disabled,
            ),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: bold ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
