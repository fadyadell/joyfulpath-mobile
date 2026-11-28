import 'package:equatable/equatable.dart';

import 'user_role.dart';

/// The `user` object returned by `POST /auth/login`.
class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.username,
    required this.role,
    required this.displayName,
    required this.forcePasswordChange,
    required this.isProfileComplete,
  });

  final String id;
  final String username;
  final UserRole role;
  final String? displayName;
  final bool forcePasswordChange;
  final bool isProfileComplete;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    final role = UserRole.tryParse(json['role'] as String?);
    if (role == null) {
      throw FormatException('Unknown role: ${json['role']}');
    }
    return AuthUser(
      id: json['id'] as String,
      username: json['username'] as String,
      role: role,
      displayName: json['displayName'] as String?,
      forcePasswordChange: json['forcePasswordChange'] as bool? ?? false,
      isProfileComplete: json['isProfileComplete'] as bool? ?? true,
    );
  }

  AuthUser copyWith({
    String? displayName,
    bool? forcePasswordChange,
    bool? isProfileComplete,
  }) =>
      AuthUser(
        id: id,
        username: username,
        role: role,
        displayName: displayName ?? this.displayName,
        forcePasswordChange: forcePasswordChange ?? this.forcePasswordChange,
        isProfileComplete: isProfileComplete ?? this.isProfileComplete,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'username': username,
        'role': role.wire,
        'displayName': displayName,
        'forcePasswordChange': forcePasswordChange,
        'isProfileComplete': isProfileComplete,
      };

  @override
  List<Object?> get props =>
      [id, username, role, displayName, forcePasswordChange, isProfileComplete];
}
