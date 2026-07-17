import 'dart:math';

import 'question.dart';

enum GameMode { ordinary, jackpot }

enum ScoringMode { classic, challenge }

class QuizSettings {
  const QuizSettings({
    this.bookId,
    this.questionCount = 10,
    this.timerSeconds = 0,
    this.scoringMode = ScoringMode.classic,
  });

  final String? bookId;
  final int questionCount;
  final int timerSeconds;
  final ScoringMode scoringMode;
}

class AnswerOption {
  const AnswerOption({required this.text, required this.isCorrect});

  final String text;
  final bool isCorrect;
}

class QuestionRound {
  const QuestionRound({required this.question, required this.options});

  final QuizQuestion question;
  final List<AnswerOption> options;

  factory QuestionRound.shuffled(QuizQuestion question, Random random) {
    final indices = List<int>.generate(
      question.options.length,
      (index) => index,
    )..shuffle(random);
    return QuestionRound(
      question: question,
      options: indices
          .map(
            (index) => AnswerOption(
              text: question.options[index],
              isCorrect: index == question.correctIndex,
            ),
          )
          .toList(growable: false),
    );
  }
}

class QuestionOutcome {
  const QuestionOutcome({
    required this.questionId,
    required this.bookId,
    required this.correct,
    required this.skipped,
  });

  final String questionId;
  final String bookId;
  final bool correct;
  final bool skipped;
}

class GameResult {
  const GameResult({
    required this.mode,
    required this.score,
    required this.outcomes,
    required this.completed,
    this.jackpotLevel = 0,
    this.jackpotAward = 0,
  });

  final GameMode mode;
  final int score;
  final List<QuestionOutcome> outcomes;
  final bool completed;
  final int jackpotLevel;
  final int jackpotAward;

  int get correct => outcomes.where((outcome) => outcome.correct).length;
  int get skipped => outcomes.where((outcome) => outcome.skipped).length;
  int get wrong => outcomes.length - correct - skipped;
}

class QuestionProgress {
  const QuestionProgress({
    this.seen = 0,
    this.correct = 0,
    this.wrong = 0,
    this.skipped = 0,
  });

  final int seen;
  final int correct;
  final int wrong;
  final int skipped;

  QuestionProgress add(QuestionOutcome outcome) => QuestionProgress(
    seen: seen + 1,
    correct: correct + (outcome.correct ? 1 : 0),
    wrong: wrong + (!outcome.correct && !outcome.skipped ? 1 : 0),
    skipped: skipped + (outcome.skipped ? 1 : 0),
  );

  Map<String, dynamic> toJson() => {
    'seen': seen,
    'correct': correct,
    'wrong': wrong,
    'skipped': skipped,
  };

  factory QuestionProgress.fromJson(Map<String, dynamic> json) =>
      QuestionProgress(
        seen: json['seen'] as int? ?? 0,
        correct: json['correct'] as int? ?? 0,
        wrong: json['wrong'] as int? ?? 0,
        skipped: json['skipped'] as int? ?? 0,
      );
}

class GameSummary {
  const GameSummary({
    required this.date,
    required this.mode,
    required this.correct,
    required this.total,
    required this.score,
  });

  final String date;
  final GameMode mode;
  final int correct;
  final int total;
  final int score;

  Map<String, dynamic> toJson() => {
    'date': date,
    'mode': mode.name,
    'correct': correct,
    'total': total,
    'score': score,
  };

  factory GameSummary.fromJson(Map<String, dynamic> json) => GameSummary(
    date: json['date'] as String,
    mode: GameMode.values.byName(json['mode'] as String),
    correct: json['correct'] as int,
    total: json['total'] as int,
    score: json['score'] as int,
  );
}

class RewardReceipt {
  const RewardReceipt({
    required this.xp,
    required this.coins,
    required this.newBadges,
  });

  final int xp;
  final int coins;
  final List<String> newBadges;
}
