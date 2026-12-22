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
  String get emptyList => 'مفيش حاجة هنا لسه';

  @override
  String get add => 'إضافة';

  @override
  String get edit => 'تعديل';

  @override
  String get delete => 'حذف';

  @override
  String get cancel => 'إلغاء';

  @override
  String get confirmAction => 'تمام';

  @override
  String get done => 'تم';

  @override
  String get confirmDelete => 'تأكيد الحذف؟ مش هينفع ترجّعه.';

  @override
  String get temporaryPassword => 'كلمة مرور مؤقتة';

  @override
  String get shownOnce => 'اكتبها دلوقتي. مش هتظهر تاني.';

  @override
  String get invalidNumber => 'اكتب رقم';

  @override
  String get search => 'بحث';

  @override
  String get stPresent => 'حاضر';

  @override
  String get stAbsent => 'غايب';

  @override
  String get stLate => 'متأخر';

  @override
  String get stExcused => 'معذور';

  @override
  String get stPending => 'في الانتظار';

  @override
  String get stApproved => 'مقبول';

  @override
  String get stRejected => 'مرفوض';

  @override
  String get stFulfilled => 'اتسلّم';

  @override
  String get stCompleted => 'مكتمل';

  @override
  String get stInProgress => 'جاري';

  @override
  String get stPublished => 'منشور';

  @override
  String get stDraft => 'مسودة';

  @override
  String get points => 'النقاط';

  @override
  String get xp => 'نقاط الخبرة';

  @override
  String get level => 'المستوى';

  @override
  String get streak => 'أيام متتالية';

  @override
  String get lessonsDone => 'دروس مكتملة';

  @override
  String get quizzesPassed => 'اختبارات ناجحة';

  @override
  String get tasksApproved => 'مهام مقبولة';

  @override
  String get attendanceRate => 'نسبة الحضور %';

  @override
  String get totalStudents => 'المخدومين';

  @override
  String get totalInstructors => 'الخدام';

  @override
  String get totalParents => 'أولياء الأمور';

  @override
  String get totalClasses => 'الفصول';

  @override
  String get totalLessons => 'الدروس';

  @override
  String get activeUsers => 'نشطين الأسبوع ده';

  @override
  String get pendingGrading => 'مهام للمراجعة';

  @override
  String get pendingRedemptions => 'طلبات البركات';

  @override
  String get recentActivity => 'آخر النشاط';

  @override
  String get myChildren => 'أولادي';

  @override
  String get readingPlan => 'خطة القراءة';

  @override
  String get readToday => 'قريت النهارده';

  @override
  String get alreadyRead => 'خلصت النهارده';

  @override
  String get announcements => 'الإعلانات';

  @override
  String get newAnnouncement => 'إعلان جديد';

  @override
  String get title => 'العنوان';

  @override
  String get details => 'التفاصيل';

  @override
  String get className => 'الفصل';

  @override
  String get allClasses => 'الكل';

  @override
  String get notifications => 'الإشعارات';

  @override
  String get markAllRead => 'تعليم الكل كمقروء';

  @override
  String get completeProfile => 'كمّل بياناتك';

  @override
  String get completeProfileHint => 'املا البيانات دي مرة واحدة علشان تكمل';

  @override
  String get dateOfBirth => 'تاريخ الميلاد';

  @override
  String get father => 'الأب';

  @override
  String get mother => 'الأم';

  @override
  String get classesTitle => 'الفصول';

  @override
  String get parentsTitle => 'الوالدين';

  @override
  String get newStudent => 'مخدوم جديد';

  @override
  String get studentName => 'اسم المخدوم بالكامل';

  @override
  String get gender => 'النوع';

  @override
  String get male => 'ولد';

  @override
  String get female => 'بنت';

  @override
  String get motherName => 'اسم الأم';

  @override
  String get motherPhone => 'تليفون الأم';

  @override
  String get fatherName => 'اسم الأب';

  @override
  String get fatherPhone => 'تليفون الأب';

  @override
  String get newClass => 'فصل جديد';

  @override
  String get description => 'الوصف';

  @override
  String get gradeLevel => 'المرحلة';

  @override
  String get academicYear => 'سنة الخدمة (مثلاً 2026)';

  @override
  String get maxStudents => 'أقصى عدد';

  @override
  String get membersCount => 'المخدومين';

  @override
  String get addStudent => 'إضافة مخدوم';

  @override
  String get addInstructor => 'إضافة خادم';

  @override
  String get instructors => 'الخدام';

  @override
  String get remove => 'إزالة';

  @override
  String get markAttendance => 'تسجيل الحضور';

  @override
  String get attendanceCode => 'كود الحضور';

  @override
  String get generateCode => 'اعرض كود النهارده';

  @override
  String get enterCode => 'اكتب الكود من الخادم';

  @override
  String get sendCode => 'سجّل حضوري';

  @override
  String get codeValid => 'صالح لمدة 15 دقيقة';

  @override
  String get history => 'السجل';

  @override
  String get alreadyMarked =>
      'الحضور متسجّل النهارده بالفعل، ومفيش حاجة اتغيّرت.';

  @override
  String get chooseClass => 'اختار فصل';

  @override
  String get newLesson => 'درس جديد';

  @override
  String get content => 'نص الدرس';

  @override
  String get bibleReferences => 'الشواهد';

  @override
  String get attachments => 'المرفقات';

  @override
  String get startLesson => 'ابدأ الدرس';

  @override
  String get completeLesson => 'خلصت الدرس';

  @override
  String get xpReward => 'نقاط الخبرة';

  @override
  String get pointsReward => 'النقاط';

  @override
  String get newTask => 'مهمة جديدة';

  @override
  String get dueDate => 'آخر ميعاد';

  @override
  String get submitTask => 'ابعت إجابتك';

  @override
  String get yourAnswer => 'إجابتك';

  @override
  String get submissions => 'الإجابات';

  @override
  String get approve => 'قبول';

  @override
  String get reject => 'رفض';

  @override
  String get feedback => 'ملاحظات';

  @override
  String get newQuiz => 'اختبار جديد';

  @override
  String get addQuestion => 'إضافة سؤال';

  @override
  String get question => 'السؤال';

  @override
  String get correctAnswer => 'الإجابة الصحيحة';

  @override
  String get wrongAnswer => 'إجابة غلط';

  @override
  String get startQuiz => 'ابدأ الاختبار';

  @override
  String get submitQuiz => 'إنهاء';

  @override
  String get passed => 'ناجح';

  @override
  String get failed => 'لم تنجح';

  @override
  String get yourScore => 'درجتك';

  @override
  String get passingScore => 'درجة النجاح %';

  @override
  String get maxAttempts => 'عدد المحاولات';

  @override
  String get questionsCount => 'الأسئلة';

  @override
  String get publish => 'منشور';

  @override
  String get redeem => 'استبدال';

  @override
  String get redeemQuestion => 'تصرف نقاطك على البركة دي؟';

  @override
  String get outOfStock => 'خلصت';

  @override
  String get inStock => 'المتاح';

  @override
  String get myRequests => 'طلباتي';

  @override
  String get rewardRequests => 'طلبات للمراجعة';

  @override
  String get deliver => 'تم التسليم';

  @override
  String get newReward => 'بركة جديدة';

  @override
  String get titleArabic => 'العنوان بالعربي';

  @override
  String get cost => 'السعر بالنقاط';

  @override
  String get stock => 'الكمية';

  @override
  String get deactivate => 'إخفاء من المتجر';

  @override
  String get earned => 'اتكسبت';

  @override
  String get locked => 'لسه';

  @override
  String get memoryMatch => 'لعبة الذاكرة';

  @override
  String get moves => 'المحاولات';

  @override
  String get wellDone => 'برافو عليك!';

  @override
  String get playAgain => 'العب تاني';

  @override
  String get newEvent => 'مناسبة جديدة';

  @override
  String get eventType => 'النوع';

  @override
  String get evService => 'خدمة';

  @override
  String get evCamp => 'معسكر';

  @override
  String get evCeremony => 'احتفال';

  @override
  String get evTraining => 'تدريب';

  @override
  String get evOther => 'أخرى';

  @override
  String get date => 'التاريخ';

  @override
  String get startTime => 'من الساعة (مثلاً 10:00)';

  @override
  String get endTime => 'لحد الساعة';

  @override
  String get location => 'المكان';

  @override
  String get capacity => 'العدد';

  @override
  String get publicEvent => 'ظاهرة للمخدومين وأولياء الأمور';

  @override
  String get attend => 'هحضر';

  @override
  String get cancelAttend => 'إلغاء الحضور';

  @override
  String get full => 'كامل العدد';

  @override
  String get newPrayer => 'طلبة صلاة جديدة';

  @override
  String get prayerText => 'نصلي من أجل إيه؟';

  @override
  String get privatePrayer => 'خاصة (للخدام فقط)';

  @override
  String get answered => 'اتصلّى من أجلها';

  @override
  String get markAnswered => 'تعليم إنه اتصلّى';

  @override
  String get reply => 'رد';

  @override
  String get newUser => 'مستخدم جديد';

  @override
  String get role => 'الدور';

  @override
  String get resetPassword => 'إعادة تعيين كلمة المرور';

  @override
  String get activate => 'تفعيل';

  @override
  String get disable => 'إيقاف';

  @override
  String get disabled => 'موقوف';

  @override
  String get family => 'العيلة';

  @override
  String get averageXp => 'متوسط الخبرة';

  @override
  String get progressTitle => 'تقدم الفصول';

  @override
  String get instructorsReport => 'الخدام';

  @override
  String get tasksCompleted => 'مهام مكتملة';

  @override
  String get quizAverage => 'متوسط الاختبارات %';

  @override
  String get achievements => 'الإنجازات';

  @override
  String welcome(String name) {
    return 'أهلاً يا $name';
  }
}
