import 'package:wordblitz/data/db/database.dart';

/// SM-2 spaced repetition algorithm.
/// quality: 0-5  (0=blackout, 3=correct with difficulty, 5=perfect)
class SpacedRepetition {
  static ReviewResult calculate(WordPair word, int quality) {
    assert(quality >= 0 && quality <= 5);

    double ef = word.easeFactor;
    int repetitions = word.repetitions;
    int interval = word.interval;

    if (quality >= 3) {
      // Correct response
      interval = switch (repetitions) {
        0 => 1,
        1 => 6,
        _ => (interval * ef).round(),
      };
      repetitions++;
    } else {
      // Incorrect — reset
      repetitions = 0;
      interval = 1;
    }

    // Update ease factor (clamped to minimum 1.3)
    ef = ef + (0.1 - (5 - quality) * (0.08 + (5 - quality) * 0.02));
    if (ef < 1.3) ef = 1.3;

    final nextReview = DateTime.now().add(Duration(days: interval));

    return ReviewResult(
      easeFactor: ef,
      interval: interval,
      repetitions: repetitions,
      nextReviewDate: nextReview,
    );
  }

  /// Convenience: "easy" press = quality 5, "hard" press = quality 2
  static ReviewResult easy(WordPair word) => calculate(word, 5);
  static ReviewResult hard(WordPair word) => calculate(word, 2);
}

class ReviewResult {
  final double easeFactor;
  final int interval;
  final int repetitions;
  final DateTime nextReviewDate;

  const ReviewResult({
    required this.easeFactor,
    required this.interval,
    required this.repetitions,
    required this.nextReviewDate,
  });
}
