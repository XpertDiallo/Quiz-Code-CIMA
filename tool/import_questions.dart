import 'dart:convert';
import 'dart:io';

const romanOrder = <String, int>{
  'I': 1,
  'II': 2,
  'III': 3,
  'IV': 4,
  'V': 5,
  'VI': 6,
  'VII': 7,
  'VIII': 8,
  'IX': 9,
};

void main() {
  final source = Directory('assets/data/source');
  if (!source.existsSync()) {
    stderr.writeln('Dossier source introuvable: ${source.path}');
    exitCode = 2;
    return;
  }

  final files = source
      .listSync()
      .whereType<File>()
      .where((file) => file.path.toLowerCase().endsWith('.json'))
      .toList();

  final questions = <Map<String, Object?>>[];
  for (final file in files) {
    final root = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
    final rawQuestions = (root['qcm'] as List<dynamic>)
        .cast<Map<String, dynamic>>();
    final fileName = file.uri.pathSegments.last;
    final match = RegExp(r'QCM_Livre_([IVX]+)_').firstMatch(fileName);
    final isComplement = match == null;
    final bookId = isComplement ? 'COMPLEMENT' : match.group(1)!;
    final bookTitle = isComplement
        ? 'Révision transversale'
        : root['livre'] as String;

    if (root['nombre_qcm'] != rawQuestions.length) {
      throw StateError('$fileName: nombre_qcm incorrect');
    }

    for (final raw in rawQuestions) {
      final options = raw['options'] as Map<String, dynamic>;
      final correctLetter = raw['reponse_correcte'] as String;
      final correctIndex = const ['A', 'B', 'C', 'D'].indexOf(correctLetter);
      if (correctIndex < 0 || options.length != 4) {
        throw StateError('$fileName#${raw['id']}: options invalides');
      }
      final localId = raw['id'] as int;
      questions.add({
        'id':
            '${isComplement ? 'C' : 'L$bookId'}-${localId.toString().padLeft(3, '0')}',
        'bookId': bookId,
        'bookTitle': bookTitle,
        'article': (raw['article'] ?? raw['reference']) as String,
        'articleTitle':
            (raw['titre_article'] ?? raw['titre_reference']) as String,
        'theme': (raw['theme'] ?? bookTitle) as String,
        'text': raw['question'] as String,
        'options': const [
          'A',
          'B',
          'C',
          'D',
        ].map((key) => options[key] as String).toList(),
        'correctIndex': correctIndex,
        'explanation': raw['justification'] as String,
      });
    }
  }

  questions.sort((a, b) {
    final aBook = a['bookId'] as String;
    final bBook = b['bookId'] as String;
    final aOrder = romanOrder[aBook] ?? 10;
    final bOrder = romanOrder[bBook] ?? 10;
    final byBook = aOrder.compareTo(bOrder);
    return byBook != 0
        ? byBook
        : (a['id'] as String).compareTo(b['id'] as String);
  });

  final ids = questions.map((q) => q['id']).toSet();
  if (questions.length != 707 || ids.length != questions.length) {
    throw StateError(
      'Banque invalide: ${questions.length} questions, ${ids.length} identifiants',
    );
  }

  final output = File('assets/data/questions.json');
  output.writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({
      'version': 1,
      'source': 'Code CIMA 2019',
      'count': questions.length,
      'questions': questions,
    }),
  );
  stdout.writeln('${questions.length} questions écrites dans ${output.path}');
}
