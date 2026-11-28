import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/localization/app_localizations.dart';

/// Landing page after sign-in, shared by all five roles in Phase 1.
/// Phase 4 replaces the body with the per-role dashboards; the account
/// switcher and sign-out stay.
class RoleHomePage extends ConsumerWidget {
  const RoleHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final auth = ref.watch(authControllerProvider);
    // Null for one frame after sign-out, before the router redirects.
    final session = auth.session;
    if (session == null) return const SizedBox.shrink();
    final user = session.user;
    final others =
        auth.accounts.where((s) => s.user.id != user.id).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          IconButton(
            tooltip: l10n.signOut,
            icon: const Icon(Icons.logout),
            onPressed: () =>
                ref.read(authControllerProvider.notifier).signOut(),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.welcome(user.displayName ?? user.username),
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(user.role.wire, key: const Key('role-label')),
          if (others.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(l10n.switchAccount,
                style: Theme.of(context).textTheme.titleMedium),
            for (final s in others)
              ListTile(
                leading: const Icon(Icons.person),
                title: Text(s.user.displayName ?? s.user.username),
                subtitle: Text(s.user.role.wire),
                onTap: () => ref
                    .read(authControllerProvider.notifier)
                    .switchTo(s.user.id),
              ),
          ],
        ],
      ),
    );
  }
}
