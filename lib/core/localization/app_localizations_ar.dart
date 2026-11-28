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
  String welcome(String name) {
    return 'أهلاً يا $name';
  }
}
