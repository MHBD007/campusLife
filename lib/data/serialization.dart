import 'package:flutter/painting.dart';

import 'models.dart';

/// JSON mapping of the models. Dates are stored as epoch milliseconds, like
/// in DATABASE_SCHEMA.md.
typedef Json = Map<String, dynamic>;

int _ms(DateTime date) => date.millisecondsSinceEpoch;
DateTime _date(Object ms) => DateTime.fromMillisecondsSinceEpoch(ms as int);
List<T> _list<T>(Object? raw, T Function(Json) read) => [
  for (final item in raw as List) read(item as Json),
];

Json courseToJson(Course c) => {
  'id': c.id,
  'title': c.title,
  'code': c.code,
  'instructor': c.instructor,
  'credits': c.credits,
  'color': c.color.toARGB32(),
};

Course courseFromJson(Json j) => Course(
  id: j['id'],
  title: j['title'],
  code: j['code'],
  instructor: j['instructor'],
  credits: j['credits'],
  color: Color(j['color'] as int),
);

Json sessionToJson(ClassSession s) => {
  'id': s.id,
  'courseId': s.courseId,
  'day': s.day,
  'start': s.start,
  'end': s.end,
  'classroom': s.classroom,
};

ClassSession sessionFromJson(Json j) => ClassSession(
  id: j['id'],
  courseId: j['courseId'],
  day: j['day'],
  start: j['start'],
  end: j['end'],
  classroom: j['classroom'],
);

Json _itemToJson(ChecklistItem i) => {'title': i.title, 'done': i.isDone};

ChecklistItem _itemFromJson(Json j) =>
    ChecklistItem(j['title'], isDone: j['done']);

Json assignmentToJson(Assignment a) => {
  'id': a.id,
  'courseId': a.courseId,
  'title': a.title,
  'description': a.description,
  'originalDeadline': _ms(a.originalDeadline),
  if (a.extendedDeadline != null) 'extendedDeadline': _ms(a.extendedDeadline!),
  'extensions': [
    for (final e in a.extensions)
      {'deadline': _ms(e.deadline), 'reason': e.reason},
  ],
  'isCompleted': a.isCompleted,
  'checklist': a.checklist.map(_itemToJson).toList(),
};

Assignment assignmentFromJson(Json j) => Assignment(
  id: j['id'],
  courseId: j['courseId'],
  title: j['title'],
  description: j['description'],
  originalDeadline: _date(j['originalDeadline']),
  extendedDeadline: j['extendedDeadline'] == null
      ? null
      : _date(j['extendedDeadline']),
  extensions: _list(
    j['extensions'],
    (e) =>
        DeadlineExtension(deadline: _date(e['deadline']), reason: e['reason']),
  ),
  isCompleted: j['isCompleted'],
  checklist: _list(j['checklist'], _itemFromJson),
);

Json examToJson(Exam e) => {
  'id': e.id,
  'courseId': e.courseId,
  'type': e.type.name,
  'date': _ms(e.date),
  'classroom': e.classroom,
  'title': e.title,
  'topics': e.topics,
  'prepPercent': e.prepPercent,
};

Exam examFromJson(Json j) => Exam(
  id: j['id'],
  courseId: j['courseId'],
  type: ExamType.values.byName(j['type']),
  date: _date(j['date']),
  classroom: j['classroom'],
  title: j['title'],
  topics: j['topics'],
  prepPercent: j['prepPercent'],
);

Json eventToJson(CampusEvent e) => {
  'id': e.id,
  'title': e.title,
  'date': _ms(e.date),
  'location': e.location,
  'category': e.category.name,
  'description': e.description,
  'hasReminder': e.hasReminder,
  'posterPath': e.posterPath,
};

CampusEvent eventFromJson(Json j) => CampusEvent(
  id: j['id'],
  title: j['title'],
  date: _date(j['date']),
  location: j['location'],
  category: EventCategory.values.byName(j['category']),
  description: j['description'],
  hasReminder: j['hasReminder'],
  posterPath: j['posterPath'] ?? '',
);

Json projectToJson(Project p) => {
  'id': p.id,
  'courseId': p.courseId,
  'title': p.title,
  'description': p.description,
  'phases': [
    for (final x in p.phases)
      {
        'id': x.id,
        'title': x.title,
        'deadline': _ms(x.deadline),
        'isCompleted': x.isCompleted,
        'tasks': x.tasks.map(_itemToJson).toList(),
      },
  ],
};

Project projectFromJson(Json j) => Project(
  id: j['id'],
  courseId: j['courseId'],
  title: j['title'],
  description: j['description'],
  phases: _list(
    j['phases'],
    (x) => ProjectPhase(
      id: x['id'],
      title: x['title'],
      deadline: _date(x['deadline']),
      isCompleted: x['isCompleted'],
      tasks: _list(x['tasks'], _itemFromJson),
    ),
  ),
);

Json studentToJson(Student s) => {
  'name': s.name,
  'major': s.major,
  'faculty': s.faculty,
  'number': s.number,
  'gpa': s.gpa,
  'photoPath': s.photoPath,
};

Student studentFromJson(Json j) => Student(
  name: j['name'],
  major: j['major'],
  faculty: j['faculty'],
  number: j['number'],
  gpa: (j['gpa'] as num).toDouble(),
  photoPath: j['photoPath'] ?? '',
);

Json semesterToJson(Semester s) => {
  'year': s.year,
  'term': s.term,
  'gpa': s.gpa,
  'credits': s.credits,
  'courseTitles': s.courseTitles,
};

Semester semesterFromJson(Json j) => Semester(
  year: j['year'],
  term: j['term'],
  gpa: (j['gpa'] as num?)?.toDouble(),
  credits: j['credits'],
  courseTitles: List<String>.from(j['courseTitles'] as List),
);
