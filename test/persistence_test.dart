import 'package:campuslife/data/models.dart';
import 'package:campuslife/data/persisted.dart';
import 'package:campuslife/data/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('every list survives a restart', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    ProviderContainer start() => ProviderContainer(
      overrides: [dataStorageProvider.overrideWithValue(prefs)],
    );

    final first = start();
    first
        .read(semestersProvider.notifier)
        .start(const Semester(year: 1405, term: 2), keepUnfinished: true);
    first.read(assignmentsProvider.notifier).extend(1, DateTime(2030), 'why');
    for (final provider in [
      sessionsProvider,
      examsProvider,
      eventsProvider,
      projectsProvider,
      studentProvider,
    ]) {
      first.read(provider);
    }
    first.dispose();

    final second = start();
    addTearDown(second.dispose);
    expect(prefs.getKeys(), hasLength(8));
    expect(second.read(semestersProvider).active.term, 2);
    expect(second.read(coursesProvider), hasLength(3));
    expect(second.read(sessionsProvider), isNotEmpty);
    expect(second.read(examsProvider).single.prepPercent, 40);
    expect(second.read(eventsProvider), hasLength(2));
    expect(second.read(projectsProvider).single.phases, hasLength(2));
    expect(second.read(studentProvider).gpa, 18.45);
    expect(
      second.read(assignmentsProvider).first.extensions.single.reason,
      'why',
    );
  });
}
