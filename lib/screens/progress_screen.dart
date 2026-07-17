import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/game.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.stateOf(context);
    final repository = AppScope.repositoryOf(context);
    final answered = state.totalCorrect + state.totalWrong;
    final accuracy = answered == 0
        ? 0
        : (state.totalCorrect * 100 / answered).round();
    final toReview = state.questionProgress.values
        .where((progress) => progress.wrong > progress.correct)
        .length;
    return AppPage(
      children: [
        Text(
          'Ta progression',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 5),
        const Text('Chaque partie construit ta maîtrise du Code CIMA.'),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF136F63), Color(0xFF0B525B)],
            ),
            borderRadius: BorderRadius.circular(27),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: _HeroMetric(
                      value: '${state.totalCorrect}',
                      label: 'bonnes réponses',
                    ),
                  ),
                  Container(width: 1, height: 44, color: Colors.white24),
                  Expanded(
                    child: _HeroMetric(
                      value: '$accuracy%',
                      label: 'de précision',
                    ),
                  ),
                  Container(width: 1, height: 44, color: Colors.white24),
                  Expanded(
                    child: _HeroMetric(
                      value: '${state.questionProgress.length}',
                      label: 'questions vues',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  const Icon(
                    Icons.menu_book_rounded,
                    color: Colors.white70,
                    size: 19,
                  ),
                  const SizedBox(width: 7),
                  Text(
                    '${state.questionProgress.length} / ${repository.questions.length} questions explorées',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              ProgressBar(
                value:
                    state.questionProgress.length / repository.questions.length,
                backgroundColor: Colors.white24,
                color: const Color(0xFFFFD166),
              ),
            ],
          ),
        ),
        const SectionTitle(
          'Maîtrise par livre',
          subtitle: 'Progression unique et précision cumulée',
        ),
        ...repository.books.map((book) {
          final ids = repository.questions
              .where((question) => question.bookId == book.id)
              .map((question) => question.id)
              .toSet();
          final entries = state.questionProgress.entries
              .where((entry) => ids.contains(entry.key))
              .map((entry) => entry.value)
              .toList();
          final seen = entries.length;
          final correct = entries.fold<int>(
            0,
            (sum, value) => sum + value.correct,
          );
          final wrong = entries.fold<int>(0, (sum, value) => sum + value.wrong);
          final bookAccuracy = correct + wrong == 0
              ? 0
              : (correct * 100 / (correct + wrong)).round();
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 22,
                      child: Text(
                        book.id == 'COMPLEMENT' ? '+' : book.id,
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(width: 13),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  book.shortTitle,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                              ),
                              Text(
                                '$bookAccuracy%',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          ProgressBar(
                            value: seen / book.questionCount,
                            height: 7,
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '$seen / ${book.questionCount} questions vues',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
        SectionTitle(
          'À consolider',
          subtitle: '$toReview questions ont plus d’erreurs que de réussites',
        ),
        Card(
          child: ListTile(
            leading: const CircleAvatar(child: Icon(Icons.replay_rounded)),
            title: const Text(
              'Entraînement intelligent',
              style: TextStyle(fontWeight: FontWeight.w900),
            ),
            subtitle: Text(
              toReview == 0
                  ? 'Aucune faiblesse détectée pour le moment.'
                  : 'Les tirages futurs privilégient les questions encore jamais vues.',
            ),
            trailing: Icon(
              toReview == 0 ? Icons.verified_rounded : Icons.lightbulb_rounded,
              color: toReview == 0
                  ? const Color(0xFF18A558)
                  : const Color(0xFFFF9F1C),
            ),
          ),
        ),
        const SectionTitle('Parties récentes'),
        if (state.recentGames.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(22),
              child: Center(
                child: Text(
                  'Joue une première partie pour voir ton historique.',
                ),
              ),
            ),
          )
        else
          ...state.recentGames
              .take(6)
              .map(
                (game) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        child: Icon(
                          game.mode == GameMode.jackpot
                              ? Icons.emoji_events_rounded
                              : Icons.quiz_rounded,
                        ),
                      ),
                      title: Text(
                        game.mode == GameMode.jackpot
                            ? 'Million Jackpot'
                            : 'Partie ordinaire',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      subtitle: Text(_formatDate(game.date)),
                      trailing: Text(
                        '${game.correct}/${game.total}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            '${formatNumber(state.totalJackpotWinnings)} CIMA Coins gagnés au Jackpot',
            style: Theme.of(context).textTheme.labelLarge,
          ),
        ),
      ],
    );
  }

  String _formatDate(String raw) {
    final date = DateTime.tryParse(raw)?.toLocal();
    if (date == null) return '';
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');
    return '$day/$month/${date.year} à $hour:$minute';
  }
}

class _HeroMetric extends StatelessWidget {
  const _HeroMetric({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w900,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 2,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.72),
            fontSize: 10,
          ),
        ),
      ],
    );
  }
}
