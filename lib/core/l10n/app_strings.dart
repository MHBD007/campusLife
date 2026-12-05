import 'package:flutter/widgets.dart';

/// UI strings in Persian (default) and English.
class AppStrings {
  const AppStrings(this.isFa);

  final bool isFa;

  String _t(String fa, String en) => isFa ? fa : en;

  // Navigation
  String get home => _t('خانه', 'Home');
  String get timetable => _t('برنامه', 'Timetable');
  String get courses => _t('دروس', 'Courses');
  String get calendar => _t('تقویم', 'Calendar');
  String get profile => _t('پروفایل', 'Profile');

  // Home
  String get hello => _t('سلام', 'Hello');
  String get gpa => _t('معدل کل', 'GPA');
  String get currentUnits => _t('واحدهای جاری', 'Credits');
  String get activeAssignments => _t('تمرین‌های فعال', 'Active tasks');
  String get todayClasses => _t('کلاس‌های امروز', "Today's classes");
  String get seeSchedule => _t('مشاهده برنامه', 'See schedule');
  String get deadlines => _t('مهلت‌ها و تکالیف', 'Deadlines');
  String get allAssignments => _t('همه تکالیف', 'All');
  String get noClasses => _t('امروز کلاسی ندارید', 'No classes today');

  // Courses
  String get coursesTitle => _t('دروس تحصیلی', 'Courses');
  String get searchCourse => _t('جستجوی درس...', 'Search courses...');
  String get all => _t('همه', 'All');
  String get hasProject => _t('دارای پروژه', 'Has project');
  String get unit => _t('واحد', 'credits');
  String get course => _t('درس', 'courses');
  String get overview => _t('نمای کلی', 'Overview');
  String get assignments => _t('تمرین‌ها', 'Assignments');
  String get projects => _t('پروژه‌ها', 'Projects');
  String get exams => _t('آزمون‌ها', 'Exams');
  String get extendDeadline => _t('تمدید مهلت', 'Extend deadline');
  String get checklist => _t('چک‌لیست', 'Checklist');
  String get deadline => _t('مهلت', 'Due');
  String get extendedTo => _t('تمدید تا', 'Extended to');
  String get empty => _t('هنوز موردی ثبت نشده', 'Nothing here yet');

  // Assignment status
  String get notStarted => _t('شروع نشده', 'Not started');
  String get inProgress => _t('در حال انجام', 'In progress');
  String get completed => _t('تکمیل شده', 'Completed');
  String get overdue => _t('دیرکرد', 'Overdue');
  String get extended => _t('تمدید شده', 'Extended');

  // Timetable / calendar
  String get weeklyPlan => _t('برنامه هفتگی', 'Weekly timetable');
  String get universityCalendar => _t('تقویم دانشگاهی', 'Calendar');
  String get eventsOfDay => _t('رویدادهای روز', 'Events on this day');

  // Profile
  String get studentProfile => _t('پروفایل دانشجو', 'Student profile');
  String get accountSettings => _t('حساب کاربری و تنظیمات', 'Settings');
  String get studentNumber => _t('شماره دانشجویی', 'Student ID');
  String get appearance => _t('پوسته ظاهری', 'Theme');
  String get light => _t('روشن', 'Light');
  String get dark => _t('تاریک', 'Dark');
  String get system => _t('سیستم', 'System');
  String get language => _t('زبان و تقویم', 'Language');
  String get semesters => _t('مدیریت نیم‌سال‌ها', 'Semesters');
  String get dataManagement => _t('مدیریت داده‌ها', 'Data management');
  String get notifications => _t('یادآورها و اعلان‌ها', 'Reminders');
  String get search => _t('جستجوی سراسری', 'Search');

  // Events
  String get events => _t('رویدادها', 'Events');
  String get newEvent => _t('رویداد جدید', 'New event');

  // Secondary screens
  String get currentSemester => _t('ترم جاری', 'Current');
  String get endSemester => _t('اتمام نیم‌سال', 'End semester');
  String get pastSemesters => _t('ترم‌های پیشین', 'Past semesters');
  String get newSemester => _t('ایجاد نیم‌سال جدید', 'New semester');
  String get privacyTitle => _t('حریم خصوصی محلی', 'Local privacy');
  String get privacyBody => _t(
    'تمام داده‌ها روی گوشی شما ذخیره می‌شوند.',
    'All data stays on your device.',
  );
  String get exportJson => _t('دریافت فایل JSON', 'Export JSON');
  String get importJson => _t('انتخاب فایل JSON', 'Import JSON');
  String get comingSoon =>
      _t('این بخش در مرحله بعد کامل می‌شود', 'Coming in a later step');
}

extension AppStringsContext on BuildContext {
  AppStrings get tr =>
      AppStrings(Localizations.localeOf(this).languageCode == 'fa');
}
