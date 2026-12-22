import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';
import '../../shared/widgets/tactile_button.dart';
import '../students/student_detail_page.dart';

/// A student's own records. They check in by typing the code the instructor
/// shows (`POST /attendance/qr/scan`), as on the web.
class MyAttendancePage extends ConsumerWidget {
  const MyAttendancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ApiView(
        path: '/attendance/me',
        builder: (context, data) {
          final l = context.l;
          final d = asMap(data);
          return [
            TactileButton(
              label: l.sendCode,
              onPressed: () => openForm(
                context,
                title: l.enterCode,
                fields: [FieldSpec('token', l.attendanceCode, required: true)],
                submit: (api, values) =>
                    api.post<Object?>('/attendance/qr/scan', body: values),
              ),
            ),
            const SizedBox(height: 12),
            StatGrid({l.attendanceRate: d['rate'], l.stPresent: d['present']}),
            SectionTitle(l.history),
            for (final r in asList(d['records']))
              RowCard(
                title: context.code(r['status']),
                subtitle: joinParts(
                    [asMap(r['class'])['name'], fmtDate(r['date'])]),
              ),
          ];
        },
      );
}

/// A parent's children (`GET /parent/children`) with each one's attendance
/// (`GET /parent/attendance?child=`). Tapping opens the child's page.
class ParentAttendancePage extends StatelessWidget {
  const ParentAttendancePage({super.key});

  @override
  Widget build(BuildContext context) => ApiList(
        path: '/parent/children',
        select: (d) => d['children'],
        header: [SectionTitle(context.l.myChildren)],
        item: (context, child) => ApiBlock(
          path: '/parent/attendance?child=${child['id']}',
          builder: (context, data) {
            final l = context.l;
            final d = asMap(data);
            final summary = asMap(d['summary']);
            final last = asList(d['attendance']).firstOrNull;
            return RowCard(
              icon: Icons.child_care,
              title: personName(child),
              subtitle: joinParts([
                '${l.attendanceRate}: ${summary['attendanceRate'] ?? 0}%',
                '${l.stPresent}: ${summary['present'] ?? 0}/'
                    '${summary['total'] ?? 0}',
                if (last != null)
                  '${context.code(last['status'])} ${fmtDate(last['date'])}',
              ]),
              onTap: () => StudentDetailPage.open(context, child),
            );
          },
        ),
      );
}

/// Staff: pick a class, then mark, share a code or read the history.
class ClassAttendancePage extends StatelessWidget {
  const ClassAttendancePage({super.key});

  @override
  Widget build(BuildContext context) => ApiList(
        path: '/classes',
        header: [SectionTitle(context.l.chooseClass)],
        item: (context, c) => RowCard(
          icon: Icons.school,
          title: '${c['name']}',
          onTap: () => openPage(
              context, '${c['name']}', _ClassSheet(classId: '${c['id']}')),
        ),
      );
}

class _ClassSheet extends ConsumerWidget {
  const _ClassSheet({required this.classId});

  final String classId;

  Future<void> _showCode(BuildContext context, WidgetRef ref) async {
    final result = await runAction(
      context,
      ref,
      (api) => api.post('/attendance/qr/generate', body: {'classId': classId}),
    );
    final token = asMap(result)['token'];
    if (token == null || !context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (dialog) => AlertDialog(
        title: Text(dialog.l.attendanceCode),
        content: SizedBox(
          width: 260,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              QrImageView(data: '$token', size: 220),
              SelectableText('$token',
                  style: Theme.of(dialog).textTheme.headlineMedium),
              Text(dialog.l.codeValid),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => ApiView(
        path: '/attendance/class/$classId',
        builder: (context, data) {
          final l = context.l;
          return [
            TactileButton(
              label: l.markAttendance,
              onPressed: () => openPage(
                  context, l.markAttendance, _MarkSheet(classId: classId)),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => _showCode(context, ref),
              icon: const Icon(Icons.qr_code),
              label: Text(l.generateCode),
            ),
            SectionTitle(l.history),
            for (final r in asList(data).take(100))
              RowCard(
                title: personName(r['student']),
                subtitle: joinParts(
                    [context.code(r['status']), fmtDate(r['date'])]),
              ),
          ];
        },
      );
}

/// Today's register. Everyone starts as present.
class _MarkSheet extends ConsumerStatefulWidget {
  const _MarkSheet({required this.classId});

  final String classId;

  @override
  ConsumerState<_MarkSheet> createState() => _MarkSheetState();
}

class _MarkSheetState extends ConsumerState<_MarkSheet> {
  final Map<String, String> _status = {};
  bool _busy = false;

  Future<void> _save(List<Json> students) async {
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    final l = context.l;
    final messenger = ScaffoldMessenger.of(context);
    // Children already recorded today are skipped by the server and left
    // out of `records`, so an empty list means nothing changed.
    final ok = await runAction(
      context,
      ref,
      (api) => api.post('/attendance/manual', body: {
        'classId': widget.classId,
        'records': [
          for (final m in students)
            {
              'studentId': m['userId'],
              'status': _status['${m['userId']}'] ?? 'present',
            },
        ],
      }),
    );
    if (!mounted) return;
    if (ok != null) {
      if (asList(asMap(ok)['records']).isEmpty) {
        messenger
          ..hideCurrentSnackBar()
          ..showSnackBar(SnackBar(content: Text(l.alreadyMarked)));
      }
      navigator.pop();
    } else {
      setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => ApiView(
        path: '/classes/${widget.classId}',
        builder: (context, data) {
          final students = [
            for (final m in asList(asMap(data)['members']))
              if (m['role'] == 'student') m,
          ];
          return [
            for (final m in students)
              RowCard(
                title: personName(m['user']),
                trailing: DropdownButton<String>(
                  value: _status['${m['userId']}'] ?? 'present',
                  items: [
                    for (final s in ['present', 'absent', 'late', 'excused'])
                      DropdownMenuItem(value: s, child: Text(context.code(s))),
                  ],
                  onChanged: (v) =>
                      setState(() => _status['${m['userId']}'] = v!),
                ),
              ),
            if (students.isEmpty)
              Text(context.l.emptyList)
            else
              TactileButton(
                label: context.l.save,
                loading: _busy,
                onPressed: () => _save(students),
              ),
          ];
        },
      );
}
