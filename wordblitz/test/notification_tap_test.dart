/// Tests for the notification-tap handling logic in NotificationService.
///
/// Covers:
///  • warm-start: valid payload → _pendingWordId set + wordTapStream emits
///  • cold-start helper: consumePendingWordId one-shot consumption
///  • edge cases: null payload, non-integer payload

import 'package:flutter_test/flutter_test.dart';
import 'package:wordblitz/services/notification_service.dart';

void main() {
  // Drain any leftover pending id before each test to keep them independent.
  setUp(() => NotificationService.consumePendingWordId());

  group('handleTapPayload', () {
    test('valid integer payload sets pendingWordId', () {
      NotificationService.handleTapPayload('42');
      expect(NotificationService.consumePendingWordId(), 42);
    });

    test('valid integer payload emits the word id on wordTapStream', () async {
      expectLater(NotificationService.wordTapStream, emits(99));
      NotificationService.handleTapPayload('99');
    });

    test('null payload does not set pendingWordId', () {
      NotificationService.handleTapPayload(null);
      expect(NotificationService.consumePendingWordId(), isNull);
    });

    test('non-integer payload does not set pendingWordId', () {
      NotificationService.handleTapPayload('not_a_number');
      expect(NotificationService.consumePendingWordId(), isNull);
    });

    test('non-integer payload does not emit on wordTapStream', () async {
      // Collect any emissions for 50 ms; expect none.
      final emitted = <int>[];
      final sub = NotificationService.wordTapStream.listen(emitted.add);
      NotificationService.handleTapPayload('bad');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();
      expect(emitted, isEmpty);
    });

    test('empty-string payload does not set pendingWordId', () {
      NotificationService.handleTapPayload('');
      expect(NotificationService.consumePendingWordId(), isNull);
    });
  });

  group('consumePendingWordId', () {
    test('returns null when nothing is pending', () {
      expect(NotificationService.consumePendingWordId(), isNull);
    });

    test('returns the pending id on first call then null on second call', () {
      NotificationService.handleTapPayload('7');
      expect(NotificationService.consumePendingWordId(), 7);
      expect(NotificationService.consumePendingWordId(), isNull);
    });

    test('second tap overwrites a not-yet-consumed pending id', () {
      NotificationService.handleTapPayload('1');
      NotificationService.handleTapPayload('2');
      expect(NotificationService.consumePendingWordId(), 2);
    });
  });
}
