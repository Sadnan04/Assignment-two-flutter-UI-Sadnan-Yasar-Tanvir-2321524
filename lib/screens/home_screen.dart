import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/student_info.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.onNavigate});

  /// Switches the bottom navigation tab (1 = Tasks).
  final ValueChanged<int> onNavigate;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedDay = AppState.today.weekday - 1;

  String get _greeting {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning,';
    if (hour < 17) return 'Good afternoon,';
    return 'Good evening,';
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;
    final dueSoon = state.dueSoon;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          _header(p),
          const SizedBox(height: 22),
          _weekStrip(p),
          const SizedBox(height: 22),
          _goalCard(state),
          const SizedBox(height: 28),
          SectionHeader(
            title: 'Due soon',
            actionLabel: 'See all',
            onAction: () => widget.onNavigate(1),
          ),
          const SizedBox(height: 14),
          for (final task in dueSoon)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _DueTaskCard(
                task: task,
                onTap: () => widget.onNavigate(1),
              ),
            ),
          if (dueSoon.isEmpty)
            AppCard(
              child: Text(
                'All caught up. Nothing due soon.',
                style: TextStyle(color: p.textMuted),
              ),
            ),
          const SizedBox(height: 16),
          SectionHeader(
            title: "Today's classes",
            actionLabel: 'Timetable',
            onAction: () => _showTimetable(state),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < state.todayClasses.length; i++) ...[
                if (i > 0) const SizedBox(width: 12),
                Expanded(child: _ClassCard(session: state.todayClasses[i])),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _header(AppPalette p) {
    return Row(
      children: [
        const InitialsAvatar(),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _greeting,
                style: TextStyle(fontSize: 13, color: p.textMuted),
              ),
              const SizedBox(height: 2),
              Text(
                StudentInfo.firstName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: p.text,
                ),
              ),
            ],
          ),
        ),
        SquareIconButton(
          icon: Icons.notifications_none_rounded,
          showDot: true,
          onTap: () => showSnack(
            context,
            'Lab 6 for CSE 464 is due tonight at 11:59 PM',
          ),
        ),
      ],
    );
  }

  Widget _weekStrip(AppPalette p) {
    return Row(
      children: List.generate(7, (i) {
        final day = AppState.weekStart.add(Duration(days: i));
        final selected = i == _selectedDay;
        return Expanded(
          child: GestureDetector(
            onTap: () => setState(() => _selectedDay = i),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              margin: const EdgeInsets.symmetric(horizontal: 3),
              padding: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: selected ? AppColors.blue : Colors.transparent,
                borderRadius: BorderRadius.circular(22),
                boxShadow: selected
                    ? const [
                        BoxShadow(
                          color: Color(0x592563EB),
                          blurRadius: 14,
                          offset: Offset(0, 6),
                        ),
                      ]
                    : null,
              ),
              child: Column(
                children: [
                  Text(
                    weekdayShort(day),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: selected ? const Color(0xD9FFFFFF) : p.textMuted,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${day.day}',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: selected ? Colors.white : p.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _goalCard(AppState state) {
    final todayCount = state.tasksOn(AppState.today).length;
    return GestureDetector(
      onTap: () => _logStudy(state),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.gradientStart, AppColors.gradientEnd],
            ),
          ),
          child: Stack(
            children: [
              const Positioned(
                right: -40,
                top: -70,
                child: _Bubble(size: 190, color: Color(0x1FFFFFFF)),
              ),
              const Positioned(
                right: 40,
                bottom: -120,
                child: _Bubble(size: 180, color: Color(0x14FFFFFF)),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 22),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "TODAY'S STUDY GOAL",
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.2,
                        color: Color(0xD9FFFFFF),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: formatMinutes(state.studiedTodayMinutes),
                            style: const TextStyle(
                              fontSize: 32,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5,
                              color: Colors.white,
                            ),
                          ),
                          TextSpan(
                            text: ' of ${formatMinutes(state.dailyGoalMinutes)}',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Color(0xCCFFFFFF),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ProgressLine(
                      value: state.studiedTodayMinutes / state.dailyGoalMinutes,
                      color: Colors.white,
                      trackColor: const Color(0x40FFFFFF),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      '$todayCount tasks due today · ${state.streakDays} day streak',
                      style: const TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w500,
                        color: Color(0xE6FFFFFF),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _logStudy(AppState state) {
    showAppSheet<void>(context, (sheetContext) {
      final p = sheetContext.palette;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SheetHeader(title: 'Log study time'),
            Text(
              'How long did you just study?',
              style: TextStyle(color: p.textMuted),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                for (final m in const [15, 30, 45, 60]) ...[
                  if (m != 15) const SizedBox(width: 10),
                  Expanded(
                    child: AppCard(
                      radius: 14,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      onTap: () {
                        state.logStudy(m);
                        Navigator.pop(sheetContext);
                        showSnack(context, 'Added ${formatMinutes(m)} of study');
                      },
                      child: Center(
                        child: Text(
                          '+${formatMinutes(m)}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: p.blueText,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      );
    });
  }

  void _showTimetable(AppState state) {
    showAppSheet<void>(context, (sheetContext) {
      final p = sheetContext.palette;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SheetHeader(title: 'Timetable · ${shortDate(AppState.today)}'),
            for (final c in state.todayClasses) ...[
              Builder(builder: (context) {
                final (tint, text, _) = toneColors(context, c.tone);
                return Row(
                  children: [
                    IconBox(
                      icon: Icons.schedule_rounded,
                      background: tint,
                      foreground: text,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        c.course,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: p.text,
                        ),
                      ),
                    ),
                    Text(
                      '${c.time} · ${c.room}',
                      style: TextStyle(color: p.textMuted),
                    ),
                  ],
                );
              }),
              const SizedBox(height: 14),
            ],
          ],
        ),
      );
    });
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}

class _DueTaskCard extends StatelessWidget {
  const _DueTaskCard({required this.task, this.onTap});

  final StudyTask task;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(16, 16, 14, 16),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 40,
            decoration: BoxDecoration(
              color: priorityBarColor(task.priority),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: p.text,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dueLabel(task),
                  style: TextStyle(fontSize: 13, color: p.textMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          PriorityChip(priority: task.priority),
        ],
      ),
    );
  }
}

class _ClassCard extends StatelessWidget {
  const _ClassCard({required this.session});

  final ClassSession session;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final (tint, accent, _) = toneColors(context, session.tone);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: tint,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            session.time,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: accent,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            session.course,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: p.text,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            session.room,
            style: TextStyle(fontSize: 13, color: p.textMuted),
          ),
        ],
      ),
    );
  }
}
