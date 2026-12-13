# CampusLife - handoff (session S03, 2026-12-12)

Docs: `C:\Users\ASUS\Desktop\CampusLife Docs\14051-HW2`. Previous notes: vault `Projects\campusLife`.

Check after every section (`--no-pub`, because pub.dev rejects requests here):
`dart format lib` ; `flutter analyze --no-pub` ; `flutter test --no-pub`
If `pub get` is needed: `PUB_HOSTED_URL=https://pub.flutter-io.cn` for that run only.

Rules: no commit/push without the user's approval. Report each finished section to the user.

## Order (small first) and progress
- [x] 1. Home: active semester, course count, upcoming exams/events (`Semester` model, `activeSemesterProvider`). Left: quick add, new-user guide.
- [x] 2. Calendar: today, type filter, event details. Left: weekly view, course filter.
- [x] 3. Courses: all / class today, search by title/code/instructor. Left: "has project" chip.
- [x] 4. Assignments: add, delete, complete/reopen, extend with reason + history
- [x] 5. Exams/quizzes: details, prep slider, add, delete
- [x] 6. Events: add/edit/delete, category, reminder flag (no real notification), poster left

Shared helpers: `core/widgets/forms.dart` (showFormSheet, FormSheet, AppTextField, DateTimeField with Jalali picker). `MonthGrid` moved to `core/widgets`.
- [x] 7. Forms: profile (faculty), timetable sessions, courses (delete cascades). Left: profile photo.
- [x] 8. Projects (phases, tasks, progress; in calendar) and semesters (end/new, archive, keep open courses)
- [x] 9. Persistence: JSON in shared_preferences (data/persisted.dart, data/serialization.dart)
- [ ] 10. Release APK
- [ ] Next: quick add on home, weekly calendar view, English-mode check, fonts + Figcraft matching, real notifications, JSON export/import, profile photo, event poster

## State at 2026-12-12 (end of S03)
- Sections 1-9: `flutter analyze --no-pub` clean, all tests passed. Not checked on a phone. Not committed.
- Release APK blocked: drive C: is full (about 0.1 GB free). The APK in `build\` is the old debug build from 12/05.
- Build needs `$env:FLUTTER_STORAGE_BASE_URL="https://storage.flutter-io.cn"` for that run (Google storage returns 403).
- After freeing space: `flutter build apk --release --no-pub`

## S05 (2026-12-13) - progress, newest state (overrides the lists above)
Order: small first. Report each finished section to the user. No commit/push without approval.
APK release was built on 12/12 (before the S05 changes); not tested on a phone.
- [x] Courses "has project" chip (was already done)
- [x] Calendar course filter
- [x] English-mode separators (no hardcoded "،")
- [x] Home quick add + new-user guide (features/home/quick_add.dart); analyze clean, 8 tests pass
- [x] Weekly calendar view + week start setting (settings_controller, MonthGrid weekOnly); analyze clean, 8 tests pass
- [x] JSON export/import (data/backup.dart); analyze clean, not tried on a phone
- [x] Profile photo, event poster (core/utils/image_store.dart); analyze clean, 8 tests pass, not tried on a phone
- [x] Fonts: BNazanin (Regular/Bold) + Inter (Regular/Bold) in assets/fonts, declared in pubspec.yaml, fontFamilyFallback in app_theme.dart. Not yet seen on a screen/phone.
- [x] Real notifications + settings (S05, 2026-12-13): core/notifications/{reminders,notification_service,reminder_sync}.dart. remindersProvider = open assignments + exams + open project phases + events with the reminder flag, fired (due - lead) with settings remindersOn/reminderHours. ReminderSync wraps the app in main.dart and re-schedules on every data/settings change. Android only, inexact alarms (no exact-alarm permission), POST_NOTIFICATIONS asked once per run. New tests: test/reminders_test.dart. analyze clean, 12 tests pass. NOT tried on a phone (permission prompt, notification actually appearing, after reboot).
- [ ] Figcraft matching (colors, spacing, sizes, icons vs the design) - not started
- [ ] Check fonts on screen, rebuild release APK (FLUTTER_STORAGE_BASE_URL=https://storage.flutter-io.cn, flutter build apk --release --no-pub), test on a phone, then ask the user before commit/push
