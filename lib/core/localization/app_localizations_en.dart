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
  String get newStudent => 'New child';

  @override
  String get studentName => 'Child\'s full name';

  @override
  String get gender => 'Gender';

  @override
  String get male => 'Male';

  @override
  String get female => 'Female';

  @override
  String get motherName => 'Mother\'s name';

  @override
  String get motherPhone => 'Mother\'s phone';

  @override
  String get fatherName => 'Father\'s name';

  @override
  String get fatherPhone => 'Father\'s phone';

  @override
  String get newClass => 'New class';

  @override
  String get description => 'Description';

  @override
  String get gradeLevel => 'Grade';

  @override
  String get academicYear => 'Academic year (e.g. 2026)';

  @override
  String get maxStudents => 'Maximum children';

  @override
  String get membersCount => 'Children';

  @override
  String get addStudent => 'Add a child';

  @override
  String get addInstructor => 'Add an instructor';

  @override
  String get instructors => 'Instructors';

  @override
  String get remove => 'Remove';

  @override
  String get markAttendance => 'Mark attendance';

  @override
  String get attendanceCode => 'Attendance code';

  @override
  String get generateCode => 'Show today\'s code';

  @override
  String get enterCode => 'Enter the code from your instructor';

  @override
  String get sendCode => 'Record my attendance';

  @override
  String get codeValid => 'Valid for 15 minutes';

  @override
  String get history => 'History';

  @override
  String get alreadyMarked => 'Already recorded today; nothing was changed.';

  @override
  String get chooseClass => 'Choose a class';

  @override
  String get newLesson => 'New lesson';

  @override
  String get content => 'Lesson text';

  @override
  String get bibleReferences => 'Bible references';

  @override
  String get attachments => 'Attachments';

  @override
  String get startLesson => 'Start lesson';

  @override
  String get completeLesson => 'I finished it';

  @override
  String get xpReward => 'XP reward';

  @override
  String get pointsReward => 'Points reward';

  @override
  String get newTask => 'New task';

  @override
  String get dueDate => 'Due date';

  @override
  String get submitTask => 'Send answer';

  @override
  String get yourAnswer => 'Your answer';

  @override
  String get submissions => 'Submissions';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get feedback => 'Feedback';

  @override
  String get newQuiz => 'New quiz';

  @override
  String get addQuestion => 'Add question';

  @override
  String get question => 'Question';

  @override
  String get correctAnswer => 'Correct answer';

  @override
  String get wrongAnswer => 'Wrong answer';

  @override
  String get startQuiz => 'Start quiz';

  @override
  String get submitQuiz => 'Finish';

  @override
  String get passed => 'Passed';

  @override
  String get failed => 'Not passed';

  @override
  String get yourScore => 'Your score';

  @override
  String get passingScore => 'Passing score %';

  @override
  String get maxAttempts => 'Attempts allowed';

  @override
  String get questionsCount => 'Questions';

  @override
  String get publish => 'Published';

  @override
  String get redeem => 'Redeem';

  @override
  String get redeemQuestion => 'Spend your points on this?';

  @override
  String get outOfStock => 'Out of stock';

  @override
  String get inStock => 'In stock';

  @override
  String get myRequests => 'My requests';

  @override
  String get rewardRequests => 'Requests to review';

  @override
  String get deliver => 'Delivered';

  @override
  String get newReward => 'New reward';

  @override
  String get titleArabic => 'Arabic title';

  @override
  String get cost => 'Cost in points';

  @override
  String get stock => 'Quantity';

  @override
  String get deactivate => 'Remove from store';

  @override
  String get earned => 'Earned';

  @override
  String get locked => 'Not yet';

  @override
  String get memoryMatch => 'Memory match';

  @override
  String get moves => 'Moves';

  @override
  String get wellDone => 'Well done!';

  @override
  String get playAgain => 'Play again';

  @override
  String get newEvent => 'New event';

  @override
  String get eventType => 'Type';

  @override
  String get evService => 'Service';

  @override
  String get evCamp => 'Camp';

  @override
  String get evCeremony => 'Ceremony';

  @override
  String get evTraining => 'Training';

  @override
  String get evOther => 'Other';

  @override
  String get date => 'Date';

  @override
  String get startTime => 'Starts at (e.g. 10:00)';

  @override
  String get endTime => 'Ends at';

  @override
  String get location => 'Place';

  @override
  String get capacity => 'Capacity';

  @override
  String get publicEvent => 'Visible to children and parents';

  @override
  String get attend => 'I\'ll attend';

  @override
  String get cancelAttend => 'Cancel';

  @override
  String get full => 'Full';

  @override
  String get newPrayer => 'New prayer request';

  @override
  String get prayerText => 'What shall we pray for?';

  @override
  String get privatePrayer => 'Private (servants only)';

  @override
  String get answered => 'Prayed for';

  @override
  String get markAnswered => 'Mark as prayed for';

  @override
  String get reply => 'Reply';

  @override
  String get newUser => 'New user';

  @override
  String get role => 'Role';

  @override
  String get resetPassword => 'Reset password';

  @override
  String get activate => 'Activate';

  @override
  String get disable => 'Disable';

  @override
  String get disabled => 'Disabled';

  @override
  String get family => 'Family';

  @override
  String get averageXp => 'Average XP';

  @override
  String get progressTitle => 'Progress by class';

  @override
  String get instructorsReport => 'Instructors';

  @override
  String get tasksCompleted => 'Tasks completed';

  @override
  String get quizAverage => 'Quiz average %';

  @override
  String get achievements => 'Achievements';

  @override
  String welcome(String name) {
    return 'Welcome, $name';
  }
}
