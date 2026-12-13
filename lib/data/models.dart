import 'package:flutter/painting.dart';

/// Plain models mirroring DATABASE_SCHEMA.md.
/// Projects (with phases and tasks) are added together with their screen.
class Course {
  const Course({
    required this.id,
    required this.title,
    required this.code,
    required this.instructor,
    required this.credits,
    required this.color,
  });

  final int id;
  final String title;
  final String code;
  final String instructor;
  final int credits;
  final Color color;
}

class ClassSession {
  const ClassSession({
    required this.id,
    required this.courseId,
    required this.day,
    required this.start,
    required this.end,
    required this.classroom,
  });

  final int id;
  final int courseId;

  /// 0 = Saturday ... 6 = Friday.
  final int day;
  final String start;
  final String end;
  final String classroom;
}

class ChecklistItem {
  const ChecklistItem(this.title, {this.isDone = false});

  final String title;
  final bool isDone;
}

enum AssignmentStatus { notStarted, inProgress, completed, overdue, extended }

/// One entry of the extension history of an assignment.
class DeadlineExtension {
  const DeadlineExtension({required this.deadline, this.reason = ''});

  final DateTime deadline;
  final String reason;
}

class Assignment {
  const Assignment({
    required this.id,
    required this.courseId,
    required this.title,
    required this.originalDeadline,
    this.description = '',
    this.extendedDeadline,
    this.extensions = const [],
    this.isCompleted = false,
    this.checklist = const [],
  });

  final int id;
  final int courseId;
  final String title;
  final String description;
  final DateTime originalDeadline;
  final DateTime? extendedDeadline;
  final List<DeadlineExtension> extensions;
  final bool isCompleted;
  final List<ChecklistItem> checklist;

  DateTime get deadline => extendedDeadline ?? originalDeadline;

  int get doneCount => checklist.where((i) => i.isDone).length;

  double get progress => isCompleted
      ? 1
      : checklist.isEmpty
      ? 0
      : doneCount / checklist.length;

  /// The "Computed Status Rule" of the schema document.
  AssignmentStatus statusAt(DateTime now) {
    if (isCompleted) return AssignmentStatus.completed;
    if (now.isAfter(deadline)) return AssignmentStatus.overdue;
    if (extendedDeadline != null) return AssignmentStatus.extended;
    return doneCount > 0
        ? AssignmentStatus.inProgress
        : AssignmentStatus.notStarted;
  }

  Assignment copyWith({
    List<ChecklistItem>? checklist,
    bool? isCompleted,
    DateTime? extendedDeadline,
    List<DeadlineExtension>? extensions,
  }) => Assignment(
    id: id,
    courseId: courseId,
    title: title,
    description: description,
    originalDeadline: originalDeadline,
    extendedDeadline: extendedDeadline ?? this.extendedDeadline,
    extensions: extensions ?? this.extensions,
    isCompleted: isCompleted ?? this.isCompleted,
    checklist: checklist ?? this.checklist,
  );
}

class ProjectPhase {
  const ProjectPhase({
    required this.id,
    required this.title,
    required this.deadline,
    this.isCompleted = false,
    this.tasks = const [],
  });

  final int id;
  final String title;
  final DateTime deadline;
  final bool isCompleted;
  final List<ChecklistItem> tasks;

  ProjectPhase copyWith({bool? isCompleted, List<ChecklistItem>? tasks}) =>
      ProjectPhase(
        id: id,
        title: title,
        deadline: deadline,
        isCompleted: isCompleted ?? this.isCompleted,
        tasks: tasks ?? this.tasks,
      );
}

class Project {
  const Project({
    required this.id,
    required this.courseId,
    required this.title,
    this.description = '',
    this.phases = const [],
  });

  final int id;
  final int courseId;
  final String title;
  final String description;
  final List<ProjectPhase> phases;

  /// Share of finished phases, 0..1.
  double get progress => phases.isEmpty
      ? 0
      : phases.where((p) => p.isCompleted).length / phases.length;

  Project withPhases(List<ProjectPhase> phases) => Project(
    id: id,
    courseId: courseId,
    title: title,
    description: description,
    phases: phases,
  );
}

enum ExamType { midterm, finalExam, quiz }

class Exam {
  const Exam({
    required this.id,
    required this.courseId,
    required this.type,
    required this.date,
    required this.classroom,
    this.title = '',
    this.topics = '',
    this.prepPercent = 0,
  });

  final int id;
  final int courseId;
  final ExamType type;
  final DateTime date;
  final String classroom;
  final String title;
  final String topics;

  /// Study progress, 0..100.
  final int prepPercent;

  Exam withPrep(int percent) => Exam(
    id: id,
    courseId: courseId,
    type: type,
    date: date,
    classroom: classroom,
    title: title,
    topics: topics,
    prepPercent: percent,
  );
}

enum EventCategory {
  academic,
  workshop,
  seminar,
  cultural,
  sports,
  personal,
  other,
}

class CampusEvent {
  const CampusEvent({
    required this.id,
    required this.title,
    required this.date,
    required this.location,
    this.category = EventCategory.other,
    this.description = '',
    this.hasReminder = false,
    this.posterPath = '',
  });

  /// Poster picture on the device, empty when none was chosen.
  final String posterPath;

  final int id;
  final String title;
  final DateTime date;
  final String location;
  final EventCategory category;
  final String description;

  /// Schedules a device notification (see core/notifications).
  final bool hasReminder;
}

class Semester {
  const Semester({
    required this.year,
    required this.term,
    this.gpa,
    this.credits = 0,
    this.courseTitles = const [],
  });

  /// Filled in when the semester is archived.
  final double? gpa;
  final int credits;
  final List<String> courseTitles;

  /// Jalali academic year, e.g. 1405.
  final int year;

  /// 1 = first (fall), 2 = second (spring).
  final int term;
}

class Student {
  const Student({
    required this.name,
    required this.major,
    required this.number,
    required this.gpa,
    this.faculty = '',
    this.photoPath = '',
  });

  /// Profile picture on the device, empty when none was chosen.
  final String photoPath;

  final String faculty;

  final String name;
  final String major;
  final String number;
  final double gpa;
}
