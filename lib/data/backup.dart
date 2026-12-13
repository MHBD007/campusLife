import 'dart:convert';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'persisted.dart';
import 'providers.dart';
import 'serialization.dart';

/// Writes all user data to a JSON file and returns it.
Future<File> writeBackup(WidgetRef ref) async {
  final semesters = ref.read(semestersProvider);
  final data = {
    'student': studentToJson(ref.read(studentProvider)),
    'semesters': {
      'active': semesterToJson(semesters.active),
      'past': semesters.past.map(semesterToJson).toList(),
    },
    'courses': ref.read(coursesProvider).map(courseToJson).toList(),
    'sessions': ref.read(sessionsProvider).map(sessionToJson).toList(),
    'assignments': ref.read(assignmentsProvider).map(assignmentToJson).toList(),
    'exams': ref.read(examsProvider).map(examToJson).toList(),
    'projects': ref.read(projectsProvider).map(projectToJson).toList(),
    'events': ref.read(eventsProvider).map(eventToJson).toList(),
  };
  final folder = await getTemporaryDirectory();
  return File(p.join(folder.path, 'campuslife_backup.json'))
      .writeAsString(jsonEncode(data));
}

/// Replaces the saved data with [text]. Throws, and changes nothing, when the
/// text is not a complete backup.
Future<void> restoreBackup(WidgetRef ref, String text) async {
  final data = jsonDecode(text) as Json;

  // Read everything first so that a broken file is rejected as a whole.
  studentFromJson(data['student'] as Json);
  final semesters = data['semesters'] as Json;
  semesterFromJson(semesters['active'] as Json);
  for (final item in semesters['past'] as List) {
    semesterFromJson(item as Json);
  }
  final readers = <String, Object Function(Json)>{
    'courses': courseFromJson,
    'sessions': sessionFromJson,
    'assignments': assignmentFromJson,
    'exams': examFromJson,
    'projects': projectFromJson,
    'events': eventFromJson,
  };
  for (final MapEntry(:key, value: read) in readers.entries) {
    for (final item in data[key] as List) {
      read(item as Json);
    }
  }

  final storage = ref.read(dataStorageProvider);
  if (storage == null) return;
  for (final key in ['student', 'semesters', ...readers.keys]) {
    await storage.setString(key, jsonEncode(data[key]));
  }
  ref
    ..invalidate(studentProvider)
    ..invalidate(semestersProvider)
    ..invalidate(coursesProvider)
    ..invalidate(sessionsProvider)
    ..invalidate(assignmentsProvider)
    ..invalidate(examsProvider)
    ..invalidate(projectsProvider)
    ..invalidate(eventsProvider);
}
