import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:study_planner/data/app_state.dart';

void main() {
  test('Due soon shows the top task for today and tomorrow', () {
    final state = AppState();
    final titles = state.dueSoon.map((t) => t.title).toList();
    expect(titles, [
      'Lab 6: Navigation and routing',
      'ER diagram for library system',
    ]);
  });

  test('Ticking a task updates the weekly count', () {
    final state = AppState();
    expect(state.tasksDoneThisWeek, 14);
    state.toggle(state.tasks.first);
    expect(state.tasksDoneThisWeek, 15);
  });

  test('Time and duration formatting', () {
    expect(formatMinutes(135), '2h 15m');
    expect(formatMinutes(720), '12h');
    expect(formatTime(const TimeOfDay(hour: 23, minute: 59)), '11:59 PM');
  });
}
