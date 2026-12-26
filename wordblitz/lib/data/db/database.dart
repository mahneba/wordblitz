import 'dart:io';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'package:wordblitz/data/models/tables.dart';

part 'database.g.dart';

@DriftDatabase(tables: [VocabSets, WordPairs])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  /// In-memory database for integration and unit tests.
  AppDatabase.forTesting() : super(NativeDatabase.memory());
  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
  );

  // ── Sets ──────────────────────────────────────────────────────────────────

  Future<List<VocabSet>> getAllSets() => select(vocabSets).get();

  Stream<List<VocabSet>> watchAllSets() => select(vocabSets).watch();

  Future<int> insertSet(VocabSetsCompanion set) =>
      into(vocabSets).insert(set);

  Future<void> deleteSet(int setId) =>
      (delete(vocabSets)..where((s) => s.id.equals(setId))).go();

  // ── Word pairs ────────────────────────────────────────────────────────────

  Future<List<WordPair>> getWordsForSet(int setId) =>
      (select(wordPairs)..where((w) => w.setId.equals(setId))).get();

  Future<WordPair?> getWordById(int id) =>
      (select(wordPairs)..where((w) => w.id.equals(id))).getSingleOrNull();

  Stream<List<WordPair>> watchWordsForSet(int setId) =>
      (select(wordPairs)..where((w) => w.setId.equals(setId))).watch();

  Future<int> countWordsForSet(int setId) async {
    final count = wordPairs.id.count();
    final query = selectOnly(wordPairs)
      ..addColumns([count])
      ..where(wordPairs.setId.equals(setId));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  Future<void> insertWords(List<WordPairsCompanion> words) async {
    await batch((b) => b.insertAll(wordPairs, words));
  }

  /// Returns the next word due for review across all sets (SM-2 order).
  Future<WordPair?> getNextWordForReview({int? setId}) async {
    final query = select(wordPairs)
      ..orderBy([
        (w) => OrderingTerm(expression: w.nextReviewDate),
      ])
      ..limit(1);
    if (setId != null) {
      query.where((w) => w.setId.equals(setId));
    }
    return query.getSingleOrNull();
  }

  /// Returns a random word from all sets (used for passive notifications).
  /// Uses DB-level ORDER BY random() to avoid loading all rows into memory.
  Future<WordPair?> getRandomWord() async {
    final query = select(wordPairs)
      ..orderBy([(w) => OrderingTerm.random()])
      ..limit(1);
    return query.getSingleOrNull();
  }

  /// Returns N random words for the study session.
  Future<List<WordPair>> getStudyWords({int? setId, int limit = 20}) async {
    final query = select(wordPairs)
      ..orderBy([(w) => OrderingTerm(expression: w.nextReviewDate)])
      ..limit(limit);
    if (setId != null) {
      query.where((w) => w.setId.equals(setId));
    }
    return query.get();
  }

  /// Returns N random words (unordered). Used for alarm batch caching
  /// where variety matters more than review order.
  Future<List<WordPair>> getRandomWordBatch({int? setId, int limit = 20}) async {
    final query = select(wordPairs)
      ..orderBy([(w) => OrderingTerm.random()])
      ..limit(limit);
    if (setId != null) {
      query.where((w) => w.setId.equals(setId));
    }
    return query.get();
  }

  /// Advance nextReviewDate by [by] without touching any SM-2 fields.
  /// Used by the background notification task to avoid showing the same word
  /// on every run before the user has had a chance to study it.
  Future<void> nudgeNextReview(int wordId, Duration by) async {
    final word = await (select(wordPairs)
          ..where((w) => w.id.equals(wordId)))
        .getSingleOrNull();
    if (word == null) return;
    final newDate = word.nextReviewDate.add(by);
    await customUpdate(
      'UPDATE word_pairs SET next_review_date = ?1 WHERE id = ?2',
      variables: [Variable.withDateTime(newDate), Variable.withInt(wordId)],
      updates: {wordPairs},
    );
  }

  /// Update SM-2 fields after a review.
  Future<void> updateReview(int wordId,
      {required double easeFactor,
      required int interval,
      required int repetitions,
      required DateTime nextReview}) async {
    await customUpdate(
      'UPDATE word_pairs SET ease_factor = ?1, "interval" = ?2, '
      'repetitions = ?3, next_review_date = ?4, '
      'times_shown = times_shown + 1 WHERE id = ?5',
      variables: [
        Variable.withReal(easeFactor),
        Variable.withInt(interval),
        Variable.withInt(repetitions),
        Variable.withDateTime(nextReview),
        Variable.withInt(wordId),
      ],
      updates: {wordPairs},
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File(p.join(dir.path, 'wordblitz.db'));
    return NativeDatabase.createInBackground(file);
  });
}
