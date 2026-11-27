import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  /// 0 = this week, -1 = last week, ...
  int _weekOffset = 0;

  DateTime get _start =>
      AppState.weekStart.add(Duration(days: 7 * _weekOffset));

  String get _weekLabel {
    final start = _start;
    final end = start.add(const Duration(days: 6));
    final range = start.month == end.month
        ? '${start.day} to ${end.day} ${monthShort(end)}'
        : '${start.day} ${monthShort(start)} to ${end.day} ${monthShort(end)}';
    if (_weekOffset == 0) return 'This week · $range';
    if (_weekOffset == -1) return 'Last week · $range';
    return range;
  }

  Future<void> _pickWeek() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start,
      firstDate: DateTime(2026, 1, 1),
      lastDate: AppState.today,
      helpText: 'Jump to week',
    );
    if (picked == null) return;
    final monday = picked.subtract(Duration(days: picked.weekday - 1));
    final diff = DateTime(monday.year, monday.month, monday.day)
        .difference(AppState.weekStart)
        .inDays;
    setState(() => _weekOffset = (diff / 7).round().clamp(-520, 0).toInt());
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final stats = state.statsForWeek(_weekOffset);
    final prev = state.statsForWeek(_weekOffset - 1);
    final goalShare = stats.minutes / AppState.weeklyGoalMinutes;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          PageHeader(
            title: 'Progress',
            icon: Icons.calendar_today_outlined,
            onTap: _pickWeek,
          ),
          const SizedBox(height: 18),
          AppCard(
            radius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
            child: Row(
              children: [
                IconButton(
                  icon: Icon(Icons.chevron_left_rounded, color: p.text),
                  onPressed: () => setState(() => _weekOffset--),
                ),
                Expanded(
                  child: Text(
                    _weekLabel,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w600,
                      color: p.text,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.chevron_right_rounded,
                    color: _weekOffset < 0 ? p.text : p.outline,
                  ),
                  onPressed: _weekOffset < 0
                      ? () => setState(() => _weekOffset++)
                      : null,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.schedule_rounded,
                  tint: p.blueTint,
                  color: p.blueText,
                  value: formatMinutes(stats.minutes),
                  label: 'Studied',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: Icons.check_box_outlined,
                  tint: p.greenTint,
                  color: p.greenText,
                  value: '${stats.tasksDone}',
                  label: 'Tasks done',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _StatCard(
                  icon: Icons.local_fire_department_outlined,
                  tint: p.amberTint,
                  color: p.amberText,
                  value: '${stats.streak} days',
                  label: 'Streak',
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        _weekOffset == 0 ? 'This week' : 'That week',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                    ),
                    Text(
                      '${(goalShare * 100).round()}%',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        color: p.blueText,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  '${formatMinutes(stats.minutes)} of '
                  '${formatMinutes(AppState.weeklyGoalMinutes)} goal',
                  style: TextStyle(fontSize: 13.5, color: p.textMuted),
                ),
                const SizedBox(height: 14),
                ProgressLine(value: goalShare, color: AppColors.blue),
                if (prev.minutes > 0) ...[
                  const SizedBox(height: 14),
                  _ChangeChip(current: stats.minutes, previous: prev.minutes),
                ],
              ],
            ),
          ),
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Courses',
            actionLabel: 'Manage',
            onAction: () => showSnack(context, 'Tap a course to see its tasks'),
          ),
          const SizedBox(height: 14),
          for (final course in state.courses)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _CourseCard(
                course: course,
                onTap: () => _showCourseTasks(course),
              ),
            ),
        ],
      ),
    );
  }

  void _showCourseTasks(Course course) {
    showAppSheet<void>(context, (sheetContext) {
      final state = AppScope.of(sheetContext);
      final p = sheetContext.palette;
      final tasks = state.tasks.where((t) => t.course == course.code).toList();
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(title: '${course.code} · ${course.name}'),
            if (tasks.isEmpty)
              Text('No tasks for this course', style: TextStyle(color: p.textMuted)),
            for (final t in tasks)
              InkWell(
                onTap: () => state.toggle(t),
                borderRadius: BorderRadius.circular(12),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Row(
                    children: [
                      RoundCheckBox(checked: t.done),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          t.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            color: t.done ? p.textMuted : p.text,
                            decoration: t.done
                                ? TextDecoration.lineThrough
                                : TextDecoration.none,
                          ),
                        ),
                      ),
                      Text(
                        relativeDay(t.day),
                        style: TextStyle(fontSize: 13, color: p.textMuted),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      );
    });
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.tint,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color tint;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconBox(icon: icon, background: tint, foreground: color, size: 36),
          const SizedBox(height: 14),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              value,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: p.text,
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(label, style: TextStyle(fontSize: 12.5, color: p.textMuted)),
        ],
      ),
    );
  }
}

class _ChangeChip extends StatelessWidget {
  const _ChangeChip({required this.current, required this.previous});

  final int current;
  final int previous;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final pct = ((current - previous) / previous * 100).round();
    final up = pct >= 0;
    final bg = up ? p.greenTint : p.redTint;
    final fg = up ? p.greenText : p.redText;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            up ? Icons.trending_up_rounded : Icons.trending_down_rounded,
            size: 14,
            color: fg,
          ),
          const SizedBox(width: 4),
          Text(
            '${up ? '+' : ''}$pct% vs last week',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
          ),
        ],
      ),
    );
  }
}

class _CourseCard extends StatelessWidget {
  const _CourseCard({required this.course, this.onTap});

  final Course course;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (tint, text, bar) = toneColors(context, course.tone);
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: tint,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              course.number,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w800,
                color: text,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${course.code} · ${course.name}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                    ),
                    Text(
                      '${(course.progress * 100).round()}%',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: text,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  'Next: ${course.next}',
                  style: TextStyle(fontSize: 13, color: p.textMuted),
                ),
                const SizedBox(height: 10),
                ProgressLine(value: course.progress, color: bar, height: 6),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
