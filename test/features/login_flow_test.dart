import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';

import '../helpers/app.dart';
import '../helpers/fakes.dart';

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

    // Username, password and role are all required.
    expect(find.text('الحقل ده مطلوب'), findsNWidgets(3));
    expect(adapter.requests, isEmpty);
  });

  testWidgets('shows a localized error on wrong credentials', (tester) async {
    final adapter = FakeAdapter(
        (_) => jsonBody('{"message":"Invalid credentials"}', 401));
    await tester.pumpWidget(appWith(MemorySessionStore(), adapter));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextFormField).at(0), 'fady');
    await tester.enterText(find.byType(TextFormField).at(1), 'bad');
    await pickRole(tester, UserRole.student);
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
      await pickRole(tester, role);
      await tester.tap(find.text('دخول'));
      await tester.pumpAndSettle();

      expect(find.text('أهلاً يا Name ${role.wire}'), findsOneWidget);
      final label = tester.widget<Text>(find.byKey(const Key('role-label')));
      expect(label.data, isNot(role.wire)); // localized, not the API value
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

const _roleAr = {
  UserRole.admin: 'مسؤول',
  UserRole.priest: 'أبونا',
  UserRole.instructor: 'خادم',
  UserRole.parent: 'ولي أمر',
  UserRole.student: 'طالب',
};

/// The server refuses a login whose role does not match, so the form needs one.
Future<void> pickRole(WidgetTester tester, UserRole role) async {
  await tester.tap(find.byType(DropdownButtonFormField<UserRole>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(_roleAr[role]!).last);
  await tester.pumpAndSettle();
}
