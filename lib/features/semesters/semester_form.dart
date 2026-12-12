import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/forms.dart';
import '../../data/models.dart';
import '../../data/providers.dart';

/// Ends the active semester and starts a new one (the next term by default).
class SemesterForm extends ConsumerStatefulWidget {
  const SemesterForm({super.key});

  @override
  ConsumerState<SemesterForm> createState() => _SemesterFormState();
}

class _SemesterFormState extends ConsumerState<SemesterForm> {
  late final Semester _active = ref.read(activeSemesterProvider);
  late final _year = TextEditingController(
    text: '${_active.term == 2 ? _active.year + 1 : _active.year}',
  );
  final _gpa = TextEditingController();
  late int _term = _active.term == 1 ? 2 : 1;
  bool _keep = true;

  @override
  void dispose() {
    _year.dispose();
    _gpa.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return FormSheet(
      title: t.newSemester,
      onSave: () => ref
          .read(semestersProvider.notifier)
          .start(
            Semester(year: int.parse(_year.text.trim()), term: _term),
            keepUnfinished: _keep,
            gpa: double.tryParse(_gpa.text.trim()),
          ),
      children: [
        Text(t.archiveWarning, style: const TextStyle(fontSize: 12)),
        ChoiceRow(
          labels: [t.firstTerm, t.secondTerm],
          selected: _term - 1,
          onSelected: (i) => setState(() => _term = i + 1),
        ),
        TextFormField(
          controller: _year,
          keyboardType: TextInputType.number,
          validator: (v) =>
              int.tryParse((v ?? '').trim()) == null ? t.invalidNumber : null,
          decoration: InputDecoration(
            labelText: t.academicYear,
            isDense: true,
            border: const OutlineInputBorder(),
          ),
        ),
        AppTextField(
          controller: _gpa,
          label: t.termGpa,
          keyboardType: TextInputType.number,
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.keepUnfinished),
          value: _keep,
          onChanged: (value) => setState(() => _keep = value),
        ),
      ],
    );
  }
}
