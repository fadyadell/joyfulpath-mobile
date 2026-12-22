import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../../core/auth/user_role.dart';
import '../../shared/data/api_data.dart';
import '../../shared/data/options.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';
import '../lessons/lessons_page.dart' show canAuthor, isStaff, isVisibleTo;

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

/// The form gives `YYYY-MM-DD`; the backend stores a DateTime and answers a
/// bare date with 500, so send midnight UTC in full ISO form.
Json _withIsoDue(Json values) {
  final due = DateTime.tryParse('${values['dueDate'] ?? ''}');
  return {
    ...values,
    if (due != null)
      'dueDate':
          DateTime.utc(due.year, due.month, due.day).toIso8601String(),
  };
}

/// A child's own submission was accepted (`approved` in older data).
bool _accepted(Json? submission) =>
    submission?['status'] == 'accepted' || submission?['status'] == 'approved';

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
          body: {..._withIsoDue(values), 'taskType': 'general'}),
    );
  }

  Widget _item(BuildContext context, WidgetRef ref, Json task) {
    final l = context.l;
    final submissions = asList(task['submissions']);
    final mine = role == UserRole.student && submissions.isNotEmpty
        ? submissions.first
        : null;
    final canSubmit = role == UserRole.student && !_accepted(mine);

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
                    submit: (api, values) => api.patch<Object?>(
                        '/tasks/${task['id']}',
                        body: _withIsoDue(values)),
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
        onAdd: canAuthor(role) ? () => _create(context, ref) : null,
        child: ApiList(
          path: '/tasks',
          where: (t) => isVisibleTo(role, t),
          header: [
            if (canAuthor(role))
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

/// `GET /tasks/submissions`, newest first, with accept and reject.
class _Submissions extends ConsumerWidget {
  const _Submissions();

  /// `PATCH /tasks/submissions/:id/review` needs status (`accepted` or
  /// `rejected`; only `accepted` awards), non-empty feedback and whole-number
  /// xpAwarded and pointsAwarded. Accepting starts from the task's rewards.
  Future<void> _review(
      BuildContext context, WidgetRef ref, Json s, bool accept) async {
    final l = context.l;
    Json task = {};
    if (accept) {
      try {
        task = asMap(await ref
            .read(apiClientProvider)
            .get<Object?>('/tasks/${s['taskId']}'));
      } catch (_) {}
      if (!context.mounted) return;
    }
    await openForm(
      context,
      title: accept ? l.approve : l.reject,
      fields: [
        FieldSpec('feedback', l.feedback,
            type: FieldType.multiline, required: true, maxLength: 2000),
        if (accept) ...[
          FieldSpec('xpAwarded', l.xp,
              type: FieldType.number,
              required: true,
              initial: task['xpReward'] ?? 0),
          FieldSpec('pointsAwarded', l.points,
              type: FieldType.number,
              required: true,
              initial: task['pointsReward'] ?? s['points'] ?? 0),
        ],
      ],
      submit: (api, values) => api.patch<Object?>(
          '/tasks/submissions/${s['id']}/review',
          body: {
            'xpAwarded': 0,
            'pointsAwarded': 0,
            ...values,
            'status': accept ? 'accepted' : 'rejected',
          }),
    );
  }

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
                Text(joinParts([
                  context.code(s['status']),
                  fmtDate(s['submittedAt']),
                  s['feedbackEn'],
                ])),
                if (s['status'] == 'pending')
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    children: [
                      TextButton(
                        onPressed: () => _review(context, ref, s, false),
                        child: Text(context.l.reject),
                      ),
                      TextButton(
                        onPressed: () => _review(context, ref, s, true),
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
