import 'package:csv/csv.dart';
import 'package:wordblitz/data/db/database.dart';

/// Parses CSV files exported from Quizlet, Excel, or Google Sheets.
/// Expected columns: term, definition  (first two columns used).
class CsvImporter {
  static List<WordPairsCompanion> parse(String content, int setId) {
    final rows = const CsvToListConverter(
      eol: '\n',
      shouldParseNumbers: false,
    ).convert(content);

    final pairs = <WordPairsCompanion>[];
    for (final row in rows) {
      if (row.length < 2) continue;
      final term = row[0].toString().trim();
      final definition = row[1].toString().trim();
      if (term.isEmpty || definition.isEmpty) continue;
      pairs.add(WordPairsCompanion.insert(
        setId: setId,
        term: term,
        definition: definition,
      ));
    }
    return pairs;
  }
}
