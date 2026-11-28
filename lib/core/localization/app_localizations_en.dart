// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Nwesl w Nwasl';

  @override
  String get loginTitle => 'Sign in';

  @override
  String get username => 'Username or email';

  @override
  String get password => 'Password';

  @override
  String get signIn => 'Sign in';

  @override
  String get requiredField => 'This field is required';

  @override
  String get roleOptional => 'Role (optional)';

  @override
  String get roleAny => 'Based on my account';

  @override
  String get rolePriest => 'Priest';

  @override
  String get roleAdmin => 'Admin';

  @override
  String get roleInstructor => 'Instructor';

  @override
  String get roleParent => 'Parent';

  @override
  String get roleStudent => 'Student';

  @override
  String get errInvalidCredentials => 'Wrong username or password';

  @override
  String get errNetwork => 'No internet connection. Please try again';

  @override
  String get errTimeout => 'The connection timed out. Please try again';

  @override
  String get errServer => 'Server problem. Please try again shortly';

  @override
  String get errUnknown => 'Something unexpected went wrong';

  @override
  String get sessionExpired => 'Your session expired. Please sign in again';

  @override
  String get signOut => 'Sign out';

  @override
  String get switchAccount => 'Switch account';

  @override
  String get addAccount => 'Add account';

  @override
  String get retry => 'Try again';

  @override
  String get comingSoon => 'This section is coming soon';

  @override
  String get save => 'Save';

  @override
  String get profileSaved => 'Profile saved';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get confirmPassword => 'Confirm new password';

  @override
  String get passwordChanged => 'Password changed';

  @override
  String get mustChangePassword => 'Change your temporary password to continue';

  @override
  String passwordTooShort(int min) {
    return 'Use at least $min characters';
  }

  @override
  String get passwordSame => 'Choose a password different from the current one';

  @override
  String get passwordMismatch => 'The passwords do not match';

  @override
  String get errCurrentPassword => 'The current password is wrong';

  @override
  String get errEmailTaken => 'This email is already used';

  @override
  String get invalidEmail => 'Enter a valid email';

  @override
  String get displayName => 'Display name';

  @override
  String get firstName => 'First name';

  @override
  String get lastName => 'Last name';

  @override
  String get email => 'Email';

  @override
  String get phone => 'Phone';

  @override
  String get address => 'Address';

  @override
  String get school => 'School';

  @override
  String get schoolYear => 'School year';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navUsers => 'Users';

  @override
  String get navClasses => 'Classes';

  @override
  String get navStudents => 'Children';

  @override
  String get navFamilies => 'Families';

  @override
  String get navLessons => 'Sunday School Lessons';

  @override
  String get navTasks => 'Tasks';

  @override
  String get navQuizzes => 'Quizzes';

  @override
  String get navAttendance => 'Attendance';

  @override
  String get navEvents => 'Events';

  @override
  String get navGames => 'Learning Hub';

  @override
  String get navStore => 'Blessing Store';

  @override
  String get navRewards => 'Blessings';

  @override
  String get navGamification => 'Rewards & Progress';

  @override
  String get navPrayers => 'Prayer Requests';

  @override
  String get navLeaderboard => 'Leaderboard';

  @override
  String get navBadges => 'Badges';

  @override
  String get navProgress => 'Progress';

  @override
  String get navReports => 'Progress Reports';

  @override
  String get navAnalytics => 'Analytics';

  @override
  String get navProfile => 'Profile';

  @override
  String get navMore => 'More';

  @override
  String get emptyList => 'Nothing here yet';

  @override
  String get add => 'Add';

  @override
  String get edit => 'Edit';

  @override
  String get delete => 'Delete';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirmAction => 'OK';

  @override
  String get done => 'Done';

  @override
  String get confirmDelete => 'Delete this? This cannot be undone.';

  @override
  String get temporaryPassword => 'Temporary password';

  @override
  String get shownOnce => 'Write it down now. It is not shown again.';

  @override
  String get invalidNumber => 'Enter a number';

  @override
  String get search => 'Search';

  @override
  String get stPresent => 'Present';

  @override
  String get stAbsent => 'Absent';

  @override
  String get stLate => 'Late';

  @override
  String get stExcused => 'Excused';

  @override
  String get stPending => 'Pending';

  @override
  String get stApproved => 'Approved';

  @override
  String get stRejected => 'Rejected';

  @override
  String get stFulfilled => 'Delivered';

  @override
  String get stCompleted => 'Completed';

  @override
  String get stInProgress => 'In progress';

  @override
  String get stPublished => 'Published';

  @override
  String get stDraft => 'Draft';

  @override
  String get points => 'Points';

  @override
  String get xp => 'XP';

  @override
  String get level => 'Level';

  @override
  String get streak => 'Streak (days)';

  @override
  String get lessonsDone => 'Lessons completed';

  @override
  String get quizzesPassed => 'Quizzes passed';

  @override
  String get tasksApproved => 'Tasks approved';

  @override
  String get attendanceRate => 'Attendance %';

  @override
  String get totalStudents => 'Children';

  @override
  String get totalInstructors => 'Instructors';

  @override
  String get totalParents => 'Parents';

  @override
  String get totalClasses => 'Classes';

  @override
  String get totalLessons => 'Lessons';

  @override
  String get activeUsers => 'Active this week';

  @override
  String get pendingGrading => 'Tasks to review';

  @override
  String get pendingRedemptions => 'Reward requests';

  @override
  String get recentActivity => 'Recent activity';

  @override
  String get myChildren => 'My children';

  @override
  String get readingPlan => 'Reading plan';

  @override
  String get readToday => 'I read today';

  @override
  String get alreadyRead => 'Done for today';

  @override
  String get announcements => 'Announcements';

  @override
  String get newAnnouncement => 'New announcement';

  @override
  String get title => 'Title';

  @override
  String get details => 'Details';

  @override
  String get className => 'Class';

  @override
  String get allClasses => 'Everyone';

  @override
  String get notifications => 'Notifications';

  @override
  String get markAllRead => 'Mark all as read';

  @override
  String get completeProfile => 'Complete your profile';

  @override
  String get completeProfileHint => 'Fill this in once to continue';

  @override
  String get dateOfBirth => 'Date of birth';

  @override
  String get father => 'Father';

  @override
  String get mother => 'Mother';

  @override
  String get classesTitle => 'Classes';

  @override
  String get parentsTitle => 'Parents';

  @override
  String welcome(String name) {
    return 'Welcome, $name';
  }
}
