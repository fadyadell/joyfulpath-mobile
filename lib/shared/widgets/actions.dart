import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/auth/auth_controller.dart';
import '../../core/localization/app_localizations.dart';
import '../../core/utils/error_text.dart';
import '../data/api_data.dart';
import '../l10n.dart';

/// Like [errorText], but keeps the server's reason when it refused the request
/// (for example "This class is full").
String actionErrorText(AppLocalizations l, Object error) {
  if (error is ApiException &&
      (error.kind == ApiErrorKind.validation ||
          error.kind == ApiErrorKind.forbidden ||
          error.kind == ApiErrorKind.conflict)) {
    return error.message;
  }
  return errorText(l, error);
}

/// Runs a write, reloads what is on screen and reports the result. Returns
/// the response, or null if it failed.
Future<Object?> runAction(
  BuildContext context,
  WidgetRef ref,
  Future<Object?> Function(ApiClient api) call, {
  String? success,
}) async {
  final l = context.l;
  final messenger = ScaffoldMessenger.of(context);
  final container = ProviderScope.containerOf(context, listen: false);
  try {
    final result = await call(ref.read(apiClientProvider));
    container.invalidate(apiGetProvider);
    messenger.showSnackBar(SnackBar(content: Text(success ?? l.done)));
    return result ?? true;
  } catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(actionErrorText(l, e))));
    return null;
  }
}

Future<bool> confirm(BuildContext context, String message) async =>
    await showDialog<bool>(
      context: context,
      builder: (dialog) => AlertDialog(
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialog, false),
            child: Text(dialog.l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialog, true),
            child: Text(dialog.l.confirmAction),
          ),
        ],
      ),
    ) ??
    false;

/// Shows credentials the server returns exactly once.
Future<void> showCredentials(
        BuildContext context, String username, String password) =>
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialog) => AlertDialog(
        title: Text(dialog.l.temporaryPassword),
        content: SelectableText('${dialog.l.username}: $username\n'
            '${dialog.l.password}: $password\n\n${dialog.l.shownOnce}'),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialog),
            child: Text(dialog.l.confirmAction),
          ),
        ],
      ),
    );
