import 'package:material_ui/material_ui.dart';

import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/api_view.dart';

/// One child's attendance and progress, from `GET /parent/attendance` and
/// `GET /parent/reports`. Parents may open their own children; staff any child
/// they may see. The backend decides.
class StudentDetailPage extends StatelessWidget {
  const StudentDetailPage({super.key, required this.id});

  final String id;

  static Future<void> open(BuildContext context, Json student) =>
      openPage(context, personName(student),
          StudentDetailPage(id: '${student['id']}'));

  @override
  Widget build(BuildContext context) => ApiView(
        path: '/parent/attendance?child=$id',
        builder: (context, data) {
          final l = context.l;
          final d = asMap(data);
          final s = asMap(d['profile']);
          final summary = asMap(d['summary']);
          final records = asList(d['attendance']);
          return [
            RowCard(icon: Icons.person, title: personName(s)),
            StatGrid({
              l.xp: s['totalXp'],
              l.points: s['totalPoints'],
              l.streak: s['currentStreak'],
              l.attendanceRate: summary['attendanceRate'],
            }),
            SectionTitle(l.navAttendance),
            if (records.isEmpty) Text(l.emptyList),
            for (final a in records.take(30))
              RowCard(
                title: context.code(a['status']),
                subtitle: joinParts(
                    [a['className'], fmtDate(a['date']), a['notes']]),
              ),
            ApiBlock(
              path: '/parent/reports?child=$id',
              builder: (context, data) {
                final r = asMap(data);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SectionTitle(l.navLessons),
                    for (final p in asList(r['progress']))
                      RowCard(
                        title: '${asMap(p['lessons'])['title'] ?? ''}',
                        subtitle: context.code(p['status']),
                      ),
                    SectionTitle(l.navQuizzes),
                    for (final q in asList(r['quizzes']))
                      RowCard(
                        title: '${asMap(q['quizzes'])['title'] ?? ''}',
                        subtitle: joinParts([
                          '${(num.tryParse('${q['percentage']}') ?? 0).round()}%',
                          q['passed'] == true ? l.passed : l.failed,
                        ]),
                      ),
                  ],
                );
              },
            ),
          ];
        },
      );
}
