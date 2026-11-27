import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/add_task_sheet.dart';
import '../widgets/common.dart';

class TasksScreen extends StatefulWidget {
  const TasksScreen({super.key});

  @override
  State<TasksScreen> createState() => _TasksScreenState();
}

class _TasksScreenState extends State<TasksScreen> {
  final TextEditingController _search = TextEditingController();
  String _query = '';
  DateTime? _dayFilter;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  Future<void> _pickDay() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dayFilter ?? AppState.today,
      firstDate: DateTime(2026, 1, 1),
      lastDate: DateTime(2027, 12, 31),
      helpText: 'Show tasks for',
    );
    if (picked != null) setState(() => _dayFilter = picked);
  }

  String _dayHeading(DateTime d) {
    final date = shortDate(d).toUpperCase();
    if (isSameDay(d, AppState.today)) return 'TODAY · $date';
    if (isSameDay(d, AppState.tomorrow)) return 'TOMORROW · $date';
    return date;
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final q = _query.trim().toLowerCase();

    final visible = state.tasks.where((t) {
      final matchesQuery = q.isEmpty ||
          t.title.toLowerCase().contains(q) ||
          t.course.toLowerCase().contains(q);
      final matchesDay = _dayFilter == null || isSameDay(t.day, _dayFilter!);
      return matchesQuery && matchesDay;
    }).toList();
    final days = visible.map((t) => t.day).toSet().toList()..sort();

    return Scaffold(
      backgroundColor: Colors.transparent,
      floatingActionButton: FloatingActionButton(
        onPressed: () => showAddTaskSheet(context),
        backgroundColor: AppColors.blue,
        foregroundColor: Colors.white,
        elevation: 3,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        child: const Icon(Icons.add_rounded, size: 30),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            PageHeader(
              title: 'Tasks',
              icon: Icons.calendar_today_outlined,
              onTap: _pickDay,
            ),
            const SizedBox(height: 18),
            _searchField(p),
            if (_dayFilter != null) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.filter_alt_outlined, size: 18, color: p.textMuted),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Showing ${shortDate(_dayFilter!)}',
                      style: TextStyle(color: p.textMuted),
                    ),
                  ),
                  GestureDetector(
                    onTap: () => setState(() => _dayFilter = null),
                    child: Text(
                      'Clear',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        color: p.blueText,
                      ),
                    ),
                  ),
                ],
              ),
            ],
            for (final day in days) ...[
              const SizedBox(height: 24),
              _dayHeader(
                p,
                day,
                visible.where((t) => isSameDay(t.day, day)).length,
              ),
              const SizedBox(height: 12),
              for (final task in visible.where((t) => isSameDay(t.day, day)))
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _TaskTile(key: ValueKey(task.id), task: task),
                ),
            ],
            if (visible.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 60),
                child: Center(
                  child: Text(
                    'No tasks found',
                    style: TextStyle(color: p.textMuted, fontSize: 15),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _searchField(AppPalette p) {
    OutlineInputBorder border(Color color, [double width = 1]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: color, width: width),
        );
    return TextField(
      controller: _search,
      onChanged: (v) => setState(() => _query = v),
      style: TextStyle(fontSize: 15, color: p.text),
      decoration: InputDecoration(
        hintText: 'Search tasks, courses...',
        hintStyle: TextStyle(color: p.textMuted, fontSize: 15),
        prefixIcon: Icon(Icons.search_rounded, color: p.textMuted, size: 22),
        suffixIcon: _query.isEmpty
            ? null
            : IconButton(
                icon: Icon(Icons.close_rounded, size: 20, color: p.textMuted),
                onPressed: () {
                  _search.clear();
                  setState(() => _query = '');
                },
              ),
        filled: true,
        fillColor: p.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 16),
        enabledBorder: border(p.border),
        focusedBorder: border(AppColors.blue, 1.5),
      ),
    );
  }

  Widget _dayHeader(AppPalette p, DateTime day, int count) {
    const base = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w700,
      letterSpacing: 0.8,
    );
    return Row(
      children: [
        Expanded(
          child: Text(_dayHeading(day), style: base.copyWith(color: p.textMuted)),
        ),
        Text(
          '$count ${count == 1 ? 'TASK' : 'TASKS'}',
          style: base.copyWith(color: p.blueText),
        ),
      ],
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({super.key, required this.task});

  final StudyTask task;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final timeColor = task.priority == Priority.high && !task.done
        ? p.redText
        : p.textMuted;

    return Dismissible(
      key: ValueKey('dismiss-${task.id}'),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: p.redTint,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(Icons.delete_outline_rounded, color: p.redText),
      ),
      onDismissed: (_) {
        final messenger = ScaffoldMessenger.of(context);
        final index = state.removeTask(task);
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(
            content: Text('Deleted "${task.title}"'),
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () => state.restoreTask(task, index),
            ),
          ));
      },
      child: AppCard(
        onTap: () => state.toggle(task),
        padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
        child: Row(
          children: [
            RoundCheckBox(checked: task.done),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    task.title,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: task.done ? p.textMuted : p.text,
                      decoration: task.done
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                      decorationColor: p.textMuted,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text.rich(
                    TextSpan(
                      style: TextStyle(fontSize: 13, color: p.textMuted),
                      children: [
                        TextSpan(text: task.course),
                        if (task.time != null) ...[
                          const TextSpan(text: ' · '),
                          TextSpan(
                            text: formatTime(task.time!),
                            style: TextStyle(color: timeColor),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            PriorityChip(priority: task.priority),
          ],
        ),
      ),
    );
  }
}
