import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/user_role.dart';
import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';

/// Upcoming events with RSVP; admins and priests manage them. Anyone may sign
/// up; `GET /events/rsvp` lists the events the caller signed up for.
class EventsPage extends ConsumerWidget {
  const EventsPage({super.key, required this.role});

  final UserRole role;

  Future<void> _edit(BuildContext context, [Json e = const {}]) {
    final l = context.l;
    final date = '${e['date'] ?? ''}';
    return openForm(
      context,
      title: e.isEmpty ? l.newEvent : l.edit,
      fields: [
        FieldSpec('title', l.title, required: true, initial: e['title']),
        FieldSpec('description', l.description,
            type: FieldType.multiline,
            required: true,
            initial: e['description']),
        FieldSpec('type', l.eventType,
            type: FieldType.choice,
            required: true,
            initial: e['type'] ?? 'service',
            options: {
              'service': l.evService,
              'camp': l.evCamp,
              'ceremony': l.evCeremony,
              'training': l.evTraining,
              'other': l.evOther,
            }),
        FieldSpec('date', l.date,
            type: FieldType.date,
            required: true,
            initial: date.length >= 10 ? date.substring(0, 10) : null),
        FieldSpec('time', l.startTime, required: true, initial: e['time']),
        FieldSpec('endTime', l.endTime,
            required: true, initial: e['endTime']),
        FieldSpec('location', l.location,
            required: true, initial: e['location']),
        FieldSpec('maxCapacity', l.capacity,
            type: FieldType.number,
            required: true,
            initial: e['maxCapacity']),
        FieldSpec('isPublic', l.publicEvent,
            type: FieldType.toggle, initial: e['isPublic'] ?? true),
      ],
      submit: (api, values) => e.isEmpty
          ? api.post<Object?>('/events', body: values)
          : api.patch<Object?>('/events/${e['id']}', body: values),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rsvp = asMap(ref.watch(apiGetProvider('/events/rsvp')).value);
    final registered = {
      for (final id in rsvp['registeredEvents'] as List? ?? const []) '$id',
    };
    return SectionScaffold(
        onAdd: role.isSupervisor ? () => _edit(context) : null,
        child: ApiList(
          path: '/events',
          item: (context, e) {
            final l = context.l;
            final going = registered.contains('${e['id']}');
            final capacity = (e['maxCapacity'] as num?) ?? 0;
            final taken = (e['currentRsvp'] as num?) ?? 0;
            final full = !going && capacity > 0 && taken >= capacity;
            return Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('${e['title']}',
                        style: Theme.of(context).textTheme.titleMedium),
                    Text(joinParts([
                      fmtDate(e['date']),
                      '${e['time']} - ${e['endTime']}',
                      e['location'],
                      '${e['currentRsvp']}/${e['maxCapacity']}',
                    ])),
                    Text('${e['description']}'),
                    OverflowBar(
                      alignment: MainAxisAlignment.end,
                      children: [
                        if (role.isSupervisor) ...[
                          IconButton(
                            tooltip: l.edit,
                            icon: const Icon(Icons.edit),
                            onPressed: () => _edit(context, e),
                          ),
                          IconButton(
                            tooltip: l.delete,
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () async {
                              if (!await confirm(context, l.confirmDelete) ||
                                  !context.mounted) {
                                return;
                              }
                              await runAction(context, ref,
                                  (api) => api.delete('/events/${e['id']}'));
                            },
                          ),
                        ],
                        TextButton(
                          onPressed: full
                              ? null
                              : () => runAction(
                                  context,
                                  ref,
                                  (api) => going
                                      ? api.delete('/events/${e['id']}/rsvp')
                                      : api.post('/events/${e['id']}/rsvp')),
                          child: Text(full
                              ? l.full
                              : going
                                  ? l.cancelAttend
                                  : l.attend),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
  }
}
