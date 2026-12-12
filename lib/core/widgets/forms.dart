import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shamsi_date/shamsi_date.dart';

import '../l10n/app_strings.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'month_grid.dart';

/// Opens [child] (usually a [FormSheet]) above the bottom navigation bar.
Future<void> showFormSheet(BuildContext context, Widget child) {
  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    useSafeArea: true,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (context) => Padding(
      // Keeps the fields above the keyboard.
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: child,
    ),
  );
}

/// Title, fields and save button. Closes itself after a valid submit.
class FormSheet extends StatefulWidget {
  const FormSheet({
    super.key,
    required this.title,
    required this.children,
    required this.onSave,
  });

  final String title;
  final List<Widget> children;
  final VoidCallback onSave;

  @override
  State<FormSheet> createState() => _FormSheetState();
}

class _FormSheetState extends State<FormSheet> {
  final _form = GlobalKey<FormState>();

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _form,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            Text(
              widget.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            ...widget.children,
            FilledButton(
              onPressed: () {
                if (!_form.currentState!.validate()) return;
                widget.onSave();
                Navigator.pop(context);
              },
              child: Text(context.tr.save),
            ),
          ],
        ),
      ),
    );
  }
}

class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    required this.controller,
    required this.label,
    this.required = false,
    this.maxLines = 1,
    this.keyboardType,
  });

  final TextEditingController controller;
  final String label;
  final bool required;
  final int maxLines;
  final TextInputType? keyboardType;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: (value) => required && (value ?? '').trim().isEmpty
          ? context.tr.requiredField
          : null,
      decoration: InputDecoration(
        labelText: label,
        isDense: true,
        border: const OutlineInputBorder(),
      ),
    );
  }
}

/// Date and time chooser. The calendar is Jalali in Persian.
class DateTimeField extends StatelessWidget {
  const DateTimeField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final DateTime value;
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      spacing: AppSpacing.sm,
      children: [
        Expanded(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.calendar_month_outlined, size: 18),
            label: Text('$label: ${context.shortDate(value)}'),
            onPressed: () async {
              final day = await showModalBottomSheet<DateTime>(
                context: context,
                useRootNavigator: true,
                isScrollControlled: true,
                builder: (_) => _DatePickerSheet(initial: value),
              );
              if (day == null) return;
              onChanged(
                DateTime(
                  day.year,
                  day.month,
                  day.day,
                  value.hour,
                  value.minute,
                ),
              );
            },
          ),
        ),
        OutlinedButton.icon(
          icon: const Icon(Icons.schedule, size: 18),
          label: Text(context.digits(DateFormat.Hm('en').format(value))),
          onPressed: () async {
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay.fromDateTime(value),
            );
            if (time == null) return;
            onChanged(
              DateTime(
                value.year,
                value.month,
                value.day,
                time.hour,
                time.minute,
              ),
            );
          },
        ),
      ],
    );
  }
}

class _DatePickerSheet extends StatefulWidget {
  const _DatePickerSheet({required this.initial});

  final DateTime initial;

  @override
  State<_DatePickerSheet> createState() => _DatePickerSheetState();
}

class _DatePickerSheetState extends State<_DatePickerSheet> {
  late DateTime _day = widget.initial;

  @override
  Widget build(BuildContext context) {
    final j = Jalali.fromDateTime(_day);
    final title = context.isFa
        ? '${j.formatter.mN} ${context.digits(j.year)}'
        : DateFormat.yMMMM('en').format(_day);
    // Jumping 31/28 days from the middle of a month reaches its neighbour.
    void shift(int days) =>
        setState(() => _day = _day.add(Duration(days: days)));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: AppSpacing.sm,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => shift(-30),
                  icon: const Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
                IconButton(
                  onPressed: () => shift(30),
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
            MonthGrid(
              selected: _day,
              markedDays: const [],
              onSelected: (day) => setState(() => _day = day),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, _day),
              child: Text(context.tr.confirm),
            ),
          ],
        ),
      ),
    );
  }
}
