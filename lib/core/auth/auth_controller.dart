import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/authentication/data/auth_repository.dart';
import '../api/api_client.dart';
import 'session.dart';
import 'session_store.dart';
import 'user_role.dart';

enum AuthStatus { restoring, signedOut, signedIn }

class AuthState extends Equatable {
  const AuthState({
    this.status = AuthStatus.restoring,
    this.session,
    this.accounts = const [],
    this.sessionExpired = false,
  });

  final AuthStatus status;
  final Session? session;

  /// All saved accounts (for account switching), including the active one.
  final List<Session> accounts;

  /// True when the user was signed out because the server rejected the token.
  final bool sessionExpired;

  @override
  List<Object?> get props => [status, session, accounts, sessionExpired];
}

final sessionStoreProvider =
    Provider<SessionStore>((ref) => SecureSessionStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  return ApiClient(
    tokenReader: () => ref.read(authControllerProvider).session?.accessToken,
    onUnauthorized: () =>
        ref.read(authControllerProvider.notifier).expireActiveSession(),
  );
});

final authRepositoryProvider =
    Provider<AuthRepository>((ref) => AuthRepository(ref.watch(apiClientProvider)));

final authControllerProvider =
    NotifierProvider<AuthController, AuthState>(AuthController.new);

class AuthController extends Notifier<AuthState> {
  SessionStore get _store => ref.read(sessionStoreProvider);

  @override
  AuthState build() {
    Future.microtask(restore);
    return const AuthState();
  }

  /// Loads persisted accounts and re-activates the last active one.
  Future<void> restore() async {
    final accounts = await _store.loadAll();
    final activeId = await _store.activeUserId();
    Session? active;
    for (final s in accounts) {
      if (s.user.id == activeId) active = s;
    }
    state = AuthState(
      status: active == null ? AuthStatus.signedOut : AuthStatus.signedIn,
      session: active,
      accounts: accounts,
    );
  }

  /// Throws [ApiException] on failure so the login form can show it.
  Future<void> signIn({
    required String username,
    required String password,
    required UserRole role,
  }) async {
    final session = await ref
        .read(authRepositoryProvider)
        .login(username: username, password: password, role: role);
    await _store.save(session);
    state = AuthState(
      status: AuthStatus.signedIn,
      session: session,
      accounts: await _store.loadAll(),
    );
  }

  Future<void> signOut() async {
    final current = state.session;
    if (current == null) return;
    await ref.read(authRepositoryProvider).logout();
    await _drop(current);
  }

  /// Called by the API client on a 401: the token is expired or the account
  /// was deactivated. There is no refresh token, so the user must sign in again.
  Future<void> expireActiveSession() async {
    final current = state.session;
    if (current == null) return;
    await _drop(current, expired: true);
  }

  /// Switch to another saved account without re-entering credentials.
  Future<void> switchTo(String userId) async {
    final target = state.accounts.where((s) => s.user.id == userId);
    if (target.isEmpty) return;
    await _store.setActive(userId);
    state = AuthState(
      status: AuthStatus.signedIn,
      session: target.first,
      accounts: state.accounts,
    );
  }

  /// Persists changes to a saved account's user, which may no longer be the
  /// active one by the time a request returns.
  Future<void> updateUser(
    String userId, {
    String? displayName,
    bool? forcePasswordChange,
    bool? isProfileComplete,
  }) async {
    for (final s in state.accounts) {
      if (s.user.id != userId) continue;
      final updated = Session(
        accessToken: s.accessToken,
        user: s.user.copyWith(
            displayName: displayName,
            forcePasswordChange: forcePasswordChange,
            isProfileComplete: isProfileComplete),
      );
      final active = state.session?.user.id == userId;
      await _store.save(updated, makeActive: active);
      state = AuthState(
        status: state.status,
        session: active ? updated : state.session,
        accounts: await _store.loadAll(),
      );
      return;
    }
  }

  Future<void> _drop(Session session, {bool expired = false}) async {
    await _store.remove(session.user.id);
    final remaining = await _store.loadAll();
    state = AuthState(
      status: AuthStatus.signedOut,
      accounts: remaining,
      sessionExpired: expired,
    );
  }
}
