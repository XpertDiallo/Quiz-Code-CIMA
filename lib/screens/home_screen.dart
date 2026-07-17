import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../models/game.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'game_launcher.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.onPlayTap});

  final VoidCallback onPlayTap;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.stateOf(context);
    final scheme = Theme.of(context).colorScheme;
    final accuracy = state.totalCorrect + state.totalWrong == 0
        ? 0
        : (state.totalCorrect * 100 / (state.totalCorrect + state.totalWrong))
              .round();
    return AppPage(
      children: [
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: scheme.primaryContainer,
                borderRadius: BorderRadius.circular(17),
              ),
              child: Icon(Icons.shield_rounded, color: scheme.primary),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Bonjour ${state.guestName} 👋',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  Text(
                    'Prêt à maîtriser le Code CIMA ?',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFFFB703).withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.monetization_on_rounded,
                    color: Color(0xFFE59C00),
                    size: 20,
                  ),
                  const SizedBox(width: 5),
                  Text(
                    formatNumber(state.coins),
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [scheme.primary, scheme.tertiary],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(28),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Niveau ${state.level}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.local_fire_department_rounded,
                    color: Color(0xFFFFD166),
                  ),
                  Text(
                    ' ${state.streak} jour${state.streak > 1 ? 's' : ''}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5),
              Text(
                '${state.xp % 250} / 250 XP avant le prochain niveau',
                style: TextStyle(color: Colors.white.withValues(alpha: 0.82)),
              ),
              const SizedBox(height: 12),
              ProgressBar(
                value: state.levelProgress,
                backgroundColor: Colors.white24,
                color: const Color(0xFFFFD166),
              ),
            ],
          ),
        ),
        const SectionTitle(
          'Défi du jour',
          subtitle: 'Obtiens 10 bonnes réponses aujourd’hui',
        ),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: scheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    state.dailyCorrect >= 10
                        ? Icons.check_rounded
                        : Icons.bolt_rounded,
                    color: scheme.secondary,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${state.dailyCorrect.clamp(0, 10)} / 10 réponses',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      const SizedBox(height: 8),
                      ProgressBar(value: state.dailyProgress, height: 8),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SectionTitle('Jouer maintenant'),
        ModeCard(
          icon: Icons.quiz_rounded,
          title: 'Partie rapide',
          subtitle: '10 questions dans tout le Code',
          colors: const [Color(0xFF00897B), Color(0xFF00695C)],
          onTap: () => launchOrdinaryGame(
            context,
            const QuizSettings(questionCount: 10),
          ),
        ),
        const SizedBox(height: 14),
        ModeCard(
          icon: Icons.emoji_events_rounded,
          title: 'Million Jackpot',
          subtitle: '15 questions pour atteindre 1 000 000',
          badge: 'JACKPOT VIRTUEL',
          colors: const [Color(0xFF8E24AA), Color(0xFF4A148C)],
          onTap: () => launchJackpotGame(context),
        ),
        const SectionTitle('Vue d’ensemble'),
        Row(
          children: [
            StatChip(
              icon: Icons.task_alt_rounded,
              value: '${state.totalCorrect}',
              label: 'Bonnes',
              color: const Color(0xFF18A558),
            ),
            const SizedBox(width: 10),
            StatChip(
              icon: Icons.track_changes_rounded,
              value: '$accuracy%',
              label: 'Précision',
              color: const Color(0xFF3A86FF),
            ),
            const SizedBox(width: 10),
            StatChip(
              icon: Icons.workspace_premium_rounded,
              value: '${state.badges.length}/10',
              label: 'Badges',
              color: const Color(0xFFFF9F1C),
            ),
          ],
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: onPlayTap,
          icon: const Icon(Icons.tune_rounded),
          label: const Text('Configurer une partie'),
        ),
      ],
    );
  }
}
