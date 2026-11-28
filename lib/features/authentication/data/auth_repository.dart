import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_user.dart';
import '../../../core/auth/session.dart';
import '../../../core/auth/user_role.dart';

/// Talks to `/auth/*`. Contract (apps/api/src/auth/auth.controller.ts):
///   POST /auth/login {username, password, role?}
///     -> {access_token, user:{id, username, role, displayName,
///         forcePasswordChange, isProfileComplete}}
/// The account's real role always comes from the server; [role] is only a
/// check that it matches what the user picked.
class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<Session> login({
    required String username,
    required String password,
    UserRole? role,
  }) async {
    final body = await _api.post<Map<String, dynamic>>(
      '/auth/login',
      auth: false,
      body: {
        'username': username.trim(),
        'password': password,
        if (role != null) 'role': role.wire,
      },
    );
    try {
      return Session(
        accessToken: body['access_token'] as String,
        user: AuthUser.fromJson(body['user'] as Map<String, dynamic>),
      );
    } on FormatException catch (e) {
      throw ApiException(ApiErrorKind.unknown, e.message);
    } on TypeError {
      throw const ApiException(
          ApiErrorKind.unknown, 'Unexpected login response');
    }
  }

  /// Best effort: the bearer token is discarded locally regardless, because
  /// the server only clears a cookie (it keeps no token list).
  Future<void> logout() async {
    try {
      await _api.post<Object?>('/auth/logout');
    } on ApiException {
      // Ignore: local sign-out must always succeed, even offline.
    }
  }
}
