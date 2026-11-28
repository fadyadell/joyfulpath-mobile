import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/role_label.dart';

/// Landing page after sign-in, shared by all five roles for now. Phase 4
/// replaces the body with the per-role dashboards; the account switcher stays.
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

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l10n.welcome(user.displayName ?? user.username),
            style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(roleLabel(l10n, user.role), key: const Key('role-label')),
        if (others.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(l10n.switchAccount,
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          for (final s in others)
            Card(
              child: ListTile(
                leading: const Icon(Icons.person),
                title: Text(s.user.displayName ?? s.user.username),
                subtitle: Text(roleLabel(l10n, s.user.role)),
                onTap: () => ref
                    .read(authControllerProvider.notifier)
                    .switchTo(s.user.id),
              ),
            ),
        ],
      ],
    );
  }
}
