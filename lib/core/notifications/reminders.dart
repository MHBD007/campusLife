import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models.dart';
import '../../data/providers.dart';
import '../l10n/app_strings.dart';
import '../settings/settings_controller.dart';

/// One upcoming item the user wants to be reminded about.
class Reminder {
  const Reminder({
    required this.title,
    required this.body,
    required this.due,
    required this.fireAt,
  });

  final String title;
  final String body;

  /// When the assignment / exam / phase / event is due.
  final DateTime due;

  /// When the notification is shown: [due] minus the chosen lead time.
  final DateTime fireAt;
}

/// Upcoming reminders, soonest first. Empty when reminders are switched off.
///
/// Sources: open assignments, exams and quizzes, open project phases and
/// events that have the reminder flag.
final remindersProvider = Provider<List<Reminder>>((ref) {
  final settings = ref.watch(settingsProvider);
  if (!settings.remindersOn) return const [];

  final t = AppStrings(settings.locale.languageCode == 'fa');
  final lead = Duration(hours: settings.reminderHours);
  final now = DateTime.now();
  final courseTitles = {
    for (final c in ref.watch(coursesProvider)) c.id: c.title,
  };
  final items = <Reminder>[];

  void add(String title, String kind, DateTime due, {int? courseId}) {
    if (!due.isAfter(now)) return;
    final course = courseId == null ? null : courseTitles[courseId];
    items.add(
      Reminder(
        title: title,
        body: [?course, kind, t.dueIn(settings.reminderHours)].join(' \u00B7 '),
        due: due,
        fireAt: due.subtract(lead),
      ),
    );
  }

  for (final a in ref.watch(assignmentsProvider)) {
    if (!a.isCompleted) {
      add(a.title, t.reminderAssignment, a.deadline, courseId: a.courseId);
    }
  }
  for (final e in ref.watch(examsProvider)) {
    final kind = switch (e.type) {
      ExamType.midterm => t.midterm,
      ExamType.finalExam => t.finalExam,
      ExamType.quiz => t.quiz,
    };
    add(e.title.isEmpty ? kind : e.title, kind, e.date, courseId: e.courseId);
  }
  for (final p in ref.watch(projectsProvider)) {
    for (final phase in p.phases) {
      if (!phase.isCompleted) {
        add(
          '${p.title} - ${phase.title}',
          t.reminderPhase,
          phase.deadline,
          courseId: p.courseId,
        );
      }
    }
  }
  for (final e in ref.watch(eventsProvider)) {
    if (e.hasReminder) add(e.title, t.reminderEvent, e.date);
  }

  items.sort((a, b) => a.due.compareTo(b.due));
  return items;
});
