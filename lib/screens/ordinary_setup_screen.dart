import 'package:flutter/material.dart';

import '../models/game.dart';
import '../state/app_scope.dart';
import '../widgets/common.dart';
import 'game_launcher.dart';

class OrdinarySetupScreen extends StatefulWidget {
  const OrdinarySetupScreen({super.key});

  @override
  State<OrdinarySetupScreen> createState() => _OrdinarySetupScreenState();
}

class _OrdinarySetupScreenState extends State<OrdinarySetupScreen> {
  String? _bookId;
  int _questionCount = 10;
  int _timerSeconds = 0;
  ScoringMode _scoring = ScoringMode.classic;

  @override
  Widget build(BuildContext context) {
    final repository = AppScope.repositoryOf(context);
    final selectedBook = _bookId == null
        ? null
        : repository.books.firstWhere((book) => book.id == _bookId);
    return Scaffold(
      appBar: AppBar(title: const Text('Configurer la partie')),
      body: AppPage(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
        children: [
          _SetupSection(
            number: '1',
            title: 'Champ des questions',
            child: Column(
              children: [
                _ChoiceCard(
                  selected: _bookId == null,
                  icon: Icons.public_rounded,
                  title: 'Tout le Code CIMA',
                  subtitle: 'Les 9 livres et le complément transversal',
                  onTap: () => setState(() => _bookId = null),
                ),
                const SizedBox(height: 10),
                _ChoiceCard(
                  selected: _bookId != null,
                  icon: Icons.menu_book_rounded,
                  title: selectedBook?.shortTitle ?? 'Choisir un livre',
                  subtitle:
                      selectedBook?.title ??
                      'Concentre-toi sur un livre précis',
                  onTap: () => _chooseBook(context),
                ),
              ],
            ),
          ),
          _SetupSection(
            number: '2',
            title: 'Nombre de questions',
            child: _InlineChoices(
              values: const [10, 20, 30],
              selectedValue: _questionCount,
              labelFor: (count) => '$count',
              keyFor: (count) => Key('question_count_$count'),
              onSelected: (count) => setState(() => _questionCount = count),
            ),
          ),
          _SetupSection(
            number: '3',
            title: 'Barème',
            child: Column(
              children: [
                _ChoiceCard(
                  selected: _scoring == ScoringMode.classic,
                  icon: Icons.add_circle_outline_rounded,
                  title: 'Mode classique',
                  subtitle: 'Bonne réponse +1 · erreur 0 · sans réponse 0',
                  onTap: () => setState(() => _scoring = ScoringMode.classic),
                ),
                const SizedBox(height: 10),
                _ChoiceCard(
                  selected: _scoring == ScoringMode.challenge,
                  icon: Icons.balance_rounded,
                  title: 'Mode challenge',
                  subtitle: 'Bonne réponse +1 · erreur −1 · sans réponse 0',
                  onTap: () => setState(() => _scoring = ScoringMode.challenge),
                ),
              ],
            ),
          ),
          _SetupSection(
            number: '4',
            title: 'Temps par question',
            child: _InlineChoices(
              values: const [0, 15, 30, 60],
              selectedValue: _timerSeconds,
              labelFor: (seconds) => seconds == 0 ? 'Libre' : '$seconds s',
              keyFor: (seconds) => Key('timer_$seconds'),
              onSelected: (seconds) => setState(() => _timerSeconds = seconds),
            ),
          ),
        ],
      ),
      bottomNavigationBar: _LaunchBar(
        onPressed: () {
          final settings = QuizSettings(
            bookId: _bookId,
            questionCount: _questionCount,
            timerSeconds: _timerSeconds,
            scoringMode: _scoring,
          );
          launchOrdinaryGame(context, settings);
        },
      ),
    );
  }

  Future<void> _chooseBook(BuildContext context) async {
    final books = AppScope.repositoryOf(context).books;
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
          children: [
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(
                'Choisir un livre',
                style: Theme.of(
                  context,
                ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900),
              ),
            ),
            ...books.map(
              (book) => ListTile(
                leading: CircleAvatar(
                  child: Text(book.id == 'COMPLEMENT' ? '+' : book.id),
                ),
                title: Text(
                  book.shortTitle,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                subtitle: Text('${book.questionCount} questions'),
                trailing: _bookId == book.id
                    ? const Icon(Icons.check_circle_rounded)
                    : null,
                onTap: () => Navigator.pop(context, book.id),
              ),
            ),
          ],
        ),
      ),
    );
    if (selected != null) setState(() => _bookId = selected);
  }
}

class _InlineChoices extends StatelessWidget {
  const _InlineChoices({
    required this.values,
    required this.selectedValue,
    required this.labelFor,
    required this.keyFor,
    required this.onSelected,
  });

  final List<int> values;
  final int selectedValue;
  final String Function(int value) labelFor;
  final Key Function(int value) keyFor;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Row(
      children: [
        for (var index = 0; index < values.length; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: Semantics(
              button: true,
              selected: selectedValue == values[index],
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: keyFor(values[index]),
                  onTap: () => onSelected(values[index]),
                  borderRadius: BorderRadius.circular(15),
                  child: Ink(
                    height: 48,
                    decoration: BoxDecoration(
                      color: selectedValue == values[index]
                          ? scheme.primaryContainer.withValues(alpha: 0.75)
                          : scheme.surface,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: selectedValue == values[index]
                            ? scheme.primary
                            : scheme.outlineVariant,
                        width: selectedValue == values[index] ? 2 : 1,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        labelFor(values[index]),
                        maxLines: 1,
                        style: TextStyle(
                          color: selectedValue == values[index]
                              ? scheme.primary
                              : scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _LaunchBar extends StatelessWidget {
  const _LaunchBar({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    const gold = Color(0xFFFFC107);
    return Material(
      color: Theme.of(context).colorScheme.surface,
      elevation: 10,
      shadowColor: Colors.black26,
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        child: Semantics(
          button: true,
          label: 'Lancer la partie',
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              key: const Key('launch_game_button'),
              onTap: onPressed,
              borderRadius: BorderRadius.circular(18),
              child: Ink(
                height: 58,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFFE082), gold, Color(0xFFFFA000)],
                  ),
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x3DFFB300),
                      blurRadius: 12,
                      offset: Offset(0, 5),
                    ),
                  ],
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.play_arrow_rounded, color: Color(0xFF412A00)),
                    SizedBox(width: 8),
                    Text(
                      'Lancer la partie',
                      style: TextStyle(
                        color: Color(0xFF412A00),
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SetupSection extends StatelessWidget {
  const _SetupSection({
    required this.number,
    required this.title,
    required this.child,
  });

  final String number;
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 13,
                child: Text(
                  number,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class _ChoiceCard extends StatelessWidget {
  const _ChoiceCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected
                ? scheme.primaryContainer.withValues(alpha: 0.55)
                : scheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: selected ? scheme.primary : scheme.outlineVariant,
              width: selected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(
                icon,
                color: selected ? scheme.primary : scheme.onSurfaceVariant,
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
                    Text(
                      subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.check_circle_rounded : Icons.circle_outlined,
                color: selected ? scheme.primary : scheme.outline,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
