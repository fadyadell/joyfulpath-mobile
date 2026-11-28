import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/api/api_client.dart';
import '../../../core/auth/auth_controller.dart';

/// The signed-in user's own account (apps/api/src/users, apps/api/src/auth):
///   GET   /users/me -> the public user row
///   PATCH /users/me  partial UpdateProfileDto
///   POST  /auth/change-password {currentPassword, newPassword}
class ProfileRepository {
  ProfileRepository(this._api);

  final ApiClient _api;

  Future<Map<String, dynamic>> fetch() =>
      _api.get<Map<String, dynamic>>('/users/me');

  Future<Map<String, dynamic>> update(Map<String, dynamic> changes) =>
      _api.patch<Map<String, dynamic>>('/users/me', body: changes);

  Future<void> changePassword(String current, String next) =>
      _api.post<Object?>('/auth/change-password',
          body: {'currentPassword': current, 'newPassword': next});
}

final profileRepositoryProvider = Provider<ProfileRepository>(
    (ref) => ProfileRepository(ref.watch(apiClientProvider)));

/// Reloads when the active account changes. No automatic retry: the screen
/// offers one.
final profileProvider = FutureProvider.autoDispose<Map<String, dynamic>>(
  (ref) {
    ref.watch(authControllerProvider.select((s) => s.session?.user.id));
    return ref.watch(profileRepositoryProvider).fetch();
  },
  retry: (_, _) => null,
);
