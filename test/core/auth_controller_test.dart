import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:joyfulpath_mobile/core/api/api_client.dart';
import 'package:joyfulpath_mobile/core/api/api_exception.dart';
import 'package:joyfulpath_mobile/core/auth/auth_controller.dart';
import 'package:joyfulpath_mobile/core/auth/user_role.dart';
import 'package:joyfulpath_mobile/core/routing/app_router.dart';

import '../helpers/fakes.dart';

ProviderContainer containerWith(MemorySessionStore store, FakeAdapter adapter) {
  final container = ProviderContainer(overrides: [
    sessionStoreProvider.overrideWithValue(store),
    apiClientProvider.overrideWith((ref) => ApiClient(
          tokenReader: () => ref.read(authControllerProvider).session?.accessToken,
          onUnauthorized: () =>
              ref.read(authControllerProvider.notifier).expireActiveSession(),
          dio: Dio(BaseOptions(baseUrl: 'http://test/api'))
            ..httpClientAdapter = adapter,
        )),
  ]);
  addTearDown(container.dispose);
  return container;
}

Future<void> settle(ProviderContainer c) async {
  c.read(authControllerProvider);
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  test('restores the persisted active session on launch', () async {
    final store = MemorySessionStore();
    await store.save(sessionFor(UserRole.parent));
    final c = containerWith(store, FakeAdapter((_) => jsonBody('{}', 200)));
    await settle(c);
    final s = c.read(authControllerProvider);
    expect(s.status, AuthStatus.signedIn);
    expect(s.session!.user.role, UserRole.parent);
  });

  test('starts signed out with nothing stored', () async {
    final c = containerWith(
        MemorySessionStore(), FakeAdapter((_) => jsonBody('{}', 200)));
    await settle(c);
    expect(c.read(authControllerProvider).status, AuthStatus.signedOut);
  });

  for (final role in UserRole.values) {
    test('signs in as ${role.wire} and persists the session', () async {
      final session = sessionFor(role);
      final store = MemorySessionStore();
      final adapter = FakeAdapter((o) {
        expect(o.path, '/auth/login');
        return jsonBody(jsonEncode(loginJson(session)), 200);
      });
      final c = containerWith(store, adapter);
      await settle(c);
      await c
          .read(authControllerProvider.notifier)
          .signIn(username: ' ${role.wire} ', password: 'pw', role: role);

      final state = c.read(authControllerProvider);
      expect(state.status, AuthStatus.signedIn);
      expect(state.session!.user.role, role);
      // username and isProfileComplete come from the token's claims.
      expect(state.session!.user.username, role.wire);
      expect(state.session!.user.isProfileComplete, isTrue);
      expect(await store.activeUserId(), session.user.id);
      // Username is trimmed and the picked role is forwarded for the server to check.
      final sent = adapter.requests.single.data as Map;
      expect(sent['username'], role.wire);
      expect(sent['role'], role.wire);
    });
  }

  test('wrong credentials leave the user signed out', () async {
    final c = containerWith(MemorySessionStore(),
        FakeAdapter((_) => jsonBody('{"message":"Invalid credentials"}', 401)));
    await settle(c);
    await expectLater(
      c.read(authControllerProvider.notifier).signIn(username: 'x', password: 'y', role: UserRole.student),
      throwsA(isA<ApiException>()
          .having((e) => e.kind, 'kind', ApiErrorKind.unauthorized)),
    );
    expect(c.read(authControllerProvider).status, AuthStatus.signedOut);
  });

  test('a 401 on an authenticated call expires the session', () async {
    final store = MemorySessionStore();
    await store.save(sessionFor(UserRole.student));
    final c = containerWith(store,
        FakeAdapter((_) => jsonBody('{"message":"Unauthorized"}', 401)));
    await settle(c);
    await expectLater(
        c.read(apiClientProvider).get<Object?>('/users/me'), throwsA(anything));
    await settle(c);
    final s = c.read(authControllerProvider);
    expect(s.status, AuthStatus.signedOut);
    expect(s.sessionExpired, isTrue);
    expect(await store.loadAll(), isEmpty);
  });

  test('sign out clears the session even when the server is unreachable',
      () async {
    final store = MemorySessionStore();
    await store.save(sessionFor(UserRole.admin));
    final c = containerWith(
        store,
        FakeAdapter((_) => throw DioException(
            requestOptions: RequestOptions(path: '/auth/logout'),
            type: DioExceptionType.connectionError)));
    await settle(c);
    await c.read(authControllerProvider.notifier).signOut();
    expect(c.read(authControllerProvider).status, AuthStatus.signedOut);
    expect(await store.loadAll(), isEmpty);
  });

  test('switches between saved accounts', () async {
    final store = MemorySessionStore();
    final a = sessionFor(UserRole.instructor);
    final b = sessionFor(UserRole.parent);
    await store.save(a);
    await store.save(b);
    final c = containerWith(store, FakeAdapter((_) => jsonBody('{}', 200)));
    await settle(c);
    expect(c.read(authControllerProvider).session!.user.id, b.user.id);
    await c.read(authControllerProvider.notifier).switchTo(a.user.id);
    expect(c.read(authControllerProvider).session!.user.role,
        UserRole.instructor);
    expect(await store.activeUserId(), a.user.id);
  });

  group('route guard', () {
    test('restoring waits on splash', () {
      expect(authRedirect(AuthStatus.restoring, Routes.home), Routes.splash);
      expect(authRedirect(AuthStatus.restoring, Routes.splash), isNull);
    });
    test('signed out is sent to login from protected routes', () {
      expect(authRedirect(AuthStatus.signedOut, Routes.home), Routes.login);
      expect(authRedirect(AuthStatus.signedOut, Routes.login), isNull);
    });
    test('signed in never sees login or splash', () {
      expect(authRedirect(AuthStatus.signedIn, Routes.login), Routes.home);
      expect(authRedirect(AuthStatus.signedIn, Routes.splash), Routes.home);
      expect(authRedirect(AuthStatus.signedIn, Routes.home), isNull);
    });
  });
}
