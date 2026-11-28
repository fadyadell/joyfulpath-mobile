import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/user_role.dart';
import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';

/// Prayer requests and their replies. The backend decides who sees which.
class PrayersPage extends ConsumerWidget {
  const PrayersPage({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final staff = role.isSupervisor || role == UserRole.instructor;
    // The backend saves replies from priests and instructors only.
    final canReply =
        role == UserRole.priest || role == UserRole.instructor;
    return SectionScaffold(
      onAdd: () => openForm(
        context,
        title: l.newPrayer,
        fields: [
          FieldSpec('title', l.title),
          FieldSpec('body', l.prayerText,
              type: FieldType.multiline, required: true),
          FieldSpec('isPrivate', l.privatePrayer, type: FieldType.toggle),
        ],
        submit: (api, values) => api.post<Object?>('/prayer-requests',
            body: {...values, 'type': 'prayer'}),
      ),
      child: ApiList(
        path: '/prayer-requests',
        item: (context, p) {
          final answered = p['isAddressed'] == true;
          return RowCard(
            icon: answered ? Icons.check_circle : Icons.volunteer_activism,
            title: '${p['title'] ?? p['body']}',
            subtitle: joinParts([
              if (p['title'] != null) p['body'],
              if (p['student'] != null) personName(p['student']),
              if (answered) l.answered,
              fmtDate(p['createdAt']),
              for (final r in asList(p['responses']))
                '\n${personName(r['responder'])}: ${r['message']}',
            ]),
            trailing: !staff
                ? null
                : PopupMenuButton<String>(
                    onSelected: (action) async {
                      if (action == 'reply') {
                        await openForm(
                          context,
                          title: l.reply,
                          fields: [
                            FieldSpec('response', l.reply,
                                type: FieldType.multiline, required: true),
                          ],
                          submit: (api, values) => api.patch<Object?>(
                              '/prayer-requests/${p['id']}',
                              body: values),
                        );
                      } else {
                        await runAction(
                            context,
                            ref,
                            (api) => api.patch('/prayer-requests/${p['id']}',
                                body: {'isAddressed': true}));
                      }
                    },
                    itemBuilder: (_) => [
                      PopupMenuItem(
                          value: 'done', child: Text(l.markAnswered)),
                      if (canReply)
                        PopupMenuItem(value: 'reply', child: Text(l.reply)),
                    ],
                  ),
          );
        },
      ),
    );
  }
}
