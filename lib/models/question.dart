class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.article,
    required this.articleTitle,
    required this.theme,
    required this.text,
    required this.options,
    required this.correctIndex,
    required this.explanation,
  });

  final String id;
  final String bookId;
  final String bookTitle;
  final String article;
  final String articleTitle;
  final String theme;
  final String text;
  final List<String> options;
  final int correctIndex;
  final String explanation;

  int get complexityScore {
    final optionLength = options.fold<int>(
      0,
      (sum, option) => sum + option.length,
    );
    final numericBonus = RegExp(r'\d').hasMatch(text) ? 80 : 0;
    return text.length +
        optionLength ~/ 2 +
        explanation.length ~/ 4 +
        numericBonus;
  }

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    return QuizQuestion(
      id: json['id'] as String,
      bookId: json['bookId'] as String,
      bookTitle: json['bookTitle'] as String,
      article: json['article'] as String,
      articleTitle: json['articleTitle'] as String,
      theme: json['theme'] as String,
      text: json['text'] as String,
      options: (json['options'] as List<dynamic>).cast<String>(),
      correctIndex: json['correctIndex'] as int,
      explanation: json['explanation'] as String,
    );
  }
}

class BookInfo {
  const BookInfo({
    required this.id,
    required this.title,
    required this.questionCount,
  });

  final String id;
  final String title;
  final int questionCount;

  String get shortTitle => id == 'COMPLEMENT' ? 'Complément' : 'Livre $id';
}
