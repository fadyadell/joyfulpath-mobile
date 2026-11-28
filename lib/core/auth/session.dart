import 'package:equatable/equatable.dart';

import 'auth_user.dart';

/// A signed-in account: the bearer token plus the user it belongs to.
class Session extends Equatable {
  const Session({required this.accessToken, required this.user});

  final String accessToken;
  final AuthUser user;

  @override
  List<Object?> get props => [accessToken, user];
}
