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
  String welcome(String name) {
    return 'Welcome, $name';
  }
}
