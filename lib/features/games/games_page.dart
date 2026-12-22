import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/data/api_data.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/tactile_button.dart';

/// Memory match, the first of the web's games. A finished game is reported
/// as `POST /games/start {gameType}` then `POST /games/:id/end {finalScore}`;
/// the server turns the score into XP (score/10) and points (score/50).
class GamesPage extends ConsumerStatefulWidget {
  const GamesPage({super.key});

  @override
  ConsumerState<GamesPage> createState() => _GamesPageState();
}

class _GamesPageState extends ConsumerState<GamesPage> {
  /// Same pairs as the web: Noah, Moses, David, Daniel, Paul, Abraham.
  static const _icons = [
    Icons.water_drop,
    Icons.splitscreen,
    Icons.music_note,
    Icons.pets,
    Icons.mail,
    Icons.wb_sunny,
  ];
  static const _names = [
    ('Noah', 'نوح'),
    ('Moses', 'موسى'),
    ('David', 'داود'),
    ('Daniel', 'دانيال'),
    ('Paul', 'بولس'),
    ('Abraham', 'إبراهيم'),
  ];

  late List<int> _cards;
  final Set<int> _matched = {};
  final List<int> _open = [];
  int _moves = 0;
  Timer? _hide;

  @override
  void initState() {
    super.initState();
    _reset();
  }

  @override
  void dispose() {
    _hide?.cancel();
    super.dispose();
  }

  void _reset() {
    _cards = [for (var i = 0; i < 6; i++) ...[i, i]]..shuffle();
    _matched.clear();
    _open.clear();
    _moves = 0;
  }

  void _tap(int index) {
    if (_open.length == 2 ||
        _open.contains(index) ||
        _matched.contains(index)) {
      return;
    }
    setState(() => _open.add(index));
    if (_open.length < 2) return;
    _moves++;
    if (_cards[_open[0]] == _cards[_open[1]]) {
      setState(() {
        _matched.addAll(_open);
        _open.clear();
      });
      if (_matched.length == _cards.length) _report();
    } else {
      _hide = Timer(const Duration(milliseconds: 800), () {
        if (mounted) setState(_open.clear);
      });
    }
  }

  /// Records the finished game: start a session, then end it with the score.
  Future<void> _report() async {
    final l = context.l;
    await runAction(
      context,
      ref,
      (api) async {
        final started = asMap(await api.post<Object?>('/games/start',
            body: {'gameType': 'memory_match'}));
        final id = asMap(started['session'])['id'];
        final ended = asMap(await api.post<Object?>('/games/$id/end',
            body: {'finalScore': 250}));
        return ended;
      },
      success: l.wellDone,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final scheme = Theme.of(context).colorScheme;
    final done = _matched.length == _cards.length;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(l.memoryMatch, style: Theme.of(context).textTheme.titleLarge),
        Text('${l.moves}: $_moves'),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          children: [
            for (var i = 0; i < _cards.length; i++)
              Material(
                key: Key('card-$i'),
                color: _matched.contains(i)
                    ? scheme.tertiaryFixed
                    : _open.contains(i)
                        ? scheme.primaryFixed
                        : scheme.primary,
                borderRadius: BorderRadius.circular(16),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _tap(i),
                  child: _matched.contains(i) || _open.contains(i)
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(_icons[_cards[i]], size: 32),
                            Text(context.isArabic
                                ? _names[_cards[i]].$2
                                : _names[_cards[i]].$1),
                          ],
                        )
                      : Icon(Icons.question_mark, color: scheme.onPrimary),
                ),
              ),
          ],
        ),
        if (done) ...[
          const SizedBox(height: 16),
          TactileButton(
              label: l.playAgain, onPressed: () => setState(_reset)),
        ],
      ],
    );
  }
}
