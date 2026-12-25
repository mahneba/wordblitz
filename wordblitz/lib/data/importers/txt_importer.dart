import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:wordblitz/data/db/database.dart';

/// Parses Quizlet-style tab-separated files.
///
/// Format produced by Quizlet export:
///   Each entry: term-side \t definition-side \n
///   Multi-line examples are folded into the term-side.
///
/// The Adverbien.txt uses `;` as a sub-separator and `\t` between term/def.
/// This parser also handles plain `term\ttranslation` lines.
class TxtImporter {
  /// Parses [content] and returns a list of [WordPairsCompanion].
  static List<WordPairsCompanion> parse(String content, int setId) {
    final pairs = <WordPairsCompanion>[];
    final lines = const LineSplitter().convert(content);

    // Collect blocks: each block ends when we hit a line containing \t
    String? currentTerm;
    List<String> termExamples = [];

    for (final line in lines) {
      final tabIdx = line.indexOf('\t');
      if (tabIdx == -1) {
        // No tab — accumulate as context/example for current entry
        final trimmed = line.trim();
        if (trimmed.isEmpty) continue;
        if (currentTerm == null) {
          // First line without tab = the main term (strip trailing ;)
          currentTerm = _cleanTerm(trimmed);
        } else {
          termExamples.add(trimmed);
        }
      } else {
        // Line with tab — split into (term-or-context, definition)
        final leftPart = line.substring(0, tabIdx).trim();
        final definition = line.substring(tabIdx + 1).trim();

        if (definition.isEmpty) continue;

        // Determine the actual term: prefer the accumulated currentTerm
        String term;
        String? termCtx;

        if (currentTerm != null) {
          term = currentTerm;
          // leftPart may itself be an example sentence — add to examples
          if (leftPart.isNotEmpty &&
              leftPart != term &&
              !leftPart.endsWith(';')) {
            termExamples.add(leftPart);
          }
          termCtx = termExamples.isNotEmpty ? termExamples.join('\n') : null;
        } else {
          // Simple one-line: leftPart is the term
          term = _cleanTerm(leftPart);
          termCtx = null;
        }

        if (term.isNotEmpty) {
          pairs.add(WordPairsCompanion.insert(
            setId: setId,
            term: term,
            definition: _cleanDefinition(definition),
            termContext: Value(termCtx),
            definitionContext: const Value(null),
          ));
        }

        // Reset for next entry
        currentTerm = null;
        termExamples = [];
      }
    }

    return pairs;
  }

  static String _cleanTerm(String s) {
    // Strip trailing semicolons and whitespace
    return s.replaceAll(RegExp(r';+\s*$'), '').trim();
  }

  static String _cleanDefinition(String s) {
    // Keep as-is but trim
    return s.trim();
  }
}
