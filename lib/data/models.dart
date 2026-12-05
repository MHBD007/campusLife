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
    required this.courseId,
    required this.day,
    required this.start,
    required this.end,
    required this.classroom,
  });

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

class Assignment {
  const Assignment({
    required this.id,
    required this.courseId,
    required this.title,
    required this.originalDeadline,
    this.extendedDeadline,
    this.isCompleted = false,
    this.checklist = const [],
  });

  final int id;
  final int courseId;
  final String title;
  final DateTime originalDeadline;
  final DateTime? extendedDeadline;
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

  Assignment copyWith({List<ChecklistItem>? checklist}) => Assignment(
    id: id,
    courseId: courseId,
    title: title,
    originalDeadline: originalDeadline,
    extendedDeadline: extendedDeadline,
    isCompleted: isCompleted,
    checklist: checklist ?? this.checklist,
  );
}

enum ExamType { midterm, finalExam, quiz }

class Exam {
  const Exam({
    required this.courseId,
    required this.type,
    required this.date,
    required this.classroom,
  });

  final int courseId;
  final ExamType type;
  final DateTime date;
  final String classroom;
}

class CampusEvent {
  const CampusEvent({
    required this.title,
    required this.date,
    required this.location,
  });

  final String title;
  final DateTime date;
  final String location;
}

class Student {
  const Student({
    required this.name,
    required this.major,
    required this.number,
    required this.gpa,
  });

  final String name;
  final String major;
  final String number;
  final double gpa;
}
