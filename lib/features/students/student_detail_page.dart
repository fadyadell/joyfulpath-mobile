import 'package:material_ui/material_ui.dart';

import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/api_view.dart';

/// `GET /students/:id`: profile, parents, classes, attendance and progress.
/// The backend limits who may read which child.
class StudentDetailPage extends StatelessWidget {
  const StudentDetailPage({super.key, required this.id});

  final String id;

  static Future<void> open(BuildContext context, Json student) =>
      openPage(context, personName(student),
          StudentDetailPage(id: '${student['id']}'));

  @override
  Widget build(BuildContext context) => ApiView(
        path: '/students/$id',
        builder: (context, data) {
          final l = context.l;
          final s = asMap(data);
          final attendance = asMap(s['attendance']);
          final progress = asMap(s['progress']);
          return [
            RowCard(
              icon: Icons.person,
              title: personName(s),
              subtitle: joinParts(
                  [s['username'], s['phone'], s['school'], s['schoolYear']]),
            ),
            StatGrid({
              l.xp: s['totalXp'],
              l.points: s['totalPoints'],
              l.streak: s['currentStreak'],
              l.attendanceRate: attendance['rate'],
            }),
            SectionTitle(l.parentsTitle),
            for (final p in asList(s['parents']))
              RowCard(
                title: personName(p),
                subtitle: joinParts([
                  p['relation'] == 'father' ? l.father : l.mother,
                  p['phone'],
                ]),
              ),
            SectionTitle(l.classesTitle),
            for (final c in asList(s['classes']))
              RowCard(
                title: '${c['name']}',
                subtitle: asList(c['instructors']).map(personName).join(', '),
              ),
            SectionTitle(l.navAttendance),
            for (final a in asList(attendance['recent']))
              RowCard(
                title: context.code(a['status']),
                subtitle: joinParts([a['className'], fmtDate(a['date'])]),
              ),
            SectionTitle(l.navTasks),
            for (final t in asList(progress['taskSubmissions']))
              RowCard(
                title: '${t['title']}',
                subtitle: context.code(t['status']),
              ),
            SectionTitle(l.navQuizzes),
            for (final q in asList(progress['quizAttempts']))
              RowCard(
                title: '${q['title']}',
                subtitle: '${(q['percentage'] as num?)?.round() ?? 0}%',
              ),
          ];
        },
      );
}
