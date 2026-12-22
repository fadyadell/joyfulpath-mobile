import 'package:material_ui/material_ui.dart';

import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/api_view.dart';

/// The student's class ranking (church-wide if they have no class).
class LeaderboardPage extends StatelessWidget {
  const LeaderboardPage({super.key});

  @override
  Widget build(BuildContext context) => ApiView(
        path: '/gamification/leaderboard/mine',
        builder: (context, data) {
          final board = asMap(data);
          final entries = asList(board['entries']);
          return [
            if (board['className'] != null)
              SectionTitle('${board['className']}'),
            if (entries.isEmpty) Text(context.l.emptyList),
            for (final e in entries)
              Card(
                color: e['isMe'] == true
                    ? Theme.of(context).colorScheme.primaryFixed
                    : null,
                child: ListTile(
                  leading: CircleAvatar(child: Text('${e['rank']}')),
                  title: Text(personName(e)),
                  trailing: Text('${context.l.xp} ${e['totalXp']}'),
                ),
              ),
          ];
        },
      );
}

/// Achievements from `GET /gamification/me`.
class BadgesPage extends StatelessWidget {
  const BadgesPage({super.key});

  @override
  Widget build(BuildContext context) => ApiList(
        path: '/gamification/me',
        select: (d) => d['achievements'],
        item: (context, a) {
          final earned = a['earned'] == true;
          return RowCard(
            icon: earned ? Icons.military_tech : Icons.lock_outline,
            title: '${a['title']}',
            subtitle: joinParts([
              a['description'],
              earned ? context.l.earned : context.l.locked,
              fmtDate(a['earnedAt']),
            ]),
          );
        },
      );
}

/// A parent's view of each child's points and level.
class ChildrenProgressPage extends StatelessWidget {
  const ChildrenProgressPage({super.key});

  @override
  Widget build(BuildContext context) => ApiList(
        path: '/parent/children',
        select: (d) => d['children'],
        item: (context, c) {
          final l = context.l;
          final level = asMap(c['currentLevel']);
          return RowCard(
            icon: Icons.emoji_events,
            title: personName(c),
            subtitle: joinParts([
              context.isArabic ? level['titleAr'] : level['title'],
              '${l.xp}: ${c['totalXp']}',
              '${l.points}: ${c['totalPoints']}',
              '${l.streak}: ${c['currentStreak']}',
              '${l.lessonsDone}: ${c['lessonsCompleted']}',
            ]),
          );
        },
      );
}
