import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/widgets/forms.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';

/// Creates a new course, or edits [course] when it is given.
class CourseForm extends ConsumerStatefulWidget {
  const CourseForm({super.key, this.course});

  final Course? course;

  @override
  ConsumerState<CourseForm> createState() => _CourseFormState();
}

class _CourseFormState extends ConsumerState<CourseForm> {
  static const _colors = [
    Color(0xFF2563EB),
    Color(0xFF0D9488),
    Color(0xFF7C3AED),
    Color(0xFFD97706),
    Color(0xFFDC2626),
    Color(0xFF16A34A),
  ];

  late final _title = TextEditingController(text: widget.course?.title);
  late final _code = TextEditingController(text: widget.course?.code);
  late final _instructor = TextEditingController(
    text: widget.course?.instructor,
  );
  late int _credits = widget.course?.credits ?? 3;
  late Color _color = widget.course?.color ?? _colors.first;

  @override
  void dispose() {
    _title.dispose();
    _code.dispose();
    _instructor.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final controller = ref.read(coursesProvider.notifier);

    return FormSheet(
      title: widget.course == null ? t.newCourse : t.editCourse,
      onSave: () => controller.save(
        Course(
          id: widget.course?.id ?? controller.nextId,
          title: _title.text.trim(),
          code: _code.text.trim(),
          instructor: _instructor.text.trim(),
          credits: _credits,
          color: _color,
        ),
      ),
      children: [
        AppTextField(controller: _title, label: t.title, required: true),
        AppTextField(controller: _code, label: t.courseCode),
        AppTextField(controller: _instructor, label: t.instructor),
        DropdownButtonFormField<int>(
          initialValue: _credits,
          decoration: InputDecoration(
            labelText: t.unit,
            isDense: true,
            border: const OutlineInputBorder(),
          ),
          items: [
            for (var i = 1; i <= 6; i++)
              DropdownMenuItem(value: i, child: Text('$i')),
          ],
          onChanged: (value) => _credits = value ?? _credits,
        ),
        Wrap(
          spacing: 8,
          children: [
            for (final color in _colors)
              IconButton(
                tooltip: t.color,
                onPressed: () => setState(() => _color = color),
                icon: Icon(
                  color == _color ? Icons.check_circle : Icons.circle,
                  color: color,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
