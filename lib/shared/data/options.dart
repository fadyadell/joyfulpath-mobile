import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/auth_controller.dart';
import '../l10n.dart';
import '../widgets/actions.dart';
import 'api_data.dart';

/// id -> label choices for pickers. Reports failures and returns null.
Future<Map<String, String>?> loadOptions(
  BuildContext context,
  WidgetRef ref,
  String path,
  String Function(Json row) label,
) async {
  final l = context.l;
  final messenger = ScaffoldMessenger.of(context);
  try {
    final data = await ref.read(apiClientProvider).get<Object?>(path);
    return {for (final r in asList(data)) '${r['id']}': label(r)};
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l, e))));
    return null;
  }
}

/// The classes the signed-in user can see.
Future<Map<String, String>?> classOptions(BuildContext context, WidgetRef ref) =>
    loadOptions(context, ref, '/classes', (c) => '${c['name']}');

/// A bottom sheet that returns the chosen key.
Future<String?> pickOne(BuildContext context, Map<String, String> options) =>
    showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: options.isEmpty
            ? Padding(
                padding: const EdgeInsets.all(32),
                child: Text(sheet.l.emptyList, textAlign: TextAlign.center),
              )
            : ListView(
                shrinkWrap: true,
                children: [
                  for (final o in options.entries)
                    ListTile(
                      title: Text(o.value),
                      onTap: () => Navigator.pop(sheet, o.key),
                    ),
                ],
              ),
      ),
    );
