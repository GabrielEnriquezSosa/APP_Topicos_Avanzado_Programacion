import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cuenta_clara/domain/session.dart';
import 'package:cuenta_clara/presentation/state/session_controller.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  group('question generation rules', () {
    test('division always divides exactly', () {
      for (final difficulty in Difficulty.values) {
        for (var i = 0; i < 200; i++) {
          final q = QuestionGenerator.generate(Operation.divide, difficulty);
          expect(q.b, isNot(0), reason: 'divisor must never be zero');
          expect(q.a, q.b * q.answer, reason: 'division must be exact');
        }
      }
    });

    test('subtraction never goes negative', () {
      for (final difficulty in Difficulty.values) {
        for (var i = 0; i < 200; i++) {
          final q = QuestionGenerator.generate(Operation.subtract, difficulty);
          expect(q.a, greaterThanOrEqualTo(q.b));
          expect(q.answer, greaterThanOrEqualTo(0));
        }
      }
    });
  });

  group('input rules', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    SessionState state() => container.read(sessionProvider);
    SessionNotifier notifier() => container.read(sessionProvider.notifier);

    void enter(String digits) {
      for (final digit in digits.split('')) {
        notifier().press(digit);
      }
    }

    test('press ignores a fourth digit (maxInputLength)', () {
      notifier().start();
      enter('123');
      expect(state().input, '123');
      notifier().press('4');
      expect(state().input, '123');
    });

    test("press normalizes a leading zero: '0' then '5' yields '5'", () {
      notifier().start();
      enter('05');
      expect(state().input, '5');
    });

    test("press keeps a single zero: '0' then '0' stays '0'", () {
      notifier().start();
      enter('00');
      expect(state().input, '0');
    });

    test('erase on empty input is a no-op', () {
      notifier().start();
      expect(state().input, '');
      notifier().erase();
      expect(state().input, '');
    });
  });

  group('submit rules', () {
    late ProviderContainer container;

    setUp(() {
      container = ProviderContainer();
    });

    tearDown(() {
      container.dispose();
    });

    SessionState state() => container.read(sessionProvider);
    SessionNotifier notifier() => container.read(sessionProvider.notifier);

    void enter(String digits) {
      for (final digit in digits.split('')) {
        notifier().press(digit);
      }
    }

    test(
      'correct submit increments correct, sets streak, moves to feedback',
      () {
        notifier().start();
        final question = state().question!;
        enter(question.answer.toString());

        notifier().submit();

        expect(state().phase, Phase.feedback);
        expect(state().correct, 1);
        expect(state().wrong, 0);
        expect(state().streak, 1);
        expect(state().bestStreak, 1);
        expect(state().lastWasCorrect, isTrue);

        // Cancel the pending advance timer or flutter_test fails on teardown.
        notifier().backToSetup();
      },
    );

    test(
      'wrong submit increments wrong, resets streak, keeps phase feedback',
      () {
        notifier().start();
        final question = state().question!;
        final wrongValue = question.answer + 1;
        enter(wrongValue.toString());

        notifier().submit();

        expect(state().phase, Phase.feedback);
        expect(state().correct, 0);
        expect(state().wrong, 1);
        expect(state().streak, 0);
        expect(state().bestStreak, 0);
        expect(state().lastWasCorrect, isFalse);

        // Cancel the pending advance timer or flutter_test fails on teardown.
        notifier().backToSetup();
      },
    );
  });
}
