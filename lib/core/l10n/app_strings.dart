import 'package:flutter/widgets.dart';

/// UI strings in Persian (default) and English.
class AppStrings {
  const AppStrings(this.isFa);

  final bool isFa;

  String _t(String fa, String en) => isFa ? fa : en;

  String get listSeparator => _t('، ', ', ');
  String get allCourses => _t('همه درس‌ها', 'All courses');

  // Quick add and new-user guide
  String get quickAdd => _t('ثبت سریع', 'Quick add');
  String get chooseCourse => _t('انتخاب درس', 'Choose a course');
  String get welcomeTitle => _t('به CampusLife خوش آمدید', 'Welcome');
  String get welcomeBody => _t(
    'برای شروع، اولین درس خود را اضافه کنید. بعد از آن می‌توانید کلاس، تکلیف و آزمون ثبت کنید.',
    'Add your first course, then plan classes, assignments and exams.',
  );

  String get monthView => _t('ماهانه', 'Month');
  String get weekView => _t('هفتگی', 'Week');
  String get weekStartDay => _t('روز شروع هفته', 'First day of week');
  String get saturday => _t('شنبه', 'Saturday');
  String get sunday => _t('یکشنبه', 'Sunday');
  String get monday => _t('دوشنبه', 'Monday');

  String get importQuestion => _t(
    'داده‌های فعلی با محتوای فایل جایگزین شوند؟',
    'Replace the current data with the file?',
  );
  String get importDone => _t('داده‌ها بازیابی شدند', 'Data restored');
  String get importFailed =>
      _t('فایل معتبر نیست', 'This is not a valid backup file');
  String get changePhoto => _t('تغییر عکس', 'Change photo');
  String get choosePoster => _t('انتخاب پوستر', 'Choose poster');

  String get remindersOn => _t('یادآورها فعال باشند', 'Enable reminders');
  String get reminderLead => _t('زمان یادآوری', 'Remind me before');
  String get hourBefore => _t('۱ ساعت', '1 hour');
  String get dayBefore => _t('۱ روز', '1 day');
  String get threeDaysBefore => _t('۳ روز', '3 days');
  String get reminderChannel => _t('یادآور درس‌ها', 'Study reminders');
  String get reminderAssignment => _t('تکلیف', 'Assignment');
  String get reminderPhase => _t('مرحله پروژه', 'Project phase');
  String get reminderEvent => _t('رویداد', 'Event');
  String dueIn(int hours) => switch (hours) {
    1 => _t('۱ ساعت دیگر', 'in 1 hour'),
    24 => _t('۱ روز دیگر', 'in 1 day'),
    72 => _t('۳ روز دیگر', 'in 3 days'),
    _ => _t('$hours ساعت دیگر', 'in $hours hours'),
  };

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

  String get activeSemester => _t('ترم فعال', 'Active semester');
  String get upcomingEvents => _t('رویدادهای پیش‌رو', 'Upcoming events');
  String get allEvents => _t('همه رویدادها', 'All events');
  String get upcomingExams => _t('امتحان‌های پیش‌رو', 'Upcoming exams');
  String semesterName(int year, String digits, int term) => _t(
    'نیم‌سال ${term == 1 ? 'اول' : 'دوم'} $digits',
    '${term == 1 ? 'Fall' : 'Spring'} $year',
  );

  // Courses
  String get coursesTitle => _t('دروس تحصیلی', 'Courses');
  String get searchCourse => _t('جستجوی درس...', 'Search courses...');
  String get all => _t('همه', 'All');
  String get classToday => _t('کلاس امروز', 'Class today');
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

  String get today => _t('امروز', 'Today');

  // Forms
  String get save => _t('ذخیره', 'Save');
  String get confirm => _t('تأیید', 'Confirm');
  String get delete => _t('حذف', 'Delete');
  String get edit => _t('ویرایش', 'Edit');
  String get title => _t('عنوان', 'Title');
  String get description => _t('توضیحات', 'Description');
  String get requiredField => _t('این فیلد لازم است', 'Required');
  String get newAssignment => _t('تکلیف جدید', 'New assignment');
  String get checklistHint =>
      _t('چک‌لیست (هر مورد در یک خط)', 'Checklist (one item per line)');
  String get markDone => _t('تکمیل شد', 'Mark as done');
  String get reopen => _t('بازگشایی', 'Reopen');
  String get newDeadline => _t('مهلت جدید', 'New deadline');
  String get reason => _t('دلیل تمدید', 'Reason');
  String get laterDeadline => _t(
    'مهلت جدید باید بعد از مهلت فعلی باشد',
    'The new deadline must be later than the current one',
  );
  String get history => _t('تاریخچه تمدید', 'Extension history');

  // Exams
  String get newExam => _t('آزمون جدید', 'New exam');
  String get date => _t('تاریخ', 'Date');
  String get midterm => _t('میان‌ترم', 'Midterm');
  String get finalExam => _t('پایان‌ترم', 'Final');
  String get quiz => _t('کوییز', 'Quiz');
  String get location => _t('مکان', 'Location');
  String get topics => _t('مباحث', 'Topics');
  String get prep => _t('میزان آمادگی', 'Preparation');

  // Event form
  String get editEvent => _t('ویرایش رویداد', 'Edit event');
  String get category => _t('دسته‌بندی', 'Category');
  String get reminder => _t('یادآور', 'Reminder');
  String get catAcademic => _t('علمی', 'Academic');
  String get catWorkshop => _t('کارگاه', 'Workshop');
  String get catSeminar => _t('سمینار', 'Seminar');
  String get catCultural => _t('فرهنگی', 'Cultural');
  String get catSports => _t('ورزشی', 'Sports');
  String get catPersonal => _t('شخصی', 'Personal');
  String get catOther => _t('سایر', 'Other');

  // Course and class forms
  String get newCourse => _t('درس جدید', 'New course');
  String get editCourse => _t('ویرایش درس', 'Edit course');
  String get courseCode => _t('کد درس', 'Course code');
  String get instructor => _t('استاد', 'Instructor');
  String get color => _t('رنگ', 'Color');
  String get deleteCourseQuestion => _t(
    'درس و همه کلاس‌ها، تکالیف و آزمون‌های آن حذف شوند؟',
    'Delete the course with its classes, assignments and exams?',
  );
  String get cancel => _t('انصراف', 'Cancel');
  String get newClass => _t('کلاس جدید', 'New class');
  String get editClass => _t('ویرایش کلاس', 'Edit class');
  String get startTime => _t('شروع', 'Start');
  String get endTime => _t('پایان', 'End');
  String get endAfterStart =>
      _t('پایان باید بعد از شروع باشد', 'End must be after start');

  // Projects
  String get newProject => _t('پروژه جدید', 'New project');
  String get newPhase => _t('فاز جدید', 'New phase');
  String get newTask => _t('وظیفه جدید', 'New task');
  String get progress => _t('پیشرفت', 'Progress');

  // Semesters
  String get academicYear => _t('سال تحصیلی', 'Academic year');
  String get firstTerm => _t('نیم‌سال اول', 'Fall');
  String get secondTerm => _t('نیم‌سال دوم', 'Spring');
  String get termGpa => _t('معدل ترم پایان‌یافته', 'GPA of the finished term');
  String get keepUnfinished => _t(
    'انتقال درس‌های دارای کار ناتمام',
    'Keep courses with unfinished work',
  );
  String get archiveWarning => _t(
    'ترم جاری آرشیو می‌شود و سایر درس‌ها از ترم فعال حذف می‌شوند.',
    'The current term is archived; other courses leave the active term.',
  );
  String get invalidNumber => _t('عدد معتبر وارد کنید', 'Enter a valid number');

  // Profile
  String get editProfile => _t('ویرایش پروفایل', 'Edit profile');
  String get fullName => _t('نام و نام خانوادگی', 'Full name');
  String get major => _t('رشته', 'Major');
  String get faculty => _t('دانشکده', 'Faculty');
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
