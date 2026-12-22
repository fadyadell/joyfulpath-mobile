import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/user_role.dart';
import '../../core/utils/role_label.dart';
import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/api_view.dart';
import '../announcements/announcements_block.dart';
import '../students/student_detail_page.dart';
import 'dashboard_blocks.dart';

/// Landing page: the role's dashboard, announcements and saved accounts.
class RoleHomePage extends ConsumerWidget {
  const RoleHomePage({super.key});

  Widget _dashboard(UserRole role) => switch (role) {
        UserRole.student => const StudentDashboard(),
        UserRole.parent => const ParentDashboard(),
        UserRole.instructor => const InstructorDashboard(),
        UserRole.admin || UserRole.priest => const SupervisorDashboard(),
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l;
    final auth = ref.watch(authControllerProvider);
    // Null for one frame after sign-out, before the router redirects.
    final session = auth.session;
    if (session == null) return const SizedBox.shrink();
    final user = session.user;
    final others =
        auth.accounts.where((s) => s.user.id != user.id).toList();

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(apiGetProvider),
      child: ListView(
        key: ValueKey(user.id),
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Text(l10n.welcome(user.displayName ?? user.username),
              style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(roleLabel(l10n, user.role), key: const Key('role-label')),
          if (others.isNotEmpty) ...[
            SectionTitle(l10n.switchAccount),
            for (final s in others)
              RowCard(
                icon: Icons.person,
                title: s.user.displayName ?? s.user.username,
                subtitle: roleLabel(l10n, s.user.role),
                onTap: () => ref
                    .read(authControllerProvider.notifier)
                    .switchTo(s.user.id),
              ),
          ],
          const SizedBox(height: 12),
          _dashboard(user.role),
          AnnouncementsBlock(role: user.role),
        ],
      ),
    );
  }
}

class ParentDashboard extends StatelessWidget {
  const ParentDashboard({super.key});

  @override
  Widget build(BuildContext context) => ApiBlock(
        path: '/parent/children',
        builder: (context, data) {
          final l = context.l;
          final children = asList(asMap(data)['children']);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SectionTitle(l.myChildren),
              if (children.isEmpty) Text(l.emptyList),
              for (final child in children)
                RowCard(
                  icon: Icons.child_care,
                  title: personName(child),
                  subtitle: joinParts([
                    '${l.xp}: ${child['totalXp'] ?? 0}',
                    '${l.points}: ${child['totalPoints'] ?? 0}',
                    '${l.streak}: ${child['currentStreak'] ?? 0}',
                  ]),
                  onTap: () => StudentDetailPage.open(context, child),
                ),
            ],
          );
        },
      );
}
