import 'package:campuslife/data/models.dart';
import 'package:campuslife/data/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a new semester archives the old one and keeps open courses', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container
        .read(semestersProvider.notifier)
        .start(const Semester(year: 1405, term: 2), keepUnfinished: true);

    final semesters = container.read(semestersProvider);
    expect(semesters.active.term, 2);
    expect(semesters.past.first.courseTitles, hasLength(4));
    // Courses 1 and 2 have open assignments, course 3 an open project.
    expect(container.read(coursesProvider).map((c) => c.id), [1, 2, 3]);
  });
}
