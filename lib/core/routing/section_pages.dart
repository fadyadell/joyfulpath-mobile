import 'package:material_ui/material_ui.dart';

import '../../features/attendance/attendance_page.dart';
import '../../features/classes/classes_page.dart';
import '../../features/dashboard/role_home_page.dart';
import '../../features/events/events_page.dart';
import '../../features/games/games_page.dart';
import '../../features/gamification/gamification_pages.dart';
import '../../features/lessons/lessons_page.dart';
import '../../features/prayers/prayers_page.dart';
import '../../features/quizzes/quizzes_page.dart';
import '../../features/reports/reports_pages.dart';
import '../../features/store/store_page.dart';
import '../../features/students/students_page.dart';
import '../../features/tasks/tasks_page.dart';
import '../../features/users/users_page.dart';
import '../auth/user_role.dart';
import 'nav_items.dart';

/// The screen behind `/section/:name` for the signed-in [role].
Widget sectionPage(NavSection section, UserRole role) => switch (section) {
      NavSection.students => StudentsPage(role: role),
      NavSection.classes => ClassesPage(role: role),
      NavSection.lessons => LessonsPage(role: role),
      NavSection.tasks => TasksPage(role: role),
      NavSection.quizzes => QuizzesPage(role: role),
      NavSection.attendance => switch (role) {
          UserRole.student => const MyAttendancePage(),
          // A parent reads attendance per child, from the child's page.
          UserRole.parent => const SingleChildScrollView(
              padding: EdgeInsets.all(12), child: ParentDashboard()),
          _ => const ClassAttendancePage(),
        },
      NavSection.store || NavSection.rewards => StorePage(role: role),
      NavSection.leaderboard => const LeaderboardPage(),
      NavSection.badges => const BadgesPage(),
      NavSection.gamification => const ChildrenProgressPage(),
      NavSection.games => const GamesPage(),
      NavSection.events => EventsPage(role: role),
      NavSection.prayers => PrayersPage(role: role),
      NavSection.users => const UsersPage(),
      NavSection.families => const FamiliesPage(),
      NavSection.progress => const ClassProgressPage(),
      NavSection.reports => role == UserRole.parent
          ? const ChildReportsPage()
          : const InstructorReportPage(),
      NavSection.analytics => const AnalyticsPage(),
      // These have their own routes.
      NavSection.dashboard || NavSection.profile => const SizedBox.shrink(),
    };
