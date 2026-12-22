import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/user_role.dart';
import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';

/// The Blessing Store.
///
/// The backend enforces the limit of 2 requests per month; its refusal is shown.
class StorePage extends ConsumerWidget {
  const StorePage({super.key, required this.role});

  final UserRole role;

  String _name(BuildContext context, Json row,
          [String key = 'title', String arabic = 'titleAr']) =>
      '${(context.isArabic ? row[arabic] : null) ?? row[key] ?? ''}';

  /// The backend rewrites every column on update, so all are always sent.
  Future<void> _edit(BuildContext context, [Json r = const {}]) {
    final l = context.l;
    return openForm(
      context,
      title: r.isEmpty ? l.newReward : l.edit,
      fields: [
        FieldSpec('title', l.title,
            required: true, initial: r['title'], maxLength: 200),
        FieldSpec('titleAr', l.titleArabic,
            initial: r['titleAr'], maxLength: 200),
        FieldSpec('description', l.description,
            type: FieldType.multiline, initial: r['description']),
        FieldSpec('pointsCost', l.cost,
            type: FieldType.number,
            required: true,
            initial: r['pointsCost']),
        FieldSpec('stock', l.stock,
            type: FieldType.number, initial: r['stock']),
      ],
      submit: (api, values) {
        // `type` is required on create; the app only makes plain items.
        final body = {
          'type': 'item',
          for (final key in ['type', 'imageUrl', 'icon', 'descriptionAr'])
            if (r[key] != null) key: r[key],
          ...values,
        };
        return r.isEmpty
            ? api.post<Object?>('/store/rewards', body: body)
            : api.patch<Object?>('/store/rewards/${r['id']}', body: body);
      },
    );
  }

  Widget _reward(BuildContext context, WidgetRef ref, Json r) {
    final l = context.l;
    final stock = r['stock'] as num?;
    final empty = stock != null && stock <= 0;
    final staff = role != UserRole.student;
    return RowCard(
      icon: Icons.redeem,
      title: _name(context, r),
      subtitle: joinParts([
        '${l.points}: ${r['pointsCost']}',
        empty ? l.outOfStock : (stock == null ? null : '${l.inStock}: $stock'),
        _name(context, r, 'description', 'descriptionAr'),
      ]),
      trailing: staff
          ? PopupMenuButton<String>(
              onSelected: (action) async {
                if (action == 'edit') {
                  await _edit(context, r);
                } else if (await confirm(context, l.deactivate) &&
                    context.mounted) {
                  await runAction(
                      context,
                      ref,
                      (api) =>
                          api.patch('/store/rewards/${r['id']}/deactivate'));
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(value: 'edit', child: Text(l.edit)),
                PopupMenuItem(value: 'off', child: Text(l.deactivate)),
              ],
            )
          : TextButton(
              onPressed: empty
                  ? null
                  : () async {
                      if (!await confirm(context, l.redeemQuestion) ||
                          !context.mounted) {
                        return;
                      }
                      await runAction(context, ref,
                          (api) => api.post('/store/redeem/${r['id']}'));
                    },
              child: Text(l.redeem),
            ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final student = role == UserRole.student;
    return SectionScaffold(
      onAdd: student ? null : () => _edit(context),
      child: ApiList(
        path: '/store/rewards',
        header: [
          OutlinedButton(
            onPressed: () => openPage(
              context,
              student ? l.myRequests : l.rewardRequests,
              _Redemptions(staff: !student),
            ),
            child: Text(student ? l.myRequests : l.rewardRequests),
          ),
          if (student)
            ApiBlock(
              path: '/gamification/me',
              builder: (context, data) =>
                  SectionTitle('${l.points}: ${asMap(data)['points'] ?? 0}'),
            ),
        ],
        item: (context, r) => _reward(context, ref, r),
      ),
    );
  }
}

class _Redemptions extends ConsumerWidget {
  const _Redemptions({required this.staff});

  final bool staff;

  @override
  Widget build(BuildContext context, WidgetRef ref) => ApiList(
        path: staff
            ? '/store/redemptions/pending'
            : '/store/redemptions/mine',
        item: (context, r) => RowCard(
          title:
              '${(context.isArabic ? r['itemTitleAr'] : null) ?? r['itemTitle']}',
          subtitle: joinParts([
            r['studentName'],
            '${context.l.points}: ${r['pointsCost']}',
            context.code(r['status']),
            fmtDate(r['createdAt']),
          ]),
          trailing: !staff
              ? null
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: context.l.deliver,
                      icon: const Icon(Icons.check),
                      onPressed: () => runAction(
                          context,
                          ref,
                          (api) => api.patch(
                              '/store/redemptions/${r['id']}/fulfill')),
                    ),
                    IconButton(
                      tooltip: context.l.reject,
                      icon: const Icon(Icons.close),
                      onPressed: () async {
                        // Rejecting refunds the points.
                        if (!await confirm(context, context.l.reject) ||
                            !context.mounted) {
                          return;
                        }
                        await runAction(
                            context,
                            ref,
                            (api) => api.patch(
                                '/store/redemptions/${r['id']}/reject'));
                      },
                    ),
                  ],
                ),
        ),
      );
}
