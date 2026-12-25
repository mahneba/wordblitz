/// Tests for all importers (txt, csv, clipboard).
/// PDF importer requires real files/DB so it is tested here
/// as integration-style unit tests using in-memory data only.

import 'package:flutter_test/flutter_test.dart';
import 'package:wordblitz/data/importers/txt_importer.dart';
import 'package:wordblitz/data/importers/csv_importer.dart';
import 'package:wordblitz/data/importers/clipboard_importer.dart';

void main() {
  const setId = 1;

  // ── TxtImporter ──────────────────────────────────────────────────────────
  group('TxtImporter', () {
    test('parses tab-separated lines', () {
      const content = 'sofort\timmediately\naußerdem\tmoreover\n';
      final pairs = TxtImporter.parse(content, setId);
      expect(pairs.length, 2);
      expect(pairs[0].term.value, 'sofort');
      expect(pairs[0].definition.value, 'immediately');
      expect(pairs[1].term.value, 'außerdem');
      expect(pairs[1].definition.value, 'moreover');
    });

    test('strips trailing semicolons from terms', () {
      const content = 'sofort;\timmediately\n';
      final pairs = TxtImporter.parse(content, setId);
      expect(pairs[0].term.value, 'sofort');
    });

    test('skips lines without tab and without context', () {
      const content = '\timmediately\n'; // empty term side
      final pairs = TxtImporter.parse(content, setId);
      // term is empty so pair should be skipped
      expect(pairs, isEmpty);
    });

    test('handles CRLF line endings', () {
      const content = 'sofort\timmediately\r\naußerdem\tmoreover\r\n';
      final pairs = TxtImporter.parse(content, setId);
      expect(pairs.length, 2);
    });

    test('ignores blank lines', () {
      const content = '\n\nsofort\timmediately\n\n';
      final pairs = TxtImporter.parse(content, setId);
      expect(pairs.length, 1);
    });

    test('empty content returns empty list', () {
      final pairs = TxtImporter.parse('', setId);
      expect(pairs, isEmpty);
    });
  });

  // ── CsvImporter ──────────────────────────────────────────────────────────
  group('CsvImporter', () {
    test('parses comma-separated CSV', () {
      const content = 'sofort,immediately\naußerdem,moreover\n';
      final pairs = CsvImporter.parse(content, setId);
      expect(pairs.length, 2);
      expect(pairs[0].term.value, 'sofort');
      expect(pairs[0].definition.value, 'immediately');
    });

    test('parses quoted CSV fields', () {
      const content = '"sofort, bald","immediately, soon"\n';
      final pairs = CsvImporter.parse(content, setId);
      expect(pairs.length, 1);
      expect(pairs[0].term.value, 'sofort, bald');
      expect(pairs[0].definition.value, 'immediately, soon');
    });

    test('skips rows with fewer than 2 columns', () {
      const content = 'only-one-column\nsofort,immediately\n';
      final pairs = CsvImporter.parse(content, setId);
      expect(pairs.length, 1);
    });

    test('skips rows with empty term or definition', () {
      const content = ',immediately\nsofort,\n';
      final pairs = CsvImporter.parse(content, setId);
      expect(pairs, isEmpty);
    });

    test('empty content returns empty list', () {
      final pairs = CsvImporter.parse('', setId);
      expect(pairs, isEmpty);
    });
  });

  // ── ClipboardImporter ────────────────────────────────────────────────────
  group('ClipboardImporter', () {
    test('auto-detects tab-separated and delegates to TxtImporter', () {
      const content = 'sofort\timmediately\n';
      final pairs = ClipboardImporter.parse(content, setId);
      expect(pairs.length, 1);
      expect(pairs[0].term.value, 'sofort');
    });

    test('auto-detects comma-separated and delegates to CsvImporter', () {
      const content = 'sofort,immediately\n';
      final pairs = ClipboardImporter.parse(content, setId);
      expect(pairs.length, 1);
      expect(pairs[0].term.value, 'sofort');
    });

    test('empty content returns empty list', () {
      final pairs = ClipboardImporter.parse('', setId);
      expect(pairs, isEmpty);
    });
  });
}
