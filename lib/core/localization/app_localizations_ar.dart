// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'نوصل و نوصل';

  @override
  String get loginTitle => 'تسجيل الدخول';

  @override
  String get username => 'اسم المستخدم أو البريد';

  @override
  String get password => 'كلمة المرور';

  @override
  String get signIn => 'دخول';

  @override
  String get requiredField => 'الحقل ده مطلوب';

  @override
  String get roleOptional => 'الدور (اختياري)';

  @override
  String get roleAny => 'حسب حسابي';

  @override
  String get rolePriest => 'أبونا';

  @override
  String get roleAdmin => 'مسؤول';

  @override
  String get roleInstructor => 'خادم';

  @override
  String get roleParent => 'ولي أمر';

  @override
  String get roleStudent => 'طالب';

  @override
  String get errInvalidCredentials => 'اسم المستخدم أو كلمة المرور غلط';

  @override
  String get errNetwork => 'مفيش اتصال بالإنترنت. جرّب تاني';

  @override
  String get errTimeout => 'الاتصال أخد وقت طويل. جرّب تاني';

  @override
  String get errServer => 'في مشكلة في السيرفر. جرّب بعد شوية';

  @override
  String get errUnknown => 'حصلت مشكلة غير متوقعة';

  @override
  String get sessionExpired => 'انتهت الجلسة. سجّل دخولك تاني';

  @override
  String get signOut => 'تسجيل الخروج';

  @override
  String get switchAccount => 'تبديل الحساب';

  @override
  String get addAccount => 'إضافة حساب';

  @override
  String get retry => 'جرّب تاني';

  @override
  String get comingSoon => 'الجزء ده هيتضاف قريب';

  @override
  String get save => 'حفظ';

  @override
  String get profileSaved => 'تم حفظ البيانات';

  @override
  String get changePassword => 'تغيير كلمة المرور';

  @override
  String get currentPassword => 'كلمة المرور الحالية';

  @override
  String get newPassword => 'كلمة المرور الجديدة';

  @override
  String get confirmPassword => 'تأكيد كلمة المرور الجديدة';

  @override
  String get passwordChanged => 'تم تغيير كلمة المرور';

  @override
  String get mustChangePassword => 'غيّر كلمة المرور المؤقتة علشان تكمل';

  @override
  String passwordTooShort(int min) {
    return 'لازم $min حروف على الأقل';
  }

  @override
  String get passwordSame => 'اختار كلمة مرور مختلفة عن الحالية';

  @override
  String get passwordMismatch => 'كلمتين المرور مش زي بعض';

  @override
  String get errCurrentPassword => 'كلمة المرور الحالية غلط';

  @override
  String get errEmailTaken => 'البريد ده مستخدم قبل كده';

  @override
  String get invalidEmail => 'اكتب بريد صحيح';

  @override
  String get displayName => 'الاسم الظاهر';

  @override
  String get firstName => 'الاسم الأول';

  @override
  String get lastName => 'اسم العائلة';

  @override
  String get email => 'البريد الإلكتروني';

  @override
  String get phone => 'رقم التليفون';

  @override
  String get address => 'العنوان';

  @override
  String get school => 'المدرسة';

  @override
  String get schoolYear => 'السنة الدراسية';

  @override
  String get navDashboard => 'الرئيسية';

  @override
  String get navUsers => 'المستخدمين';

  @override
  String get navClasses => 'فصول مدارس الأحد';

  @override
  String get navStudents => 'المخدومين';

  @override
  String get navFamilies => 'العائلات';

  @override
  String get navLessons => 'دروس مدارس الأحد';

  @override
  String get navTasks => 'المهام';

  @override
  String get navQuizzes => 'الاختبارات';

  @override
  String get navAttendance => 'تسجيل الحضور';

  @override
  String get navEvents => 'مناسبات الكنيسة';

  @override
  String get navGames => 'مركز الألعاب والتعليم';

  @override
  String get navStore => 'متجر البركات';

  @override
  String get navRewards => 'البركات';

  @override
  String get navGamification => 'البركات والتقدم';

  @override
  String get navPrayers => 'طلبات الصلاة';

  @override
  String get navLeaderboard => 'ترتيب المخدومين';

  @override
  String get navBadges => 'الشارات';

  @override
  String get navProgress => 'التقدم';

  @override
  String get navReports => 'تقارير التقدم';

  @override
  String get navAnalytics => 'التحليلات';

  @override
  String get navProfile => 'الملف الشخصي';

  @override
  String get navMore => 'المزيد';

  @override
  String welcome(String name) {
    return 'أهلاً يا $name';
  }
}
