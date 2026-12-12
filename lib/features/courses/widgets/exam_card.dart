import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/formatters.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/forms.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';

extension ExamTypeLabel on ExamType {
  String label(AppStrings t) => switch (this) {
    ExamType.midterm => t.midterm,
    ExamType.finalExam => t.finalExam,
    ExamType.quiz => t.quiz,
  };
}

/// Exam details with an adjustable preparation slider.
class ExamCard extends ConsumerWidget {
  const ExamCard({super.key, required this.exam});

  final Exam exam;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    final c = context.colors;
    final e = exam;
    final controller = ref.read(examsProvider.notifier);
    const small = TextStyle(fontSize: 12);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.sm,
            children: [
              Expanded(
                child: Text(
                  e.title.isEmpty ? e.type.label(t) : e.title,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              PillBadge(label: e.type.label(t), color: c.tertiary),
              IconButton(
                tooltip: t.delete,
                visualDensity: VisualDensity.compact,
                icon: Icon(Icons.delete_outline, size: 20, color: c.disabled),
                onPressed: () => controller.remove(e.id),
              ),
            ],
          ),
          Text(
            '${context.fullDate(e.date)} • '
            '${context.digits(DateFormat.Hm('en').format(e.date))}',
            style: small,
          ),
          Text('${t.location}: ${e.classroom}', style: small),
          if (e.topics.isNotEmpty)
            Text('${t.topics}: ${e.topics}', style: small),
          Text(
            '${t.prep}: ${context.digits(e.prepPercent)}%',
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
          ),
          Slider(
            value: e.prepPercent.toDouble(),
            max: 100,
            divisions: 20,
            padding: EdgeInsets.zero,
            onChanged: (value) => controller.setPrep(e.id, value.round()),
          ),
        ],
      ),
    );
  }
}

class NewExamForm extends ConsumerStatefulWidget {
  const NewExamForm({super.key, required this.courseId});

  final int courseId;

  @override
  ConsumerState<NewExamForm> createState() => _NewExamFormState();
}

class _NewExamFormState extends ConsumerState<NewExamForm> {
  final _title = TextEditingController();
  final _classroom = TextEditingController();
  final _topics = TextEditingController();
  ExamType _type = ExamType.midterm;
  DateTime _date = DateUtils.dateOnly(DateTime.now())
      .add(const Duration(days: 7, hours: 9));

  @override
  void dispose() {
    _title.dispose();
    _classroom.dispose();
    _topics.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    return FormSheet(
      title: t.newExam,
      onSave: () => ref
          .read(examsProvider.notifier)
          .add(
            courseId: widget.courseId,
            type: _type,
            title: _title.text.trim(),
            date: _date,
            classroom: _classroom.text.trim(),
            topics: _topics.text.trim(),
          ),
      children: [
        ChoiceRow(
          labels: [for (final type in ExamType.values) type.label(t)],
          selected: _type.index,
          onSelected: (i) => setState(() => _type = ExamType.values[i]),
        ),
        AppTextField(controller: _title, label: t.title),
        DateTimeField(
          label: t.date,
          value: _date,
          onChanged: (value) => setState(() => _date = value),
        ),
        AppTextField(controller: _classroom, label: t.location, required: true),
        AppTextField(controller: _topics, label: t.topics, maxLines: 3),
      ],
    );
  }
}
