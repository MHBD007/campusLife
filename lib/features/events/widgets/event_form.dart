import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/app_strings.dart';
import '../../../core/utils/image_store.dart';
import '../../../core/widgets/common.dart';
import '../../../core/widgets/forms.dart';
import '../../../data/models.dart';
import '../../../data/providers.dart';

extension EventCategoryLabel on EventCategory {
  String label(AppStrings t) => switch (this) {
    EventCategory.academic => t.catAcademic,
    EventCategory.workshop => t.catWorkshop,
    EventCategory.seminar => t.catSeminar,
    EventCategory.cultural => t.catCultural,
    EventCategory.sports => t.catSports,
    EventCategory.personal => t.catPersonal,
    EventCategory.other => t.catOther,
  };
}

/// Creates a new event, or edits [event] when it is given.
class EventForm extends ConsumerStatefulWidget {
  const EventForm({super.key, this.event});

  final CampusEvent? event;

  @override
  ConsumerState<EventForm> createState() => _EventFormState();
}

class _EventFormState extends ConsumerState<EventForm> {
  late final _title = TextEditingController(text: widget.event?.title);
  late final _location = TextEditingController(text: widget.event?.location);
  late final _description = TextEditingController(
    text: widget.event?.description,
  );
  late EventCategory _category =
      widget.event?.category ?? EventCategory.personal;
  late bool _reminder = widget.event?.hasReminder ?? false;
  late String _poster = widget.event?.posterPath ?? '';
  late DateTime _date =
      widget.event?.date ??
      DateUtils.dateOnly(DateTime.now())
          .add(const Duration(days: 1, hours: 10));

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tr;
    final controller = ref.read(eventsProvider.notifier);

    return FormSheet(
      title: widget.event == null ? t.newEvent : t.editEvent,
      onSave: () => controller.save(
        CampusEvent(
          id: widget.event?.id ?? controller.nextId,
          title: _title.text.trim(),
          location: _location.text.trim(),
          description: _description.text.trim(),
          category: _category,
          hasReminder: _reminder,
          posterPath: _poster,
          date: _date,
        ),
      ),
      children: [
        AppTextField(controller: _title, label: t.title, required: true),
        Text(t.category, style: const TextStyle(fontSize: 12)),
        ChoiceRow(
          labels: [for (final x in EventCategory.values) x.label(t)],
          selected: _category.index,
          onSelected: (i) =>
              setState(() => _category = EventCategory.values[i]),
        ),
        DateTimeField(
          label: t.date,
          value: _date,
          onChanged: (value) => setState(() => _date = value),
        ),
        AppTextField(controller: _location, label: t.location, required: true),
        AppTextField(
          controller: _description,
          label: t.description,
          maxLines: 3,
        ),
        OutlinedButton.icon(
          onPressed: () async {
            final path = await pickAndStoreImage();
            if (path != null && mounted) setState(() => _poster = path);
          },
          icon: Icon(_poster.isEmpty ? Icons.image_outlined : Icons.check),
          label: Text(t.choosePoster),
        ),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(t.reminder),
          value: _reminder,
          onChanged: (value) => setState(() => _reminder = value),
        ),
      ],
    );
  }
}
