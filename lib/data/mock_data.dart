import 'package:flutter/painting.dart';

import 'models.dart';

/// Sample data taken from the design screens. Dates are relative to today so
/// the app always has upcoming items.
abstract final class MockData {
  static DateTime _inDays(int days, [int hour = 23, int minute = 59]) {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + days, hour, minute);
  }

  static const student = Student(
    name: 'حسین احمدی',
    major: 'مهندسی کامپیوتر',
    number: '403106573',
    faculty: 'دانشکده مهندسی کامپیوتر',
    gpa: 18.45,
  );

  static const activeSemester = Semester(year: 1405, term: 1);

  /// Newest first.
  static const pastSemesters = [
    Semester(year: 1404, term: 2, gpa: 18.20, credits: 20),
    Semester(year: 1404, term: 1, gpa: 17.90, credits: 17),
  ];

  static const courses = [
    Course(
      id: 1,
      title: 'ساختمان داده‌ها',
      code: 'CE204',
      instructor: 'دکتر محمدی',
      credits: 3,
      color: Color(0xFF2563EB),
    ),
    Course(
      id: 2,
      title: 'سیستم‌های عامل',
      code: 'CE424',
      instructor: 'دکتر حسینی',
      credits: 3,
      color: Color(0xFF0D9488),
    ),
    Course(
      id: 3,
      title: 'پایگاه داده‌ها',
      code: 'CE384',
      instructor: 'دکتر کریمی',
      credits: 3,
      color: Color(0xFF7C3AED),
    ),
    Course(
      id: 4,
      title: 'شبکه‌های کامپیوتری',
      code: 'CE443',
      instructor: 'مهندس اکبری',
      credits: 3,
      color: Color(0xFFD97706),
    ),
  ];

  static const sessions = [
    ClassSession(
      id: 1,
      courseId: 1,
      day: 0,
      start: '08:00',
      end: '10:00',
      classroom: 'کلاس ۱۰۲',
    ),
    ClassSession(
      id: 2,
      courseId: 1,
      day: 2,
      start: '08:00',
      end: '10:00',
      classroom: 'کلاس ۱۰۲',
    ),
    ClassSession(
      id: 3,
      courseId: 2,
      day: 2,
      start: '13:30',
      end: '15:30',
      classroom: 'کلاس ۲۰۴',
    ),
    ClassSession(
      id: 4,
      courseId: 2,
      day: 4,
      start: '13:30',
      end: '15:30',
      classroom: 'کلاس ۲۰۴',
    ),
    ClassSession(
      id: 5,
      courseId: 3,
      day: 1,
      start: '10:00',
      end: '12:00',
      classroom: 'کلاس ۳۰۱',
    ),
    ClassSession(
      id: 6,
      courseId: 3,
      day: 3,
      start: '10:00',
      end: '12:00',
      classroom: 'کلاس ۳۰۱',
    ),
    ClassSession(
      id: 7,
      courseId: 4,
      day: 3,
      start: '14:00',
      end: '16:00',
      classroom: 'کلاس ۱۰۵',
    ),
  ];

  static List<Assignment> assignments() => [
    Assignment(
      id: 1,
      courseId: 1,
      title: 'تمرین ۳: درخت جستجو و AVL',
      originalDeadline: _inDays(3),
      extendedDeadline: _inDays(6),
      checklist: const [
        ChecklistItem('سوال ۱: درج و حذف در BST', isDone: true),
        ChecklistItem('سوال ۲: پیمایش درخت', isDone: true),
        ChecklistItem('سوال ۳: چرخش‌های AVL'),
      ],
    ),
    Assignment(
      id: 2,
      courseId: 2,
      title: 'تمرین ۲: زمان‌بندی پردازه‌ها',
      originalDeadline: _inDays(9),
      checklist: const [ChecklistItem('شبیه‌سازی Round Robin')],
    ),
  ];

  static List<Project> projects() => [
    Project(
      id: 1,
      courseId: 3,
      title: 'سامانه مدیریت کتابخانه',
      description: 'طراحی و پیاده‌سازی پایگاه داده',
      phases: [
        ProjectPhase(
          id: 1,
          title: 'فاز ۱: مدل‌سازی ER',
          deadline: _inDays(-2),
          isCompleted: true,
          tasks: const [ChecklistItem('نمودار ER', isDone: true)],
        ),
        ProjectPhase(
          id: 2,
          title: 'فاز ۲: جدول‌ها و کوئری‌ها',
          deadline: _inDays(12),
          tasks: const [
            ChecklistItem('ساخت جدول‌ها'),
            ChecklistItem('کوئری‌های گزارش'),
          ],
        ),
      ],
    ),
  ];

  static List<Exam> exams() => [
    Exam(
      id: 1,
      title: 'امتحان میان‌ترم',
      topics: 'پردازه‌ها، زمان‌بندی، همگام‌سازی',
      prepPercent: 40,
      courseId: 2,
      type: ExamType.midterm,
      date: _inDays(5, 9, 0),
      classroom: 'تالار ۲',
    ),
  ];

  static List<CampusEvent> events() => [
    CampusEvent(
      id: 1,
      category: EventCategory.workshop,
      title: 'کارگاه آشنایی با Git',
      date: _inDays(0, 16, 0),
      location: 'سالن جابر',
    ),
    CampusEvent(
      id: 2,
      category: EventCategory.seminar,
      title: 'سمینار هوش مصنوعی',
      date: _inDays(4, 11, 0),
      location: 'آمفی‌تئاتر مرکزی',
    ),
  ];
}
