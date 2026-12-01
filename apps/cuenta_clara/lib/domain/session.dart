/// Domain layer — pure Dart. No Flutter, no plugins, no state management.
///
/// The session is a four-state machine. It is the whole point of the app:
/// configuring → playing → feedback → summary.
library;

import 'dart:math';

enum Operation {
  add('+', 'Suma'),
  subtract('−', 'Resta'),
  multiply('×', 'Multiplicación'),
  divide('÷', 'División');

  const Operation(this.symbol, this.label);

  final String symbol;
  final String label;
}

enum Difficulty {
  easy('Fácil', 'hasta 10'),
  medium('Medio', 'hasta 50');

  const Difficulty(this.label, this.hint);

  final String label;
  final String hint;
}

enum Phase { setup, playing, feedback, summary }

class Question {
  const Question({
    required this.a,
    required this.b,
    required this.op,
    required this.answer,
  });

  final int a;
  final int b;
  final Operation op;
  final int answer;

  String get prompt => '$a ${op.symbol} $b';
}

class SessionState {
  const SessionState({
    this.phase = Phase.setup,
    this.operation = Operation.add,
    this.difficulty = Difficulty.easy,
    this.question,
    this.input = '',
    this.correct = 0,
    this.wrong = 0,
    this.streak = 0,
    this.bestStreak = 0,
    this.lastWasCorrect = false,
  });

  static const int totalQuestions = 10;
  static const int maxInputLength = 3;

  final Phase phase;
  final Operation operation;
  final Difficulty difficulty;
  final Question? question;
  final String input;
  final int correct;
  final int wrong;
  final int streak;
  final int bestStreak;
  final bool lastWasCorrect;

  int get answered => correct + wrong;
  bool get isFinished => answered >= totalQuestions;
  double get accuracy => answered == 0 ? 0 : correct / answered;
  double get progress => answered / totalQuestions;
  bool get canSubmit => input.isNotEmpty && phase == Phase.playing;

  SessionState copyWith({
    Phase? phase,
    Operation? operation,
    Difficulty? difficulty,
    Question? question,
    String? input,
    int? correct,
    int? wrong,
    int? streak,
    int? bestStreak,
    bool? lastWasCorrect,
  }) {
    return SessionState(
      phase: phase ?? this.phase,
      operation: operation ?? this.operation,
      difficulty: difficulty ?? this.difficulty,
      question: question ?? this.question,
      input: input ?? this.input,
      correct: correct ?? this.correct,
      wrong: wrong ?? this.wrong,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      lastWasCorrect: lastWasCorrect ?? this.lastWasCorrect,
    );
  }
}

/// The question generation rule, as a small pure class.
///
/// Division is built backwards from the product so it always divides
/// exactly. A remainder is a different lesson and a different layout.
abstract final class QuestionGenerator {
  static Question generate(Operation operation, Difficulty difficulty) {
    final random = Random();
    final easy = difficulty == Difficulty.easy;

    if (operation == Operation.add) {
      final max = easy ? 10 : 50;
      final a = random.nextInt(max) + 1;
      final b = random.nextInt(max) + 1;
      return Question(a: a, b: b, op: operation, answer: a + b);
    }

    if (operation == Operation.subtract) {
      final max = easy ? 10 : 50;
      final a = random.nextInt(max) + 1;
      final b = random.nextInt(a) + 1; // never negative: subtraction first
      return Question(a: a, b: b, op: operation, answer: a - b);
    }

    if (operation == Operation.multiply) {
      final max = easy ? 5 : 10;
      final a = random.nextInt(max) + 1;
      final b = random.nextInt(max) + 1;
      return Question(a: a, b: b, op: operation, answer: a * b);
    }

    final max = easy ? 5 : 10;
    final divisor = random.nextInt(max) + 1;
    final quotient = random.nextInt(max) + 1;
    return Question(
      a: divisor * quotient,
      b: divisor,
      op: operation,
      answer: quotient,
    );
  }
}
