import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/auth/user_role.dart';
import '../../shared/data/api_data.dart';
import '../../shared/data/options.dart';
import '../../shared/l10n.dart';
import '../../shared/widgets/actions.dart';
import '../../shared/widgets/api_view.dart';
import '../../shared/widgets/form_page.dart';
import '../../shared/widgets/tactile_button.dart';
import '../lessons/lessons_page.dart' show canAuthor, isStaff, isVisibleTo;

class QuizzesPage extends ConsumerWidget {
  const QuizzesPage({super.key, required this.role});

  final UserRole role;

  Future<void> _create(BuildContext context, WidgetRef ref) async {
    final classes = await classOptions(context, ref);
    if (classes == null || !context.mounted) return;
    final l = context.l;
    await openForm(
      context,
      title: l.newQuiz,
      fields: [
        FieldSpec('classId', l.className,
            type: FieldType.choice, options: classes, required: true),
        FieldSpec('title', l.title, required: true),
        FieldSpec('description', l.description),
        FieldSpec('passingScore', l.passingScore,
            type: FieldType.number, initial: 50),
        FieldSpec('maxAttempts', l.maxAttempts,
            type: FieldType.number, initial: 1),
        FieldSpec('xpReward', l.xpReward, type: FieldType.number),
        FieldSpec('pointsReward', l.pointsReward, type: FieldType.number),
        FieldSpec('status', l.publish,
            type: FieldType.choice,
            initial: 'published',
            options: {'published': l.stPublished, 'draft': l.stDraft}),
      ],
      submit: (api, values) => api.post<Object?>('/quizzes',
          body: {...values, 'quizType': 'general'}),
    );
  }

  /// One right answer and up to three wrong ones, stored in random order.
  /// The backend's AnswerDto declares `isCorrect` as a string, so it refuses
  /// the boolean until that is fixed there; a string or no flag cannot
  /// store a right answer at all.
  Future<void> _addQuestion(BuildContext context, Json quiz) {
    final l = context.l;
    return openForm(
      context,
      title: l.addQuestion,
      fields: [
        FieldSpec('questionText', l.question, required: true),
        FieldSpec('correct', l.correctAnswer, required: true),
        FieldSpec('wrong1', l.wrongAnswer, required: true),
        FieldSpec('wrong2', l.wrongAnswer),
        FieldSpec('wrong3', l.wrongAnswer),
      ],
      submit: (api, values) => api.post<Object?>(
        '/quizzes/${quiz['id']}/questions',
        body: {
          'questionType': 'MCQ',
          'questionText': values['questionText'],
          'answers': [
            {'answerText': values['correct'], 'isCorrect': true},
            for (final key in ['wrong1', 'wrong2', 'wrong3'])
              if (values[key] != null)
                {'answerText': values[key], 'isCorrect': false},
          ]..shuffle(),
        },
      ),
    );
  }

  Future<void> _take(BuildContext context, WidgetRef ref, Json quiz) async {
    // Starting uses up one of the allowed attempts, so ask first.
    if (!await confirm(context, context.l.startQuiz) || !context.mounted) {
      return;
    }
    final attempt = asMap(await runAction(context, ref,
        (api) => api.post('/quizzes/${quiz['id']}/start')));
    if (attempt['id'] == null || !context.mounted) return;
    await openPage(context, '${quiz['title']}',
        QuizPlayer(quiz: quiz, attemptId: '${attempt['id']}'));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => SectionScaffold(
        onAdd: canAuthor(role) ? () => _create(context, ref) : null,
        child: ApiList(
          path: '/quizzes',
          where: (q) => isVisibleTo(role, q),
          item: (context, quiz) {
            final l = context.l;
            final questions = asList(quiz['questions']);
            final attempts = asList(quiz['attempts']);
            final used = attempts.length;
            final allowed = (quiz['maxAttempts'] as num?) ?? 1;
            final best = attempts.fold<num>(0, (max, a) {
              final p = num.tryParse('${a['percentage']}') ?? 0;
              return p > max ? p : max;
            });
            final canTake = role == UserRole.student &&
                questions.isNotEmpty &&
                used < allowed;
            return RowCard(
              icon: Icons.quiz,
              title: '${quiz['title']}',
              subtitle: joinParts([
                '${l.questionsCount}: ${questions.length}',
                if (role == UserRole.student && used > 0)
                  '${l.yourScore}: ${best.round()}%',
                if (isStaff(role)) context.code(quiz['status']),
              ]),
              onTap: canTake ? () => _take(context, ref, quiz) : null,
              trailing: canAuthor(role)
                  ? IconButton(
                      tooltip: l.addQuestion,
                      icon: const Icon(Icons.playlist_add),
                      onPressed: () => _addQuestion(context, quiz),
                    )
                  : null,
            );
          },
        ),
      );
}

/// Answers one attempt and submits it. The server does the grading.
class QuizPlayer extends ConsumerStatefulWidget {
  const QuizPlayer({super.key, required this.quiz, required this.attemptId});

  final Json quiz;
  final String attemptId;

  @override
  ConsumerState<QuizPlayer> createState() => _QuizPlayerState();
}

class _QuizPlayerState extends ConsumerState<QuizPlayer> {
  late final List<Json> _questions = asList(widget.quiz['questions']);
  late final Map<String, List<Json>> _choices = {
    for (final q in _questions)
      '${q['id']}': asList(q['answers'])..shuffle(),
  };
  final Map<String, String> _answers = {};
  Json? _result;
  bool _busy = false;

  Future<void> _submit() async {
    setState(() => _busy = true);
    final result = await runAction(
      context,
      ref,
      (api) => api.post(
        '/quizzes/attempts/${widget.attemptId}/submit',
        body: {
          // `answer` is the Answer id for choice questions; the backend
          // refuses empty answers, so unanswered questions are left out.
          'answers': [
            for (final a in _answers.entries)
              if (a.value.trim().isNotEmpty)
                {'questionId': a.key, 'answer': a.value.trim()},
          ],
        },
      ),
    );
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (result != null) _result = asMap(result);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final result = _result;
    if (result != null) {
      final percentage = num.tryParse('${result['percentage']}') ?? 0;
      return ListView(
        padding: const EdgeInsets.all(24),
        children: [
          StatGrid({l.yourScore: '${percentage.round()}%'}),
          Text(result['passed'] == true ? l.passed : l.failed,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.headlineSmall),
        ],
      );
    }
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        for (final q in _questions) ...[
          SectionTitle('${q['questionText']}'),
          if (q['questionType'] == 'SHORT')
            TextField(onChanged: (v) => _answers['${q['id']}'] = v)
          else
            RadioGroup<String>(
              groupValue: _answers['${q['id']}'],
              onChanged: (v) => setState(() => _answers['${q['id']}'] = v!),
              child: Column(
                children: [
                  for (final a in _choices['${q['id']}']!)
                    RadioListTile<String>(
                      value: '${a['id']}',
                      title: Text('${a['answerText']}'),
                    ),
                ],
              ),
            ),
        ],
        const SizedBox(height: 16),
        TactileButton(
            label: l.submitQuiz, loading: _busy, onPressed: _submit),
      ],
    );
  }
}
