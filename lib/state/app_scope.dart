import 'package:flutter/widgets.dart';

import '../data/question_repository.dart';
import 'app_state.dart';

class AppScope extends InheritedNotifier<AppState> {
  const AppScope({
    super.key,
    required AppState state,
    required this.repository,
    required super.child,
  }) : super(notifier: state);

  final QuestionRepository repository;

  static AppState stateOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope introuvable');
    return scope!.notifier!;
  }

  static QuestionRepository repositoryOf(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'AppScope introuvable');
    return scope!.repository;
  }
}
