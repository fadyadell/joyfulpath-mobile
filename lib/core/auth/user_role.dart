/// The five roles defined by the backend (`USER_ROLES` in
/// apps/api/src/common/auth-user.ts). The backend stays authoritative; this
/// is only used to choose navigation.
enum UserRole {
  priest('priest'),
  admin('admin'),
  instructor('instructor'),
  parent('parent'),
  student('student');

  const UserRole(this.wire);

  /// Value sent to / received from the API.
  final String wire;

  /// Admin and priest supervise the whole Sunday School (backend
  /// `SUPERVISOR_ROLES`).
  bool get isSupervisor => this == priest || this == admin;

  static UserRole? tryParse(String? value) {
    for (final r in UserRole.values) {
      if (r.wire == value) return r;
    }
    return null;
  }
}
