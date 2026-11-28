import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'localization/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In ar, this message translates to:
  /// **'نوصل و نوصل'**
  String get appName;

  /// No description provided for @loginTitle.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الدخول'**
  String get loginTitle;

  /// No description provided for @username.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم أو البريد'**
  String get username;

  /// No description provided for @password.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور'**
  String get password;

  /// No description provided for @signIn.
  ///
  /// In ar, this message translates to:
  /// **'دخول'**
  String get signIn;

  /// No description provided for @requiredField.
  ///
  /// In ar, this message translates to:
  /// **'الحقل ده مطلوب'**
  String get requiredField;

  /// No description provided for @roleOptional.
  ///
  /// In ar, this message translates to:
  /// **'الدور (اختياري)'**
  String get roleOptional;

  /// No description provided for @roleAny.
  ///
  /// In ar, this message translates to:
  /// **'حسب حسابي'**
  String get roleAny;

  /// No description provided for @rolePriest.
  ///
  /// In ar, this message translates to:
  /// **'أبونا'**
  String get rolePriest;

  /// No description provided for @roleAdmin.
  ///
  /// In ar, this message translates to:
  /// **'مسؤول'**
  String get roleAdmin;

  /// No description provided for @roleInstructor.
  ///
  /// In ar, this message translates to:
  /// **'خادم'**
  String get roleInstructor;

  /// No description provided for @roleParent.
  ///
  /// In ar, this message translates to:
  /// **'ولي أمر'**
  String get roleParent;

  /// No description provided for @roleStudent.
  ///
  /// In ar, this message translates to:
  /// **'طالب'**
  String get roleStudent;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In ar, this message translates to:
  /// **'اسم المستخدم أو كلمة المرور غلط'**
  String get errInvalidCredentials;

  /// No description provided for @errNetwork.
  ///
  /// In ar, this message translates to:
  /// **'مفيش اتصال بالإنترنت. جرّب تاني'**
  String get errNetwork;

  /// No description provided for @errTimeout.
  ///
  /// In ar, this message translates to:
  /// **'الاتصال أخد وقت طويل. جرّب تاني'**
  String get errTimeout;

  /// No description provided for @errServer.
  ///
  /// In ar, this message translates to:
  /// **'في مشكلة في السيرفر. جرّب بعد شوية'**
  String get errServer;

  /// No description provided for @errUnknown.
  ///
  /// In ar, this message translates to:
  /// **'حصلت مشكلة غير متوقعة'**
  String get errUnknown;

  /// No description provided for @sessionExpired.
  ///
  /// In ar, this message translates to:
  /// **'انتهت الجلسة. سجّل دخولك تاني'**
  String get sessionExpired;

  /// No description provided for @signOut.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الخروج'**
  String get signOut;

  /// No description provided for @switchAccount.
  ///
  /// In ar, this message translates to:
  /// **'تبديل الحساب'**
  String get switchAccount;

  /// No description provided for @addAccount.
  ///
  /// In ar, this message translates to:
  /// **'إضافة حساب'**
  String get addAccount;

  /// No description provided for @retry.
  ///
  /// In ar, this message translates to:
  /// **'جرّب تاني'**
  String get retry;

  /// No description provided for @comingSoon.
  ///
  /// In ar, this message translates to:
  /// **'الجزء ده هيتضاف قريب'**
  String get comingSoon;

  /// No description provided for @save.
  ///
  /// In ar, this message translates to:
  /// **'حفظ'**
  String get save;

  /// No description provided for @profileSaved.
  ///
  /// In ar, this message translates to:
  /// **'تم حفظ البيانات'**
  String get profileSaved;

  /// No description provided for @changePassword.
  ///
  /// In ar, this message translates to:
  /// **'تغيير كلمة المرور'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الجديدة'**
  String get newPassword;

  /// No description provided for @confirmPassword.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد كلمة المرور الجديدة'**
  String get confirmPassword;

  /// No description provided for @passwordChanged.
  ///
  /// In ar, this message translates to:
  /// **'تم تغيير كلمة المرور'**
  String get passwordChanged;

  /// No description provided for @mustChangePassword.
  ///
  /// In ar, this message translates to:
  /// **'غيّر كلمة المرور المؤقتة علشان تكمل'**
  String get mustChangePassword;

  /// No description provided for @passwordTooShort.
  ///
  /// In ar, this message translates to:
  /// **'لازم {min} حروف على الأقل'**
  String passwordTooShort(int min);

  /// No description provided for @passwordSame.
  ///
  /// In ar, this message translates to:
  /// **'اختار كلمة مرور مختلفة عن الحالية'**
  String get passwordSame;

  /// No description provided for @passwordMismatch.
  ///
  /// In ar, this message translates to:
  /// **'كلمتين المرور مش زي بعض'**
  String get passwordMismatch;

  /// No description provided for @errCurrentPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة المرور الحالية غلط'**
  String get errCurrentPassword;

  /// No description provided for @errEmailTaken.
  ///
  /// In ar, this message translates to:
  /// **'البريد ده مستخدم قبل كده'**
  String get errEmailTaken;

  /// No description provided for @invalidEmail.
  ///
  /// In ar, this message translates to:
  /// **'اكتب بريد صحيح'**
  String get invalidEmail;

  /// No description provided for @displayName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الظاهر'**
  String get displayName;

  /// No description provided for @firstName.
  ///
  /// In ar, this message translates to:
  /// **'الاسم الأول'**
  String get firstName;

  /// No description provided for @lastName.
  ///
  /// In ar, this message translates to:
  /// **'اسم العائلة'**
  String get lastName;

  /// No description provided for @email.
  ///
  /// In ar, this message translates to:
  /// **'البريد الإلكتروني'**
  String get email;

  /// No description provided for @phone.
  ///
  /// In ar, this message translates to:
  /// **'رقم التليفون'**
  String get phone;

  /// No description provided for @address.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get address;

  /// No description provided for @school.
  ///
  /// In ar, this message translates to:
  /// **'المدرسة'**
  String get school;

  /// No description provided for @schoolYear.
  ///
  /// In ar, this message translates to:
  /// **'السنة الدراسية'**
  String get schoolYear;

  /// No description provided for @navDashboard.
  ///
  /// In ar, this message translates to:
  /// **'الرئيسية'**
  String get navDashboard;

  /// No description provided for @navUsers.
  ///
  /// In ar, this message translates to:
  /// **'المستخدمين'**
  String get navUsers;

  /// No description provided for @navClasses.
  ///
  /// In ar, this message translates to:
  /// **'فصول مدارس الأحد'**
  String get navClasses;

  /// No description provided for @navStudents.
  ///
  /// In ar, this message translates to:
  /// **'المخدومين'**
  String get navStudents;

  /// No description provided for @navFamilies.
  ///
  /// In ar, this message translates to:
  /// **'العائلات'**
  String get navFamilies;

  /// No description provided for @navLessons.
  ///
  /// In ar, this message translates to:
  /// **'دروس مدارس الأحد'**
  String get navLessons;

  /// No description provided for @navTasks.
  ///
  /// In ar, this message translates to:
  /// **'المهام'**
  String get navTasks;

  /// No description provided for @navQuizzes.
  ///
  /// In ar, this message translates to:
  /// **'الاختبارات'**
  String get navQuizzes;

  /// No description provided for @navAttendance.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الحضور'**
  String get navAttendance;

  /// No description provided for @navEvents.
  ///
  /// In ar, this message translates to:
  /// **'مناسبات الكنيسة'**
  String get navEvents;

  /// No description provided for @navGames.
  ///
  /// In ar, this message translates to:
  /// **'مركز الألعاب والتعليم'**
  String get navGames;

  /// No description provided for @navStore.
  ///
  /// In ar, this message translates to:
  /// **'متجر البركات'**
  String get navStore;

  /// No description provided for @navRewards.
  ///
  /// In ar, this message translates to:
  /// **'البركات'**
  String get navRewards;

  /// No description provided for @navGamification.
  ///
  /// In ar, this message translates to:
  /// **'البركات والتقدم'**
  String get navGamification;

  /// No description provided for @navPrayers.
  ///
  /// In ar, this message translates to:
  /// **'طلبات الصلاة'**
  String get navPrayers;

  /// No description provided for @navLeaderboard.
  ///
  /// In ar, this message translates to:
  /// **'ترتيب المخدومين'**
  String get navLeaderboard;

  /// No description provided for @navBadges.
  ///
  /// In ar, this message translates to:
  /// **'الشارات'**
  String get navBadges;

  /// No description provided for @navProgress.
  ///
  /// In ar, this message translates to:
  /// **'التقدم'**
  String get navProgress;

  /// No description provided for @navReports.
  ///
  /// In ar, this message translates to:
  /// **'تقارير التقدم'**
  String get navReports;

  /// No description provided for @navAnalytics.
  ///
  /// In ar, this message translates to:
  /// **'التحليلات'**
  String get navAnalytics;

  /// No description provided for @navProfile.
  ///
  /// In ar, this message translates to:
  /// **'الملف الشخصي'**
  String get navProfile;

  /// No description provided for @navMore.
  ///
  /// In ar, this message translates to:
  /// **'المزيد'**
  String get navMore;

  /// No description provided for @welcome.
  ///
  /// In ar, this message translates to:
  /// **'أهلاً يا {name}'**
  String welcome(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
