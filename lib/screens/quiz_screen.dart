import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/app_theme.dart';
import '../core/sound_service.dart';
import '../models/game.dart';
import '../state/app_scope.dart';
import '../state/game_controller.dart';
import '../widgets/common.dart';
import 'result_screen.dart';

class QuizScreen extends StatefulWidget {
  const QuizScreen({super.key, required this.controller});

  final GameController controller;

  @override
  State<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends State<QuizScreen> {
  Timer? _timer;
  final SoundService _sound = SoundService();
  int _secondsLeft = 0;
  String _lastQuestionId = '';
  bool _finishing = false;

  GameController get controller => widget.controller;

  @override
  void initState() {
    super.initState();
    controller.addListener(_controllerChanged);
    _lastQuestionId = controller.current.question.id;
    _startTimer();
  }

  @override
  void dispose() {
    _timer?.cancel();
    unawaited(_sound.dispose());
    controller.removeListener(_controllerChanged);
    controller.dispose();
    super.dispose();
  }

  void _controllerChanged() {
    if (!mounted) return;
    if (controller.answered) {
      _timer?.cancel();
      unawaited(_sound.stopCountdown());
    }
    final newId = controller.finished
        ? _lastQuestionId
        : controller.current.question.id;
    if (!controller.finished && newId != _lastQuestionId) {
      _lastQuestionId = newId;
      _startTimer();
    }
    setState(() {});
    if (controller.finished && !_finishing) {
      _finishing = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _completeGame());
    }
  }

  void _startTimer() {
    _timer?.cancel();
    unawaited(_sound.stopCountdown());
    _secondsLeft = controller.settings.timerSeconds;
    if (_secondsLeft <= 0) return;
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || controller.answered || controller.finished) {
        timer.cancel();
        return;
      }
      setState(() => _secondsLeft -= 1);
      if (_secondsLeft == 5 && AppScope.stateOf(context).soundEnabled) {
        unawaited(_sound.playCountdown());
      }
      if (_secondsLeft <= 0) {
        timer.cancel();
        controller.timeout();
        _feedback(false);
      }
    });
  }

  Future<void> _completeGame() async {
    _timer?.cancel();
    final result = controller.buildResult();
    final state = AppScope.stateOf(context);
    await _sound.stopCountdown();
    final receipt = await state.recordGame(result);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ResultScreen(result: result, receipt: receipt),
      ),
    );
  }

  void _answer(int index) {
    final correct = controller.answer(index);
    _feedback(correct);
  }

  void _feedback(bool correct) {
    final state = AppScope.stateOf(context);
    if (state.hapticsEnabled) {
      correct ? HapticFeedback.mediumImpact() : HapticFeedback.heavyImpact();
    }
    if (state.soundEnabled) {
      unawaited(correct ? _sound.playCorrect() : _sound.playWrong());
    }
  }

  Future<bool> _confirmQuit() async {
    final quit = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Quitter la partie ?'),
        content: const Text(
          'La progression de cette partie ne sera pas enregistrée.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Continuer'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Quitter'),
          ),
        ],
      ),
    );
    return quit ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final isJackpot = controller.mode == GameMode.jackpot;
    final scheme = Theme.of(context).colorScheme;
    final round = controller.current;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) async {
        if (!didPop && await _confirmQuit() && context.mounted) {
          Navigator.pop(context);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () async {
              if (await _confirmQuit() && context.mounted) {
                Navigator.pop(context);
              }
            },
          ),
          title: Text(isJackpot ? 'Million Jackpot' : 'Partie ordinaire'),
          actions: [
            if (isJackpot)
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    formatNumber(controller.jackpotTarget),
                    style: const TextStyle(
                      color: Color(0xFFE5A000),
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(right: 16),
                child: Center(
                  child: Text(
                    'Score ${controller.score}',
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                ),
              ),
          ],
        ),
        body: SafeArea(
          top: false,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Text(
                          'Question ${controller.currentIndex + 1}/${controller.totalQuestions}',
                          style: const TextStyle(fontWeight: FontWeight.w800),
                        ),
                        const Spacer(),
                        if (controller.settings.timerSeconds > 0)
                          Row(
                            children: [
                              Icon(
                                Icons.timer_outlined,
                                size: 19,
                                color: _secondsLeft <= 10
                                    ? scheme.error
                                    : scheme.primary,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$_secondsLeft s',
                                style: TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: _secondsLeft <= 10
                                      ? scheme.error
                                      : null,
                                ),
                              ),
                            ],
                          )
                        else
                          const Row(
                            children: [
                              Icon(Icons.all_inclusive_rounded, size: 19),
                              SizedBox(width: 4),
                              Text('Libre'),
                            ],
                          ),
                      ],
                    ),
                    const SizedBox(height: 9),
                    ProgressBar(
                      value:
                          (controller.currentIndex + 1) /
                          controller.totalQuestions,
                      color: isJackpot ? const Color(0xFF9C27B0) : null,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                  physics: const BouncingScrollPhysics(),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: scheme.secondaryContainer.withValues(
                            alpha: 0.55,
                          ),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.menu_book_rounded,
                              size: 17,
                              color: scheme.secondary,
                            ),
                            const SizedBox(width: 7),
                            Expanded(
                              child: Text(
                                '${round.question.article} · ${round.question.articleTitle}',
                                maxLines: 2,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        round.question.text,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w900,
                          height: 1.28,
                        ),
                      ),
                      const SizedBox(height: 20),
                      ...List.generate(
                        round.options.length,
                        (index) => _OptionButton(
                          index: index,
                          option: round.options[index],
                          answered: controller.answered,
                          selected: controller.selectedOption == index,
                          hidden: controller.hiddenOptions.contains(index),
                          onTap: () => _answer(index),
                        ),
                      ),
                      if (controller.answered) ...[
                        const SizedBox(height: 8),
                        _FeedbackCard(
                          correct:
                              controller.selectedOption != null &&
                              round
                                  .options[controller.selectedOption!]
                                  .isCorrect,
                          timedOut: controller.timedOut,
                          explanation: round.question.explanation,
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                decoration: BoxDecoration(
                  color: scheme.surface,
                  border: Border(top: BorderSide(color: scheme.outlineVariant)),
                ),
                child: controller.answered
                    ? FilledButton.icon(
                        onPressed: controller.advance,
                        icon: Icon(
                          controller.endedByWrong ||
                                  controller.currentIndex ==
                                      controller.totalQuestions - 1
                              ? Icons.flag_rounded
                              : Icons.arrow_forward_rounded,
                        ),
                        label: Text(
                          controller.endedByWrong ||
                                  controller.currentIndex ==
                                      controller.totalQuestions - 1
                              ? 'Voir le résultat'
                              : 'Question suivante',
                        ),
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: controller.usedFifty
                                  ? null
                                  : controller.useFiftyFifty,
                              icon: const Icon(Icons.filter_2_rounded),
                              label: const Text('50–50'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: controller.usedPass
                                  ? null
                                  : controller.pass,
                              icon: const Icon(Icons.fast_forward_rounded),
                              label: const Text('Passer'),
                            ),
                          ),
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionButton extends StatelessWidget {
  const _OptionButton({
    required this.index,
    required this.option,
    required this.answered,
    required this.selected,
    required this.hidden,
    required this.onTap,
  });

  final int index;
  final AnswerOption option;
  final bool answered;
  final bool selected;
  final bool hidden;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    Color border = scheme.outlineVariant;
    Color background = scheme.surface;
    Color foreground = scheme.onSurface;
    IconData? statusIcon;
    if (answered && option.isCorrect) {
      border = const Color(0xFF18A558);
      background = const Color(0xFF18A558).withValues(alpha: 0.12);
      foreground = const Color(0xFF08783B);
      statusIcon = Icons.check_circle_rounded;
    } else if (answered && selected) {
      border = scheme.error;
      background = scheme.errorContainer.withValues(alpha: 0.55);
      foreground = scheme.error;
      statusIcon = Icons.cancel_rounded;
    }
    return AnimatedOpacity(
      opacity: hidden ? 0.28 : 1,
      duration: const Duration(milliseconds: 250),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 11),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: hidden || answered ? null : onTap,
            borderRadius: BorderRadius.circular(18),
            child: Ink(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: background,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: border,
                  width: selected || (answered && option.isCorrect) ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: foreground.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: Text(
                      String.fromCharCode(65 + index),
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      hidden ? 'Réponse éliminée' : option.text,
                      style: TextStyle(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                        height: 1.3,
                      ),
                    ),
                  ),
                  if (statusIcon != null) Icon(statusIcon, color: foreground),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _FeedbackCard extends StatelessWidget {
  const _FeedbackCard({
    required this.correct,
    required this.timedOut,
    required this.explanation,
  });

  final bool correct;
  final bool timedOut;
  final String explanation;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = correct ? const Color(0xFF18A558) : scheme.error;
    final title = timedOut
        ? 'Temps écoulé'
        : correct
        ? 'Bonne réponse !'
        : 'Ce n’est pas la bonne réponse';
    return Container(
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                correct ? Icons.check_circle_rounded : Icons.info_rounded,
                color: color,
              ),
              const SizedBox(width: 8),
              Text(
                title,
                style: TextStyle(color: color, fontWeight: FontWeight.w900),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(explanation, style: const TextStyle(height: 1.4)),
        ],
      ),
    );
  }
}
