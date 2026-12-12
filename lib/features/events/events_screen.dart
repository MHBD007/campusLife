import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/l10n/app_strings.dart';
import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_page.dart';
import '../../core/widgets/common.dart';
import '../../data/providers.dart';
import '../../core/widgets/forms.dart';
import 'widgets/event_details.dart';
import 'widgets/event_form.dart';

/// The events section of the product overview.
/// The design file has no screen for it, so it reuses the shared cards.
class EventsScreen extends ConsumerWidget {
  const EventsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tr;
    final events = ref.watch(eventsProvider);

    return AppPage(
      title: t.events,
      children: [
        if (events.isEmpty) EmptyState(message: t.empty),
        for (final e in events)
          AccentCard(
            accent: context.colors.secondary,
            title: e.title,
            subtitle: '${e.category.label(t)} • ${e.location}',
            tag: context.shortDate(e.date),
            onTap: () => showEventDetails(context, e),
          ),
        FilledButton.icon(
          onPressed: () => showFormSheet(context, const EventForm()),
          icon: const Icon(Icons.add),
          label: Text(t.newEvent),
        ),
      ],
    );
  }
}
