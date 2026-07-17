import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:quiz_code_cima/core/app_theme.dart';
import 'package:quiz_code_cima/data/question_repository.dart';
import 'package:quiz_code_cima/screens/ordinary_setup_screen.dart';
import 'package:quiz_code_cima/screens/profile_screen.dart';
import 'package:quiz_code_cima/state/app_scope.dart';
import 'package:quiz_code_cima/state/app_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late QuestionRepository repository;

  setUpAll(() async {
    repository = await QuestionRepository.load();
  });

  Future<AppState> freshState() async {
    SharedPreferences.setMockInitialValues({});
    return AppState.create();
  }

  testWidgets(
    'les quantités et les chronos restent alignés et le bouton est accessible',
    (tester) async {
      tester.view.physicalSize = const Size(360, 800);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);
      final state = await freshState();

      await tester.pumpWidget(
        AppScope(
          state: state,
          repository: repository,
          child: MaterialApp(
            theme: buildAppTheme('ocean', dark: false),
            home: const OrdinarySetupScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final questionCenters = [10, 20, 30]
          .map(
            (value) =>
                tester.getCenter(find.byKey(Key('question_count_$value'))).dy,
          )
          .toList();
      expect(questionCenters.toSet().length, 1);

      await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
      await tester.pumpAndSettle();

      final timerCenters = [0, 15, 30, 60]
          .map((value) => tester.getCenter(find.byKey(Key('timer_$value'))).dy)
          .toList();
      expect(timerCenters.toSet().length, 1);

      final launchRect = tester.getRect(
        find.byKey(const Key('launch_game_button')),
      );
      expect(launchRect.bottom, lessThanOrEqualTo(800));
      expect(launchRect.height, greaterThanOrEqualTo(48));

      await tester.tap(find.byKey(const Key('timer_15')));
      await tester.tap(find.byKey(const Key('launch_game_button')));
      await tester.pumpAndSettle();
      expect(find.text('Partie ordinaire'), findsOneWidget);
      expect(find.text('15 s'), findsOneWidget);

      await tester.pumpWidget(const SizedBox.shrink());
    },
  );

  testWidgets('la boutique affiche quatre cartes sans débordement', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final state = await freshState();

    await tester.pumpWidget(
      AppScope(
        state: state,
        repository: repository,
        child: MaterialApp(
          theme: buildAppTheme('ocean', dark: false),
          home: const Scaffold(body: ProfileScreen()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final scrollable = find.byType(ListView).first;
    for (final theme in appThemes) {
      final card = find.byKey(Key('theme_card_${theme.key}'));
      var attempts = 0;
      while (card.evaluate().isEmpty && attempts < 12) {
        await tester.drag(scrollable, const Offset(0, -320));
        await tester.pumpAndSettle();
        attempts++;
      }
      expect(card, findsOneWidget);
      expect(
        find.descendant(of: card, matching: find.byIcon(theme.icon)),
        findsOneWidget,
      );
      if (theme.key != 'ocean') {
        expect(
          find.descendant(of: card, matching: find.text('Acheter')),
          findsOneWidget,
        );
      }
      expect(tester.takeException(), isNull);
    }
  });

  test(
    'les trois effets audio sont des fichiers WAV intégrés valides',
    () async {
      for (final asset in const [
        'assets/audio/applause.wav',
        'assets/audio/wrong_hooo.wav',
        'assets/audio/countdown.wav',
      ]) {
        final data = await rootBundle.load(asset);
        expect(data.lengthInBytes, greaterThan(80000));
        final bytes = data.buffer.asUint8List(data.offsetInBytes, 12);
        expect(ascii.decode(bytes.sublist(0, 4)), 'RIFF');
        expect(ascii.decode(bytes.sublist(8, 12)), 'WAVE');
      }
    },
  );
}
