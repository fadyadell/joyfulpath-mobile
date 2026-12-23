// Drives the main actions of each role through the real UI against a REAL
// backend, in an order where later steps use what earlier ones made:
// admin (user, class, event, reward) -> instructor (lesson, task, quiz, code)
// -> student (check in, lesson, task, quiz, RSVP, redeem, prayer, game)
// -> instructor (review, reward request, register) -> parent -> priest.
//
// Run against a local dev API seeded with the demo seed (never production),
// one file at a time so the throttle is not shared:
//   flutter test test_live --concurrency=1 \
//     --dart-define=LIVE_API=http://localhost:3001/api
// Override the class test_student and test_instructor share with
// --dart-define=LIVE_CLASS=... (default: the demo seed's class).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';
import 'package:joyfulpath_mobile/core/routing/nav_items.dart';
import 'package:joyfulpath_mobile/core/utils/role_label.dart';
import 'package:material_ui/material_ui.dart';

import '../test/features/login_flow_test.dart' show pickRole;
import 'harness.dart';

const seedClass = String.fromEnvironment('LIVE_CLASS',
    defaultValue: 'St. George Class (Grade 5)');

/// Makes this run's rows unique, so reruns do not trip over old data.
final stamp = '${DateTime.now().millisecondsSinceEpoch % 100000000}';
final lessonTitle = 'درس $stamp';
final taskTitle = 'مهمة $stamp';
final quizTitle = 'اختبار $stamp';
final rightAnswer = 'صح $stamp';
final eventTitle = 'مناسبة $stamp';
final rewardTitle = 'بركة $stamp';
final prayerText = 'صلاة $stamp';

/// Set by the instructor, used by the student.
String? attendanceCode;

/// Whether the student's redemption went through (the backend allows two a
/// month), so the instructor has a request to handle.
var redeemed = false;

void live(String name, Future<void> Function(WidgetTester tester) body) =>
    testWidgets(name, (tester) async {
      if (api.isEmpty) {
        markTestSkipped('set --dart-define=LIVE_API');
        return;
      }
      await body(tester);
    }, timeout: const Timeout(Duration(minutes: 10)));

void main() {
  // flutter_test replaces HttpClient with a fake that answers 400; use the real one.
  setUpAll(() => HttpOverrides.global = null);

  live('admin: users, a class, an event and a reward', (t) async {
    final s = Live();
    await s.start(t, UserRole.admin);
    expect(find.byType(NavigationBar), findsOneWidget,
        reason: 'login failed: ${s.failures}');
    final first = 'Live$stamp';
    final username = 'live_$stamp';
    String? resetTo;

    await s.run(t, 'create user', () async {
      await s.open(t, NavSection.users);
      await s.tap(t, find.byType(FloatingActionButton));
      await fill(t, 'username', username);
      await fill(t, 'firstName', first);
      await fill(t, 'lastName', 'Test');
      await choose(t, 'role', roleLabel(ar, UserRole.student));
      await s.save(t);
      final shown = t.widget<SelectableText>(find.descendant(
          of: find.byType(AlertDialog), matching: find.byType(SelectableText)));
      expect(shown.data, contains(username));
      final temp = shown.data!.split('\n')[1].split(': ').last.trim();
      expect(temp.length, greaterThanOrEqualTo(8),
          reason: 'temporary password shown: ${shown.data}');
      await s.tap(t, find.text(ar.confirmAction));
    });

    await s.run(t, 'find, reset password, disable and enable', () async {
      await t.enterText(find.byType(TextField).first, first);
      await t.pump(const Duration(milliseconds: 500));
      await s.settle(t);
      final row = find.text('$first Test');
      expect(row, findsOneWidget, reason: 'search by name');
      Future<void> menu(String item) async {
        await s.tap(t, inCard(row, find.byType(PopupMenuButton<String>)));
        await s.tap(t, find.text(item).last);
      }

      await menu(ar.resetPassword);
      await s.tap(t, find.text(ar.confirmAction).last); // confirm
      expect(find.text(ar.temporaryPassword), findsOneWidget);
      resetTo = t
          .widget<SelectableText>(find.descendant(
              of: find.byType(AlertDialog),
              matching: find.byType(SelectableText)))
          .data!
          .split('\n')[1]
          .split(': ')
          .last
          .trim();
      await s.tap(t, find.text(ar.confirmAction).last); // close credentials
      await menu(ar.disable);
      expect(inCard(row, find.textContaining(ar.disabled)), findsOneWidget);
      await menu(ar.activate);
      expect(inCard(row, find.textContaining(ar.disabled)), findsNothing);
    });

    await s.run(t, 'create class', () async {
      await s.open(t, NavSection.classes);
      await s.tap(t, find.byType(FloatingActionButton));
      await fill(t, 'name', 'فصل $stamp');
      await s.save(t);
      await reveal(t, find.text('فصل $stamp'));
    });

    await s.run(t, 'create event', () async {
      await s.open(t, NavSection.events);
      await s.tap(t, find.byType(FloatingActionButton));
      await fill(t, 'title', eventTitle);
      await fill(t, 'description', 'Live test');
      await pickDate(t, 'date', daysAhead: 2);
      await fill(t, 'time', '10:00');
      await fill(t, 'endTime', '12:00');
      await fill(t, 'location', 'Hall');
      await fill(t, 'maxCapacity', '50');
      await s.save(t);
      await reveal(t, find.text(eventTitle));
    });

    await s.run(t, 'create reward', () async {
      await s.open(t, NavSection.rewards);
      await s.tap(t, find.byType(FloatingActionButton));
      await fill(t, 'title', rewardTitle);
      await fill(t, 'pointsCost', '1');
      await fill(t, 'stock', '5');
      await s.save(t);
      await reveal(t, find.text(rewardTitle));
    });

    await s.run(t, 'the new user signs in with the reset password', () async {
      expect(resetTo, isNotNull, reason: 'the reset step failed');
      await s.tap(t, find.byTooltip(ar.signOut));
      await t.enterText(find.byType(TextFormField).at(0), username);
      await t.enterText(find.byType(TextFormField).at(1), resetTo!);
      await pickRole(t, UserRole.student);
      await s.tap(t, find.text('دخول'));
      // A temporary password has to be changed before anything else.
      expect(find.text(ar.mustChangePassword), findsOneWidget);
    });

    await s.finish(t, 'admin');
  });

  live('instructor: lesson, task, quiz and attendance code', (t) async {
    final s = Live();
    await s.start(t, UserRole.instructor);
    expect(find.byType(NavigationBar), findsOneWidget,
        reason: 'login failed: ${s.failures}');

    await s.run(t, 'create lesson', () async {
      await s.open(t, NavSection.lessons);
      await s.tap(t, find.byType(FloatingActionButton));
      await choose(t, 'classId', seedClass);
      await fill(t, 'title', lessonTitle);
      await fill(t, 'content', 'نص الدرس للتجربة');
      await s.save(t);
      await reveal(t, find.text(lessonTitle));
    });

    await s.run(t, 'create task with a due date', () async {
      await s.open(t, NavSection.tasks);
      await s.tap(t, find.byType(FloatingActionButton));
      await choose(t, 'classId', seedClass);
      await fill(t, 'title', taskTitle);
      await fill(t, 'description', 'اكتب آية');
      await pickDate(t, 'dueDate', daysAhead: 3);
      await s.save(t);
      await reveal(t, find.text(taskTitle));
    });

    await s.run(t, 'create quiz and its question', () async {
      await s.open(t, NavSection.quizzes);
      await s.tap(t, find.byType(FloatingActionButton));
      await choose(t, 'classId', seedClass);
      await fill(t, 'title', quizTitle);
      await s.save(t);
      final row = find.text(quizTitle);
      await reveal(t, row);
      await s.tap(t, inCard(row, find.byTooltip(ar.addQuestion)));
      await fill(t, 'questionText', 'مين بنى الفلك؟');
      await fill(t, 'correct', rightAnswer);
      await fill(t, 'wrong1', 'موسى');
      await s.save(t);
      await reveal(t, row);
      expect(inCard(row, find.textContaining('${ar.questionsCount}: 1')),
          findsOneWidget);
    });

    await s.run(t, 'show attendance code', () async {
      await s.open(t, NavSection.attendance);
      await s.tap(t, find.text(seedClass));
      await s.tap(t, find.text(ar.generateCode));
      final code = t.widget<SelectableText>(find.descendant(
          of: find.byType(AlertDialog), matching: find.byType(SelectableText)));
      attendanceCode = code.data;
      expect(attendanceCode, isNotEmpty);
      expect(attendanceCode,
          (s.responses['POST /api/attendance/qr/generate'] as Map?)?['token']);
    });

    await s.finish(t, 'instructor');
  });

  live('student: check in, learn, submit, quiz, RSVP, redeem, pray, play',
      (t) async {
    final s = Live();
    await s.start(t, UserRole.student);
    if (find.text(ar.completeProfile).evaluate().isNotEmpty) {
      await s.run(t, 'complete profile', () async {
        await s.tap(t, find.text(ar.completeProfile).last);
        await pickDate(t, 'dateOfBirth', daysAhead: 0);
        await fill(t, 'phone', '01000000000');
        await fill(t, 'address', 'Cairo');
        await fill(t, 'school', 'School');
        await fill(t, 'schoolYear', '5');
        await s.save(t);
      });
    }
    expect(find.byType(NavigationBar), findsOneWidget,
        reason: 'login failed: ${s.failures}');

    await s.run(t, 'check in with the code', () async {
      expect(attendanceCode, isNotNull, reason: 'the instructor step failed');
      await s.open(t, NavSection.attendance);
      await s.tap(t, find.text(ar.sendCode));
      await fill(t, 'token', attendanceCode!);
      await s.save(t);
      expect(find.text(ar.enterCode), findsNothing, reason: 'form closed');
    });

    await s.run(t, 'start and complete the lesson', () async {
      await s.open(t, NavSection.lessons);
      await s.tap(t, find.text(lessonTitle));
      await s.tap(t, find.text(ar.startLesson));
      await s.tap(t, find.text(ar.completeLesson));
      await back(t);
      await s.settle(t);
      expect(inCard(find.text(lessonTitle), find.textContaining(ar.stCompleted)),
          findsOneWidget);
    });

    await s.run(t, 'submit the task', () async {
      await s.open(t, NavSection.tasks);
      await s.tap(t, find.text(taskTitle));
      await fill(t, 'content', 'إجابتي $stamp');
      await s.save(t);
      expect(inCard(find.text(taskTitle), find.textContaining(ar.stPending)),
          findsOneWidget);
    });

    await s.run(t, 'take the quiz and pass', () async {
      await s.open(t, NavSection.quizzes);
      await s.tap(t, find.text(quizTitle));
      await s.tap(t, find.text(ar.confirmAction).last);
      await s.tap(t, find.text(rightAnswer));
      await s.tap(t, find.text(ar.submitQuiz));
      expect(find.text(ar.passed), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
      await back(t);
      await s.settle(t);
    });

    await s.run(t, 'RSVP to the event', () async {
      await s.open(t, NavSection.events);
      final title = find.text(eventTitle);
      await reveal(t, title);
      await s.tap(t, inCard(title, find.text(ar.attend)));
      expect(inCard(title, find.text(ar.cancelAttend)), findsOneWidget);
    });

    await s.run(t, 'redeem a reward', () async {
      // Two requests a month; a refusal says so and is not an app error.
      s.allow = (line) => line.contains('/store/redeem/') && line.contains('400');
      await s.open(t, NavSection.store);
      final title = find.text(rewardTitle);
      await reveal(t, title);
      await s.tap(t, inCard(title, find.text(ar.redeem)));
      await s.tap(t, find.text(ar.confirmAction).last);
      redeemed = s.notes.every((n) => !n.contains('/store/redeem/'));
      if (redeemed) {
        await s.tap(t, find.text(ar.myRequests));
        await reveal(t, find.text(rewardTitle));
        await back(t);
        await s.settle(t);
      }
    });

    await s.run(t, 'send a prayer request', () async {
      await s.open(t, NavSection.prayers);
      await s.tap(t, find.byType(FloatingActionButton));
      await fill(t, 'body', prayerText);
      await s.save(t);
      await reveal(t, find.text(prayerText));
    });

    await s.run(t, 'play memory match to the end', () async {
      await s.open(t, NavSection.games);
      IconData? face(int i) => t
          .widget<Icon>(find.descendant(
              of: find.byKey(Key('card-$i')), matching: find.byType(Icon)))
          .icon;
      Future<void> flip(int i) async {
        await reveal(t, find.byKey(Key('card-$i')));
        await t.tap(find.byKey(Key('card-$i')));
        await t.pump();
      }

      // Look at every card two by two, then match the pairs.
      final seen = <int, IconData?>{};
      for (var i = 0; i < 12; i += 2) {
        await flip(i);
        await flip(i + 1);
        seen[i] = face(i);
        seen[i + 1] = face(i + 1);
        await t.pump(const Duration(milliseconds: 900));
      }
      final matched = {
        for (var i = 0; i < 12; i += 2)
          if (seen[i] == seen[i + 1]) ...[i, i + 1],
      };
      final left = [for (var i = 0; i < 12; i++) if (!matched.contains(i)) i];
      while (left.isNotEmpty) {
        final a = left.removeAt(0);
        final b = left.firstWhere((j) => seen[j] == seen[a]);
        left.remove(b);
        await flip(a);
        await flip(b);
      }
      await s.settle(t);
      expect(find.text(ar.wellDone), findsOneWidget);
      expect(find.text(ar.playAgain), findsOneWidget);
    });

    await s.finish(t, 'student');
  });

  live('instructor: review the submission, a reward request, the register',
      (t) async {
    final s = Live();
    await s.start(t, UserRole.instructor);
    expect(find.byType(NavigationBar), findsOneWidget,
        reason: 'login failed: ${s.failures}');

    await s.run(t, 'accept the submission', () async {
      await s.open(t, NavSection.tasks);
      await s.tap(t, find.text(ar.submissions));
      final row = find.textContaining(taskTitle);
      await reveal(t, row);
      await s.tap(t, inCard(row, find.text(ar.approve)));
      await fill(t, 'feedback', 'برافو');
      await s.save(t);
      expect(inCard(row, find.textContaining(ar.stApproved)), findsOneWidget);
      expect(inCard(row, find.text(ar.approve)), findsNothing);
    });

    await s.run(t, 'reject the reward request (refunds the points)', () async {
      if (!redeemed) {
        s.notes.add('no redemption this run (monthly limit), nothing to handle');
        return;
      }
      await s.open(t, NavSection.store);
      await s.tap(t, find.text(ar.rewardRequests));
      final row = find.text(rewardTitle);
      await reveal(t, row);
      await s.tap(t, inCard(row, find.byTooltip(ar.reject)));
      await s.tap(t, find.text(ar.confirmAction).last);
      expect(row, findsNothing, reason: 'handled requests leave the list');
    });

    await s.run(t, 'mark the register', () async {
      await s.open(t, NavSection.attendance);
      await s.tap(t, find.text(seedClass));
      await s.tap(t, find.text(ar.markAttendance));
      await s.tap(t, find.text(ar.save).last);
      expect(find.text(ar.markAttendance), findsWidgets,
          reason: 'back on the class page');
    });

    await s.run(t, "reply to the student's prayer and mark it answered",
        () async {
      await s.open(t, NavSection.prayers);
      final row = find.text(prayerText);
      await reveal(t, row);
      await s.tap(t, inCard(row, find.byType(PopupMenuButton<String>)));
      await s.tap(t, find.text(ar.reply).last);
      await fill(t, 'response', 'نصلي معاك');
      await s.save(t);
      await reveal(t, row);
      await s.tap(t, inCard(row, find.byType(PopupMenuButton<String>)));
      await s.tap(t, find.text(ar.markAnswered).last);
      await reveal(t, row);
      expect(inCard(row, find.byIcon(Icons.check_circle)), findsOneWidget);
    });

    await s.finish(t, 'instructor review');
  });

  live('parent: children, a child, attendance and reports', (t) async {
    final s = Live();
    await s.start(t, UserRole.parent);
    expect(find.byType(NavigationBar), findsOneWidget,
        reason: 'login failed: ${s.failures}');

    Future<void> openChild(String where) async {
      final child = find.byIcon(Icons.child_care);
      expect(child, findsWidgets, reason: 'children listed on $where');
      await s.tap(t, child.first);
      expect(find.text(ar.navAttendance), findsWidgets);
      expect(find.text(ar.navQuizzes), findsOneWidget,
          reason: 'the report block loaded');
      await back(t);
      await s.settle(t);
    }

    await s.run(t, 'children on the home page', () async {
      expect(find.text(ar.myChildren), findsOneWidget);
      await openChild('home');
    });
    await s.run(t, 'attendance page', () async {
      await s.open(t, NavSection.attendance);
      expect(find.textContaining(ar.attendanceRate), findsWidgets);
      await openChild('attendance');
    });
    await s.run(t, 'reports page', () async {
      await s.open(t, NavSection.reports);
      await s.tap(t, find.byIcon(Icons.bar_chart).first);
      expect(find.text(ar.navQuizzes), findsOneWidget);
      await back(t);
      await s.settle(t);
    });

    await s.finish(t, 'parent');
  });

  live('priest: families search, class progress, instructors', (t) async {
    final s = Live();
    await s.start(t, UserRole.priest);
    expect(find.byType(NavigationBar), findsOneWidget,
        reason: 'login failed: ${s.failures}');

    await s.run(t, 'search families', () async {
      await s.open(t, NavSection.families);
      final tiles = find.byType(ExpansionTile);
      expect(tiles, findsWidgets, reason: 'families listed');
      final name = (t.widget<ExpansionTile>(tiles.first).title as Text).data!;
      final term = name.split(' ').first;
      await t.enterText(find.byType(TextField).first, term);
      await t.pump(const Duration(milliseconds: 500));
      await s.settle(t);
      expect(find.text(name), findsWidgets, reason: 'search "$term"');
      await s.tap(t, find.text(name));
      expect(find.byIcon(Icons.child_care), findsWidgets,
          reason: 'children under the family');
    });
    await s.run(t, 'class progress', () async {
      await s.open(t, NavSection.progress);
      expect(find.text(seedClass), findsWidgets);
    });
    await s.run(t, 'instructors report', () async {
      await s.open(t, NavSection.reports);
      expect(find.text(ar.instructorsReport), findsOneWidget);
      expect(find.byIcon(Icons.person), findsWidgets);
    });

    await s.finish(t, 'priest');
  });
}
