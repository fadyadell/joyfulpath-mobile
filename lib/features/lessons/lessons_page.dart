import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/user_role.dart';
import '../../shared/data/api_data.dart';
import '../../shared/data/options.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';
import '../../shared/widgets/tactile_button.dart';

bool isStaff(UserRole role) =>
    role.isSupervisor || role == UserRole.instructor;

/// Who may create lessons, tasks and quizzes and review submissions: the
/// backend refuses priests (403) although they may edit and delete.
bool canAuthor(UserRole role) =>
    role == UserRole.admin || role == UserRole.instructor;

/// What children see. Seeded and older rows use other statuses than
/// `published` (e.g. `active`), so only drafts are hidden.
bool isVisibleTo(UserRole role, Json row) =>
    isStaff(role) || row['status'] != 'draft';

/// `bibleReferences` is free text, or a JSON array (schema default `[]`).
String bibleRefsText(Object? raw) {
  final text = '${raw ?? ''}'.trim();
  if (!text.startsWith('[')) return text;
  try {
    return (jsonDecode(text) as List).map((r) => '$r').join(', ');
  } on Object {
    return text;
  }
}

/// Create (with [classes]) or edit a lesson.
List<FieldSpec> _lessonFields(BuildContext context,
    {Json lesson = const {}, Map<String, String>? classes}) {
  final l = context.l;
  return [
    if (classes != null)
      FieldSpec('classId', l.className,
          type: FieldType.choice, options: classes, required: true),
    FieldSpec('title', l.title, required: true, initial: lesson['title']),
    FieldSpec('content', l.content,
        type: FieldType.multiline,
        required: true,
        initial: lesson['content']),
    FieldSpec('description', l.description,
        initial: lesson['description']),
    FieldSpec('bibleReferences', l.bibleReferences,
        initial: bibleRefsText(lesson['bibleReferences'])),
    FieldSpec('xpReward', l.xpReward,
        type: FieldType.number, initial: lesson['xpReward']),
    FieldSpec('pointsReward', l.pointsReward,
        type: FieldType.number, initial: lesson['pointsReward']),
    FieldSpec('status', l.publish,
        type: FieldType.choice,
        initial: lesson['status'] ?? 'published',
        options: {'published': l.stPublished, 'draft': l.stDraft}),
  ];
}

class LessonsPage extends ConsumerWidget {
  const LessonsPage({super.key, required this.role});

  final UserRole role;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final classes = await classOptions(context, ref);
    if (classes == null || !context.mounted) return;
    await openForm(
      context,
      title: context.l.newLesson,
      fields: _lessonFields(context, classes: classes),
      submit: (api, values) => api.post<Object?>('/lessons', body: values),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionScaffold(
        onAdd: canAuthor(role) ? () => _create(context, ref) : null,
        child: ApiList(
          path: '/lessons',
          where: (l) => isVisibleTo(role, l),
          item: (context, lesson) {
            final progress = asList(lesson['progress']);
            return RowCard(
              icon: Icons.menu_book,
              title: '${lesson['title']}',
              subtitle: joinParts([
                lesson['description'],
                if (progress.isNotEmpty)
                  context.code(progress.first['status']),
                if (isStaff(role)) context.code(lesson['status']),
              ]),
              onTap: () => openPage(context, '${lesson['title']}',
                  _LessonDetail(id: '${lesson['id']}', role: role)),
            );
          },
        ),
      );
}

class _LessonDetail extends ConsumerWidget {
  const _LessonDetail({required this.id, required this.role});

  final String id;
  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ApiView(
        path: '/lessons/$id',
        builder: (context, data) {
          final l = context.l;
          final lesson = asMap(data);
          final refs = bibleRefsText(lesson['bibleReferences']);
          final attachments = asList(lesson['attachments']);
          return [
            Text('${lesson['title']}',
                style: Theme.of(context).textTheme.headlineSmall),
            if (refs.isNotEmpty) ...[
              SectionTitle(l.bibleReferences),
              Text(refs),
            ],
            const SizedBox(height: 12),
            SelectableText('${lesson['content'] ?? ''}'),
            if (attachments.isNotEmpty) ...[
              SectionTitle(l.attachments),
              // Opening files is not built yet; the web has them.
              for (final a in attachments)
                RowCard(
                    icon: Icons.attach_file, title: '${a['fileName']}'),
            ],
            const SizedBox(height: 24),
            if (role == UserRole.student) ...[
              OutlinedButton(
                onPressed: () => runAction(context, ref,
                    (api) => api.post('/lessons/$id/start')),
                child: Text(l.startLesson),
              ),
              const SizedBox(height: 12),
              TactileButton(
                label: l.completeLesson,
                onPressed: () => runAction(context, ref,
                    (api) => api.post('/lessons/$id/complete')),
              ),
            ],
            if (isStaff(role)) ...[
              OutlinedButton(
                onPressed: () => openForm(
                  context,
                  title: l.edit,
                  fields: _lessonFields(context, lesson: lesson),
                  submit: (api, values) =>
                      api.patch<Object?>('/lessons/$id', body: values),
                ),
                child: Text(l.edit),
              ),
              TextButton(
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  if (!await confirm(context, l.confirmDelete) ||
                      !context.mounted) {
                    return;
                  }
                  navigator.pop();
                  await runAction(
                      context, ref, (api) => api.delete('/lessons/$id'));
                },
                child: Text(l.delete),
              ),
            ],
          ];
        },
      );
}
