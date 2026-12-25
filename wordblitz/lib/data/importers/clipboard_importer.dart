import 'package:wordblitz/data/db/database.dart';
import 'package:wordblitz/data/importers/txt_importer.dart';
import 'package:wordblitz/data/importers/csv_importer.dart';

/// Parses pasted clipboard text.
/// Auto-detects separator (tab first, then comma).
class ClipboardImporter {
  static List<WordPairsCompanion> parse(String text, int setId) {
    // If text has tabs — use TxtImporter
    if (text.contains('\t')) {
      return TxtImporter.parse(text, setId);
    }
    // Otherwise assume CSV
    return CsvImporter.parse(text, setId);
  }
}
