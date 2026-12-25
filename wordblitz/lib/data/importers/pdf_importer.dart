import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'package:wordblitz/data/db/database.dart';
import 'package:wordblitz/data/importers/txt_importer.dart';

/// Best-effort PDF importer.
/// Extracts all text from the PDF and then tries to parse it
/// as a tab-separated vocabulary list (same as TxtImporter).
/// Works best with Quizlet list-format PDFs.
class PdfImporter {
  static Future<List<WordPairsCompanion>> parse(
      File pdfFile, int setId) async {
    final bytes = await pdfFile.readAsBytes();
    final document = PdfDocument(inputBytes: bytes);

    final String text;
    try {
      final extractor = PdfTextExtractor(document);
      text = extractor.extractText();
    } finally {
      document.dispose();
    }

    if (text.isEmpty) {
      throw Exception(
          'Could not extract text from PDF. The file may be image-based.');
    }

    // Try tab-separated first
    final tabPairs = TxtImporter.parse(text, setId);
    if (tabPairs.isNotEmpty) return tabPairs;

    // Fallback: try to split lines by 2+ spaces or large gap (heuristic)
    final lines = text.split('\n');
    final pairs = <WordPairsCompanion>[];
    for (final line in lines) {
      final parts = line.split(RegExp(r'\s{2,}'));
      if (parts.length >= 2) {
        final term = parts[0].trim();
        final definition = parts[1].trim();
        if (term.isNotEmpty && definition.isNotEmpty) {
          pairs.add(WordPairsCompanion.insert(
            setId: setId,
            term: term,
            definition: definition,
          ));
        }
      }
    }
    return pairs;
  }
}
