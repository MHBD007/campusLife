import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/widgets/forms.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

class ProfileForm extends ConsumerStatefulWidget {
  const ProfileForm({super.key});

  @override
  ConsumerState<ProfileForm> createState() => _ProfileFormState();
}

class _ProfileFormState extends ConsumerState<ProfileForm> {
  late final Student _student = ref.read(studentProvider);
  late final _name = TextEditingController(text: _student.name);
  late final _major = TextEditingController(text: _student.major);
  late final _faculty = TextEditingController(text: _student.faculty);
  late final _number = TextEditingController(text: _student.number);

  @override
  void dispose() {
    _name.dispose();
    _major.dispose();
    _faculty.dispose();
    _number.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return FormSheet(
      title: t.editProfile,
      onSave: () => ref
          .read(studentProvider.notifier)
          .save(
            Student(
              name: _name.text.trim(),
              major: _major.text.trim(),
              faculty: _faculty.text.trim(),
              number: _number.text.trim(),
              gpa: _student.gpa,
              photoPath: ref.read(studentProvider).photoPath,
            ),
          ),
      children: [
        AppTextField(controller: _name, label: t.fullName, required: true),
        AppTextField(controller: _major, label: t.major),
        AppTextField(controller: _faculty, label: t.faculty),
        AppTextField(
          controller: _number,
          label: t.studentNumber,
          keyboardType: TextInputType.number,
        ),
      ],
    );
  }
}
