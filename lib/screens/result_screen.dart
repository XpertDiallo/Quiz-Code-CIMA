import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import '../core/rewards.dart';
import '../models/game.dart';
import '../widgets/common.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key, required this.result, required this.receipt});

  final GameResult result;
  final RewardReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final isJackpot = result.mode == GameMode.jackpot;
    final ratio = result.outcomes.isEmpty
        ? 0.0
        : result.correct / result.outcomes.length;
    final color = ratio >= 0.8
        ? const Color(0xFF18A558)
        : ratio >= 0.5
        ? const Color(0xFFFF9F1C)
        : Theme.of(context).colorScheme.error;
    final title = isJackpot && result.completed
        ? 'Millionnaire !'
        : ratio >= 0.8
        ? 'Excellent travail !'
        : ratio >= 0.5
        ? 'Belle progression !'
        : 'Continue à t’entraîner !';
    return Scaffold(
      body: SafeArea(
        child: AppPage(
          children: [
            const SizedBox(height: 18),
            Center(
              child: Container(
                width: 104,
                height: 104,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [color.withValues(alpha: 0.75), color],
                  ),
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: color.withValues(alpha: 0.28),
                      blurRadius: 28,
                      offset: const Offset(0, 12),
                    ),
                  ],
                ),
                child: Icon(
                  isJackpot
                      ? Icons.emoji_events_rounded
                      : Icons.auto_awesome_rounded,
                  color: Colors.white,
                  size: 54,
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              textAlign: TextAlign.center,
              style: Theme.of(
                context,
              ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              isJackpot
                  ? 'Niveau ${result.jackpotLevel} sur 15 atteint'
                  : '${result.correct} bonne${result.correct > 1 ? 's' : ''} réponse${result.correct > 1 ? 's' : ''} sur ${result.outcomes.length}',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 24),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    StatChip(
                      icon: Icons.check_rounded,
                      value: '${result.correct}',
                      label: 'Bonnes',
                      color: const Color(0xFF18A558),
                    ),
                    const SizedBox(width: 9),
                    StatChip(
                      icon: Icons.close_rounded,
                      value: '${result.wrong}',
                      label: 'Erreurs',
                      color: const Color(0xFFE63946),
                    ),
                    const SizedBox(width: 9),
                    StatChip(
                      icon: Icons.fast_forward_rounded,
                      value: '${result.skipped}',
                      label: 'Passées',
                      color: const Color(0xFFFF9F1C),
                    ),
                  ],
                ),
              ),
            ),
            const SectionTitle('Récompenses gagnées'),
            Row(
              children: [
                Expanded(
                  child: _RewardTile(
                    icon: Icons.bolt_rounded,
                    value: '+${receipt.xp}',
                    label: 'XP',
                    color: const Color(0xFF3A86FF),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _RewardTile(
                    icon: Icons.monetization_on_rounded,
                    value: '+${formatNumber(receipt.coins)}',
                    label: 'CIMA Coins',
                    color: const Color(0xFFFFB703),
                  ),
                ),
              ],
            ),
            if (receipt.newBadges.isNotEmpty) ...[
              const SectionTitle('Nouveau badge débloqué'),
              ...receipt.newBadges.map((key) {
                final badge = badgeByKey(key);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: badge.color.withValues(alpha: 0.15),
                        child: Icon(badge.icon, color: badge.color),
                      ),
                      title: Text(
                        badge.name,
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                      subtitle: Text(badge.description),
                      trailing: const Icon(
                        Icons.verified_rounded,
                        color: Color(0xFF18A558),
                      ),
                    ),
                  ),
                );
              }),
            ],
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () =>
                  Navigator.of(context).popUntil((route) => route.isFirst),
              icon: const Icon(Icons.home_rounded),
              label: const Text('Retour à l’accueil'),
            ),
          ],
        ),
      ),
    );
  }
}

class _RewardTile extends StatelessWidget {
  const _RewardTile({
    required this.icon,
    required this.value,
    required this.label,
    required this.color,
  });

  final IconData icon;
  final String value;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 18),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 29),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
