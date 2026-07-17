import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_code_cima/app.dart';
import 'package:quiz_code_cima/data/question_repository.dart';
import 'package:quiz_code_cima/state/app_state.dart';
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

  testWidgets('l’accueil démarre avec le compte Invité et les modes de jeu', (
    tester,
  ) async {
    await tester.pumpWidget(
      QuizCodeCimaApp(state: state, repository: repository),
    );
    await tester.pump();

    expect(find.textContaining('Bonjour Invité'), findsOneWidget);
    expect(find.text('Partie rapide'), findsOneWidget);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
    await tester.pump();
    expect(find.text('Million Jackpot'), findsOneWidget);
  });
}
