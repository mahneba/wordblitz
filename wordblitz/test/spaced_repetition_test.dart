import 'package:flutter_test/flutter_test.dart';
import 'package:wordblitz/domain/spaced_repetition.dart';
import 'package:wordblitz/data/db/database.dart';

// ---------------------------------------------------------------------------
// Helper: build a WordPair data class without a real database
// ---------------------------------------------------------------------------
WordPair _word({
  int id = 1,
  int setId = 1,
  double easeFactor = 2.5,
  int interval = 1,
  int repetitions = 0,
}) =>
    WordPair(
      id: id,
      setId: setId,
      term: 'test',
      definition: 'test',
      termContext: null,
      definitionContext: null,
      easeFactor: easeFactor,
      interval: interval,
      repetitions: repetitions,
      nextReviewDate: DateTime.now(),
      timesShown: 0,
    );

void main() {
  group('SpacedRepetition.calculate', () {
    // ── First correct answer (repetitions = 0) ──────────────────────────
    test('first correct review → interval = 1 day', () {
      final r = SpacedRepetition.calculate(_word(repetitions: 0), 3);
      expect(r.interval, 1);
      expect(r.repetitions, 1);
    });

    // ── Second correct answer (repetitions = 1) ──────────────────────────
    test('second correct review → interval = 6 days', () {
      final r = SpacedRepetition.calculate(_word(repetitions: 1, interval: 1), 3);
      expect(r.interval, 6);
      expect(r.repetitions, 2);
    });

    // ── Subsequent correct answer: interval grows by ease factor ─────────
    test('third correct review → interval multiplied by ease factor', () {
      final word = _word(repetitions: 2, interval: 6, easeFactor: 2.5);
      final r = SpacedRepetition.calculate(word, 3);
      expect(r.interval, (6 * 2.5).round()); // 15
      expect(r.repetitions, 3);
    });

    // ── Incorrect answer resets to ground zero ────────────────────────────
    test('incorrect review resets interval and repetitions', () {
      final word = _word(repetitions: 5, interval: 30, easeFactor: 2.5);
      final r = SpacedRepetition.calculate(word, 2); // quality < 3
      expect(r.interval, 1);
      expect(r.repetitions, 0);
    });

    // ── Ease factor clamped to 1.3 ───────────────────────────────────────
    test('ease factor does not drop below 1.3 after many wrong answers', () {
      WordPair w = _word(easeFactor: 1.35);
      for (int i = 0; i < 20; i++) {
        final r = SpacedRepetition.calculate(w, 0);
        w = _word(easeFactor: r.easeFactor);
      }
      final r = SpacedRepetition.calculate(w, 0);
      expect(r.easeFactor, greaterThanOrEqualTo(1.3));
    });

    // ── Ease factor improves on a perfect score ───────────────────────────
    test('perfect score increases ease factor', () {
      final word = _word(easeFactor: 2.5, repetitions: 2, interval: 6);
      final r = SpacedRepetition.calculate(word, 5);
      expect(r.easeFactor, greaterThan(2.5));
    });

    // ── Next review date is in the future ────────────────────────────────
    test('nextReviewDate is after today', () {
      final before = DateTime.now();
      final r = SpacedRepetition.calculate(_word(), 3);
      expect(r.nextReviewDate.isAfter(before), isTrue);
    });

    // ── Convenience methods ───────────────────────────────────────────────
    test('easy() gives a better result than hard()', () {
      final word = _word(repetitions: 2, interval: 6);
      final easyResult = SpacedRepetition.easy(word);
      final hardResult = SpacedRepetition.hard(word);
      expect(easyResult.interval, greaterThan(hardResult.interval));
    });
  });
}
