import 'package:flutter/material.dart';

import 'data/app_state.dart';
import 'screens/main_screen.dart';
import 'theme/app_theme.dart';

void main() => runApp(const StudyApp());

class StudyApp extends StatefulWidget {
  const StudyApp({super.key});

  @override
  State<StudyApp> createState() => _StudyAppState();
}

class _StudyAppState extends State<StudyApp> {
  final AppState _state = AppState();

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      notifier: _state,
      child: ListenableBuilder(
        listenable: _state,
        builder: (context, _) => MaterialApp(
          title: 'Study Planner',
          debugShowCheckedModeBanner: false,
          theme: buildTheme(Brightness.light),
          darkTheme: buildTheme(Brightness.dark),
          themeMode: _state.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: const MainScreen(),
        ),
      ),
    );
  }
}
