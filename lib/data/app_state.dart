import 'package:flutter/material.dart';

enum Priority { high, medium, low }

extension PriorityLabel on Priority {
  String get label => switch (this) {
        Priority.high => 'High',
        Priority.medium => 'Medium',
        Priority.low => 'Low',
      };
}

enum CourseTone { blue, amber, green }

class Course {
  const Course({
    required this.code,
    required this.name,
    required this.next,
    required this.progress,
    required this.tone,
  });

  final String code;
  final String name;
  final String next;
  final double progress;
  final CourseTone tone;

  /// "CSE 464" -> "464"
  String get number => code.split(' ').last;
}

class ClassSession {
  const ClassSession({
    required this.time,
    required this.course,
    required this.room,
    required this.tone,
  });

  final String time;
  final String course;
  final String room;
  final CourseTone tone;
}

class StudyTask {
  StudyTask({
    required this.id,
    required this.title,
    required this.course,
    required this.day,
    required this.priority,
    this.time,
    this.done = false,
  });

  final int id;
  final String title;
  final String course;
  final DateTime day;
  final TimeOfDay? time;
  final Priority priority;
  bool done;
}

class WeekStats {
  const WeekStats(this.minutes, this.tasksDone, this.streak);
  final int minutes;
  final int tasksDone;
  final int streak;
}

/// All app data lives here so every page stays in sync.
class AppState extends ChangeNotifier {
  /// The design is set on Friday 13 November 2026.
  static final DateTime today = DateTime(2026, 11, 13);
  static DateTime get tomorrow => today.add(const Duration(days: 1));
  static DateTime get weekStart =>
      today.subtract(Duration(days: today.weekday - 1));

  static const int weeklyGoalMinutes = 12 * 60;

  final List<Course> courses = const [
    Course(
      code: 'CSE 464',
      name: 'Mobile Dev',
      next: 'Lab 6, today',
      progress: 0.72,
      tone: CourseTone.blue,
    ),
    Course(
      code: 'CSE 303',
      name: 'Databases',
      next: 'ER diagram, Sat',
      progress: 0.58,
      tone: CourseTone.amber,
    ),
    Course(
      code: 'MAT 212',
      name: 'Linear Algebra',
      next: 'Problem set 4, Mon',
      progress: 0.84,
      tone: CourseTone.green,
    ),
  ];

  final List<ClassSession> todayClasses = const [
    ClassSession(
      time: '10:00 AM',
      course: 'CSE 464',
      room: 'Room 7012',
      tone: CourseTone.blue,
    ),
    ClassSession(
      time: '1:30 PM',
      course: 'MAT 212',
      room: 'Room 3021',
      tone: CourseTone.green,
    ),
  ];

  final List<StudyTask> tasks = [
    StudyTask(
      id: 1,
      title: 'Lab 6: Navigation and routing',
      course: 'CSE 464',
      day: today,
      time: const TimeOfDay(hour: 23, minute: 59),
      priority: Priority.high,
    ),
    StudyTask(
      id: 2,
      title: 'Read chapter 7: Normalization',
      course: 'CSE 303',
      day: today,
      time: const TimeOfDay(hour: 18, minute: 0),
      priority: Priority.medium,
    ),
    StudyTask(
      id: 3,
      title: 'Submit quiz 3 reflection',
      course: 'MAT 212',
      day: today,
      time: const TimeOfDay(hour: 14, minute: 0),
      priority: Priority.low,
      done: true,
    ),
    StudyTask(
      id: 4,
      title: 'ER diagram for library system',
      course: 'CSE 303',
      day: tomorrow,
      time: const TimeOfDay(hour: 17, minute: 0),
      priority: Priority.medium,
    ),
    StudyTask(
      id: 5,
      title: 'Watch lecture 9',
      course: 'CSE 464',
      day: tomorrow,
      priority: Priority.low,
    ),
  ];

  int _nextId = 6;

  int studiedTodayMinutes = 135;
  final int dailyGoalMinutes = 180;
  int weekMinutes = 561;
  final int streakDays = 6;

  bool notifications = true;
  bool darkMode = false;
  TimeOfDay studyReminder = const TimeOfDay(hour: 20, minute: 0);

  /// Tasks finished earlier this week that are no longer in the list.
  static const int _earlierDoneThisWeek = 13;

  int get tasksDoneThisWeek =>
      _earlierDoneThisWeek + tasks.where((t) => t.done).length;

  List<StudyTask> tasksOn(DateTime day) =>
      tasks.where((t) => isSameDay(t.day, day)).toList();

  /// The most important unfinished task for each of the next two days.
  List<StudyTask> get dueSoon {
    final pending = tasks.where((t) => !t.done).toList();
    final days = pending.map((t) => t.day).toSet().toList()..sort();
    final result = <StudyTask>[];
    for (final d in days) {
      final ofDay = pending.where((t) => isSameDay(t.day, d)).toList()
        ..sort((a, b) => a.priority.index.compareTo(b.priority.index));
      result.add(ofDay.first);
      if (result.length == 2) break;
    }
    return result;
  }

  WeekStats statsForWeek(int offset) {
    switch (offset) {
      case 0:
        return WeekStats(weekMinutes, tasksDoneThisWeek, streakDays);
      case -1:
        return const WeekStats(476, 11, 4);
      case -2:
        return const WeekStats(512, 12, 5);
      case -3:
        return const WeekStats(390, 9, 3);
      default:
        return const WeekStats(0, 0, 0);
    }
  }

  void toggle(StudyTask task) {
    task.done = !task.done;
    notifyListeners();
  }

  void addTask({
    required String title,
    required String course,
    required DateTime day,
    required Priority priority,
    TimeOfDay? time,
  }) {
    tasks.add(StudyTask(
      id: _nextId++,
      title: title,
      course: course,
      day: day,
      time: time,
      priority: priority,
    ));
    notifyListeners();
  }

  int removeTask(StudyTask task) {
    final index = tasks.indexOf(task);
    tasks.removeAt(index);
    notifyListeners();
    return index;
  }

  void restoreTask(StudyTask task, int index) {
    tasks.insert(index.clamp(0, tasks.length).toInt(), task);
    notifyListeners();
  }

  void logStudy(int minutes) {
    studiedTodayMinutes += minutes;
    weekMinutes += minutes;
    notifyListeners();
  }

  void setNotifications(bool value) {
    notifications = value;
    notifyListeners();
  }

  void setDarkMode(bool value) {
    darkMode = value;
    notifyListeners();
  }

  void setStudyReminder(TimeOfDay value) {
    studyReminder = value;
    notifyListeners();
  }
}

/// Makes [AppState] available to every widget below it.
class AppScope extends InheritedNotifier<AppState> {
  const AppScope({super.key, required super.notifier, required super.child});

  static AppState of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.notifier!;
}

// ---------- Formatting helpers ----------

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

String weekdayShort(DateTime d) => _weekdays[d.weekday - 1];

String monthShort(DateTime d) => _months[d.month - 1];

/// "Fri, 13 Nov"
String shortDate(DateTime d) => '${weekdayShort(d)}, ${d.day} ${monthShort(d)}';

/// "Today", "Tomorrow" or "Mon"
String relativeDay(DateTime d) {
  if (isSameDay(d, AppState.today)) return 'Today';
  if (isSameDay(d, AppState.tomorrow)) return 'Tomorrow';
  return weekdayShort(d);
}

/// "11:59 PM"
String formatTime(TimeOfDay t) {
  final hour = t.hourOfPeriod == 0 ? 12 : t.hourOfPeriod;
  final minute = t.minute.toString().padLeft(2, '0');
  return '$hour:$minute ${t.period == DayPeriod.am ? 'AM' : 'PM'}';
}

/// 135 -> "2h 15m", 180 -> "3h"
String formatMinutes(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  if (h == 0) return '${m}m';
  if (m == 0) return '${h}h';
  return '${h}h ${m}m';
}

/// "CSE 464 · Today, 11:59 PM"
String dueLabel(StudyTask t) {
  final time = t.time == null ? '' : ', ${formatTime(t.time!)}';
  return '${t.course} · ${relativeDay(t.day)}$time';
}
