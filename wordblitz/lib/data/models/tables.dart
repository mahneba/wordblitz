import 'package:drift/drift.dart';

/// Vocabulary set (e.g. "Adverbien", "Verben")
class VocabSets extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text().withLength(min: 1, max: 200)();
  TextColumn get sourceLanguage => text().withDefault(const Constant('de'))();
  TextColumn get targetLanguage => text().withDefault(const Constant('en'))();
  DateTimeColumn get importedAt => dateTime().withDefault(currentDateAndTime)();
}

/// A single word pair within a set
class WordPairs extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get setId => integer().references(VocabSets, #id, onDelete: KeyAction.cascade)();
  TextColumn get term => text()();        // German word / source
  TextColumn get definition => text()();  // English translation / target
  TextColumn get termContext => text().nullable()(); // example sentences (source side)
  TextColumn get definitionContext => text().nullable()(); // notes (target side)

  // SM-2 spaced repetition fields
  RealColumn get easeFactor => real().withDefault(const Constant(2.5))();
  IntColumn get interval => integer().withDefault(const Constant(1))();      // days
  IntColumn get repetitions => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextReviewDate => dateTime().withDefault(currentDateAndTime)();
  IntColumn get timesShown => integer().withDefault(const Constant(0))();
}
