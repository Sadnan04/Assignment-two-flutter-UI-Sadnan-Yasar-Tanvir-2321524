import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';
import 'common.dart';

Future<void> showAddTaskSheet(BuildContext context) {
  return showAppSheet<void>(context, (_) => const _AddTaskSheet());
}

class _AddTaskSheet extends StatefulWidget {
  const _AddTaskSheet();

  @override
  State<_AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<_AddTaskSheet> {
  final TextEditingController _title = TextEditingController();
  String _course = 'CSE 464';
  DateTime _day = AppState.today;
  TimeOfDay? _time;
  Priority _priority = Priority.medium;
  String? _error;

  @override
  void dispose() {
    _title.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _time ?? const TimeOfDay(hour: 17, minute: 0),
    );
    if (picked != null) setState(() => _time = picked);
  }

  void _save() {
    final title = _title.text.trim();
    if (title.isEmpty) {
      setState(() => _error = 'Give the task a title');
      return;
    }
    AppScope.of(context).addTask(
      title: title,
      course: _course,
      day: _day,
      time: _time,
      priority: _priority,
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 12, 20, 24 + bottomInset),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SheetHeader(title: 'New task'),
          TextField(
            controller: _title,
            autofocus: true,
            textCapitalization: TextCapitalization.sentences,
            style: TextStyle(color: p.text),
            onChanged: (_) {
              if (_error != null) setState(() => _error = null);
            },
            decoration: InputDecoration(
              hintText: 'Task title',
              hintStyle: TextStyle(color: p.textMuted),
              errorText: _error,
              filled: true,
              fillColor: p.background,
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.border),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: AppColors.blue, width: 1.5),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.redText),
              ),
              focusedErrorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: BorderSide(color: p.redText, width: 1.5),
              ),
            ),
          ),
          _label(p, 'Course'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final c in state.courses)
                _Choice(
                  label: c.code,
                  selected: _course == c.code,
                  onTap: () => setState(() => _course = c.code),
                ),
            ],
          ),
          _label(p, 'Due'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Choice(
                label: 'Today',
                selected: isSameDay(_day, AppState.today),
                onTap: () => setState(() => _day = AppState.today),
              ),
              _Choice(
                label: 'Tomorrow',
                selected: isSameDay(_day, AppState.tomorrow),
                onTap: () => setState(() => _day = AppState.tomorrow),
              ),
              _Choice(
                label: _time == null ? 'Add time' : formatTime(_time!),
                icon: Icons.schedule_rounded,
                selected: _time != null,
                onTap: _pickTime,
              ),
            ],
          ),
          _label(p, 'Priority'),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final pr in Priority.values)
                _Choice(
                  label: pr.label,
                  selected: _priority == pr,
                  onTap: () => setState(() => _priority = pr),
                ),
            ],
          ),
          const SizedBox(height: 26),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _save,
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.blue,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
              child: const Text(
                'Add task',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _label(AppPalette p, String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 10),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: p.textMuted,
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? p.blueText : p.text;
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? p.blueTint : p.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: selected ? AppColors.blue : p.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: fg),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
