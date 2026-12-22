import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/user_role.dart';
import '../../core/utils/role_label.dart';
import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';
import '../students/students_page.dart' show SearchableList;

/// A one-time password like the server's: no look-alike characters, so it is
/// easy to read out. The backend wants at least 8 characters.
String temporaryPassword([int length = 10]) {
  const alphabet = 'abcdefghjkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  final random = Random.secure();
  return String.fromCharCodes([
    for (var i = 0; i < length; i++)
      alphabet.codeUnitAt(random.nextInt(alphabet.length)),
  ]);
}

/// Account management for admins. Search goes by name (`?name=`, matched
/// case-sensitively by the backend), so it finds anyone beyond the first page.
class UsersPage extends ConsumerWidget {
  const UsersPage({super.key});

  Map<String, String> _roles(BuildContext context) => {
        for (final r in UserRole.values) r.wire: roleLabel(context.l, r),
      };

  Future<void> _create(BuildContext context) async {
    final l = context.l;
    Json created = {};
    final saved = await openForm(
      context,
      title: l.newUser,
      fields: [
        FieldSpec('username', l.username,
            required: true, minLength: 3, maxLength: 50),
        FieldSpec('firstName', l.firstName, required: true, maxLength: 100),
        FieldSpec('lastName', l.lastName, required: true, maxLength: 100),
        FieldSpec('role', l.role,
            type: FieldType.choice,
            required: true,
            options: _roles(context)),
        FieldSpec('email', l.email),
        FieldSpec('phone', l.phone, maxLength: 30),
      ],
      // Sent without a password: the server makes a one-time one and returns
      // it once as `temporaryPassword`.
      submit: (api, values) async {
        created = asMap(await api.post<Object?>('/users', body: values));
      },
    );
    if (saved && context.mounted && created['temporaryPassword'] != null) {
      await showCredentials(context, '${created['username']}',
          '${created['temporaryPassword']}');
    }
  }

  Future<void> _action(
      BuildContext context, WidgetRef ref, Json u, String action) async {
    final l = context.l;
    final path = '/users/${u['id']}';
    switch (action) {
      case 'edit':
        await openForm(
          context,
          title: l.edit,
          fields: [
            FieldSpec('displayName', l.displayName,
                initial: u['displayName']),
            FieldSpec('phone', l.phone, initial: u['phone']),
            FieldSpec('role', l.role,
                type: FieldType.choice,
                initial: u['role'],
                options: _roles(context)),
          ],
          submit: (api, values) => api.patch<Object?>(path, body: values),
        );
      case 'status':
        await runAction(
            context,
            ref,
            (api) => api.patch('$path/toggle-status',
                body: {'isActive': u['isActive'] != true}));
      case 'reset':
        if (!await confirm(context, l.resetPassword) || !context.mounted) {
          return;
        }
        // The server sets the password it is given and returns no password.
        final password = temporaryPassword();
        final result = await runAction(context, ref,
            (api) => api.post('$path/reset-password',
                body: {'password': password}));
        if (result != null && context.mounted) {
          await showCredentials(context, '${u['username']}', password);
        }
      case 'delete':
        if (!await confirm(context, l.confirmDelete) || !context.mounted) {
          return;
        }
        await runAction(context, ref, (api) => api.delete(path));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionScaffold(
        onAdd: () => _create(context),
        child: SearchableList(
          path: '/users?limit=100',
          param: 'name',
          item: (context, u) {
            final l = context.l;
            final role = UserRole.tryParse(u['role'] as String?);
            return RowCard(
              icon: Icons.person,
              title: personName(u),
              subtitle: joinParts([
                u['username'],
                if (role != null) roleLabel(l, role),
                if (u['isActive'] == false) l.disabled,
              ]),
              trailing: PopupMenuButton<String>(
                onSelected: (a) => _action(context, ref, u, a),
                itemBuilder: (_) => [
                  PopupMenuItem(value: 'edit', child: Text(l.edit)),
                  PopupMenuItem(
                    value: 'status',
                    child: Text(
                        u['isActive'] == true ? l.disable : l.activate),
                  ),
                  PopupMenuItem(
                      value: 'reset', child: Text(l.resetPassword)),
                  PopupMenuItem(value: 'delete', child: Text(l.delete)),
                ],
              ),
            );
          },
        ),
      );
}
