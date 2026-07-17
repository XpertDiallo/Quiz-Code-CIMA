import 'package:flutter/material.dart';

import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'game_launcher.dart';
import 'ordinary_setup_screen.dart';

class PlayScreen extends StatelessWidget {
  const PlayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = AppScope.repositoryOf(context);
    return AppPage(
      children: [
        Text(
          'Choisis ton défi',
          style: Theme.of(
            context,
          ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 5),
        Text(
          '${repository.questions.length} questions officielles disponibles hors connexion.',
          style: Theme.of(context).textTheme.bodyMedium,
        ),
        const SizedBox(height: 24),
        ModeCard(
          icon: Icons.tune_rounded,
          title: 'Partie ordinaire',
          subtitle:
              'Choisis le livre, le nombre de questions, le barème et le chrono.',
          colors: const [Color(0xFF00A896), Color(0xFF026A63)],
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const OrdinarySetupScreen()),
          ),
        ),
        const SizedBox(height: 16),
        ModeCard(
          icon: Icons.emoji_events_rounded,
          title: 'Million Jackpot',
          subtitle:
              'Une difficulté croissante, deux paliers garantis et 1 000 000 de CIMA Coins.',
          badge: '15 QUESTIONS',
          colors: const [Color(0xFF9C27B0), Color(0xFF4A148C)],
          onTap: () => _showJackpotIntro(context),
        ),
        const SectionTitle('Règles des jokers'),
        _RuleTile(
          icon: Icons.filter_2_rounded,
          title: '50–50',
          subtitle:
              'Élimine deux mauvaises réponses. Utilisable une fois par partie.',
          color: const Color(0xFF3A86FF),
        ),
        const SizedBox(height: 10),
        _RuleTile(
          icon: Icons.fast_forward_rounded,
          title: 'Je passe',
          subtitle:
              'Ignore une question ordinaire ou la remplace dans le Jackpot.',
          color: const Color(0xFFFF9F1C),
        ),
        const SectionTitle('Les 9 livres + complément'),
        ...repository.books.map(
          (book) => Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Card(
              child: ListTile(
                leading: CircleAvatar(
                  child: Text(book.id == 'COMPLEMENT' ? '+' : book.id),
                ),
                title: Text(
                  book.shortTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text(
                  book.title.replaceFirst('${book.shortTitle} - ', ''),
                ),
                trailing: Text(
                  '${book.questionCount}',
                  style: const TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _showJackpotIntro(BuildContext context) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 4, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFD54F), Color(0xFFFF8F00)],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(
                  Icons.emoji_events_rounded,
                  color: Colors.white,
                  size: 42,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Million Jackpot',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Réponds correctement à 15 questions de difficulté croissante. Une erreur arrête la partie. Les niveaux 5 et 10 sont des paliers garantis.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              const Wrap(
                spacing: 8,
                runSpacing: 8,
                alignment: WrapAlignment.center,
                children: [
                  Chip(
                    avatar: Icon(Icons.timer_outlined, size: 18),
                    label: Text('45 s / question'),
                  ),
                  Chip(
                    avatar: Icon(Icons.filter_2_rounded, size: 18),
                    label: Text('50–50'),
                  ),
                  Chip(
                    avatar: Icon(Icons.fast_forward_rounded, size: 18),
                    label: Text('Passer'),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              FilledButton.icon(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  launchJackpotGame(context);
                },
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Commencer le défi'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RuleTile extends StatelessWidget {
  const _RuleTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.color,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(15),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 13),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 2),
                  Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
