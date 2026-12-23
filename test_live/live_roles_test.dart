// Signs in to a REAL backend as each role through the login screen, then
// opens every section of that role and records every failed API call.
//
// Run against a local dev API seeded with the demo seed (never production):
//   flutter test test_live --concurrency=1 \
//     --dart-define=LIVE_API=http://localhost:3001/api
// Accounts: test_<role> / demo123 (override with --dart-define=LIVE_PASSWORD=...).
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';
import 'package:joyfulpath_mobile/core/routing/nav_items.dart';
import 'package:material_ui/material_ui.dart';

import 'harness.dart';

void main() {
  // flutter_test replaces HttpClient with a fake that answers 400; use the real one.
  setUpAll(() => HttpOverrides.global = null);

  for (final role in UserRole.values) {
    testWidgets('${role.wire}: sign in and open every section', (tester) async {
      if (api.isEmpty) {
        markTestSkipped('set --dart-define=LIVE_API');
        return;
      }
      final s = Live();

      if (role == UserRole.student) {
        // A student with an incomplete profile is sent to the complete-profile
        // form first (live_actions_test drives that form); complete it with
        // the same call the form makes.
        await tester.runAsync(() async {
          final login = await s.dio.post<Map<String, dynamic>>('/auth/login',
              data: {'username': 'test_student', 'password': password, 'role': 'student'});
          await s.dio.patch<Object?>('/users/complete-profile',
              data: {
                'dateOfBirth': '2014-05-01T00:00:00.000Z',
                'phone': '01000000000',
                'address': 'Cairo',
                'school': 'School',
                'schoolYear': '5',
              },
              options: Options(headers: {
                'Authorization': 'Bearer ${login.data!['access_token']}'
              }));
        });
      }

      await s.start(tester, role);
      expect(find.byType(NavigationBar), findsOneWidget,
          reason: 'login failed: ${s.failures}');

      for (final section in sectionsFor(role)) {
        await s.run(tester, section.name, () async {
          GoRouter.of(tester.element(find.byType(NavigationBar)))
              .go(section.path);
          await s.settle(tester);
        });
      }
      await s.finish(tester, role.wire);
    }, timeout: const Timeout(Duration(minutes: 10)));
  }
}
