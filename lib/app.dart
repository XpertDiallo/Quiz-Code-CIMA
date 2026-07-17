import 'package:flutter/material.dart';

import 'core/app_theme.dart';
import 'data/question_repository.dart';
import 'screens/main_shell.dart';
import 'state/app_scope.dart';
import 'state/app_state.dart';

class QuizCodeCimaApp extends StatelessWidget {
  const QuizCodeCimaApp({
    super.key,
    required this.state,
    required this.repository,
  });

  final AppState state;
  final QuestionRepository repository;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: state,
      builder: (context, _) => AppScope(
        state: state,
        repository: repository,
        child: MaterialApp(
          title: 'Quiz Code CIMA',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(state.themeKey, dark: false),
          darkTheme: buildAppTheme(state.themeKey, dark: true),
          themeMode: state.darkMode ? ThemeMode.dark : ThemeMode.light,
          home: const MainShell(),
        ),
      ),
    );
  }
}
