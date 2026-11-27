import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

import '../theme/app_theme.dart';
import 'home_screen.dart';
import 'profile_screen.dart';
import 'progress_screen.dart';
import 'tasks_screen.dart';

/// Bottom navigation with a PageView, as required by the assignment.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  final PageController _pageController = PageController();

  void _goTo(int index) {
    setState(() => _currentIndex = index);
    _pageController.jumpToPage(index);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  BottomNavigationBarItem _item(IconData icon, String label) {
    return BottomNavigationBarItem(
      icon: Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: Icon(icon),
      ),
      activeIcon: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 5),
        decoration: BoxDecoration(
          color: context.palette.navPill,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Icon(icon),
      ),
      label: label,
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: PageView(
          controller: _pageController,
          physics: const NeverScrollableScrollPhysics(),
          onPageChanged: (index) => setState(() => _currentIndex = index),
          children: [
            HomeScreen(onNavigate: _goTo),
            const TasksScreen(),
            const ProfileScreen(),
            const ProgressScreen(),
          ],
        ),
        bottomNavigationBar: Container(
          decoration: BoxDecoration(
            color: p.surface,
            border: Border(top: BorderSide(color: p.border)),
          ),
          child: BottomNavigationBar(
            currentIndex: _currentIndex,
            onTap: _goTo,
            type: BottomNavigationBarType.fixed,
            backgroundColor: p.surface,
            elevation: 0,
            iconSize: 22,
            selectedItemColor: p.blueText,
            unselectedItemColor: p.textMuted,
            selectedFontSize: 12,
            unselectedFontSize: 12,
            selectedLabelStyle:
                GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w700),
            unselectedLabelStyle:
                GoogleFonts.plusJakartaSans(fontWeight: FontWeight.w500),
            items: [
              _item(Icons.home_outlined, 'Home'),
              _item(Icons.check_box_outlined, 'Tasks'),
              _item(Icons.person_outline_rounded, 'Profile'),
              _item(Icons.bar_chart_rounded, 'Progress'),
            ],
          ),
        ),
      ),
    );
  }
}
