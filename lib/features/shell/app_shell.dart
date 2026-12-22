import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/routing/nav_items.dart';
import '../../shared/widgets/api_view.dart';
import '../notifications/notifications_page.dart';

/// App bar and role-based bottom navigation around every signed-in screen.
class AppShell extends ConsumerWidget {
  const AppShell({
    super.key,
    required this.location,
    required this.child,
    this.navigator,
  });

  final String location;
  final Widget child;

  /// The navigator [child] holds. Pages opened from a section are pushed
  /// there without a route of their own, so going to another tab would leave
  /// them on top; [_goTo] closes them first.
  final GlobalKey<NavigatorState>? navigator;

  void _goTo(GoRouter router, String path) {
    navigator?.currentState?.popUntil((route) => route.settings is Page);
    router.go(path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authControllerProvider).session?.user;
    // Null for one frame after sign-out, before the router redirects.
    if (user == null) return const SizedBox.shrink();

    final all = sectionsFor(user.role);
    final bar = barSectionsFor(user.role);
    final current = all.firstWhere((s) => s.path == location,
        orElse: () => NavSection.dashboard);
    final barIndex = bar.indexOf(current);

    return Scaffold(
      appBar: AppBar(
        title: Text(current == NavSection.dashboard
            ? l10n.appName
            : current.label(l10n)),
        actions: [
          IconButton(
            tooltip: l10n.notifications,
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () => openPage<void>(
                context, l10n.notifications, const NotificationsPage()),
          ),
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: barIndex < 0 ? bar.length : barIndex,
        onDestinationSelected: (i) {
          if (i < bar.length) {
            _goTo(GoRouter.of(context), bar[i].path);
          } else {
            _showMore(
                context,
                [
                  for (final s in all)
                    if (!bar.contains(s)) s,
                ],
                current);
          }
        },
        destinations: [
          for (final s in bar)
            NavigationDestination(icon: Icon(s.icon), label: s.label(l10n)),
          NavigationDestination(
              icon: const Icon(Icons.grid_view), label: l10n.navMore),
        ],
      ),
    );
  }

  void _showMore(
      BuildContext context, List<NavSection> sections, NavSection current) {
    final l10n = AppLocalizations.of(context);
    final router = GoRouter.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheet) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final s in sections)
              ListTile(
                leading: Icon(s.icon),
                title: Text(s.label(l10n)),
                selected: s == current,
                onTap: () {
                  Navigator.of(sheet).pop();
                  _goTo(router, s.path);
                },
              ),
          ],
        ),
      ),
    );
  }
}
