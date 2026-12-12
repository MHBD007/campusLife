import 'package:campuslife/data/providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('removing a course removes what belongs to it', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    container.read(coursesProvider.notifier).remove(2);

    expect(container.read(coursesProvider).any((c) => c.id == 2), isFalse);
    expect(
      container.read(sessionsProvider).any((s) => s.courseId == 2),
      isFalse,
    );
    expect(
      container.read(assignmentsProvider).any((a) => a.courseId == 2),
      isFalse,
    );
    expect(container.read(examsProvider).any((e) => e.courseId == 2), isFalse);
  });
}
