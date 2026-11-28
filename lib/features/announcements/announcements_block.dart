import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/user_role.dart';
import '../../shared/data/api_data.dart';
import '../../shared/data/options.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';

/// Announcements on the dashboard. `GET /announcements` returns church-wide
/// ones; with `classId` it adds that class's.
class AnnouncementsBlock extends ConsumerWidget {
  const AnnouncementsBlock({super.key, required this.role});

  final UserRole role;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final classes = await classOptions(context, ref);
    if (classes == null || !context.mounted) return;
    await openForm(
      context,
      title: l.newAnnouncement,
      fields: [
        FieldSpec('title', l.title, required: true),
        FieldSpec('content', l.details,
            type: FieldType.multiline, required: true),
        // Instructors may only post to their own classes.
        FieldSpec('classId', l.className,
            type: FieldType.choice,
            options: classes,
            required: role == UserRole.instructor),
      ],
      submit: (api, values) =>
          api.post<Object?>('/announcements', body: values),
    );
  }

  Widget _list(String path) => ApiBlock(
        path: path,
        builder: (context, data) {
          final rows = asList(data);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (rows.isEmpty) Text(context.l.emptyList),
              for (final a in rows.take(10))
                RowCard(
                  icon: Icons.campaign,
                  title: '${a['title']}',
                  subtitle: joinParts([
                    a['content'],
                    personName(a['author']),
                    fmtDate(a['createdAt']),
                  ]),
                ),
            ],
          );
        },
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final canPost = role.isSupervisor || role == UserRole.instructor;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: SectionTitle(context.l.announcements)),
            if (canPost)
              IconButton(
                tooltip: context.l.newAnnouncement,
                icon: const Icon(Icons.add),
                onPressed: () => _create(context, ref),
              ),
          ],
        ),
        if (role.isSupervisor)
          _list('/announcements')
        else
          ApiBlock(
            path: '/classes',
            builder: (_, data) {
              final classes = asList(data);
              return _list(classes.isEmpty
                  ? '/announcements'
                  : '/announcements?classId=${classes.first['id']}');
            },
          ),
      ],
    );
  }
}
