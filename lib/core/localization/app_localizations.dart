import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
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
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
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

  /// No description provided for @emptyList.
  ///
  /// In ar, this message translates to:
  /// **'مفيش حاجة هنا لسه'**
  String get emptyList;

  /// No description provided for @add.
  ///
  /// In ar, this message translates to:
  /// **'إضافة'**
  String get add;

  /// No description provided for @edit.
  ///
  /// In ar, this message translates to:
  /// **'تعديل'**
  String get edit;

  /// No description provided for @delete.
  ///
  /// In ar, this message translates to:
  /// **'حذف'**
  String get delete;

  /// No description provided for @cancel.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء'**
  String get cancel;

  /// No description provided for @confirmAction.
  ///
  /// In ar, this message translates to:
  /// **'تمام'**
  String get confirmAction;

  /// No description provided for @done.
  ///
  /// In ar, this message translates to:
  /// **'تم'**
  String get done;

  /// No description provided for @confirmDelete.
  ///
  /// In ar, this message translates to:
  /// **'تأكيد الحذف؟ مش هينفع ترجّعه.'**
  String get confirmDelete;

  /// No description provided for @temporaryPassword.
  ///
  /// In ar, this message translates to:
  /// **'كلمة مرور مؤقتة'**
  String get temporaryPassword;

  /// No description provided for @shownOnce.
  ///
  /// In ar, this message translates to:
  /// **'اكتبها دلوقتي. مش هتظهر تاني.'**
  String get shownOnce;

  /// No description provided for @invalidNumber.
  ///
  /// In ar, this message translates to:
  /// **'اكتب رقم'**
  String get invalidNumber;

  /// No description provided for @search.
  ///
  /// In ar, this message translates to:
  /// **'بحث'**
  String get search;

  /// No description provided for @stPresent.
  ///
  /// In ar, this message translates to:
  /// **'حاضر'**
  String get stPresent;

  /// No description provided for @stAbsent.
  ///
  /// In ar, this message translates to:
  /// **'غايب'**
  String get stAbsent;

  /// No description provided for @stLate.
  ///
  /// In ar, this message translates to:
  /// **'متأخر'**
  String get stLate;

  /// No description provided for @stExcused.
  ///
  /// In ar, this message translates to:
  /// **'معذور'**
  String get stExcused;

  /// No description provided for @stPending.
  ///
  /// In ar, this message translates to:
  /// **'في الانتظار'**
  String get stPending;

  /// No description provided for @stApproved.
  ///
  /// In ar, this message translates to:
  /// **'مقبول'**
  String get stApproved;

  /// No description provided for @stRejected.
  ///
  /// In ar, this message translates to:
  /// **'مرفوض'**
  String get stRejected;

  /// No description provided for @stFulfilled.
  ///
  /// In ar, this message translates to:
  /// **'اتسلّم'**
  String get stFulfilled;

  /// No description provided for @stCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مكتمل'**
  String get stCompleted;

  /// No description provided for @stInProgress.
  ///
  /// In ar, this message translates to:
  /// **'جاري'**
  String get stInProgress;

  /// No description provided for @stPublished.
  ///
  /// In ar, this message translates to:
  /// **'منشور'**
  String get stPublished;

  /// No description provided for @stDraft.
  ///
  /// In ar, this message translates to:
  /// **'مسودة'**
  String get stDraft;

  /// No description provided for @points.
  ///
  /// In ar, this message translates to:
  /// **'النقاط'**
  String get points;

  /// No description provided for @xp.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الخبرة'**
  String get xp;

  /// No description provided for @level.
  ///
  /// In ar, this message translates to:
  /// **'المستوى'**
  String get level;

  /// No description provided for @streak.
  ///
  /// In ar, this message translates to:
  /// **'أيام متتالية'**
  String get streak;

  /// No description provided for @lessonsDone.
  ///
  /// In ar, this message translates to:
  /// **'دروس مكتملة'**
  String get lessonsDone;

  /// No description provided for @quizzesPassed.
  ///
  /// In ar, this message translates to:
  /// **'اختبارات ناجحة'**
  String get quizzesPassed;

  /// No description provided for @tasksApproved.
  ///
  /// In ar, this message translates to:
  /// **'مهام مقبولة'**
  String get tasksApproved;

  /// No description provided for @attendanceRate.
  ///
  /// In ar, this message translates to:
  /// **'نسبة الحضور %'**
  String get attendanceRate;

  /// No description provided for @totalStudents.
  ///
  /// In ar, this message translates to:
  /// **'المخدومين'**
  String get totalStudents;

  /// No description provided for @totalInstructors.
  ///
  /// In ar, this message translates to:
  /// **'الخدام'**
  String get totalInstructors;

  /// No description provided for @totalParents.
  ///
  /// In ar, this message translates to:
  /// **'أولياء الأمور'**
  String get totalParents;

  /// No description provided for @totalClasses.
  ///
  /// In ar, this message translates to:
  /// **'الفصول'**
  String get totalClasses;

  /// No description provided for @totalLessons.
  ///
  /// In ar, this message translates to:
  /// **'الدروس'**
  String get totalLessons;

  /// No description provided for @activeUsers.
  ///
  /// In ar, this message translates to:
  /// **'نشطين الأسبوع ده'**
  String get activeUsers;

  /// No description provided for @pendingGrading.
  ///
  /// In ar, this message translates to:
  /// **'مهام للمراجعة'**
  String get pendingGrading;

  /// No description provided for @pendingRedemptions.
  ///
  /// In ar, this message translates to:
  /// **'طلبات البركات'**
  String get pendingRedemptions;

  /// No description provided for @recentActivity.
  ///
  /// In ar, this message translates to:
  /// **'آخر النشاط'**
  String get recentActivity;

  /// No description provided for @myChildren.
  ///
  /// In ar, this message translates to:
  /// **'أولادي'**
  String get myChildren;

  /// No description provided for @readingPlan.
  ///
  /// In ar, this message translates to:
  /// **'خطة القراءة'**
  String get readingPlan;

  /// No description provided for @readToday.
  ///
  /// In ar, this message translates to:
  /// **'قريت النهارده'**
  String get readToday;

  /// No description provided for @alreadyRead.
  ///
  /// In ar, this message translates to:
  /// **'خلصت النهارده'**
  String get alreadyRead;

  /// No description provided for @announcements.
  ///
  /// In ar, this message translates to:
  /// **'الإعلانات'**
  String get announcements;

  /// No description provided for @newAnnouncement.
  ///
  /// In ar, this message translates to:
  /// **'إعلان جديد'**
  String get newAnnouncement;

  /// No description provided for @title.
  ///
  /// In ar, this message translates to:
  /// **'العنوان'**
  String get title;

  /// No description provided for @details.
  ///
  /// In ar, this message translates to:
  /// **'التفاصيل'**
  String get details;

  /// No description provided for @className.
  ///
  /// In ar, this message translates to:
  /// **'الفصل'**
  String get className;

  /// No description provided for @allClasses.
  ///
  /// In ar, this message translates to:
  /// **'الكل'**
  String get allClasses;

  /// No description provided for @notifications.
  ///
  /// In ar, this message translates to:
  /// **'الإشعارات'**
  String get notifications;

  /// No description provided for @markAllRead.
  ///
  /// In ar, this message translates to:
  /// **'تعليم الكل كمقروء'**
  String get markAllRead;

  /// No description provided for @completeProfile.
  ///
  /// In ar, this message translates to:
  /// **'كمّل بياناتك'**
  String get completeProfile;

  /// No description provided for @completeProfileHint.
  ///
  /// In ar, this message translates to:
  /// **'املا البيانات دي مرة واحدة علشان تكمل'**
  String get completeProfileHint;

  /// No description provided for @dateOfBirth.
  ///
  /// In ar, this message translates to:
  /// **'تاريخ الميلاد'**
  String get dateOfBirth;

  /// No description provided for @father.
  ///
  /// In ar, this message translates to:
  /// **'الأب'**
  String get father;

  /// No description provided for @mother.
  ///
  /// In ar, this message translates to:
  /// **'الأم'**
  String get mother;

  /// No description provided for @classesTitle.
  ///
  /// In ar, this message translates to:
  /// **'الفصول'**
  String get classesTitle;

  /// No description provided for @parentsTitle.
  ///
  /// In ar, this message translates to:
  /// **'الوالدين'**
  String get parentsTitle;

  /// No description provided for @newStudent.
  ///
  /// In ar, this message translates to:
  /// **'مخدوم جديد'**
  String get newStudent;

  /// No description provided for @studentName.
  ///
  /// In ar, this message translates to:
  /// **'اسم المخدوم بالكامل'**
  String get studentName;

  /// No description provided for @gender.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get gender;

  /// No description provided for @male.
  ///
  /// In ar, this message translates to:
  /// **'ولد'**
  String get male;

  /// No description provided for @female.
  ///
  /// In ar, this message translates to:
  /// **'بنت'**
  String get female;

  /// No description provided for @motherName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الأم'**
  String get motherName;

  /// No description provided for @motherPhone.
  ///
  /// In ar, this message translates to:
  /// **'تليفون الأم'**
  String get motherPhone;

  /// No description provided for @fatherName.
  ///
  /// In ar, this message translates to:
  /// **'اسم الأب'**
  String get fatherName;

  /// No description provided for @fatherPhone.
  ///
  /// In ar, this message translates to:
  /// **'تليفون الأب'**
  String get fatherPhone;

  /// No description provided for @newClass.
  ///
  /// In ar, this message translates to:
  /// **'فصل جديد'**
  String get newClass;

  /// No description provided for @description.
  ///
  /// In ar, this message translates to:
  /// **'الوصف'**
  String get description;

  /// No description provided for @gradeLevel.
  ///
  /// In ar, this message translates to:
  /// **'المرحلة'**
  String get gradeLevel;

  /// No description provided for @academicYear.
  ///
  /// In ar, this message translates to:
  /// **'سنة الخدمة (مثلاً 2026)'**
  String get academicYear;

  /// No description provided for @maxStudents.
  ///
  /// In ar, this message translates to:
  /// **'أقصى عدد'**
  String get maxStudents;

  /// No description provided for @membersCount.
  ///
  /// In ar, this message translates to:
  /// **'المخدومين'**
  String get membersCount;

  /// No description provided for @addStudent.
  ///
  /// In ar, this message translates to:
  /// **'إضافة مخدوم'**
  String get addStudent;

  /// No description provided for @addInstructor.
  ///
  /// In ar, this message translates to:
  /// **'إضافة خادم'**
  String get addInstructor;

  /// No description provided for @instructors.
  ///
  /// In ar, this message translates to:
  /// **'الخدام'**
  String get instructors;

  /// No description provided for @remove.
  ///
  /// In ar, this message translates to:
  /// **'إزالة'**
  String get remove;

  /// No description provided for @markAttendance.
  ///
  /// In ar, this message translates to:
  /// **'تسجيل الحضور'**
  String get markAttendance;

  /// No description provided for @attendanceCode.
  ///
  /// In ar, this message translates to:
  /// **'كود الحضور'**
  String get attendanceCode;

  /// No description provided for @generateCode.
  ///
  /// In ar, this message translates to:
  /// **'اعرض كود النهارده'**
  String get generateCode;

  /// No description provided for @enterCode.
  ///
  /// In ar, this message translates to:
  /// **'اكتب الكود من الخادم'**
  String get enterCode;

  /// No description provided for @sendCode.
  ///
  /// In ar, this message translates to:
  /// **'سجّل حضوري'**
  String get sendCode;

  /// No description provided for @codeValid.
  ///
  /// In ar, this message translates to:
  /// **'صالح لمدة 15 دقيقة'**
  String get codeValid;

  /// No description provided for @history.
  ///
  /// In ar, this message translates to:
  /// **'السجل'**
  String get history;

  /// No description provided for @alreadyMarked.
  ///
  /// In ar, this message translates to:
  /// **'الحضور متسجّل النهارده بالفعل، ومفيش حاجة اتغيّرت.'**
  String get alreadyMarked;

  /// No description provided for @chooseClass.
  ///
  /// In ar, this message translates to:
  /// **'اختار فصل'**
  String get chooseClass;

  /// No description provided for @newLesson.
  ///
  /// In ar, this message translates to:
  /// **'درس جديد'**
  String get newLesson;

  /// No description provided for @content.
  ///
  /// In ar, this message translates to:
  /// **'نص الدرس'**
  String get content;

  /// No description provided for @bibleReferences.
  ///
  /// In ar, this message translates to:
  /// **'الشواهد'**
  String get bibleReferences;

  /// No description provided for @attachments.
  ///
  /// In ar, this message translates to:
  /// **'المرفقات'**
  String get attachments;

  /// No description provided for @startLesson.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الدرس'**
  String get startLesson;

  /// No description provided for @completeLesson.
  ///
  /// In ar, this message translates to:
  /// **'خلصت الدرس'**
  String get completeLesson;

  /// No description provided for @xpReward.
  ///
  /// In ar, this message translates to:
  /// **'نقاط الخبرة'**
  String get xpReward;

  /// No description provided for @pointsReward.
  ///
  /// In ar, this message translates to:
  /// **'النقاط'**
  String get pointsReward;

  /// No description provided for @newTask.
  ///
  /// In ar, this message translates to:
  /// **'مهمة جديدة'**
  String get newTask;

  /// No description provided for @dueDate.
  ///
  /// In ar, this message translates to:
  /// **'آخر ميعاد'**
  String get dueDate;

  /// No description provided for @submitTask.
  ///
  /// In ar, this message translates to:
  /// **'ابعت إجابتك'**
  String get submitTask;

  /// No description provided for @yourAnswer.
  ///
  /// In ar, this message translates to:
  /// **'إجابتك'**
  String get yourAnswer;

  /// No description provided for @submissions.
  ///
  /// In ar, this message translates to:
  /// **'الإجابات'**
  String get submissions;

  /// No description provided for @approve.
  ///
  /// In ar, this message translates to:
  /// **'قبول'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In ar, this message translates to:
  /// **'رفض'**
  String get reject;

  /// No description provided for @feedback.
  ///
  /// In ar, this message translates to:
  /// **'ملاحظات'**
  String get feedback;

  /// No description provided for @newQuiz.
  ///
  /// In ar, this message translates to:
  /// **'اختبار جديد'**
  String get newQuiz;

  /// No description provided for @addQuestion.
  ///
  /// In ar, this message translates to:
  /// **'إضافة سؤال'**
  String get addQuestion;

  /// No description provided for @question.
  ///
  /// In ar, this message translates to:
  /// **'السؤال'**
  String get question;

  /// No description provided for @correctAnswer.
  ///
  /// In ar, this message translates to:
  /// **'الإجابة الصحيحة'**
  String get correctAnswer;

  /// No description provided for @wrongAnswer.
  ///
  /// In ar, this message translates to:
  /// **'إجابة غلط'**
  String get wrongAnswer;

  /// No description provided for @startQuiz.
  ///
  /// In ar, this message translates to:
  /// **'ابدأ الاختبار'**
  String get startQuiz;

  /// No description provided for @submitQuiz.
  ///
  /// In ar, this message translates to:
  /// **'إنهاء'**
  String get submitQuiz;

  /// No description provided for @passed.
  ///
  /// In ar, this message translates to:
  /// **'ناجح'**
  String get passed;

  /// No description provided for @failed.
  ///
  /// In ar, this message translates to:
  /// **'لم تنجح'**
  String get failed;

  /// No description provided for @yourScore.
  ///
  /// In ar, this message translates to:
  /// **'درجتك'**
  String get yourScore;

  /// No description provided for @passingScore.
  ///
  /// In ar, this message translates to:
  /// **'درجة النجاح %'**
  String get passingScore;

  /// No description provided for @maxAttempts.
  ///
  /// In ar, this message translates to:
  /// **'عدد المحاولات'**
  String get maxAttempts;

  /// No description provided for @questionsCount.
  ///
  /// In ar, this message translates to:
  /// **'الأسئلة'**
  String get questionsCount;

  /// No description provided for @publish.
  ///
  /// In ar, this message translates to:
  /// **'منشور'**
  String get publish;

  /// No description provided for @redeem.
  ///
  /// In ar, this message translates to:
  /// **'استبدال'**
  String get redeem;

  /// No description provided for @redeemQuestion.
  ///
  /// In ar, this message translates to:
  /// **'تصرف نقاطك على البركة دي؟'**
  String get redeemQuestion;

  /// No description provided for @outOfStock.
  ///
  /// In ar, this message translates to:
  /// **'خلصت'**
  String get outOfStock;

  /// No description provided for @inStock.
  ///
  /// In ar, this message translates to:
  /// **'المتاح'**
  String get inStock;

  /// No description provided for @myRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلباتي'**
  String get myRequests;

  /// No description provided for @rewardRequests.
  ///
  /// In ar, this message translates to:
  /// **'طلبات للمراجعة'**
  String get rewardRequests;

  /// No description provided for @deliver.
  ///
  /// In ar, this message translates to:
  /// **'تم التسليم'**
  String get deliver;

  /// No description provided for @newReward.
  ///
  /// In ar, this message translates to:
  /// **'بركة جديدة'**
  String get newReward;

  /// No description provided for @titleArabic.
  ///
  /// In ar, this message translates to:
  /// **'العنوان بالعربي'**
  String get titleArabic;

  /// No description provided for @cost.
  ///
  /// In ar, this message translates to:
  /// **'السعر بالنقاط'**
  String get cost;

  /// No description provided for @stock.
  ///
  /// In ar, this message translates to:
  /// **'الكمية'**
  String get stock;

  /// No description provided for @deactivate.
  ///
  /// In ar, this message translates to:
  /// **'إخفاء من المتجر'**
  String get deactivate;

  /// No description provided for @earned.
  ///
  /// In ar, this message translates to:
  /// **'اتكسبت'**
  String get earned;

  /// No description provided for @locked.
  ///
  /// In ar, this message translates to:
  /// **'لسه'**
  String get locked;

  /// No description provided for @memoryMatch.
  ///
  /// In ar, this message translates to:
  /// **'لعبة الذاكرة'**
  String get memoryMatch;

  /// No description provided for @moves.
  ///
  /// In ar, this message translates to:
  /// **'المحاولات'**
  String get moves;

  /// No description provided for @wellDone.
  ///
  /// In ar, this message translates to:
  /// **'برافو عليك!'**
  String get wellDone;

  /// No description provided for @playAgain.
  ///
  /// In ar, this message translates to:
  /// **'العب تاني'**
  String get playAgain;

  /// No description provided for @newEvent.
  ///
  /// In ar, this message translates to:
  /// **'مناسبة جديدة'**
  String get newEvent;

  /// No description provided for @eventType.
  ///
  /// In ar, this message translates to:
  /// **'النوع'**
  String get eventType;

  /// No description provided for @evService.
  ///
  /// In ar, this message translates to:
  /// **'خدمة'**
  String get evService;

  /// No description provided for @evCamp.
  ///
  /// In ar, this message translates to:
  /// **'معسكر'**
  String get evCamp;

  /// No description provided for @evCeremony.
  ///
  /// In ar, this message translates to:
  /// **'احتفال'**
  String get evCeremony;

  /// No description provided for @evTraining.
  ///
  /// In ar, this message translates to:
  /// **'تدريب'**
  String get evTraining;

  /// No description provided for @evOther.
  ///
  /// In ar, this message translates to:
  /// **'أخرى'**
  String get evOther;

  /// No description provided for @date.
  ///
  /// In ar, this message translates to:
  /// **'التاريخ'**
  String get date;

  /// No description provided for @startTime.
  ///
  /// In ar, this message translates to:
  /// **'من الساعة (مثلاً 10:00)'**
  String get startTime;

  /// No description provided for @endTime.
  ///
  /// In ar, this message translates to:
  /// **'لحد الساعة'**
  String get endTime;

  /// No description provided for @location.
  ///
  /// In ar, this message translates to:
  /// **'المكان'**
  String get location;

  /// No description provided for @capacity.
  ///
  /// In ar, this message translates to:
  /// **'العدد'**
  String get capacity;

  /// No description provided for @publicEvent.
  ///
  /// In ar, this message translates to:
  /// **'ظاهرة للمخدومين وأولياء الأمور'**
  String get publicEvent;

  /// No description provided for @attend.
  ///
  /// In ar, this message translates to:
  /// **'هحضر'**
  String get attend;

  /// No description provided for @cancelAttend.
  ///
  /// In ar, this message translates to:
  /// **'إلغاء الحضور'**
  String get cancelAttend;

  /// No description provided for @full.
  ///
  /// In ar, this message translates to:
  /// **'كامل العدد'**
  String get full;

  /// No description provided for @newPrayer.
  ///
  /// In ar, this message translates to:
  /// **'طلبة صلاة جديدة'**
  String get newPrayer;

  /// No description provided for @prayerText.
  ///
  /// In ar, this message translates to:
  /// **'نصلي من أجل إيه؟'**
  String get prayerText;

  /// No description provided for @privatePrayer.
  ///
  /// In ar, this message translates to:
  /// **'خاصة (للخدام فقط)'**
  String get privatePrayer;

  /// No description provided for @answered.
  ///
  /// In ar, this message translates to:
  /// **'اتصلّى من أجلها'**
  String get answered;

  /// No description provided for @markAnswered.
  ///
  /// In ar, this message translates to:
  /// **'تعليم إنه اتصلّى'**
  String get markAnswered;

  /// No description provided for @reply.
  ///
  /// In ar, this message translates to:
  /// **'رد'**
  String get reply;

  /// No description provided for @newUser.
  ///
  /// In ar, this message translates to:
  /// **'مستخدم جديد'**
  String get newUser;

  /// No description provided for @role.
  ///
  /// In ar, this message translates to:
  /// **'الدور'**
  String get role;

  /// No description provided for @resetPassword.
  ///
  /// In ar, this message translates to:
  /// **'إعادة تعيين كلمة المرور'**
  String get resetPassword;

  /// No description provided for @activate.
  ///
  /// In ar, this message translates to:
  /// **'تفعيل'**
  String get activate;

  /// No description provided for @disable.
  ///
  /// In ar, this message translates to:
  /// **'إيقاف'**
  String get disable;

  /// No description provided for @disabled.
  ///
  /// In ar, this message translates to:
  /// **'موقوف'**
  String get disabled;

  /// No description provided for @family.
  ///
  /// In ar, this message translates to:
  /// **'العيلة'**
  String get family;

  /// No description provided for @averageXp.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الخبرة'**
  String get averageXp;

  /// No description provided for @progressTitle.
  ///
  /// In ar, this message translates to:
  /// **'تقدم الفصول'**
  String get progressTitle;

  /// No description provided for @instructorsReport.
  ///
  /// In ar, this message translates to:
  /// **'الخدام'**
  String get instructorsReport;

  /// No description provided for @tasksCompleted.
  ///
  /// In ar, this message translates to:
  /// **'مهام مكتملة'**
  String get tasksCompleted;

  /// No description provided for @quizAverage.
  ///
  /// In ar, this message translates to:
  /// **'متوسط الاختبارات %'**
  String get quizAverage;

  /// No description provided for @achievements.
  ///
  /// In ar, this message translates to:
  /// **'الإنجازات'**
  String get achievements;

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
