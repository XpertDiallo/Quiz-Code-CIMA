import 'package:flutter/material.dart';

import '../models/game.dart';
import '../state/app_scope.dart';
import '../state/game_controller.dart';
import 'quiz_screen.dart';

Future<void> launchOrdinaryGame(
  BuildContext context,
  QuizSettings settings,
) async {
  final state = AppScope.stateOf(context);
  final repository = AppScope.repositoryOf(context);
  final questions = repository.selectOrdinary(
    settings: settings,
    seenIds: state.seenQuestionIds,
  );
  final controller = GameController.ordinary(
    questions: questions,
    settings: settings,
  );
  await Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => QuizScreen(controller: controller)));
}

Future<void> launchJackpotGame(BuildContext context) async {
  final repository = AppScope.repositoryOf(context);
  final controller = GameController.jackpot(
    questions: repository.selectJackpot(),
  );
  await Navigator.of(
    context,
  ).push(MaterialPageRoute(builder: (_) => QuizScreen(controller: controller)));
}
