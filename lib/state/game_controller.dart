import 'dart:math';

import 'package:flutter/foundation.dart';

import '../models/game.dart';
import '../models/question.dart';

class GameController extends ChangeNotifier {
  GameController.ordinary({
    required List<QuizQuestion> questions,
    required this.settings,
    Random? random,
  }) : mode = GameMode.ordinary,
       _rounds = questions
           .map((q) => QuestionRound.shuffled(q, random ?? Random()))
           .toList(),
       _reserve = null;

  GameController.jackpot({
    required List<QuizQuestion> questions,
    Random? random,
  }) : assert(questions.length >= 16),
       mode = GameMode.jackpot,
       settings = const QuizSettings(questionCount: 15, timerSeconds: 45),
       _rounds = questions
           .take(15)
           .map((q) => QuestionRound.shuffled(q, random ?? Random()))
           .toList(),
       _reserve = QuestionRound.shuffled(questions[15], random ?? Random());

  static const jackpotLadder = <int>[
    100,
    200,
    300,
    500,
    1000,
    2000,
    5000,
    10000,
    20000,
    50000,
    100000,
    200000,
    350000,
    500000,
    1000000,
  ];

  final GameMode mode;
  final QuizSettings settings;
  final List<QuestionRound> _rounds;
  QuestionRound? _reserve;
  final List<QuestionOutcome> _outcomes = [];
  final Set<int> hiddenOptions = {};

  int currentIndex = 0;
  int score = 0;
  int? selectedOption;
  bool answered = false;
  bool timedOut = false;
  bool usedFifty = false;
  bool usedPass = false;
  bool finished = false;
  bool endedByWrong = false;

  QuestionRound get current => _rounds[currentIndex];
  int get totalQuestions => _rounds.length;
  int get correctCount => _outcomes.where((outcome) => outcome.correct).length;
  int get wrongCount =>
      _outcomes.where((outcome) => !outcome.correct && !outcome.skipped).length;
  int get skippedCount => _outcomes.where((outcome) => outcome.skipped).length;
  int get jackpotTarget => jackpotLadder[currentIndex];

  bool answer(int optionIndex) {
    if (answered || finished || hiddenOptions.contains(optionIndex)) {
      return false;
    }
    selectedOption = optionIndex;
    answered = true;
    final correct = current.options[optionIndex].isCorrect;
    _record(correct: correct, skipped: false);
    if (correct) {
      score += 1;
    } else {
      if (settings.scoringMode == ScoringMode.challenge) score -= 1;
      if (mode == GameMode.jackpot) endedByWrong = true;
    }
    notifyListeners();
    return correct;
  }

  void timeout() {
    if (answered || finished) return;
    answered = true;
    timedOut = true;
    _record(correct: false, skipped: false);
    if (settings.scoringMode == ScoringMode.challenge) score -= 1;
    if (mode == GameMode.jackpot) endedByWrong = true;
    notifyListeners();
  }

  bool useFiftyFifty() {
    if (usedFifty || answered || finished) return false;
    final wrong = <int>[];
    for (var index = 0; index < current.options.length; index++) {
      if (!current.options[index].isCorrect) wrong.add(index);
    }
    wrong.shuffle();
    hiddenOptions.addAll(wrong.take(2));
    usedFifty = true;
    notifyListeners();
    return true;
  }

  bool pass() {
    if (usedPass || answered || finished) return false;
    usedPass = true;
    if (mode == GameMode.jackpot && _reserve != null) {
      _rounds[currentIndex] = _reserve!;
      _reserve = null;
      hiddenOptions.clear();
      notifyListeners();
      return true;
    }
    _record(correct: false, skipped: true);
    _moveForward();
    notifyListeners();
    return true;
  }

  void advance() {
    if (!answered || finished) return;
    if (endedByWrong) {
      finished = true;
    } else {
      _moveForward();
    }
    notifyListeners();
  }

  void _record({required bool correct, required bool skipped}) {
    _outcomes.add(
      QuestionOutcome(
        questionId: current.question.id,
        bookId: current.question.bookId,
        correct: correct,
        skipped: skipped,
      ),
    );
  }

  void _moveForward() {
    if (currentIndex >= _rounds.length - 1) {
      finished = true;
      return;
    }
    currentIndex += 1;
    selectedOption = null;
    answered = false;
    timedOut = false;
    hiddenOptions.clear();
  }

  GameResult buildResult() {
    final completed = mode == GameMode.ordinary ? finished : correctCount == 15;
    var jackpotAward = 0;
    if (mode == GameMode.jackpot) {
      if (correctCount == 15) {
        jackpotAward = jackpotLadder.last;
      } else if (correctCount >= 10) {
        jackpotAward = jackpotLadder[9];
      } else if (correctCount >= 5) {
        jackpotAward = jackpotLadder[4];
      }
    }
    return GameResult(
      mode: mode,
      score: score,
      outcomes: List.unmodifiable(_outcomes),
      completed: completed,
      jackpotLevel: mode == GameMode.jackpot ? correctCount : 0,
      jackpotAward: jackpotAward,
    );
  }
}
