import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'mock_data.dart';
import 'models.dart';
import 'persisted.dart';
import 'serialization.dart';

// Screens only depend on these providers. The mock data seeds the first run,
// after that the saved state is used.

/// The active semester and the archived ones (newest first).
typedef Semesters = ({Semester active, List<Semester> past});

final semestersProvider = NotifierProvider<SemestersController, Semesters>(
  SemestersController.new,
);
final activeSemesterProvider = Provider(
  (ref) => ref.watch(semestersProvider).active,
);
final studentProvider = NotifierProvider<StudentController, Student>(
  StudentController.new,
);
final coursesProvider = NotifierProvider<CoursesController, List<Course>>(
  CoursesController.new,
);
final sessionsProvider =
    NotifierProvider<SessionsController, List<ClassSession>>(
      SessionsController.new,
    );
final examsProvider = NotifierProvider<ExamsController, List<Exam>>(
  ExamsController.new,
);
final eventsProvider = NotifierProvider<EventsController, List<CampusEvent>>(
  EventsController.new,
);

final projectsProvider = NotifierProvider<ProjectsController, List<Project>>(
  ProjectsController.new,
);
final courseByIdProvider = Provider.family<Course?, int>(
  (ref, id) => ref.watch(coursesProvider).where((c) => c.id == id).firstOrNull,
);

class ExamsController extends Notifier<List<Exam>> with Persisted<List<Exam>> {
  @override
  String get storageKey => 'exams';
  @override
  Object encode(List<Exam> value) => value.map(examToJson).toList();
  @override
  List<Exam> decode(Object? json) => [
    for (final item in json as List) examFromJson(item as Json),
  ];

  @override
  List<Exam> build() => restore(() => MockData.exams());

  void add({
    required int courseId,
    required ExamType type,
    required String title,
    required DateTime date,
    required String classroom,
    required String topics,
  }) {
    final id = state.fold(0, (max, e) => e.id > max ? e.id : max) + 1;
    state = [
      ...state,
      Exam(
        id: id,
        courseId: courseId,
        type: type,
        title: title,
        date: date,
        classroom: classroom,
        topics: topics,
      ),
    ];
  }

  void removeCourse(int courseId) => state = [
    for (final e in state)
      if (e.courseId != courseId) e,
  ];

  void setPrep(int id, int percent) =>
      state = [for (final e in state) e.id == id ? e.withPrep(percent) : e];

  void remove(int id) => state = [
    for (final e in state)
      if (e.id != id) e,
  ];
}

class SemestersController extends Notifier<Semesters>
    with Persisted<Semesters> {
  @override
  String get storageKey => 'semesters';
  @override
  Object encode(Semesters value) => {
    'active': semesterToJson(value.active),
    'past': value.past.map(semesterToJson).toList(),
  };
  @override
  Semesters decode(Object? json) {
    final map = json as Json;
    return (
      active: semesterFromJson(map['active'] as Json),
      past: [
        for (final item in map['past'] as List) semesterFromJson(item as Json),
      ],
    );
  }

  @override
  Semesters build() => restore(
    () => (active: MockData.activeSemester, past: MockData.pastSemesters),
  );

  /// Archives the active semester and starts [next]. With [keepUnfinished],
  /// courses that still have open work move to the new semester.
  void start(Semester next, {required bool keepUnfinished, double? gpa}) {
    final courses = ref.read(coursesProvider);
    final open = <int>{
      for (final a in ref.read(assignmentsProvider))
        if (!a.isCompleted) a.courseId,
      for (final p in ref.read(projectsProvider))
        if (p.progress < 1) p.courseId,
    };
    final archived = Semester(
      year: state.active.year,
      term: state.active.term,
      gpa: gpa,
      credits: courses.fold(0, (sum, c) => sum + c.credits),
      courseTitles: [for (final c in courses) c.title],
    );
    for (final course in courses) {
      if (!keepUnfinished || !open.contains(course.id)) {
        ref.read(coursesProvider.notifier).remove(course.id);
      }
    }
    state = (active: next, past: [archived, ...state.past]);
  }
}

class CoursesController extends Notifier<List<Course>>
    with Persisted<List<Course>> {
  @override
  String get storageKey => 'courses';
  @override
  Object encode(List<Course> value) => value.map(courseToJson).toList();
  @override
  List<Course> decode(Object? json) => [
    for (final item in json as List) courseFromJson(item as Json),
  ];

  @override
  List<Course> build() => restore(() => MockData.courses);

  int get nextId => state.fold(0, (max, c) => c.id > max ? c.id : max) + 1;

  /// Adds [course], or replaces the one with the same id in place.
  void save(Course course) => state = state.any((c) => c.id == course.id)
      ? [for (final c in state) c.id == course.id ? course : c]
      : [...state, course];

  /// Also removes everything that belongs to the course.
  void remove(int id) {
    ref.read(sessionsProvider.notifier).removeCourse(id);
    ref.read(assignmentsProvider.notifier).removeCourse(id);
    ref.read(examsProvider.notifier).removeCourse(id);
    ref.read(projectsProvider.notifier).removeCourse(id);
    state = [
      for (final c in state)
        if (c.id != id) c,
    ];
  }
}

class SessionsController extends Notifier<List<ClassSession>>
    with Persisted<List<ClassSession>> {
  @override
  String get storageKey => 'sessions';
  @override
  Object encode(List<ClassSession> value) => value.map(sessionToJson).toList();
  @override
  List<ClassSession> decode(Object? json) => [
    for (final item in json as List) sessionFromJson(item as Json),
  ];

  @override
  List<ClassSession> build() => restore(() => MockData.sessions);

  int get nextId => state.fold(0, (max, s) => s.id > max ? s.id : max) + 1;

  void save(ClassSession session) => state = [
    for (final s in state)
      if (s.id != session.id) s,
    session,
  ];

  void remove(int id) => state = [
    for (final s in state)
      if (s.id != id) s,
  ];

  void removeCourse(int courseId) => state = [
    for (final s in state)
      if (s.courseId != courseId) s,
  ];
}

class ProjectsController extends Notifier<List<Project>>
    with Persisted<List<Project>> {
  @override
  String get storageKey => 'projects';
  @override
  Object encode(List<Project> value) => value.map(projectToJson).toList();
  @override
  List<Project> decode(Object? json) => [
    for (final item in json as List) projectFromJson(item as Json),
  ];

  @override
  List<Project> build() => restore(() => MockData.projects());

  void add(int courseId, String title, String description) {
    final id = state.fold(0, (max, p) => p.id > max ? p.id : max) + 1;
    state = [
      ...state,
      Project(
        id: id,
        courseId: courseId,
        title: title,
        description: description,
      ),
    ];
  }

  void remove(int id) => state = [
    for (final p in state)
      if (p.id != id) p,
  ];

  void removeCourse(int courseId) => state = [
    for (final p in state)
      if (p.courseId != courseId) p,
  ];

  void addPhase(int projectId, String title, DateTime deadline) => _update(
    projectId,
    (p) => p.withPhases([
      ...p.phases,
      ProjectPhase(
        id: p.phases.fold(0, (max, x) => x.id > max ? x.id : max) + 1,
        title: title,
        deadline: deadline,
      ),
    ]),
  );

  void togglePhase(int projectId, int phaseId) => _updatePhase(
    projectId,
    phaseId,
    (x) => x.copyWith(isCompleted: !x.isCompleted),
  );

  void addTask(int projectId, int phaseId, String title) => _updatePhase(
    projectId,
    phaseId,
    (x) => x.copyWith(tasks: [...x.tasks, ChecklistItem(title)]),
  );

  void toggleTask(int projectId, int phaseId, int index) => _updatePhase(
    projectId,
    phaseId,
    (x) => x.copyWith(
      tasks: [
        for (final (i, task) in x.tasks.indexed)
          i == index ? ChecklistItem(task.title, isDone: !task.isDone) : task,
      ],
    ),
  );

  void _update(int id, Project Function(Project) change) =>
      state = [for (final p in state) p.id == id ? change(p) : p];

  void _updatePhase(
    int projectId,
    int phaseId,
    ProjectPhase Function(ProjectPhase) change,
  ) => _update(
    projectId,
    (p) => p.withPhases([
      for (final x in p.phases) x.id == phaseId ? change(x) : x,
    ]),
  );
}

class StudentController extends Notifier<Student> with Persisted<Student> {
  @override
  String get storageKey => 'student';
  @override
  Object encode(Student value) => studentToJson(value);
  @override
  Student decode(Object? json) => studentFromJson(json as Json);

  @override
  Student build() => restore(() => MockData.student);

  void save(Student student) => state = student;

  void setPhoto(String path) => state = Student(
    name: state.name,
    major: state.major,
    faculty: state.faculty,
    number: state.number,
    gpa: state.gpa,
    photoPath: path,
  );
}

class EventsController extends Notifier<List<CampusEvent>>
    with Persisted<List<CampusEvent>> {
  @override
  String get storageKey => 'events';
  @override
  Object encode(List<CampusEvent> value) => value.map(eventToJson).toList();
  @override
  List<CampusEvent> decode(Object? json) => [
    for (final item in json as List) eventFromJson(item as Json),
  ];

  @override
  List<CampusEvent> build() => restore(() => MockData.events());

  int get nextId => state.fold(0, (max, e) => e.id > max ? e.id : max) + 1;

  /// Adds [event], or replaces the one with the same id.
  void save(CampusEvent event) => state = [
    for (final e in state)
      if (e.id != event.id) e,
    event,
  ]..sort((a, b) => a.date.compareTo(b.date));

  void remove(int id) => state = [
    for (final e in state)
      if (e.id != id) e,
  ];
}

class AssignmentsController extends Notifier<List<Assignment>>
    with Persisted<List<Assignment>> {
  @override
  String get storageKey => 'assignments';
  @override
  Object encode(List<Assignment> value) => value.map(assignmentToJson).toList();
  @override
  List<Assignment> decode(Object? json) => [
    for (final item in json as List) assignmentFromJson(item as Json),
  ];

  @override
  List<Assignment> build() => restore(() => MockData.assignments());

  void add({
    required int courseId,
    required String title,
    required String description,
    required DateTime deadline,
    required List<String> checklist,
  }) {
    final id = state.fold(0, (max, a) => a.id > max ? a.id : max) + 1;
    state = [
      ...state,
      Assignment(
        id: id,
        courseId: courseId,
        title: title,
        description: description,
        originalDeadline: deadline,
        checklist: [for (final item in checklist) ChecklistItem(item)],
      ),
    ];
  }

  void remove(int id) => state = [
    for (final a in state)
      if (a.id != id) a,
  ];

  void removeCourse(int courseId) => state = [
    for (final a in state)
      if (a.courseId != courseId) a,
  ];

  void toggleCompleted(int id) =>
      _update(id, (a) => a.copyWith(isCompleted: !a.isCompleted));

  /// Keeps the original deadline and records every extension.
  void extend(int id, DateTime deadline, String reason) => _update(
    id,
    (a) => a.copyWith(
      extendedDeadline: deadline,
      extensions: [
        ...a.extensions,
        DeadlineExtension(deadline: deadline, reason: reason),
      ],
    ),
  );

  void _update(int id, Assignment Function(Assignment) change) =>
      state = [for (final a in state) a.id == id ? change(a) : a];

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
