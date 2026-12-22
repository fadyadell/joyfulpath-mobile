import 'dart:async';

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
import 'student_detail_page.dart';

/// A search box above a server-side searched list.
class SearchableList extends StatefulWidget {
  const SearchableList({
    super.key,
    required this.path,
    required this.item,
    this.param = 'search',
  });

  /// Without the search parameter.
  final String path;

  /// The query parameter the endpoint searches by.
  final String param;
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
                : '${widget.path}$join${widget.param}=${Uri.encodeQueryComponent(_term)}',
            item: widget.item,
          ),
        ),
      ],
    );
  }
}

/// Children visible to staff. Admins and priests add, edit and archive
/// them; instructors only read (the backend refuses them). Excel import
/// stays on the web.
class StudentsPage extends ConsumerWidget {
  const StudentsPage({super.key, required this.role});

  final UserRole role;

  bool get _canManage => role.isSupervisor;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final classes = await classOptions(context, ref);
    if (classes == null || !context.mounted) return;
    Json created = {};
    final saved = await openForm(
      context,
      title: l.newStudent,
      fields: [
        FieldSpec('studentName', l.studentName,
            required: true, minLength: 2, maxLength: 200),
        FieldSpec('username', l.username,
            required: true, minLength: 3, maxLength: 50),
        FieldSpec('classId', l.className,
            type: FieldType.choice, options: classes),
        FieldSpec('dateOfBirth', l.dateOfBirth, type: FieldType.date),
        FieldSpec('year', l.schoolYear, maxLength: 100),
        FieldSpec('phone', l.phone, maxLength: 20),
        FieldSpec('address', l.address, maxLength: 300),
        FieldSpec('fatherName', l.fatherName, maxLength: 200),
        FieldSpec('fatherPhone', l.fatherPhone, maxLength: 20),
        FieldSpec('motherName', l.motherName, maxLength: 200),
        FieldSpec('motherPhone', l.motherPhone, maxLength: 20),
      ],
      submit: (api, values) async {
        created = asMap(await api.post<Object?>('/students', body: values));
      },
    );
    if (!saved || !context.mounted) return;
    // Without a password in the request the server makes one-time passwords
    // for the child and for any parent account it created.
    for (final c in [
      if (created['temporaryPassword'] != null) created,
      ...asList(created['parentCredentials']),
    ]) {
      if (!context.mounted) return;
      await showCredentials(
          context, '${c['username']}', '${c['temporaryPassword'] ?? ''}');
    }
  }

  /// The list row lacks the address and school year, so read the account.
  Future<void> _edit(BuildContext context, WidgetRef ref, Json row) async {
    final l = context.l;
    Json s;
    try {
      s = asMap(await ref
          .read(apiClientProvider)
          .get<Object?>('/users/${row['id']}'));
    } catch (_) {
      s = row;
    }
    if (!context.mounted) return;
    await openForm(
      context,
      title: l.edit,
      fields: [
        for (final f in [
          ('displayName', l.displayName, s['displayName']),
          ('year', l.schoolYear, s['schoolYear']),
          ('phone', l.phone, s['phone']),
          ('address', l.address, s['address']),
        ])
          FieldSpec(f.$1, f.$2, initial: f.$3),
      ],
      submit: (api, values) =>
          api.patch<Object?>('/students/${row['id']}', body: values),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionScaffold(
        onAdd: _canManage ? () => _create(context, ref) : null,
        child: SearchableList(
          path: '/students?take=200',
          item: (context, s) => RowCard(
            icon: Icons.person,
            title: personName(s),
            subtitle: joinParts([
              s['username'],
              asMap(s['currentLevel'])['title'],
              '${context.l.xp}: ${s['totalXp'] ?? 0}',
            ]),
            onTap: () => StudentDetailPage.open(context, s),
            trailing: !_canManage
                ? null
                : PopupMenuButton<String>(
                    onSelected: (action) async {
                      if (action == 'edit') {
                        await _edit(context, ref, s);
                      } else if (await confirm(
                              context, context.l.confirmDelete) &&
                          context.mounted) {
                        // Archives the account (`DELETE /users/:id`); there
                        // is no `DELETE /students/:id`.
                        await runAction(context, ref,
                            (api) => api.delete('/users/${s['id']}'));
                      }
                    },
                    itemBuilder: (context) => [
                      PopupMenuItem(
                          value: 'edit', child: Text(context.l.edit)),
                      PopupMenuItem(
                          value: 'delete', child: Text(context.l.delete)),
                    ],
                  ),
          ),
        ),
      );
}
