import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_data.dart';
import 'models.dart';

// Screens only depend on these providers, so replacing the mock data with the
// Drift database later does not change the UI structure.

final studentProvider = Provider((ref) => MockData.student);
final coursesProvider = Provider((ref) => MockData.courses);
final sessionsProvider = Provider((ref) => MockData.sessions);
final examsProvider = Provider((ref) => MockData.exams());
final eventsProvider = Provider((ref) => MockData.events());

final courseByIdProvider = Provider.family<Course?, int>(
  (ref, id) => ref.watch(coursesProvider).where((c) => c.id == id).firstOrNull,
);

class AssignmentsController extends Notifier<List<Assignment>> {
  @override
  List<Assignment> build() => MockData.assignments();

  void toggleItem(int assignmentId, int itemIndex) {
    state = [
      for (final a in state)
        if (a.id == assignmentId)
          a.copyWith(
            checklist: [
              for (final (i, item) in a.checklist.indexed)
                i == itemIndex
                    ? ChecklistItem(item.title, isDone: !item.isDone)
                    : item,
            ],
          )
        else
          a,
    ];
  }
}

final assignmentsProvider =
    NotifierProvider<AssignmentsController, List<Assignment>>(
      AssignmentsController.new,
    );
