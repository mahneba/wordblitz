/// Tests for the quiet-hours gate in the background notification task.
/// The logic lives in main.dart's callbackDispatcher; we extract and test it
/// here as a pure function so it can run without Workmanager.

import 'package:flutter_test/flutter_test.dart';

/// Mirrors the quiet-hours check from callbackDispatcher exactly.
/// Returns true when the task should SEND the notification (inside active window).
bool shouldSendNotification({
  required int nowH,
  required int nowM,
  required int startH,
  required int startM,
  required int endH,
  required int endM,
}) {
  final startMinutes = startH * 60 + startM;
  final endMinutes = endH * 60 + endM;
  final nowMinutes = nowH * 60 + nowM;

  // Skip when outside the active window
  if (nowMinutes < startMinutes || nowMinutes >= endMinutes) return false;
  return true;
}

void main() {
  // Default active window: 08:00 – 22:00
  const sh = 8, sm = 0, eh = 22, em = 0;

  group('Quiet-hours gate', () {
    test('sends notification during active hours (10:00)', () {
      expect(shouldSendNotification(nowH: 10, nowM: 0, startH: sh, startM: sm, endH: eh, endM: em), isTrue);
    });

    test('sends notification at exact start time (08:00)', () {
      expect(shouldSendNotification(nowH: 8, nowM: 0, startH: sh, startM: sm, endH: eh, endM: em), isTrue);
    });

    test('suppresses notification just before start (07:59)', () {
      expect(shouldSendNotification(nowH: 7, nowM: 59, startH: sh, startM: sm, endH: eh, endM: em), isFalse);
    });

    test('suppresses notification at midnight (00:00)', () {
      expect(shouldSendNotification(nowH: 0, nowM: 0, startH: sh, startM: sm, endH: eh, endM: em), isFalse);
    });

    test('suppresses notification at exact end time (22:00)', () {
      // End time is exclusive — 22:00 is already outside the window
      expect(shouldSendNotification(nowH: 22, nowM: 0, startH: sh, startM: sm, endH: eh, endM: em), isFalse);
    });

    test('suppresses notification after end time (23:00)', () {
      expect(shouldSendNotification(nowH: 23, nowM: 0, startH: sh, startM: sm, endH: eh, endM: em), isFalse);
    });

    test('sends notification one minute before end (21:59)', () {
      expect(shouldSendNotification(nowH: 21, nowM: 59, startH: sh, startM: sm, endH: eh, endM: em), isTrue);
    });

    test('custom window: narrow 12:00–13:00, 11:30 is suppressed', () {
      expect(shouldSendNotification(nowH: 11, nowM: 30, startH: 12, startM: 0, endH: 13, endM: 0), isFalse);
    });

    test('custom window: narrow 12:00–13:00, 12:30 is allowed', () {
      expect(shouldSendNotification(nowH: 12, nowM: 30, startH: 12, startM: 0, endH: 13, endM: 0), isTrue);
    });
  });
}
