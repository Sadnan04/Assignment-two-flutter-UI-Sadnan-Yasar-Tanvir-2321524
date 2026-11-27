import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/student_info.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final p = context.palette;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: [
          PageHeader(
            title: 'Profile',
            icon: Icons.settings_outlined,
            onTap: () => showAboutDialog(
              context: context,
              applicationName: 'Study Planner',
              applicationVersion: '1.0.0',
              applicationLegalese: 'Made by ${StudentInfo.name}',
            ),
          ),
          const SizedBox(height: 6),
          const Center(child: InitialsAvatar(size: 84, fontSize: 28)),
          const SizedBox(height: 14),
          Center(
            child: Text(
              StudentInfo.name,
              style: TextStyle(
                fontSize: 21,
                fontWeight: FontWeight.w800,
                color: p.text,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Center(
            child: Text(
              StudentInfo.studentId,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: p.blueText,
              ),
            ),
          ),
          const SizedBox(height: 26),
          _title(p, 'Personal details'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: _divided(p, const [
                _InfoRow(
                  icon: Icons.badge_outlined,
                  label: 'Student ID',
                  value: StudentInfo.studentId,
                ),
                _InfoRow(
                  icon: Icons.mail_outline_rounded,
                  label: 'Email',
                  value: StudentInfo.email,
                ),
                _InfoRow(
                  icon: Icons.phone_outlined,
                  label: 'Phone',
                  value: StudentInfo.phone,
                ),
                _InfoRow(
                  icon: Icons.menu_book_outlined,
                  label: 'Department',
                  value: StudentInfo.department,
                ),
                _InfoRow(
                  icon: Icons.calendar_today_outlined,
                  label: 'Semester',
                  value: StudentInfo.semester,
                ),
              ]),
            ),
          ),
          const SizedBox(height: 24),
          _title(p, 'Preferences'),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: _divided(p, [
                _Row(
                  icon: Icons.notifications_none_rounded,
                  label: 'Notifications',
                  trailing: _AppSwitch(
                    value: state.notifications,
                    onChanged: state.setNotifications,
                  ),
                ),
                _Row(
                  icon: Icons.access_time_rounded,
                  label: 'Study reminder',
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: state.studyReminder,
                    );
                    if (picked != null) state.setStudyReminder(picked);
                  },
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        formatTime(state.studyReminder),
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w500,
                          color: p.text,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.chevron_right_rounded, color: p.textMuted),
                    ],
                  ),
                ),
                _Row(
                  icon: Icons.dark_mode_outlined,
                  label: 'Dark mode',
                  trailing: _AppSwitch(
                    value: state.darkMode,
                    onChanged: state.setDarkMode,
                  ),
                ),
              ]),
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            onTap: () => _confirmLogout(context),
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: Text(
                'Log out',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: p.redText,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _title(AppPalette p, String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w700,
          color: p.text,
        ),
      ),
    );
  }

  List<Widget> _divided(AppPalette p, List<Widget> rows) {
    final out = <Widget>[];
    for (var i = 0; i < rows.length; i++) {
      if (i > 0) {
        out.add(Divider(
          height: 1,
          thickness: 1,
          indent: 16,
          endIndent: 16,
          color: p.border,
        ));
      }
      out.add(rows[i]);
    }
    return out;
  }

  Future<void> _confirmLogout(BuildContext context) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('You will need to sign in again next time.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              'Log out',
              style: TextStyle(color: ctx.palette.redText),
            ),
          ),
        ],
      ),
    );
    if (yes == true && context.mounted) {
      showSnack(context, 'Logged out');
    }
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.trailing,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            IconBox(icon: icon, background: p.blueTint, foreground: p.blueText),
            const SizedBox(width: 14),
            Text(
              label,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: p.text,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Align(alignment: Alignment.centerRight, child: trailing),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return _Row(
      icon: icon,
      label: label,
      trailing: Text(
        value,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.right,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: p.textMuted,
        ),
      ),
    );
  }
}

class _AppSwitch extends StatelessWidget {
  const _AppSwitch({required this.value, required this.onChanged});

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 32,
      child: FittedBox(
        child: Switch(
          value: value,
          onChanged: onChanged,
          activeTrackColor: AppColors.blue,
          inactiveTrackColor: context.palette.track,
          thumbColor: const WidgetStatePropertyAll(Colors.white),
          trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
        ),
      ),
    );
  }
}
