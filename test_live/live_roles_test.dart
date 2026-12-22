// Signs in to a REAL backend as each role through the login screen, then
// opens every section of that role and records every failed API call.
//
// Run against a local dev API seeded with the demo seed (never production):
//   flutter test test_live --dart-define=LIVE_API=http://localhost:3001/api
// Accounts: test_<role> / demo123 (override with --dart-define=LIVE_PASSWORD=...).
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:joyfulpath_mobile/app.dart';
import 'package:joyfulpath_mobile/core/api/api_client.dart';
import 'package:joyfulpath_mobile/core/auth/auth_controller.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';
import 'package:joyfulpath_mobile/core/routing/nav_items.dart';
import 'package:material_ui/material_ui.dart';

import '../test/features/login_flow_test.dart' show pickRole;
import '../test/helpers/fakes.dart';

const api = String.fromEnvironment('LIVE_API');
const password = String.fromEnvironment('LIVE_PASSWORD', defaultValue: 'demo123');

/// Lets real network calls finish between frames.
Future<void> settleLive(WidgetTester tester, {int rounds = 15}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 80)));
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  // flutter_test replaces HttpClient with a fake that answers 400; use the real one.
  setUpAll(() => HttpOverrides.global = null);

  for (final role in UserRole.values) {
    testWidgets('${role.wire}: sign in and open every section', (tester) async {
      if (api.isEmpty) {
        markTestSkipped('set --dart-define=LIVE_API');
        return;
      }
      tester.view.physicalSize = const Size(400, 860);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final failures = <String>[];
      var current = 'login';
      final dio = Dio(BaseOptions(baseUrl: api))
        ..interceptors.add(InterceptorsWrapper(onError: (e, h) {
          failures.add('[$current] ${e.requestOptions.method} '
              '${e.requestOptions.uri.path}${e.requestOptions.uri.hasQuery ? '?${e.requestOptions.uri.query}' : ''}'
              ' -> ${e.response?.statusCode} ${e.response?.data is Map ? (e.response!.data as Map)['message'] : e.message}');
          h.next(e);
        }));

      if (role == UserRole.student) {
        // A student with an incomplete profile is sent to the complete-profile
        // form first (its date picker is not driven here); complete it with the
        // same call the form makes.
        await tester.runAsync(() async {
          final login = await dio.post<Map<String, dynamic>>('/auth/login',
              data: {'username': 'test_student', 'password': password, 'role': 'student'});
          await dio.patch<Object?>('/users/complete-profile',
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

      await tester.pumpWidget(ProviderScope(
        overrides: [
          sessionStoreProvider.overrideWithValue(MemorySessionStore()),
          apiClientProvider.overrideWith((ref) => ApiClient(
                tokenReader: () =>
                    ref.read(authControllerProvider).session?.accessToken,
                onUnauthorized: () => ref
                    .read(authControllerProvider.notifier)
                    .expireActiveSession(),
                dio: dio,
              )),
        ],
        child: const JoyfulPathApp(),
      ));
      await settleLive(tester, rounds: 5);

      await tester.enterText(find.byType(TextFormField).at(0), 'test_${role.wire}');
      await tester.enterText(find.byType(TextFormField).at(1), password);
      await pickRole(tester, role);
      await tester.tap(find.text('دخول'));
      await settleLive(tester);
      expect(find.byType(NavigationBar), findsOneWidget,
          reason: 'login failed: $failures');

      for (final section in sectionsFor(role)) {
        current = section.name;
        GoRouter.of(tester.element(find.byType(NavigationBar))).go(section.path);
        await settleLive(tester);
        final ex = tester.takeException();
        if (ex != null) failures.add('[$current] exception: $ex');
        if (find.byType(ErrorWidget).evaluate().isNotEmpty) {
          failures.add('[$current] ErrorWidget shown');
        }
      }
      // ignore: avoid_print
      print('${role.wire}: ${failures.isEmpty ? 'all sections OK' : failures.join('\n  ')}');
      // Drop the app and let the HTTP client's idle timers run out.
      await tester.pumpWidget(const SizedBox());
      dio.close(force: true);
      await tester.pump(const Duration(seconds: 20));
      expect(failures, isEmpty);
    });
  }
}
