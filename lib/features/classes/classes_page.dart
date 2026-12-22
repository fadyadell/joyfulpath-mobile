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
    // Required by the backend (`Class.academicYear`).
    FieldSpec('academicYear', l.academicYear,
        required: true,
        initial: c['academicYear'] ?? '${DateTime.now().year}',
        maxLength: 20),
    FieldSpec('gradeLevel', l.gradeLevel,
        initial: c['gradeLevel'], maxLength: 100),
    FieldSpec('maxStudents', l.maxStudents,
        type: FieldType.number, initial: c['maxStudents']),
  ];
}

/// Admins and instructors create, edit and delete classes and add or remove
/// children; the backend refuses priests (403).
bool canManageClasses(UserRole role) =>
    role == UserRole.admin || role == UserRole.instructor;

/// `members[]` holds children and instructors, told apart by `role`.
List<Json> classMembers(Json c, String role) => [
      for (final m in asList(c['members']))
        if (m['role'] == role) m,
    ];

class ClassesPage extends ConsumerWidget {
  const ClassesPage({super.key, required this.role});

  final UserRole role;

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionScaffold(
        onAdd: !canManageClasses(role)
            ? null
            : () => openForm(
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
              '${context.l.membersCount}: ${classMembers(c, 'student').length}',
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

  /// Only children can be added; the backend has no route for instructors.
  Future<void> _addStudent(
      BuildContext context, WidgetRef ref, Set<String> current) async {
    final options = await loadOptions(
        context, ref, '/students?take=200', personName);
    if (options == null || !context.mounted) return;
    options.removeWhere((key, _) => current.contains(key));
    final picked = await pickOne(context, options);
    if (picked == null || !context.mounted) return;
    await runAction(
        context, ref, (api) => api.post('/classes/$id/students/$picked'));
  }

  Widget _student(BuildContext context, WidgetRef ref, Json user,
          {required bool manage}) =>
      RowCard(
        icon: Icons.person,
        title: personName(user),
        onTap: () => StudentDetailPage.open(context, user),
        trailing: !manage
            ? null
            : IconButton(
                tooltip: context.l.remove,
                icon: const Icon(Icons.person_remove),
                onPressed: () async {
                  if (!await confirm(context, context.l.confirmDelete) ||
                      !context.mounted) {
                    return;
                  }
                  await runAction(
                      context,
                      ref,
                      (api) =>
                          api.delete('/classes/$id/students/${user['id']}'));
                },
              ),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) => ApiView(
        path: '/classes/$id',
        builder: (context, data) {
          final l = context.l;
          final c = asMap(data);
          final manage = canManageClasses(role);
          final students = classMembers(c, 'student');
          return [
            RowCard(
              title: '${c['name']}',
              subtitle: joinParts(
                  [c['description'], c['gradeLevel'], c['academicYear']]),
              trailing: !manage
                  ? null
                  : IconButton(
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
            for (final m in classMembers(c, 'instructor'))
              RowCard(icon: Icons.person, title: personName(m['user'])),
            SectionTitle(l.membersCount),
            for (final m in students)
              _student(context, ref, asMap(m['user']), manage: manage),
            if (manage)
              OutlinedButton(
                onPressed: () => _addStudent(context, ref,
                    {for (final m in students) '${m['userId']}'}),
                child: Text(l.addStudent),
              ),
            // Deleting a class also deletes its lessons, tasks and records.
            if (role == UserRole.admin)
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
