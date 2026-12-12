import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/forms.dart';
import '../../../data/providers.dart';

class NewProjectForm extends ConsumerStatefulWidget {
  const NewProjectForm({super.key, required this.courseId});

  final int courseId;

  @override
  ConsumerState<NewProjectForm> createState() => _NewProjectFormState();
}

class _NewProjectFormState extends ConsumerState<NewProjectForm> {
  final _title = TextEditingController();
  final _description = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return FormSheet(
      title: t.newProject,
      onSave: () => ref
          .read(projectsProvider.notifier)
          .add(widget.courseId, _title.text.trim(), _description.text.trim()),
      children: [
        AppTextField(controller: _title, label: t.title, required: true),
        AppTextField(
          controller: _description,
          label: t.description,
          maxLines: 3,
        ),
      ],
    );
  }
}

class NewPhaseForm extends ConsumerStatefulWidget {
  const NewPhaseForm({super.key, required this.projectId});

  final int projectId;

  @override
  ConsumerState<NewPhaseForm> createState() => _NewPhaseFormState();
}

class _NewPhaseFormState extends ConsumerState<NewPhaseForm> {
  final _title = TextEditingController();
  DateTime _deadline = DateUtils.dateOnly(DateTime.now())
      .add(const Duration(days: 14, hours: 23, minutes: 59));

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return FormSheet(
      title: t.newPhase,
      onSave: () => ref
          .read(projectsProvider.notifier)
          .addPhase(widget.projectId, _title.text.trim(), _deadline),
      children: [
        AppTextField(controller: _title, label: t.title, required: true),
        DateTimeField(
          label: t.deadline,
          value: _deadline,
          onChanged: (value) => setState(() => _deadline = value),
        ),
      ],
    );
  }
}

class NewTaskForm extends ConsumerStatefulWidget {
  const NewTaskForm({
    super.key,
    required this.projectId,
    required this.phaseId,
  });

  final int projectId;
  final int phaseId;

  @override
  ConsumerState<NewTaskForm> createState() => _NewTaskFormState();
}

class _NewTaskFormState extends ConsumerState<NewTaskForm> {
  final _title = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return FormSheet(
      title: t.newTask,
      onSave: () => ref
          .read(projectsProvider.notifier)
          .addTask(widget.projectId, widget.phaseId, _title.text.trim()),
      children: [
        AppTextField(controller: _title, label: t.title, required: true),
      ],
    );
  }
}
