# Study Planner (Assignment 2, Flutter UI)

Four pages (Home, Tasks, Profile, Progress) switched with a `BottomNavigationBar`
and a `PageView` (`NeverScrollableScrollPhysics` + `jumpToPage`), in `lib/screens/main_screen.dart`.

## Run it

```bash
cd study_planner
flutter create .        # adds the android/ios/web folders, keeps lib/ as is
flutter pub get
flutter run
```

## Your details

Edit `lib/data/student_info.dart`. Name, initials, ID, email, phone, department
and semester all come from that one file.

## What works

- Home: tap a day in the week strip, tap the blue goal card to log study time,
  "See all" opens Tasks, "Timetable" shows today's classes.
- Tasks: tick tasks, search by title or course, filter by date (calendar button),
  swipe left to delete (with Undo), + button to add a task.
- Profile: notifications and dark mode switches, pick a study reminder time.
- Progress: move between weeks, tap a course to see and tick its tasks.

## Files

```
lib/
  main.dart                 app + theme mode
  data/app_state.dart       tasks, courses, stats (shared by all pages)
  data/student_info.dart    your personal details
  theme/app_theme.dart      colours (light + dark) and font
  screens/                  main_screen, home, tasks, profile, progress
  widgets/                  shared cards, chips, add-task sheet
```
