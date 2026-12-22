import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/presentation/login_page.dart';
import '../../features/dashboard/role_home_page.dart';
import '../../features/profile/presentation/change_password_page.dart';
import '../../features/profile/presentation/complete_profile_page.dart';
import '../../features/profile/presentation/profile_page.dart';
import '../../features/shell/app_shell.dart';
import '../../shared/widgets/state_views.dart';
import '../auth/auth_controller.dart';
import '../auth/user_role.dart';
import 'nav_items.dart';
import 'section_pages.dart';

abstract class Routes {
  static const splash = '/';
  static const login = '/login';
  static const home = '/home';
  static const profile = '/profile';
  static const changePassword = '/change-password';
  static const completeProfile = '/complete-profile';
}

/// Route guard: restoring -> splash, signed out -> login, signed in -> home
/// (never the login page). A temporary password must be changed first, and
/// sections outside the role's menu fall back to home. The backend still
/// enforces every permission.
String? authRedirect(
  AuthStatus status,
  String location, {
  bool mustChangePassword = false,
  bool mustCompleteProfile = false,
  UserRole? role,
}) {
  switch (status) {
    case AuthStatus.restoring:
      return location == Routes.splash ? null : Routes.splash;
    case AuthStatus.signedOut:
      return location == Routes.login ? null : Routes.login;
    case AuthStatus.signedIn:
      if (mustChangePassword) {
        return location == Routes.changePassword ? null : Routes.changePassword;
      }
      // As on the web: new students fill in their details once.
      if (mustCompleteProfile) {
        return location == Routes.completeProfile
            ? null
            : Routes.completeProfile;
      }
      if (location == Routes.login ||
          location == Routes.splash ||
          location == Routes.completeProfile) {
        return Routes.home;
      }
      if (role != null &&
          location.startsWith('/section/') &&
          !sectionsFor(role).any((s) => s.path == location)) {
        return Routes.home;
      }
      return null;
  }
}

final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen<AuthState>(authControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);

  // The tabs' navigator, so a tab can close the pages opened above a section.
  final shellNavigator = GlobalKey<NavigatorState>(debugLabel: 'shell');

  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: refresh,
    redirect: (context, state) {
      final auth = ref.read(authControllerProvider);
      return authRedirect(
        auth.status,
        state.matchedLocation,
        mustChangePassword: auth.session?.user.forcePasswordChange ?? false,
        role: auth.session?.user.role,
        mustCompleteProfile: auth.session?.user.role == UserRole.student &&
            !auth.session!.user.isProfileComplete,
      );
    },
    routes: [
      GoRoute(
        path: Routes.splash,
        builder: (_, _) => const Scaffold(body: LoadingView()),
      ),
      GoRoute(path: Routes.login, builder: (_, _) => const LoginPage()),
      GoRoute(
        path: Routes.changePassword,
        builder: (_, _) => const ChangePasswordPage(),
      ),
      GoRoute(
        path: Routes.completeProfile,
        builder: (_, _) => const CompleteProfilePage(),
      ),
      ShellRoute(
        navigatorKey: shellNavigator,
        builder: (_, state, child) => AppShell(
            location: state.uri.path,
            navigator: shellNavigator,
            child: child),
        routes: [
          GoRoute(path: Routes.home, builder: (_, _) => const RoleHomePage()),
          GoRoute(
              path: Routes.profile, builder: (_, _) => const ProfilePage()),
          GoRoute(
            path: '/section/:name',
            // Rebuilt per section and account, so no state leaks across.
            pageBuilder: (_, state) {
              final role = ref.read(authControllerProvider).session?.user.role;
              final section =
                  NavSection.values.asNameMap()[state.pathParameters['name']];
              return NoTransitionPage(
                key: state.pageKey,
                child: role == null || section == null
                    ? const LoadingView()
                    : sectionPage(section, role),
              );
            },
          ),
        ],
      ),
    ],
  );
});
