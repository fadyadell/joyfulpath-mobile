import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/presentation/login_page.dart';
import '../../features/dashboard/role_home_page.dart';
import '../auth/auth_controller.dart';

abstract class Routes {
  static const splash = '/';
  static const login = '/login';
  static const home = '/home';
}

/// Route guard: restoring -> splash, signed out -> login, signed in -> home
/// (never the login page). The backend still enforces every permission.
String? authRedirect(AuthStatus status, String location) {
  switch (status) {
    case AuthStatus.restoring:
      return location == Routes.splash ? null : Routes.splash;
    case AuthStatus.signedOut:
      return location == Routes.login ? null : Routes.login;
    case AuthStatus.signedIn:
      return (location == Routes.login || location == Routes.splash)
          ? Routes.home
          : null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<AuthState>(authControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) => authRedirect(
        ref.read(authControllerProvider).status, state.matchedLocation),
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, _) =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginPage()),
      GoRoute(path: Routes.home, builder: (_, _) => const RoleHomePage()),
    ],
  );
});
