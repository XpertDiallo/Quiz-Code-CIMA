import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_code_cima/data/question_repository.dart';
import 'package:quiz_code_cima/models/game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('la banque contient 707 questions valides et 10 catégories', () async {
    final repository = await QuestionRepository.load();

    expect(repository.questions, hasLength(707));
    expect(repository.books, hasLength(10));
    expect(repository.questions.map((q) => q.id).toSet(), hasLength(707));
    expect(repository.questions.every((q) => q.options.length == 4), isTrue);
    expect(
      repository.questions.every(
        (q) => q.correctIndex >= 0 && q.correctIndex < 4,
      ),
      isTrue,
    );
    expect(
      repository.questions.every(
        (q) =>
            q.text.isNotEmpty &&
            q.explanation.isNotEmpty &&
            q.article.isNotEmpty,
      ),
      isTrue,
    );
  });

  test(
    'le tirage ordinaire évite les questions déjà vues en priorité',
    () async {
      final repository = await QuestionRepository.load();
      final firstTen = repository.questions.take(10).map((q) => q.id).toSet();
      final selected = repository.selectOrdinary(
        settings: const QuizSettings(bookId: 'I', questionCount: 20),
        seenIds: firstTen,
      );

      expect(selected, hasLength(20));
      expect(selected.map((q) => q.id).toSet(), hasLength(20));
      expect(selected.any((q) => firstTen.contains(q.id)), isFalse);
    },
  );

  test('le Jackpot prépare 15 niveaux et une réserve distincte', () async {
    final repository = await QuestionRepository.load();
    final selected = repository.selectJackpot();

    expect(selected, hasLength(16));
    expect(selected.map((q) => q.id).toSet(), hasLength(16));
    for (var index = 1; index < 15; index++) {
      expect(
        selected[index].complexityScore,
        greaterThanOrEqualTo(selected[index - 1].complexityScore),
      );
    }
  });
}
