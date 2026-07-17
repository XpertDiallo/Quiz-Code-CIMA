import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_code_cima/models/game.dart';
import 'package:quiz_code_cima/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('une partie met à jour XP, coins, statistiques et badges', () async {
    final state = await AppState.create();
    const result = GameResult(
      mode: GameMode.ordinary,
      score: 2,
      outcomes: [
        QuestionOutcome(
          questionId: 'Q1',
          bookId: 'I',
          correct: true,
          skipped: false,
        ),
        QuestionOutcome(
          questionId: 'Q2',
          bookId: 'I',
          correct: true,
          skipped: false,
        ),
      ],
      completed: true,
    );

    final receipt = await state.recordGame(result);

    expect(receipt.xp, 40);
    expect(receipt.coins, 54);
    expect(state.totalGames, 1);
    expect(state.totalCorrect, 2);
    expect(state.badges, containsAll(['first_game', 'perfect']));
    expect(state.questionProgress, hasLength(2));
  });

  test('l’état local est restauré après un redémarrage', () async {
    final state = await AppState.create();
    await state.updateGuestName('Testeur');
    await state.purchaseTheme('ocean', 0);
    final restored = await AppState.create();

    expect(restored.guestName, 'Testeur');
    expect(restored.themeKey, 'ocean');
  });
}
