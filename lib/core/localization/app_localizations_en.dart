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
  String welcome(String name) {
    return 'Welcome, $name';
  }
}
