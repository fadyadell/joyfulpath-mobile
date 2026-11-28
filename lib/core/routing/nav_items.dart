import 'package:material_ui/material_ui.dart';

import '../auth/user_role.dart';
import '../localization/app_localizations.dart';

/// Sections per role, in the order of the web app's `NAV_ITEMS`
/// (apps/web/src/lib/constants.ts). The web gives priest, admin and instructor
/// no profile entry; the app adds one so everyone can change their password.
enum NavSection {
  dashboard(Icons.dashboard),
  users(Icons.manage_accounts),
  classes(Icons.school),
  students(Icons.groups),
  families(Icons.family_restroom),
  lessons(Icons.menu_book),
  tasks(Icons.task_alt),
  quizzes(Icons.quiz),
  attendance(Icons.event_available),
  events(Icons.event),
  games(Icons.sports_esports),
  store(Icons.shopping_bag),
  rewards(Icons.redeem),
  gamification(Icons.emoji_events),
  prayers(Icons.volunteer_activism),
  leaderboard(Icons.leaderboard),
  badges(Icons.military_tech),
  progress(Icons.trending_up),
  reports(Icons.bar_chart),
  analytics(Icons.analytics),
  profile(Icons.person);

  const NavSection(this.icon);

  final IconData icon;

  String get path => switch (this) {
        dashboard => '/home',
        profile => '/profile',
        _ => '/section/$name',
      };

  String label(AppLocalizations l) => switch (this) {
        dashboard => l.navDashboard,
        users => l.navUsers,
        classes => l.navClasses,
        students => l.navStudents,
        families => l.navFamilies,
        lessons => l.navLessons,
        tasks => l.navTasks,
        quizzes => l.navQuizzes,
        attendance => l.navAttendance,
        events => l.navEvents,
        games => l.navGames,
        store => l.navStore,
        rewards => l.navRewards,
        gamification => l.navGamification,
        prayers => l.navPrayers,
        leaderboard => l.navLeaderboard,
        badges => l.navBadges,
        progress => l.navProgress,
        reports => l.navReports,
        analytics => l.navAnalytics,
        profile => l.navProfile,
      };
}

List<NavSection> sectionsFor(UserRole role) {
  const d = NavSection.dashboard;
  const p = NavSection.profile;
  return switch (role) {
    UserRole.instructor => const [
        d, NavSection.classes, NavSection.students, NavSection.attendance,
        NavSection.lessons, NavSection.tasks, NavSection.quizzes,
        NavSection.store, NavSection.prayers, p,
      ],
    UserRole.priest => const [
        d, NavSection.students, NavSection.families, NavSection.progress,
        NavSection.reports, p,
      ],
    UserRole.student => const [
        d, NavSection.lessons, NavSection.tasks, NavSection.quizzes,
        NavSection.attendance, NavSection.events, NavSection.games,
        NavSection.store, NavSection.prayers, NavSection.leaderboard,
        NavSection.badges, p,
      ],
    UserRole.parent => const [
        d, NavSection.attendance, NavSection.reports,
        NavSection.gamification, NavSection.events, p,
      ],
    UserRole.admin => const [
        d, NavSection.users, NavSection.classes, NavSection.students,
        NavSection.lessons, NavSection.tasks, NavSection.quizzes,
        NavSection.attendance, NavSection.events, NavSection.rewards,
        NavSection.prayers, NavSection.analytics, p,
      ],
  };
}

/// The four sections in the bottom bar (as web `MobileNav`); the rest are
/// under "More".
List<NavSection> barSectionsFor(UserRole role) => switch (role) {
      UserRole.student => const [
          NavSection.dashboard, NavSection.lessons, NavSection.tasks,
          NavSection.games,
        ],
      UserRole.admin => const [
          NavSection.dashboard, NavSection.users, NavSection.classes,
          NavSection.analytics,
        ],
      _ => sectionsFor(role).take(4).toList(),
    };
