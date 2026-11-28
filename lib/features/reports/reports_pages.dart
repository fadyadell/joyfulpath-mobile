import 'package:material_ui/material_ui.dart';

import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/api_view.dart';
import '../dashboard/dashboard_blocks.dart';
import '../students/student_detail_page.dart';
import '../students/students_page.dart' show SearchableList;

/// `GET /priests/families`.
class FamiliesPage extends StatelessWidget {
  const FamiliesPage({super.key});

  @override
  Widget build(BuildContext context) => SearchableList(
        path: '/priests/families',
        item: (context, f) {
          final l = context.l;
          return Card(
            child: ExpansionTile(
              leading: const Icon(Icons.family_restroom),
              title: Text('${f['name']}'),
              children: [
                for (final (label, key) in [
                  (l.father, 'father'),
                  (l.mother, 'mother'),
                ])
                  if (f[key] != null)
                    ListTile(
                      title: Text(personName(f[key])),
                      subtitle: Text(joinParts([label, asMap(f[key])['phone']])),
                    ),
                for (final child in asList(f['children']))
                  ListTile(
                    leading: const Icon(Icons.child_care),
                    title: Text(personName(child)),
                    subtitle: Text(
                        asList(child['classes']).map((c) => c['name']).join(', ')),
                    onTap: () => StudentDetailPage.open(context, child),
                  ),
              ],
            ),
          );
        },
      );
}

/// Per-class figures from `GET /analytics/supervision`.
class ClassProgressPage extends StatelessWidget {
  const ClassProgressPage({super.key});

  @override
  Widget build(BuildContext context) => ApiList(
        path: '/analytics/supervision',
        select: (d) => d['classes'],
        item: (context, c) {
          final l = context.l;
          return RowCard(
            icon: Icons.school,
            title: '${c['name']}',
            subtitle: joinParts([
              asList(c['instructors']).map(personName).join(', '),
              '${l.membersCount}: ${c['studentCount']}',
              '${l.attendanceRate}: ${c['attendanceRate']}',
              '${l.averageXp}: ${c['averageXp']}',
              '${l.navLessons}: ${c['lessons']}',
              '${l.navTasks}: ${c['tasks']}',
              '${l.navQuizzes}: ${c['quizzes']}',
            ]),
          );
        },
      );
}

/// Instructors and their classes, from the same supervision data.
class InstructorReportPage extends StatelessWidget {
  const InstructorReportPage({super.key});

  @override
  Widget build(BuildContext context) => ApiList(
        path: '/analytics/supervision',
        select: (d) => d['instructors'],
        header: [SectionTitle(context.l.instructorsReport)],
        item: (context, i) => RowCard(
          icon: Icons.person,
          title: personName(i),
          subtitle: joinParts([
            i['phone'],
            asList(i['classes']).map((c) => c['name']).join(', '),
            '${context.l.membersCount}: ${i['studentCount']}',
          ]),
        ),
      );
}

/// Church-wide totals, then a link to the class breakdown.
class AnalyticsPage extends StatelessWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context) => ApiView(
        path: '/analytics/dashboard',
        builder: (context, data) => [
          analyticsGrid(context, asMap(data)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () => openPage(context, context.l.progressTitle,
                const ClassProgressPage()),
            child: Text(context.l.progressTitle),
          ),
        ],
      );
}

/// A parent's report per child, `GET /analytics/student/:id`.
class ChildReportsPage extends StatelessWidget {
  const ChildReportsPage({super.key});

  @override
  Widget build(BuildContext context) => ApiList(
        path: '/parents/children',
        item: (context, child) => RowCard(
          icon: Icons.bar_chart,
          title: personName(child),
          onTap: () => openPage(
              context, personName(child), _ChildReport(id: '${child['id']}')),
        ),
      );
}

class _ChildReport extends StatelessWidget {
  const _ChildReport({required this.id});

  final String id;

  @override
  Widget build(BuildContext context) => ApiView(
        path: '/analytics/student/$id',
        builder: (context, data) {
          final l = context.l;
          final d = asMap(data);
          final overview = asMap(d['overview']);
          final attendance = asMap(d['attendance']);
          final learning = asMap(d['learning']);
          return [
            StatGrid({
              l.xp: overview['totalXp'],
              l.points: overview['totalPoints'],
              l.streak: overview['currentStreak'],
              l.attendanceRate: attendance['rate'],
              l.stPresent: attendance['present'],
              l.stAbsent: attendance['absent'],
              l.tasksCompleted: learning['tasksCompleted'],
              l.quizAverage: learning['quizAvgScore'],
              l.achievements: learning['achievementsCount'],
            }),
            SectionTitle(l.navQuizzes),
            for (final q in asList(d['recentQuizzes']))
              RowCard(
                title: '${asMap(q['quiz'])['title']}',
                subtitle: joinParts([
                  '${(q['percentage'] as num?)?.round() ?? 0}%',
                  fmtDate(q['completedAt']),
                ]),
              ),
          ];
        },
      );
}
