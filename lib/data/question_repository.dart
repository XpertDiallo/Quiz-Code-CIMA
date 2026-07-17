import 'dart:convert';
import 'dart:math';

import 'package:flutter/services.dart';

import '../models/game.dart';
import '../models/question.dart';

class QuestionRepository {
  QuestionRepository._(this.questions, this.books);

  final List<QuizQuestion> questions;
  final List<BookInfo> books;

  static Future<QuestionRepository> load({AssetBundle? bundle}) async {
    final source = bundle ?? rootBundle;
    final raw = await source.loadString('assets/data/questions.json');
    final json = jsonDecode(raw) as Map<String, dynamic>;
    final questions = (json['questions'] as List<dynamic>)
        .map((item) => QuizQuestion.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
    if (json['count'] != 707 || questions.length != 707) {
      throw StateError('La banque QCM doit contenir exactement 707 questions.');
    }

    const order = <String>[
      'I',
      'II',
      'III',
      'IV',
      'V',
      'VI',
      'VII',
      'VIII',
      'IX',
      'COMPLEMENT',
    ];
    final books = <BookInfo>[];
    for (final id in order) {
      final scoped = questions
          .where((question) => question.bookId == id)
          .toList();
      books.add(
        BookInfo(
          id: id,
          title: scoped.first.bookTitle,
          questionCount: scoped.length,
        ),
      );
    }
    return QuestionRepository._(questions, books);
  }

  List<QuizQuestion> selectOrdinary({
    required QuizSettings settings,
    required Set<String> seenIds,
    Random? random,
  }) {
    final rng = random ?? Random();
    final scoped = questions
        .where(
          (question) =>
              settings.bookId == null || question.bookId == settings.bookId,
        )
        .toList();
    final unseen =
        scoped.where((question) => !seenIds.contains(question.id)).toList()
          ..shuffle(rng);
    final seen =
        scoped.where((question) => seenIds.contains(question.id)).toList()
          ..shuffle(rng);
    final selected = <QuizQuestion>[...unseen, ...seen];
    return selected
        .take(min(settings.questionCount, selected.length))
        .toList(growable: false);
  }

  List<QuizQuestion> selectJackpot({Random? random}) {
    final rng = random ?? Random();
    final sorted = [...questions]
      ..sort((a, b) => a.complexityScore.compareTo(b.complexityScore));
    final selected = <QuizQuestion>[];
    for (var level = 0; level < 15; level++) {
      final start = sorted.length * level ~/ 15;
      final end = sorted.length * (level + 1) ~/ 15;
      final bucket = sorted.sublist(start, end)..shuffle(rng);
      selected.add(bucket.first);
    }
    final reservePool =
        sorted.where((question) => !selected.contains(question)).toList()
          ..shuffle(rng);
    selected.add(reservePool.first);
    return selected;
  }
}
