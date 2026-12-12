import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/forms.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

/// Creates or edits a weekly class. Needs at least one course.
class SessionForm extends ConsumerStatefulWidget {
  const SessionForm({super.key, required this.day, this.session});

  final int day;
  final ClassSession? session;

  @override
  ConsumerState<SessionForm> createState() => _SessionFormState();
}

class _SessionFormState extends ConsumerState<SessionForm> {
  late final _classroom = TextEditingController(
    text: widget.session?.classroom,
  );
  late int _courseId =
      widget.session?.courseId ?? ref.read(coursesProvider).first.id;
  late int _day = widget.session?.day ?? widget.day;
  late String _start = widget.session?.start ?? '08:00';
  late String _end = widget.session?.end ?? '10:00';

  @override
  void dispose() {
    _classroom.dispose();
    super.dispose();
  }

  Future<void> _pick(String current, ValueChanged<String> set) async {
    final parts = current.split(':').map(int.parse).toList();
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: parts[0], minute: parts[1]),
    );
    if (time == null) return;
    String two(int n) => n.toString().padLeft(2, '0');
    setState(() => set('${two(time.hour)}:${two(time.minute)}'));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final courses = ref.watch(coursesProvider);
    final controller = ref.read(sessionsProvider.notifier);
    final days = context.isFa
        ? const ['ش', 'ی', 'د', 'س', 'چ', 'پ', 'ج']
        : const ['Sat', 'Sun', 'Mon', 'Tue', 'Wed', 'Thu', 'Fri'];

    return FormSheet(
      title: widget.session == null ? t.newClass : t.editClass,
      onSave: () => controller.save(
        ClassSession(
          id: widget.session?.id ?? controller.nextId,
          courseId: _courseId,
          day: _day,
          start: _start,
          end: _end,
          classroom: _classroom.text.trim(),
        ),
      ),
      children: [
        ChoiceRow(
          labels: [for (final x in courses) x.title],
          selected: courses.indexWhere((x) => x.id == _courseId),
          onSelected: (i) => setState(() => _courseId = courses[i].id),
        ),
        ChoiceRow(
          labels: days,
          selected: _day,
          onSelected: (i) => setState(() => _day = i),
        ),
        FormField<void>(
          // "HH:mm" strings sort in time order.
          validator: (_) => _end.compareTo(_start) > 0 ? null : t.endAfterStart,
          builder: (field) => Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pick(_start, (v) => _start = v),
                      child: Text('${t.startTime}: ${context.digits(_start)}'),
                    ),
                  ),
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => _pick(_end, (v) => _end = v),
                      child: Text('${t.endTime}: ${context.digits(_end)}'),
                    ),
                  ),
                ],
              ),
              if (field.hasError)
                Text(
                  field.errorText!,
                  style: TextStyle(fontSize: 11, color: context.colors.error),
                ),
            ],
          ),
        ),
        AppTextField(controller: _classroom, label: t.location, required: true),
        if (widget.session != null)
          TextButton.icon(
            icon: const Icon(Icons.delete_outline),
            label: Text(t.delete),
            onPressed: () {
              controller.remove(widget.session!.id);
              Navigator.pop(context);
            },
          ),
      ],
    );
  }
}
