/// Tests for the notification-tap handling logic in NotificationService.
///
/// Covers:
///  • warm-start: valid payload → _pendingWordId/_pendingSetId set + wordTapStream emits
///  • cold-start helper: consumePendingWordAndSetId one-shot consumption
///  • edge cases: null payload, non-integer payload, JSON payload

import 'package:flutter_test/flutter_test.dart';
import 'package:wordblitz/services/notification_service.dart';

void main() {
  // Drain any leftover pending id before each test to keep them independent.
  setUp(() => NotificationService.consumePendingWordAndSetId());

  group('handleTapPayload', () {
    test('valid integer payload sets pendingWordId', () {
      NotificationService.handleTapPayload('42');
      expect(NotificationService.consumePendingWordAndSetId(), (42, null));
    });

    test('valid JSON payload sets pendingWordId and pendingSetId', () {
      NotificationService.handleTapPayload('{"word":10,"set":3}');
      expect(NotificationService.consumePendingWordAndSetId(), (10, 3));
    });

    test('valid integer payload emits the word id on wordTapStream', () async {
      expectLater(NotificationService.wordTapStream, emits((99, null)));
      NotificationService.handleTapPayload('99');
    });

    test('null payload does not set pendingWordId', () {
      NotificationService.handleTapPayload(null);
      expect(NotificationService.consumePendingWordAndSetId(), (null, null));
    });

    test('non-integer payload does not set pendingWordId', () {
      NotificationService.handleTapPayload('not_a_number');
      expect(NotificationService.consumePendingWordAndSetId(), (null, null));
    });

    test('non-integer payload does not emit on wordTapStream', () async {
      // Collect any emissions for 50 ms; expect none.
      final emitted = <(int, int?)>[];
      final sub = NotificationService.wordTapStream.listen(emitted.add);
      NotificationService.handleTapPayload('bad');
      await Future<void>.delayed(const Duration(milliseconds: 50));
      await sub.cancel();
      expect(emitted, isEmpty);
    });

    test('empty-string payload does not set pendingWordId', () {
      NotificationService.handleTapPayload('');
      expect(NotificationService.consumePendingWordAndSetId(), (null, null));
    });
  });

  group('consumePendingWordAndSetId', () {
    test('returns (null, null) when nothing is pending', () {
      expect(NotificationService.consumePendingWordAndSetId(), (null, null));
    });

    test('returns the pending id on first call then (null, null) on second call', () {
      NotificationService.handleTapPayload('7');
      expect(NotificationService.consumePendingWordAndSetId(), (7, null));
      expect(NotificationService.consumePendingWordAndSetId(), (null, null));
    });

    test('second tap overwrites a not-yet-consumed pending id', () {
      NotificationService.handleTapPayload('1');
      NotificationService.handleTapPayload('2');
      expect(NotificationService.consumePendingWordAndSetId(), (2, null));
    });
  });
}
