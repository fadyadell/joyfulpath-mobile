import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';
import 'package:joyfulpath_mobile/core/localization/app_localizations_ar.dart';
import 'package:joyfulpath_mobile/core/routing/nav_items.dart';
import 'package:joyfulpath_mobile/shared/widgets/tactile_button.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app.dart';
import '../helpers/fakes.dart';

/// Answers from [routes], keyed `METHOD /path` (query ignored) or by the
/// exact path with its query; anything else gets `{}`.
FakeAdapter fakeApi(Map<String, Object> routes) => FakeAdapter((o) {
      final bare = o.path.split('?').first;
      final body = routes[o.path] ??
          routes['${o.method} $bare'] ??
          <String, Object>{};
      return jsonBody(jsonEncode(body), 200);
    });

/// Signs in as [role] and opens [section].
Future<void> openSection(WidgetTester tester, UserRole role,
    NavSection section, FakeAdapter adapter) async {
  // Tall, so long forms fit without scrolling.
  tester.view.physicalSize = const Size(400, 1600);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final store = MemorySessionStore();
  await store.save(sessionFor(role));
  await tester.pumpWidget(appWith(store, adapter));
  await tester.pumpAndSettle();
  GoRouter.of(tester.element(find.byType(NavigationBar))).go(section.path);
  await tester.pumpAndSettle();
}

/// The app runs in Arabic in tests.
final ar = AppLocalizationsAr();

RequestOptions sent(FakeAdapter adapter, String method, String path) =>
    adapter.requests.singleWhere((r) => r.method == method && r.path == path);

Future<void> save(WidgetTester tester) async {
  await tester.tap(find.text('حفظ'));
  await tester.pumpAndSettle();
}

const kid = {'id': 's1', 'firstName': 'مينا', 'lastName': 'عادل'};
const teacher = {'id': 'i1', 'firstName': 'بطرس', 'lastName': 'مرقس'};

/// The real `GET /classes/:id` shape: children and instructors share
/// `members[]`.
const classRow = {
  'id': 'c1',
  'name': 'فصل مارجرجس',
  'academicYear': '2026',
  'members': [
    {'id': 'm1', 'userId': 's1', 'role': 'student', 'user': kid},
    {'id': 'm2', 'userId': 'i1', 'role': 'instructor', 'user': teacher},
  ],
};

void main() {
  group('classes', () {
    testWidgets('a new class is sent with its academic year',
        (tester) async {
      final api = fakeApi({'GET /classes': [classRow]});
      await openSection(tester, UserRole.admin, NavSection.classes, api);
      expect(find.textContaining(': 1'), findsOneWidget,
          reason: 'one child among the members');

      await tester.tap(find.byTooltip('إضافة'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('field-name')), 'فصل');
      await save(tester);

      expect(sent(api, 'POST', '/classes').data, {
        'name': 'فصل',
        'academicYear': '${DateTime.now().year}',
      });
    });

    testWidgets('instructors are listed but cannot be added or removed',
        (tester) async {
      final api = fakeApi({
        'GET /classes': [classRow],
        'GET /classes/c1': classRow,
      });
      await openSection(tester, UserRole.instructor, NavSection.classes, api);
      await tester.tap(find.text('فصل مارجرجس'));
      await tester.pumpAndSettle();

      expect(find.text('بطرس مرقس'), findsOneWidget);
      expect(find.text('إضافة خادم'), findsNothing);
      expect(find.byIcon(Icons.person_remove), findsOneWidget);

      await tester.tap(find.byIcon(Icons.person_remove));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تمام'));
      await tester.pumpAndSettle();
      sent(api, 'DELETE', '/classes/c1/students/s1');
    });
  });

  group('students', () {
    const listed = {
      'data': [
        {...kid, 'username': 'mina', 'totalXp': 40},
      ],
      'total': 1,
      'skip': 0,
      'take': 200,
    };

    testWidgets('a new child is sent with a username and its logins shown',
        (tester) async {
      final api = fakeApi({
        'GET /students': listed,
        'GET /classes': [classRow],
        'POST /students': {
          'id': 's2',
          'username': 'kid2',
          'temporaryPassword': 'Abc23456xy',
          'parentCredentials': [
            {'username': 'mother_0100', 'temporaryPassword': 'Pqr23456xy'},
          ],
        },
      });
      await openSection(tester, UserRole.priest, NavSection.students, api);
      expect(find.text('مينا عادل'), findsOneWidget);

      await tester.tap(find.byTooltip('إضافة'));
      await tester.pumpAndSettle();
      await tester.enterText(
          find.byKey(const Key('field-studentName')), 'كيرلس');
      await tester.enterText(find.byKey(const Key('field-username')), 'kid2');
      await tester.enterText(
          find.byKey(const Key('field-motherPhone')), '0100');
      await save(tester);

      expect(sent(api, 'POST', '/students').data, {
        'studentName': 'كيرلس',
        'username': 'kid2',
        'motherPhone': '0100',
      });
      expect(find.textContaining('Abc23456xy'), findsOneWidget);
      await tester.tap(find.text('تمام'));
      await tester.pumpAndSettle();
      expect(find.textContaining('Pqr23456xy'), findsOneWidget);
    });

    testWidgets('deleting a child archives the account', (tester) async {
      final api = fakeApi({'GET /students': listed});
      await openSection(tester, UserRole.admin, NavSection.students, api);
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('حذف'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تمام'));
      await tester.pumpAndSettle();
      sent(api, 'DELETE', '/users/s1');
    });

    testWidgets('instructors only read the list', (tester) async {
      final api = fakeApi({'GET /students': listed});
      await openSection(
          tester, UserRole.instructor, NavSection.students, api);
      expect(find.text('مينا عادل'), findsOneWidget);
      expect(find.byTooltip('إضافة'), findsNothing);
      expect(find.byType(PopupMenuButton<String>), findsNothing);
    });

    testWidgets('a child\'s page reads the parent attendance and reports',
        (tester) async {
      final api = fakeApi({
        'GET /students': listed,
        '/parent/attendance?child=s1': {
          'profile': {...kid, 'totalXp': 40},
          'summary': {'total': 1, 'present': 1, 'attendanceRate': 100},
          'attendance': [
            {'id': 'a1', 'date': '2026-06-28', 'status': 'present'},
          ],
        },
        '/parent/reports?child=s1': {
          'progress': <Object>[],
          'quizzes': [
            {
              'id': 'q1',
              'percentage': 66.6,
              'passed': false,
              'quizzes': {'id': 'z', 'title': 'اختبار الخلق'},
            },
          ],
        },
      });
      await openSection(tester, UserRole.admin, NavSection.students, api);
      await tester.tap(find.text('مينا عادل'));
      await tester.pumpAndSettle();
      expect(find.text('100'), findsOneWidget);
      expect(find.text('اختبار الخلق'), findsOneWidget);
      expect(find.textContaining('67%'), findsOneWidget);
    });
  });

  group('users', () {
    final users = {
      'data': [
        {
          ...kid,
          'id': 'u9',
          'username': 'mina',
          'role': 'student',
          'isActive': true,
        },
      ],
      'total': 1,
      'page': 1,
      'limit': 100,
    };

    testWidgets('search goes by name', (tester) async {
      final api = fakeApi({'GET /users': users});
      await openSection(tester, UserRole.admin, NavSection.users, api);
      await tester.enterText(find.byType(TextField), 'Mi');
      await tester.pump(const Duration(milliseconds: 500));
      await tester.pumpAndSettle();
      expect(api.requests.last.path, '/users?limit=100&name=Mi');
    });

    testWidgets('a reset sends a new password and shows it once',
        (tester) async {
      final api = fakeApi({'GET /users': users});
      await openSection(tester, UserRole.admin, NavSection.users, api);
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('إعادة تعيين كلمة المرور'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تمام'));
      await tester.pumpAndSettle();

      final body = sent(api, 'POST', '/users/u9/reset-password').data as Map;
      final password = body['password'] as String;
      expect(password.length, greaterThanOrEqualTo(8));
      expect(find.textContaining(password), findsOneWidget);
    });
  });

  group('tasks', () {
    final task = {
      'id': 't1',
      'classId': 'c1',
      'title': 'احفظ تكوين 1:1',
      'description': 'وصف',
      'status': 'active',
      'xpReward': 30,
      'pointsReward': 5,
      'dueDate': '2027-01-10T00:00:00.000Z',
      'submissions': <Object>[],
    };

    testWidgets('an edited due date is sent as a full ISO date',
        (tester) async {
      final api = fakeApi({'GET /tasks': [task]});
      await openSection(tester, UserRole.instructor, NavSection.tasks, api);
      await tester.tap(find.byType(PopupMenuButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('تعديل'));
      await tester.pumpAndSettle();
      await save(tester);

      final body = sent(api, 'PATCH', '/tasks/t1').data as Map;
      expect(body['dueDate'], '2027-01-10T00:00:00.000Z');
    });

    testWidgets('accepting sends feedback, XP and points', (tester) async {
      final api = fakeApi({
        'GET /tasks': [task],
        'GET /tasks/t1': task,
        'GET /tasks/submissions': [
          {
            'id': 'sub1',
            'taskId': 't1',
            'studentName': 'مينا',
            'taskTitleEn': 'احفظ',
            'submissionText': 'في البدء',
            'status': 'pending',
            'points': 5,
          },
        ],
      });
      await openSection(tester, UserRole.instructor, NavSection.tasks, api);
      await tester.tap(find.text('الإجابات'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('قبول'));
      await tester.pumpAndSettle();
      await tester.enterText(find.byKey(const Key('field-feedback')), 'برافو');
      await save(tester);

      expect(sent(api, 'PATCH', '/tasks/submissions/sub1/review').data, {
        'xpAwarded': 30,
        'pointsAwarded': 5,
        'feedback': 'برافو',
        'status': 'accepted',
      });
    });

    testWidgets('a child sees active tasks and cannot redo accepted ones',
        (tester) async {
      final api = fakeApi({
        'GET /tasks': [
          {
            ...task,
            'submissions': [
              {'id': 'x', 'status': 'accepted', 'feedback': 'برافو'},
            ],
          },
          {...task, 'id': 't2', 'title': 'مسودة', 'status': 'draft'},
        ],
      });
      await openSection(tester, UserRole.student, NavSection.tasks, api);
      expect(find.text('احفظ تكوين 1:1'), findsOneWidget);
      expect(find.text('مسودة'), findsNothing);
      await tester.tap(find.text('احفظ تكوين 1:1'));
      await tester.pumpAndSettle();
      expect(find.text('ابعت إجابتك'), findsNothing);
    });
  });

  group('events', () {
    Map<String, Object> event(String id, int taken) => {
          'id': id,
          'title': 'رحلة $id',
          'description': 'وصف',
          'type': 'camp',
          'date': '2027-02-01T00:00:00.000Z',
          'time': '10:00',
          'endTime': '12:00',
          'location': 'الدير',
          'maxCapacity': 2,
          'currentRsvp': taken,
          'isPublic': true,
        };

    testWidgets('sign-ups come from GET /events/rsvp', (tester) async {
      final api = fakeApi({
        'GET /events': [event('e1', 1), event('e2', 2)],
        'GET /events/rsvp': {
          'registeredEvents': ['e1'],
        },
      });
      await openSection(tester, UserRole.student, NavSection.events, api);
      expect(find.text(ar.cancelAttend), findsOneWidget);
      expect(find.text(ar.full), findsOneWidget);

      await tester.tap(find.text(ar.cancelAttend));
      await tester.pumpAndSettle();
      sent(api, 'DELETE', '/events/e1/rsvp');
    });

    testWidgets("a section's result does not cover the next section's add button",
        (tester) async {
      final api = fakeApi({
        'GET /events': [event('e1', 0)],
        'GET /events/rsvp': {'registeredEvents': <String>[]},
      });
      await openSection(tester, UserRole.admin, NavSection.events, api);
      tester.view.physicalSize = const Size(400, 860); // a phone
      await tester.pumpAndSettle();
      await tester.tap(find.text(ar.attend));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));
      expect(find.text(ar.done), findsOneWidget, reason: 'snack bar shown');

      GoRouter.of(tester.element(find.byType(NavigationBar)))
          .go(NavSection.classes.path);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 300));
      await tester.tap(find.byType(FloatingActionButton));
      await tester.pumpAndSettle();
      expect(find.text(ar.newClass), findsOneWidget);
    });
  });

  group('attendance', () {
    testWidgets('a register sends classId and records only',
        (tester) async {
      final api = fakeApi({
        'GET /classes': [classRow],
        'GET /classes/c1': classRow,
        'GET /attendance/class/c1': <Object>[],
        'POST /attendance/manual': {
          'message': 'Attendance submitted successfully',
          'records': <Object>[],
        },
      });
      await openSection(
          tester, UserRole.instructor, NavSection.attendance, api);
      await tester.tap(find.text('فصل مارجرجس'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(TactileButton, ar.markAttendance));
      await tester.pumpAndSettle();
      await save(tester);

      expect(sent(api, 'POST', '/attendance/manual').data, {
        'classId': 'c1',
        'records': [
          {'studentId': 's1', 'status': 'present'},
        ],
      });
      expect(find.text(ar.alreadyMarked), findsOneWidget);
    });

    testWidgets('a parent sees each child\'s attendance', (tester) async {
      final api = fakeApi({
        'GET /parent/children': {
          'children': [kid],
        },
        '/parent/attendance?child=s1': {
          'summary': {'total': 4, 'present': 3, 'attendanceRate': 75},
          'attendance': [
            {'id': 'a1', 'date': '2026-06-28', 'status': 'present'},
          ],
        },
      });
      await openSection(tester, UserRole.parent, NavSection.attendance, api);
      expect(find.text('مينا عادل'), findsOneWidget);
      expect(find.textContaining('75%'), findsOneWidget);
      expect(find.textContaining('3/4'), findsOneWidget);
    });
  });
}
