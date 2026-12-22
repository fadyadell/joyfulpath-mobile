import 'dart:convert';

import '../../../core/api/api_client.dart';
import '../../../core/api/api_exception.dart';
import '../../../core/auth/auth_user.dart';
import '../../../core/auth/session.dart';
import '../../../core/auth/user_role.dart';

/// Talks to `/auth/*`. Contract (apps/api/src/auth/auth.controller.ts):
///   POST /auth/login {username, password, role}
///     -> {access_token, user:{id, role, displayName, forcePasswordChange}}
/// [role] is required: the server refuses the login when it does not match
/// the account's role. `username` and `isProfileComplete` are not in `user`,
/// so they are read from the token's claims.
class AuthRepository {
  AuthRepository(this._api);

  final ApiClient _api;

  Future<Session> login({
    required String username,
    required String password,
    required UserRole role,
  }) async {
    final body = await _api.post<Map<String, dynamic>>(
      '/auth/login',
      auth: false,
      body: {
        'username': username.trim(),
        'password': password,
        'role': role.wire,
      },
    );
    try {
      final token = body['access_token'] as String;
      final claims = jwtClaims(token);
      final user = <String, dynamic>{
        'username': claims['username'] ?? username.trim(),
        'isProfileComplete': claims['isProfileComplete'],
        ...(body['user'] as Map<String, dynamic>),
      };
      return Session(accessToken: token, user: AuthUser.fromJson(user));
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

/// The payload of a JWT, or an empty map if it cannot be read. Used only to
/// fill in display fields; the server still checks the token.
Map<String, dynamic> jwtClaims(String token) {
  final parts = token.split('.');
  if (parts.length != 3) return const {};
  try {
    final json = utf8.decode(base64Url.decode(base64Url.normalize(parts[1])));
    final value = jsonDecode(json);
    return value is Map<String, dynamic> ? value : const {};
  } catch (_) {
    return const {};
  }
}
