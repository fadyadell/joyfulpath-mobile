import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';
import 'package:joyfulpath_mobile/core/routing/nav_items.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app.dart';
import '../helpers/fakes.dart';

/// A phone-sized screen, so layouts are checked at a realistic width.
void usePhone(WidgetTester tester) {
  tester.view.physicalSize = const Size(360, 780);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

const person = {
  'id': 'p1',
  'displayName': 'مينا عادل',
  'firstName': 'مينا',
  'lastName': 'عادل',
  'username': 'mina',
};

/// One row carrying the fields the list screens read.
const row = {
  ...person,
  'name': 'فصل ابتدائي',
  'title': 'عنوان طويل جداً علشان نتأكد إن السطر بيلف من غير ما يخرج برّه',
  'description': 'وصف',
  'status': 'published',
  'type': 'prayer',
  'body': 'من أجل أسرتي',
  'content': 'نص',
  'isActive': true,
  'role': 'student',
  'studentCount': 3,
  'pointsCost': 100,
  'stock': 2,
  'rank': 1,
  'totalXp': 40,
  'date': '2026-12-01T00:00:00.000Z',
  'time': '10:00',
  'endTime': '12:00',
  'location': 'الكنيسة',
  'currentRsvp': 1,
  'maxCapacity': 10,
  'payload': '{"title":"t","message":"m"}',
  'questions': <Object>[],
  'attempts': <Object>[],
  'submissions': <Object>[],
  'progress': <Object>[],
  'classes': <Object>[],
  'instructors': <Object>[],
  'children': <Object>[],
};

Object bodyFor(String path) {
  if (path.startsWith('/gamification/leaderboard')) {
    return {'className': 'فصل', 'entries': [row]};
  }
  if (path == '/gamification/me') {
    return {'achievements': [row], 'points': 5, 'levelProgress': 40};
  }
  if (path == '/attendance/me') {
    return {'records': [row], 'rate': 50, 'present': 1};
  }
  if (path == '/analytics/supervision') {
    return {'classes': [row], 'instructors': [row]};
  }
  if (path.startsWith('/analytics') ||
      path.startsWith('/instructors') ||
      path.startsWith('/reading-plans')) {
    return <String, Object>{};
  }
  return [row];
}

void main() {
  for (final role in UserRole.values) {
    testWidgets('every ${role.wire} section renders on a phone',
        (tester) async {
      usePhone(tester);
      final store = MemorySessionStore();
      await store.save(sessionFor(role));
      final adapter =
          FakeAdapter((o) => jsonBody(jsonEncode(bodyFor(o.path)), 200));
      await tester.pumpWidget(appWith(store, adapter));
      await tester.pumpAndSettle();

      for (final section in sectionsFor(role)) {
        final context = tester.element(find.byType(NavigationBar));
        GoRouter.of(context).go(section.path);
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull,
            reason: '${role.wire} ${section.name}');
        expect(find.byType(ErrorWidget), findsNothing,
            reason: '${role.wire} ${section.name}');
      }
    });
  }

  testWidgets('a student can finish a quiz', (tester) async {
    usePhone(tester);
    final quiz = {
      'id': 'q1',
      'title': 'اختبار',
      'status': 'published',
      'maxAttempts': 1,
      'attempts': <Object>[],
      'questions': [
        {
          'id': 'k1',
          'questionText': 'مين بنى الفلك؟',
          'questionType': 'MCQ',
          'answers': [
            {'id': 'a1', 'answerText': 'نوح'},
            {'id': 'a2', 'answerText': 'موسى'},
          ],
        },
      ],
    };
    final adapter = FakeAdapter((o) {
      final Object body = switch (o.path) {
        '/quizzes' => [quiz],
        '/quizzes/q1/start' => {'id': 't1'},
        '/quizzes/attempts/t1/submit' => {'percentage': '100', 'passed': true},
        _ => <String, Object>{},
      };
      return jsonBody(jsonEncode(body), 200);
    });
    final store = MemorySessionStore();
    await store.save(sessionFor(UserRole.student));
    await tester.pumpWidget(appWith(store, adapter));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(NavigationBar)))
        .go(NavSection.quizzes.path);
    await tester.pumpAndSettle();

    await tester.tap(find.text('اختبار'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('تمام'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('نوح'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('إنهاء'));
    await tester.pumpAndSettle();

    expect(find.text('ناجح'), findsOneWidget);
    final submit = adapter.requests
        .singleWhere((r) => r.path == '/quizzes/attempts/t1/submit');
    expect(submit.data, {
      'answers': [
        {'questionId': 'k1', 'answer': 'a1'},
      ],
    });
  });

  testWidgets('a server refusal is shown on the form', (tester) async {
    usePhone(tester);
    final adapter = FakeAdapter((o) => o.method == 'POST'
        ? jsonBody('{"message":"Invalid or expired QR code"}', 400)
        : jsonBody('{}', 200));
    final store = MemorySessionStore();
    await store.save(sessionFor(UserRole.student));
    await tester.pumpWidget(appWith(store, adapter));
    await tester.pumpAndSettle();
    GoRouter.of(tester.element(find.byType(NavigationBar)))
        .go(NavSection.attendance.path);
    await tester.pumpAndSettle();

    await tester.tap(find.text('سجّل حضوري'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('field-token')), 'ABC');
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    expect(find.text('Invalid or expired QR code'), findsOneWidget);
  });
}
