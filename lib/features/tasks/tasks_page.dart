import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/user_role.dart';
import '../../shared/data/api_data.dart';
import '../../shared/data/options.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';
import '../lessons/lessons_page.dart' show isStaff;

List<FieldSpec> _taskFields(BuildContext context,
    {Json task = const {}, Map<String, String>? classes}) {
  final l = context.l;
  final due = '${task['dueDate'] ?? ''}';
  return [
    if (classes != null)
      FieldSpec('classId', l.className,
          type: FieldType.choice, options: classes, required: true),
    FieldSpec('title', l.title, required: true, initial: task['title']),
    FieldSpec('description', l.description,
        type: FieldType.multiline,
        required: true,
        initial: task['description']),
    FieldSpec('dueDate', l.dueDate,
        type: FieldType.date,
        initial: due.length >= 10 ? due.substring(0, 10) : null),
    FieldSpec('xpReward', l.xpReward,
        type: FieldType.number, initial: task['xpReward']),
    FieldSpec('pointsReward', l.pointsReward,
        type: FieldType.number, initial: task['pointsReward']),
  ];
}

class TasksPage extends ConsumerWidget {
  const TasksPage({super.key, required this.role});

  final UserRole role;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final classes = await classOptions(context, ref);
    if (classes == null || !context.mounted) return;
    await openForm(
      context,
      title: context.l.newTask,
      fields: _taskFields(context, classes: classes),
      submit: (api, values) => api.post<Object?>('/tasks',
          body: {...values, 'taskType': 'general'}),
    );
  }

  Widget _item(BuildContext context, WidgetRef ref, Json task) {
    final l = context.l;
    final submissions = asList(task['submissions']);
    final mine = role == UserRole.student && submissions.isNotEmpty
        ? submissions.first
        : null;
    final canSubmit = role == UserRole.student && mine?['status'] != 'approved';

    return RowCard(
      icon: Icons.task_alt,
      title: '${task['title']}',
      subtitle: joinParts([
        task['description'],
        fmtDate(task['dueDate']),
        if (mine != null) context.code(mine['status']),
        mine?['feedback'],
      ]),
      onTap: canSubmit
          ? () => openForm(
                context,
                title: l.submitTask,
                fields: [
                  FieldSpec('content', l.yourAnswer,
                      type: FieldType.multiline,
                      required: true,
                      initial: mine?['content']),
                ],
                submit: (api, values) => api.post<Object?>(
                    '/tasks/${task['id']}/submit',
                    body: values),
              )
          : null,
      trailing: !isStaff(role)
          ? null
          : PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'edit') {
                  await openForm(
                    context,
                    title: l.edit,
                    fields: _taskFields(context, task: task),
                    submit: (api, values) => api
                        .patch<Object?>('/tasks/${task['id']}', body: values),
                  );
                } else if (await confirm(context, l.confirmDelete) &&
                    context.mounted) {
                  await runAction(context, ref,
                      (api) => api.delete('/tasks/${task['id']}'));
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(l.edit)),
                PopupMenuItem(value: 'delete', child: Text(l.delete)),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionScaffold(
        onAdd: isStaff(role) ? () => _create(context, ref) : null,
        child: ApiList(
          path: '/tasks',
          where: (t) => isStaff(role) || t['status'] == 'published',
          header: [
            if (isStaff(role))
              OutlinedButton(
                onPressed: () => openPage(
                    context, context.l.submissions, const _Submissions()),
                child: Text(context.l.submissions),
              ),
          ],
          item: (context, task) => _item(context, ref, task),
        ),
      );
}

/// `GET /tasks/submissions`, newest first, with approve and reject.
class _Submissions extends ConsumerWidget {
  const _Submissions();

  Future<void> _review(BuildContext context, Json s, String status) => openForm(
        context,
        title: status == 'approved' ? context.l.approve : context.l.reject,
        fields: [
          FieldSpec('feedback', context.l.feedback,
              type: FieldType.multiline, maxLength: 2000),
        ],
        submit: (api, values) => api.patch<Object?>(
            '/tasks/submissions/${s['id']}/review',
            body: {...values, 'status': status}),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) => ApiList(
        path: '/tasks/submissions',
        item: (context, s) => Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('${s['studentName']} · ${s['taskTitleEn']}',
                    style: Theme.of(context).textTheme.titleSmall),
                Text('${s['submissionText'] ?? ''}'),
                Text(joinParts(
                    [context.code(s['status']), fmtDate(s['submittedAt'])])),
                if (s['status'] == 'pending')
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => _review(context, s, 'rejected'),
                        child: Text(context.l.reject),
                      ),
                      TextButton(
                        onPressed: () => _review(context, s, 'approved'),
                        child: Text(context.l.approve),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      );
}
