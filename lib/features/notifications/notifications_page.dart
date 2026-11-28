import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';

/// In-app notifications. The backend has no push, so this is fetch-on-open and
/// pull-to-refresh.
class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  /// `payload` is a JSON string `{title, message, ...}`.
  static Json _payload(Object? raw) {
    try {
      return asMap(jsonDecode('$raw'));
    } on FormatException {
      return {};
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ApiList(
        path: '/notifications',
        header: [
          Align(
            alignment: AlignmentDirectional.centerEnd,
            child: TextButton(
              onPressed: () => runAction(context, ref,
                  (api) => api.patch('/notifications/mark-all-read')),
              child: Text(context.l.markAllRead),
            ),
          ),
        ],
        item: (context, n) {
          final payload = _payload(n['payload']);
          final unread = n['readAt'] == null;
          return RowCard(
            icon: unread ? Icons.notifications_active : Icons.notifications_none,
            title: '${payload['title'] ?? n['type']}',
            subtitle: joinParts([payload['message'], fmtDate(n['createdAt'])]),
            onTap: unread
                ? () => runAction(context, ref,
                    (api) => api.patch('/notifications/${n['id']}/read'))
                : null,
            trailing: IconButton(
              tooltip: context.l.delete,
              icon: const Icon(Icons.close),
              onPressed: () => runAction(context, ref,
                  (api) => api.delete('/notifications/${n['id']}')),
            ),
          );
        },
      );
}
