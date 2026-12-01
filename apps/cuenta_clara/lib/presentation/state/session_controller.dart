import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/session.dart';

/// Presentation layer — the Riverpod Notifier IS the use case.
///
/// Haptic feedback and the advance timers are UI feedback, so they live here,
/// not in the domain. Timing contract: 750 ms advance on correct, 1700 ms on
/// wrong, and every path that abandons the session cancels the timer.
final sessionProvider = NotifierProvider<SessionNotifier, SessionState>(
  SessionNotifier.new,
);

class SessionNotifier extends Notifier<SessionState> {
  Timer? _advance;

  @override
  SessionState build() {
    ref.onDispose(() => _advance?.cancel());
    return const SessionState();
  }

  void selectOperation(Operation operation) {
    if (state.phase != Phase.setup) return;
    state = state.copyWith(operation: operation);
  }

  void selectDifficulty(Difficulty difficulty) {
    if (state.phase != Phase.setup) return;
    state = state.copyWith(difficulty: difficulty);
  }

  void start() {
    _advance?.cancel();
    state = SessionState(
      phase: Phase.playing,
      operation: state.operation,
      difficulty: state.difficulty,
      question: QuestionGenerator.generate(state.operation, state.difficulty),
    );
  }

  void backToSetup() {
    _advance?.cancel();
    state = SessionState(
      operation: state.operation,
      difficulty: state.difficulty,
    );
  }

  void press(String digit) {
    if (state.phase != Phase.playing) return;
    if (state.input.length >= SessionState.maxInputLength) return;

    final input = state.input;
    if (input.isEmpty && digit == '0') {
      state = state.copyWith(input: '0');
      return;
    }
    if (input == '0') {
      state = state.copyWith(input: digit == '0' ? '0' : digit);
      return;
    }
    state = state.copyWith(input: input + digit);
  }

  void erase() {
    if (state.phase != Phase.playing || state.input.isEmpty) return;
    state = state.copyWith(
      input: state.input.substring(0, state.input.length - 1),
    );
  }

  void submit() {
    final question = state.question;
    if (state.phase != Phase.playing ||
        question == null ||
        state.input.isEmpty) {
      return;
    }

    final value = int.tryParse(state.input);
    final isCorrect = value == question.answer;
    final streak = isCorrect ? state.streak + 1 : 0;

    // Result haptics live with the transition: the feedback must land at the
    // same instant the color does, not one frame later.
    if (isCorrect) {
      HapticFeedback.lightImpact();
    } else {
      HapticFeedback.heavyImpact();
    }

    state = state.copyWith(
      phase: Phase.feedback,
      correct: isCorrect ? state.correct + 1 : state.correct,
      wrong: isCorrect ? state.wrong : state.wrong + 1,
      streak: streak,
      bestStreak: streak > state.bestStreak ? streak : state.bestStreak,
      lastWasCorrect: isCorrect,
    );

    _advance?.cancel();
    // Wrong answers stay longer: the user must be able to read the right answer.
    _advance = Timer(Duration(milliseconds: isCorrect ? 750 : 1700), _next);
  }

  void _next() {
    if (state.isFinished) {
      state = SessionState(
        phase: Phase.summary,
        operation: state.operation,
        difficulty: state.difficulty,
        correct: state.correct,
        wrong: state.wrong,
        bestStreak: state.bestStreak,
      );
      return;
    }

    state = SessionState(
      phase: Phase.playing,
      operation: state.operation,
      difficulty: state.difficulty,
      question: QuestionGenerator.generate(state.operation, state.difficulty),
      correct: state.correct,
      wrong: state.wrong,
      streak: state.streak,
      bestStreak: state.bestStreak,
    );
  }
}
