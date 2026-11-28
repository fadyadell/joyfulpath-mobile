import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joyfulpath_mobile/app.dart';
import 'package:joyfulpath_mobile/core/api/api_client.dart';
import 'package:joyfulpath_mobile/core/auth/auth_controller.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';

import '../helpers/fakes.dart';

Widget appWith(MemorySessionStore store, FakeAdapter adapter) => ProviderScope(
      overrides: [
        sessionStoreProvider.overrideWithValue(store),
        apiClientProvider.overrideWith((ref) => ApiClient(
              tokenReader: () =>
                  ref.read(authControllerProvider).session?.accessToken,
              onUnauthorized: () => ref
                  .read(authControllerProvider.notifier)
                  .expireActiveSession(),
              dio: Dio(BaseOptions(baseUrl: 'http://test/api'))
                ..httpClientAdapter = adapter,
            )),
      ],
      child: const JoyfulPathApp(),
    );

void main() {
  testWidgets('shows the login screen in Arabic RTL when signed out',
      (tester) async {
    await tester.pumpWidget(appWith(
        MemorySessionStore(), FakeAdapter((_) => jsonBody('{}', 200))));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(Directionality.of(tester.element(find.text('دخول'))),
        TextDirection.rtl);
  });

  testWidgets('validates required fields before calling the API',
      (tester) async {
    final adapter = FakeAdapter((_) => jsonBody('{}', 200));
    await tester.pumpWidget(appWith(MemorySessionStore(), adapter));
    await tester.pumpAndSettle();

    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();

    expect(find.text('الحقل ده مطلوب'), findsNWidgets(2));
    expect(adapter.requests, isEmpty);
  });

  testWidgets('shows a localized error on wrong credentials', (tester) async {
    final adapter = FakeAdapter(
        (_) => jsonBody('{"message":"Invalid credentials"}', 401));
    await tester.pumpWidget(appWith(MemorySessionStore(), adapter));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'fady');
    await tester.enterText(find.byType(TextFormField).at(1), 'bad');
    await tester.tap(find.text('دخول'));
    await tester.pumpAndSettle();

    expect(find.text('اسم المستخدم أو كلمة المرور غلط'), findsOneWidget);
  });

  for (final role in UserRole.values) {
    testWidgets('signing in as ${role.wire} lands on the home page',
        (tester) async {
      final session = sessionFor(role);
      final adapter = FakeAdapter(
          (_) => jsonBody(jsonEncode(loginJson(session)), 200));
      await tester.pumpWidget(appWith(MemorySessionStore(), adapter));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), role.wire);
      await tester.enterText(find.byType(TextFormField).at(1), 'pw');
      await tester.tap(find.text('دخول'));
      await tester.pumpAndSettle();

      expect(find.text('أهلاً يا Name ${role.wire}'), findsOneWidget);
      expect(find.byKey(const Key('role-label')), findsOneWidget);
      expect(find.text(role.wire), findsOneWidget);
    });
  }

  testWidgets('a stored session skips login (persistent login)',
      (tester) async {
    final store = MemorySessionStore();
    await store.save(sessionFor(UserRole.student));
    await tester.pumpWidget(
        appWith(store, FakeAdapter((_) => jsonBody('{}', 200))));
    await tester.pumpAndSettle();

    expect(find.text('أهلاً يا Name student'), findsOneWidget);
    expect(find.text('دخول'), findsNothing);
  });

  testWidgets('signing out returns to login', (tester) async {
    final store = MemorySessionStore();
    await store.save(sessionFor(UserRole.admin));
    await tester.pumpWidget(
        appWith(store, FakeAdapter((_) => jsonBody('{}', 200))));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.logout));
    await tester.pumpAndSettle();

    expect(find.text('تسجيل الدخول'), findsOneWidget);
    expect(await store.loadAll(), isEmpty);
  });
}
