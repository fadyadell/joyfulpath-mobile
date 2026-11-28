import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/user_role.dart';
import '../../shared/data/api_data.dart';
import '../../shared/data/options.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';
import '../students/student_detail_page.dart';

List<FieldSpec> _classFields(BuildContext context, [Json c = const {}]) {
  final l = context.l;
  return [
    FieldSpec('name', l.title,
        required: true, initial: c['name'], maxLength: 150),
    FieldSpec('description', l.description,
        type: FieldType.multiline,
        initial: c['description'],
        maxLength: 1000),
    FieldSpec('gradeLevel', l.gradeLevel,
        initial: c['gradeLevel'], maxLength: 100),
    FieldSpec('maxStudents', l.maxStudents,
        type: FieldType.number, initial: c['maxStudents']),
  ];
}

class ClassesPage extends ConsumerWidget {
  const ClassesPage({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionScaffold(
        onAdd: () => openForm(
          context,
          title: context.l.newClass,
          fields: _classFields(context),
          submit: (api, values) => api.post<Object?>('/classes', body: values),
        ),
        child: ApiList(
          path: '/classes',
          item: (context, c) => RowCard(
            icon: Icons.school,
            title: '${c['name']}',
            subtitle: joinParts([
              c['gradeLevel'],
              '${context.l.membersCount}: ${c['studentCount'] ?? 0}',
            ]),
            onTap: () => openPage(context, '${c['name']}',
                ClassDetail(id: '${c['id']}', role: role)),
          ),
        ),
      );
}

class ClassDetail extends ConsumerWidget {
  const ClassDetail({super.key, required this.id, required this.role});

  final String id;
  final UserRole role;

  Future<void> _addMember(
      BuildContext context, WidgetRef ref, String kind) async {
    final options = await loadOptions(
      context,
      ref,
      kind == 'students'
          ? '/students?take=200'
          : '/users?role=instructor&limit=100',
      personName,
    );
    if (options == null || !context.mounted) return;
    final picked = await pickOne(context, options);
    if (picked == null || !context.mounted) return;
    await runAction(
        context, ref, (api) => api.post('/classes/$id/$kind/$picked'));
  }

  Widget _member(BuildContext context, WidgetRef ref, Json user, String kind,
          {bool removable = true}) =>
      RowCard(
        icon: Icons.person,
        title: personName(user),
        subtitle: '${user['phone'] ?? ''}',
        onTap: kind == 'students'
            ? () => StudentDetailPage.open(context, user)
            : null,
        trailing: removable
            ? IconButton(
                tooltip: context.l.remove,
                icon: const Icon(Icons.person_remove),
                onPressed: () async {
                  if (!await confirm(context, context.l.confirmDelete) ||
                      !context.mounted) {
                    return;
                  }
                  await runAction(context, ref,
                      (api) => api.delete('/classes/$id/$kind/${user['id']}'));
                },
              )
            : null,
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) => ApiView(
        path: '/classes/$id',
        builder: (context, data) {
          final l = context.l;
          final c = asMap(data);
          final supervisor = role.isSupervisor;
          return [
            RowCard(
              title: '${c['name']}',
              subtitle: joinParts([c['description'], c['academicYear']]),
              trailing: IconButton(
                tooltip: l.edit,
                icon: const Icon(Icons.edit),
                onPressed: () => openForm(
                  context,
                  title: l.edit,
                  fields: _classFields(context, c),
                  submit: (api, values) =>
                      api.patch<Object?>('/classes/$id', body: values),
                ),
              ),
            ),
            SectionTitle(l.instructors),
            for (final i in asList(c['instructors']))
              _member(context, ref, i, 'instructors', removable: supervisor),
            if (supervisor)
              OutlinedButton(
                onPressed: () => _addMember(context, ref, 'instructors'),
                child: Text(l.addInstructor),
              ),
            SectionTitle(l.membersCount),
            for (final m in asList(c['members']))
              if (m['role'] == 'student')
                _member(context, ref, asMap(m['user']), 'students'),
            OutlinedButton(
              onPressed: () => _addMember(context, ref, 'students'),
              child: Text(l.addStudent),
            ),
            if (supervisor)
              TextButton(
                onPressed: () async {
                  final navigator = Navigator.of(context);
                  if (!await confirm(context, l.confirmDelete) ||
                      !context.mounted) {
                    return;
                  }
                  navigator.pop();
                  await runAction(
                      context, ref, (api) => api.delete('/classes/$id'));
                },
                child: Text(l.delete),
              ),
          ];
        },
      );
}
