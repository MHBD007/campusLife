import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/widgets/forms.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';

class NewAssignmentForm extends ConsumerStatefulWidget {
  const NewAssignmentForm({super.key, required this.courseId});

  final int courseId;

  @override
  ConsumerState<NewAssignmentForm> createState() => _NewAssignmentFormState();
}

class _NewAssignmentFormState extends ConsumerState<NewAssignmentForm> {
  final _title = TextEditingController();
  final _description = TextEditingController();
  final _checklist = TextEditingController();
  DateTime _deadline = DateUtils.dateOnly(DateTime.now())
      .add(const Duration(days: 7, hours: 23, minutes: 59));

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    _checklist.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return FormSheet(
      title: t.newAssignment,
      onSave: () => ref
          .read(assignmentsProvider.notifier)
          .add(
            courseId: widget.courseId,
            title: _title.text.trim(),
            description: _description.text.trim(),
            deadline: _deadline,
            checklist: [
              for (final line in _checklist.text.split('\n'))
                if (line.trim().isNotEmpty) line.trim(),
            ],
          ),
      children: [
        AppTextField(controller: _title, label: t.title, required: true),
        AppTextField(
          controller: _description,
          label: t.description,
          maxLines: 3,
        ),
        DateTimeField(
          label: t.deadline,
          value: _deadline,
          onChanged: (value) => setState(() => _deadline = value),
        ),
        AppTextField(
          controller: _checklist,
          label: t.checklistHint,
          maxLines: 4,
        ),
      ],
    );
  }
}

class ExtendDeadlineForm extends ConsumerStatefulWidget {
  const ExtendDeadlineForm({super.key, required this.assignment});

  final Assignment assignment;

  @override
  ConsumerState<ExtendDeadlineForm> createState() => _ExtendDeadlineFormState();
}

class _ExtendDeadlineFormState extends ConsumerState<ExtendDeadlineForm> {
  final _reason = TextEditingController();
  late DateTime _deadline = widget.assignment.deadline.add(
    const Duration(days: 3),
  );

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return FormSheet(
      title: t.extendDeadline,
      onSave: () => ref
          .read(assignmentsProvider.notifier)
          .extend(widget.assignment.id, _deadline, _reason.text.trim()),
      children: [
        // A FormField so that an earlier date blocks saving.
        FormField<void>(
          validator: (_) => _deadline.isAfter(widget.assignment.deadline)
              ? null
              : t.laterDeadline,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DateTimeField(
                label: t.newDeadline,
                value: _deadline,
                onChanged: (value) => setState(() => _deadline = value),
              ),
              if (field.hasError)
                Text(
                  field.errorText!,
                  style: TextStyle(fontSize: 11, color: context.colors.error),
                ),
            ],
          ),
        ),
        AppTextField(controller: _reason, label: t.reason, maxLines: 2),
      ],
    );
  }
}
