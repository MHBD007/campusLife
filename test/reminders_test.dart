import 'package:campuslife/core/notifications/reminders.dart';
import 'package:campuslife/core/settings/settings_controller.dart';
import 'package:campuslife/data/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<ProviderContainer> _container({
  Map<String, Object> prefs = const {},
}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final container = ProviderContainer(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(
        await SharedPreferences.getInstance(),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('upcoming exams, assignments and phases become reminders', () async {
    final container = await _container();

    final reminders = container.read(remindersProvider);

    expect(reminders, isNotEmpty);
    final now = DateTime.now();
    expect(reminders.every((r) => r.due.isAfter(now)), isTrue);
    // Soonest first.
    for (var i = 1; i < reminders.length; i++) {
      expect(reminders[i - 1].due.isAfter(reminders[i].due), isFalse);
    }
  });

  test('fire time is the due time minus the chosen lead', () async {
    final container = await _container(prefs: {'reminder_hours': 72});

    for (final r in container.read(remindersProvider)) {
      expect(r.due.difference(r.fireAt), const Duration(hours: 72));
    }
  });

  test('no reminders when they are switched off', () async {
    final container = await _container(prefs: {'reminders_on': false});

    expect(container.read(remindersProvider), isEmpty);
  });

  test('a completed assignment gets no reminder', () async {
    final container = await _container();
    final open = container
        .read(assignmentsProvider)
        .where((a) => !a.isCompleted && a.deadline.isAfter(DateTime.now()))
        .first;
    final before = container.read(remindersProvider).length;

    container.read(assignmentsProvider.notifier).toggleCompleted(open.id);

    expect(container.read(remindersProvider).length, before - 1);
  });
}
