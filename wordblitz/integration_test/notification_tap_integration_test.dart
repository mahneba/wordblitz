/// Integration test: notification tap navigates to the correct flashcard.
///
/// Runs on a connected device / emulator.  Launch with:
///   flutter test integration_test/notification_tap_integration_test.dart
///
/// The test mounts only HomeScreen in isolation (no Workmanager / TTS / widget
/// service), backed by an in-memory Drift database.  A notification tap is
/// simulated by calling NotificationService.handleTapPayload(), which fires the
/// same broadcast stream that HomeScreen subscribes to in production.

import 'package:drift/drift.dart' hide isNull;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:provider/provider.dart';
import 'package:wordblitz/data/db/database.dart';
import 'package:wordblitz/services/notification_service.dart';
import 'package:wordblitz/ui/home/home_screen.dart';

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

/// Builds a minimal widget tree that satisfies HomeScreen's dependencies.
Widget _buildApp(AppDatabase db) {
  return Provider<AppDatabase>.value(
    value: db,
    child: const MaterialApp(home: HomeScreen()),
  );
}

/// Seeds the database with one set and the given [terms].
/// Returns the inserted [WordPair] list in the same order.
Future<List<WordPair>> _seedWords(
    AppDatabase db, List<String> terms) async {
  final setId = await db.insertSet(
    VocabSetsCompanion.insert(name: 'Integration Test Set'),
  );

  final companions = terms.indexed.map(((int, String) t) {
    final (i, term) = t;
    return WordPairsCompanion.insert(
      setId: setId,
      term: term,
      definition: 'definition of $term',
      // Spread review dates so SM-2 ordering is deterministic.
      nextReviewDate: Value(DateTime(2020, 1, i + 1)),
    );
  }).toList();

  await db.insertWords(companions);
  return db.getStudyWords();
}

// ---------------------------------------------------------------------------
// Tests
// ---------------------------------------------------------------------------

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  late AppDatabase db;

  setUp(() async {
    db = AppDatabase.forTesting();
  });

  tearDown(() async {
    // Drain any unconsumed notification state between tests.
    NotificationService.consumePendingWordAndSetId();
    await db.close();
  });

  group('Notification tap — warm start', () {
    testWidgets(
        'tapping a notification for a word not on screen navigates to it',
        (tester) async {
      final words = await _seedWords(db, ['Lernen', 'Schlafen', 'Essen']);

      await tester.pumpWidget(_buildApp(db));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // SM-2 order: word 0 (earliest nextReviewDate) is shown first.
      expect(find.text('Lernen'), findsOneWidget,
          reason: 'first word should be visible after load');

      // Simulate tapping a notification for the LAST word.
      final targetWord = words.last; // 'Essen'
      NotificationService.handleTapPayload(targetWord.id.toString());
      await tester.pumpAndSettle();

      expect(find.text('Essen'), findsOneWidget,
          reason: 'HomeScreen should jump to the notified word');
    });

    testWidgets(
        'tapping a notification for the currently shown word does not crash',
        (tester) async {
      final words = await _seedWords(db, ['Trinken', 'Laufen']);

      await tester.pumpWidget(_buildApp(db));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      final shownWord = words.first; // 'Trinken'
      expect(find.text('Trinken'), findsOneWidget);

      // Tap for the word that's already on screen — should be a no-op.
      NotificationService.handleTapPayload(shownWord.id.toString());
      await tester.pumpAndSettle();

      expect(find.text('Trinken'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets(
        'tapping a notification for the second word in the deck jumps to it',
        (tester) async {
      final words = await _seedWords(db, ['Wort_A', 'Wort_B']);

      await tester.pumpWidget(_buildApp(db));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.text('Wort_A'), findsOneWidget);

      final secondWord = words[1]; // 'Wort_B'
      NotificationService.handleTapPayload(secondWord.id.toString());
      await tester.pumpAndSettle();

      expect(find.text('Wort_B'), findsOneWidget);
    });

    testWidgets('invalid payload is ignored and deck stays unchanged',
        (tester) async {
      await _seedWords(db, ['Hund', 'Katze']);

      await tester.pumpWidget(_buildApp(db));
      await tester.pumpAndSettle(const Duration(seconds: 3));

      expect(find.text('Hund'), findsOneWidget);

      NotificationService.handleTapPayload('not_a_number');
      await tester.pumpAndSettle();

      // Should still show the first word — nothing changed.
      expect(find.text('Hund'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  });
}
