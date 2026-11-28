import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';

/// `GET /gamification/me`.
class StudentDashboard extends StatelessWidget {
  const StudentDashboard({super.key});

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ApiBlock(
            path: '/gamification/me',
            builder: (context, data) {
              final l = context.l;
              final me = asMap(data);
              final level = asMap(me['level']);
              final stats = asMap(me['stats']);
              final progress = (me['levelProgress'] as num?) ?? 0;
              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(joinParts([
                    '${l.level} ${level['number'] ?? 1}',
                    context.isArabic ? level['titleAr'] : level['title'],
                  ])),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                      value: progress / 100, minHeight: 12),
                  const SizedBox(height: 8),
                  StatGrid({
                    l.xp: me['xp'],
                    l.points: me['points'],
                    l.streak: me['streak'],
                    l.lessonsDone: stats['lessonsCompleted'],
                    l.quizzesPassed: stats['quizzesPassed'],
                    l.attendanceRate: stats['attendanceRate'],
                  }),
                ],
              );
            },
          ),
          const ReadingPlanCard(),
        ],
      );
}

/// `GET /reading-plans/active`, then its progress. One "read today" per day.
class ReadingPlanCard extends ConsumerWidget {
  const ReadingPlanCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => ApiBlock(
        path: '/reading-plans/active',
        builder: (_, data) {
          final plan = asMap(data);
          final id = plan['id'];
          if (id == null) return const SizedBox.shrink();
          return ApiBlock(
            path: '/reading-plans/$id/progress',
            builder: (context, data) {
              final l = context.l;
              final progress = asMap(data);
              final streak = (progress['streak'] as num?) ?? 0;
              final updated =
                  DateTime.tryParse('${progress['updatedAt']}')?.toLocal();
              final doneToday = streak > 0 &&
                  updated != null &&
                  DateUtils.isSameDay(updated, DateTime.now());
              return RowCard(
                icon: Icons.auto_stories,
                title: '${plan['title']}',
                subtitle: '${l.readingPlan} · ${l.streak}: $streak',
                trailing: TextButton(
                  onPressed: doneToday
                      ? null
                      : () => runAction(
                            context,
                            ref,
                            (api) => api.post(
                              '/reading-plans/$id/progress',
                              body: {
                                'progress': progress['progress'] ?? '{}',
                                'completedToday': true,
                              },
                            ),
                          ),
                  child: Text(doneToday ? l.alreadyRead : l.readToday),
                ),
              );
            },
          );
        },
      );
}

/// `GET /instructors/dashboard`.
class InstructorDashboard extends StatelessWidget {
  const InstructorDashboard({super.key});

  @override
  Widget build(BuildContext context) => ApiBlock(
        path: '/instructors/dashboard',
        builder: (context, data) {
          final l = context.l;
          final d = asMap(data);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              StatGrid({
                l.totalStudents: d['totalStudents'],
                l.pendingGrading: d['pendingGrading'],
                l.pendingRedemptions: d['pendingRedemptions'],
                l.totalClasses: asList(d['classes']).length,
              }),
              SectionTitle(l.recentActivity),
              for (final a in asList(d['recentActivity']))
                RowCard(
                  title: '${a['title']}',
                  subtitle: joinParts([
                    personName(a['user']),
                    context.code(a['status']),
                    fmtDate(a['createdAt']),
                  ]),
                ),
            ],
          );
        },
      );
}

/// `GET /analytics/dashboard` (admin and priest).
class SupervisorDashboard extends StatelessWidget {
  const SupervisorDashboard({super.key});

  @override
  Widget build(BuildContext context) => ApiBlock(
        path: '/analytics/dashboard',
        builder: (context, data) => analyticsGrid(context, asMap(data)),
      );
}

Widget analyticsGrid(BuildContext context, Json d) {
  final l = context.l;
  return StatGrid({
    l.totalStudents: d['totalStudents'],
    l.totalInstructors: d['totalInstructors'],
    l.totalParents: d['totalParents'],
    l.totalClasses: d['totalClasses'],
    l.totalLessons: d['totalLessons'],
    l.activeUsers: d['activeUsers'],
    l.attendanceRate: d['attendanceRate'],
    l.pendingGrading: d['pendingSubmissions'],
    l.pendingRedemptions: d['pendingRedemptions'],
  });
}
