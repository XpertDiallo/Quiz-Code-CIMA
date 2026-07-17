import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_code_cima/models/game.dart';
import 'package:quiz_code_cima/models/question.dart';
import 'package:quiz_code_cima/state/game_controller.dart';

QuizQuestion question(int index) => QuizQuestion(
  id: 'Q-$index',
  bookId: 'I',
  bookTitle: 'Livre I',
  article: 'Article $index',
  articleTitle: 'Titre',
  theme: 'Test',
  text: 'Question $index',
  options: const ['Bonne', 'Fausse 1', 'Fausse 2', 'Fausse 3'],
  correctIndex: 0,
  explanation: 'Justification',
);

int correctDisplayIndex(GameController controller) =>
    controller.current.options.indexWhere((option) => option.isCorrect);

int wrongDisplayIndex(GameController controller) =>
    controller.current.options.indexWhere((option) => !option.isCorrect);

void main() {
  test(
    'le mode classique compte +1 pour une bonne réponse et 0 pour une erreur',
    () {
      final controller = GameController.ordinary(
        questions: [question(1), question(2)],
        settings: const QuizSettings(questionCount: 2),
        random: Random(1),
      );

      controller.answer(correctDisplayIndex(controller));
      expect(controller.score, 1);
      controller.advance();
      controller.answer(wrongDisplayIndex(controller));
      expect(controller.score, 1);
      controller.advance();

      final result = controller.buildResult();
      expect(result.correct, 1);
      expect(result.wrong, 1);
      expect(result.completed, isTrue);
    },
  );

  test('le mode challenge retire un point pour une erreur', () {
    final controller = GameController.ordinary(
      questions: [question(1)],
      settings: const QuizSettings(
        questionCount: 1,
        scoringMode: ScoringMode.challenge,
      ),
      random: Random(2),
    );

    controller.answer(wrongDisplayIndex(controller));
    expect(controller.score, -1);
  });

  test('le 50-50 masque exactement deux mauvaises réponses', () {
    final controller = GameController.ordinary(
      questions: [question(1)],
      settings: const QuizSettings(questionCount: 1),
      random: Random(3),
    );

    expect(controller.useFiftyFifty(), isTrue);
    expect(controller.hiddenOptions, hasLength(2));
    expect(
      controller.hiddenOptions.every(
        (i) => !controller.current.options[i].isCorrect,
      ),
      isTrue,
    );
    expect(controller.useFiftyFifty(), isFalse);
  });

  test('passer une question ordinaire produit une réponse neutre', () {
    final controller = GameController.ordinary(
      questions: [question(1), question(2)],
      settings: const QuizSettings(
        questionCount: 2,
        scoringMode: ScoringMode.challenge,
      ),
      random: Random(4),
    );

    controller.pass();
    expect(controller.currentIndex, 1);
    expect(controller.score, 0);
    expect(controller.skippedCount, 1);
  });

  test(
    'le joker Passer remplace la question Jackpot sans changer de niveau',
    () {
      final controller = GameController.jackpot(
        questions: List.generate(16, question),
        random: Random(5),
      );
      final initialId = controller.current.question.id;

      controller.pass();
      expect(controller.currentIndex, 0);
      expect(controller.current.question.id, isNot(initialId));
      expect(controller.skippedCount, 0);
    },
  );

  test(
    'une erreur Jackpot après le niveau 5 conserve le palier de 1000 coins',
    () {
      final controller = GameController.jackpot(
        questions: List.generate(16, question),
        random: Random(6),
      );
      for (var level = 0; level < 5; level++) {
        controller.answer(correctDisplayIndex(controller));
        controller.advance();
      }
      controller.answer(wrongDisplayIndex(controller));
      controller.advance();

      final result = controller.buildResult();
      expect(result.jackpotLevel, 5);
      expect(result.jackpotAward, 1000);
      expect(result.completed, isFalse);
    },
  );
}
