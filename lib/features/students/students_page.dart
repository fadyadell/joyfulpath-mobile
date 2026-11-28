import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/user_role.dart';
import '../../shared/data/api_data.dart';
import '../../shared/data/options.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';
import 'student_detail_page.dart';

/// A search box above a server-side searched list.
class SearchableList extends StatefulWidget {
  const SearchableList({super.key, required this.path, required this.item});

  /// Without the `search` parameter.
  final String path;
  final Widget Function(BuildContext context, Json row) item;

  @override
  State<SearchableList> createState() => _SearchableListState();
}

class _SearchableListState extends State<SearchableList> {
  String _term = '';
  Timer? _debounce;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _changed(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 400),
        () => setState(() => _term = value.trim()));
  }

  @override
  Widget build(BuildContext context) {
    final join = widget.path.contains('?') ? '&' : '?';
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
          child: TextField(
            onChanged: _changed,
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search),
              hintText: context.l.search,
            ),
          ),
        ),
        Expanded(
          child: ApiList(
            path: _term.isEmpty
                ? widget.path
                : '${widget.path}${join}search=${Uri.encodeQueryComponent(_term)}',
            item: widget.item,
          ),
        ),
      ],
    );
  }
}

/// Children visible to staff. Excel import stays on the web.
class StudentsPage extends ConsumerWidget {
  const StudentsPage({super.key, required this.role});

  final UserRole role;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final classes = await classOptions(context, ref);
    if (classes == null || !context.mounted) return;
    Json credentials = {};
    final saved = await openForm(
      context,
      title: l.newStudent,
      fields: [
        FieldSpec('studentName', l.studentName,
            required: true, minLength: 2, maxLength: 200),
        // Instructors may only add children to their own classes.
        FieldSpec('classId', l.className,
            type: FieldType.choice,
            options: classes,
            required: role == UserRole.instructor),
        FieldSpec('gender', l.gender,
            type: FieldType.choice,
            options: {'male': l.male, 'female': l.female}),
        FieldSpec('dateOfBirth', l.dateOfBirth, type: FieldType.date),
        FieldSpec('year', l.schoolYear, maxLength: 100),
        FieldSpec('school', l.school, maxLength: 150),
        FieldSpec('phone', l.phone, maxLength: 20),
        FieldSpec('address', l.address, maxLength: 300),
        FieldSpec('fatherName', l.fatherName, maxLength: 200),
        FieldSpec('fatherPhone', l.fatherPhone, maxLength: 20),
        FieldSpec('motherName', l.motherName, maxLength: 200),
        FieldSpec('motherPhone', l.motherPhone, maxLength: 20),
      ],
      submit: (api, values) async {
        credentials =
            asMap(await api.post<Object?>('/students', body: values));
      },
    );
    if (!saved || !context.mounted) return;
    for (final c in [
      ...asList(credentials['students']),
      ...asList(credentials['parents']),
    ]) {
      if (!context.mounted) return;
      await showCredentials(
          context, '${c['username']}', '${c['temporaryPassword'] ?? ''}');
    }
  }

  Future<void> _edit(BuildContext context, Json s) => openForm(
        context,
        title: context.l.edit,
        fields: [
          for (final f in [
            ('displayName', context.l.displayName, s['displayName']),
            ('year', context.l.schoolYear, s['schoolYear']),
            ('school', context.l.school, s['school']),
            ('phone', context.l.phone, s['phone']),
          ])
            FieldSpec(f.$1, f.$2, initial: f.$3),
        ],
        submit: (api, values) =>
            api.patch<Object?>('/students/${s['id']}', body: values),
      );

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionScaffold(
        onAdd: () => _create(context, ref),
        child: SearchableList(
          path: '/students?take=200',
          item: (context, s) => RowCard(
            icon: Icons.person,
            title: personName(s),
            subtitle: joinParts([
              asList(s['classes']).map((c) => c['name']).join(', '),
              s['schoolYear'],
            ]),
            onTap: () => StudentDetailPage.open(context, s),
            trailing: PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'edit') {
                  await _edit(context, s);
                } else if (await confirm(context, context.l.confirmDelete) &&
                    context.mounted) {
                  await runAction(context, ref,
                      (api) => api.delete('/students/${s['id']}'));
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(value: 'edit', child: Text(context.l.edit)),
                PopupMenuItem(value: 'delete', child: Text(context.l.delete)),
              ],
            ),
          ),
        ),
      );
}
