import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_code_cima/data/question_repository.dart';
import 'package:quiz_code_cima/models/game.dart';
import 'package:quiz_code_cima/screens/quiz_screen.dart';
import 'package:quiz_code_cima/state/app_scope.dart';
import 'package:quiz_code_cima/state/app_state.dart';
import 'package:quiz_code_cima/state/game_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late AppState state;
  late QuestionRepository repository;

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    state = await AppState.create();
    repository = await QuestionRepository.load();
  });

  testWidgets('une réponse correcte affiche la justification puis avance', (
    tester,
  ) async {
    final questions = repository.questions.take(2).toList();
    final controller = GameController.ordinary(
      questions: questions,
      settings: const QuizSettings(questionCount: 2),
      random: Random(42),
    );
    await tester.pumpWidget(
      AppScope(
        state: state,
        repository: repository,
        child: MaterialApp(home: QuizScreen(controller: controller)),
      ),
    );

    expect(find.text(questions.first.text), findsOneWidget);
    await tester.tap(
      find.text(questions.first.options[questions.first.correctIndex]),
    );
    await tester.pump();
    expect(find.text('Bonne réponse !'), findsOneWidget);
    expect(find.text(questions.first.explanation), findsOneWidget);

    await tester.tap(find.text('Question suivante'));
    await tester.pump();
    expect(find.text(questions[1].text), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });
}
