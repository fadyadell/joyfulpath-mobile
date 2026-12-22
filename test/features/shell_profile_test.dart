import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:joyfulpath_mobile/core/auth/auth_controller.dart';
import 'package:joyfulpath_mobile/core/auth/session.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';
import 'package:joyfulpath_mobile/core/routing/app_router.dart';
import 'package:joyfulpath_mobile/core/routing/nav_items.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/app.dart';
import '../helpers/fakes.dart';

Future<MemorySessionStore> storeWith(Session session) async {
  final store = MemorySessionStore();
  await store.save(session);
  return store;
}

const profile = {
  'id': 'u-parent',
  'username': 'parent',
  'role': 'parent',
  'displayName': 'Name parent',
  'firstName': 'A',
  'lastName': 'B',
  'email': 'a@b.co',
};

Future<void> openProfile(WidgetTester tester) async {
  await tester.tap(find.text('المزيد'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('الملف الشخصي'));
  await tester.pumpAndSettle();
}

void main() {
  test('every role has four bar sections and a way to the profile', () {
    for (final role in UserRole.values) {
      final all = sectionsFor(role);
      final bar = barSectionsFor(role);
      expect(bar, hasLength(4), reason: role.wire);
      expect(all, containsAll(bar), reason: role.wire);
      expect(all, contains(NavSection.profile), reason: role.wire);
      expect(bar, isNot(contains(NavSection.profile)), reason: role.wire);
    }
  });

  test('guard forces a password change and blocks other roles\' sections', () {
    expect(
        authRedirect(AuthStatus.signedIn, Routes.home,
            mustChangePassword: true),
        Routes.changePassword);
    expect(
        authRedirect(AuthStatus.signedIn, '/section/users',
            role: UserRole.student),
        Routes.home);
    expect(
        authRedirect(AuthStatus.signedIn, '/section/users',
            role: UserRole.admin),
        isNull);
  });

  testWidgets('bottom bar opens a section', (tester) async {
    await tester.pumpWidget(appWith(
        await storeWith(sessionFor(UserRole.student)),
        FakeAdapter((_) => jsonBody('{}', 200))));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.menu_book));
    await tester.pumpAndSettle();

    expect(find.text('مفيش حاجة هنا لسه'), findsOneWidget);
  });

  testWidgets('saving the profile sends only changed fields', (tester) async {
    final adapter = FakeAdapter((o) => jsonBody(
        jsonEncode(o.method == 'PATCH'
            ? {...profile, ...o.data as Map<String, dynamic>}
            : profile),
        200));
    final store = await storeWith(sessionFor(UserRole.parent));
    await tester.pumpWidget(appWith(store, adapter));
    await tester.pumpAndSettle();
    await openProfile(tester);

    await tester.enterText(
        find.byKey(const Key('profile-displayName')), 'New Name');
    await tester.enterText(find.byKey(const Key('profile-email')), '');
    await tester.ensureVisible(find.text('حفظ'));
    await tester.tap(find.text('حفظ'));
    await tester.pumpAndSettle();

    final patch = adapter.requests.singleWhere((r) => r.method == 'PATCH');
    // There is no PATCH /users/me; the profile is saved by id.
    expect(patch.path, '/users/${profile['id']}');
    expect(patch.data, {'displayName': 'New Name', 'email': null});
    expect((await store.loadAll()).single.user.displayName, 'New Name');
  });

  testWidgets('a failed profile load can be retried', (tester) async {
    var calls = 0;
    final adapter = FakeAdapter((o) => o.path == '/users/me' && ++calls == 1
        ? jsonBody('{}', 500)
        : jsonBody(jsonEncode(profile), 200));
    await tester.pumpWidget(
        appWith(await storeWith(sessionFor(UserRole.parent)), adapter));
    await tester.pumpAndSettle();
    await openProfile(tester);

    await tester.tap(find.text('جرّب تاني'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('profile-email')), findsOneWidget);
  });

  testWidgets('a temporary password must be changed first', (tester) async {
    var reject = true;
    final adapter = FakeAdapter((_) => reject
        ? jsonBody('{"message":"Current password is incorrect"}', 400)
        : jsonBody('{}', 200));
    final base = sessionFor(UserRole.student);
    final store = await storeWith(Session(
        accessToken: base.accessToken,
        user: base.user.copyWith(forcePasswordChange: true)));
    await tester.pumpWidget(appWith(store, adapter));
    await tester.pumpAndSettle();
    expect(find.text('غيّر كلمة المرور المؤقتة علشان تكمل'), findsOneWidget);

    Future<void> submit(String next, String confirm) async {
      await tester.enterText(
          find.byKey(const Key('current-password')), 'temp1234');
      await tester.enterText(find.byKey(const Key('new-password')), next);
      await tester.enterText(
          find.byKey(const Key('confirm-password')), confirm);
      await tester.ensureVisible(find.text('حفظ'));
      await tester.tap(find.text('حفظ'));
      await tester.pumpAndSettle();
    }

    await submit('short', 'other');
    expect(adapter.requests, isEmpty);

    await submit('longenough1', 'longenough1');
    expect(find.text('كلمة المرور الحالية غلط'), findsOneWidget);

    reject = false;
    await submit('longenough1', 'longenough1');
    final change = adapter.requests
        .lastWhere((r) => r.path == '/auth/change-password');
    expect(change.data,
        {'password': 'longenough1', 'currentPassword': 'temp1234'});
    expect(find.text('أهلاً يا Name student'), findsOneWidget);
    expect((await store.loadAll()).single.user.forcePasswordChange, isFalse);
  });
}
