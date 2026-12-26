import 'dart:async';
import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wordblitz/data/db/database.dart';
import 'package:wordblitz/services/notification_service.dart';

/// Schedules exact alarms via Android's AlarmManager as a fallback for
/// Samsung / Doze-restricted devices where WorkManager periodic tasks
/// are aggressively deferred.
///
/// Architecture:
/// 1. scheduleRepeating() pre-caches a batch of 20 random words in
///    SharedPreferences, then schedules ONE exact alarm via native.
/// 2. When the alarm fires, AlarmReceiver reads the next cached word,
///    shows the notification, increments the batch index, and schedules
///    the next exact alarm.
/// 3. This chains exact alarms (setExactAndAllowWhileIdle) which Samsung
///    respects, unlike setRepeating or WorkManager periodic tasks.
/// 4. When the batch is exhausted, notifications stop until the user
///    opens the app (which calls rescheduleAfterReboot).
class AlarmService {
  static const _channel = MethodChannel('com.wordblitz.app/alarm');
  static const _batchKey = 'flutter.cached_alarm_batch';
  static const _indexKey = 'flutter.cached_alarm_index';
  static const _batchSize = 20;

  static bool? _isSamsung;

  /// Whether the device is manufactured by Samsung (One UI).
  static Future<bool> get isSamsungDevice async {
    if (_isSamsung != null) return _isSamsung!;
    try {
      final result = await _channel.invokeMethod<bool>('isSamsungDevice');
      _isSamsung = result ?? false;
    } catch (_) {
      _isSamsung = false;
    }
    return _isSamsung!;
  }

  /// Call once at app startup. Registers the method channel handler for
  /// alarm notification taps and checks for a cold-start tap intent.
  static Future<void> init() async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onAlarmNotificationTap') {
        _forwardTap(call.arguments);
      }
    });
    try {
      final initial = await _channel.invokeMethod<dynamic>('consumeInitialAlarmTap');
      if (initial != null) {
        _forwardTap(initial);
      }
    } catch (_) {}
  }

  static void _forwardTap(dynamic args) {
    if (args is Map) {
      final wordId = args['word'] as int?;
      final setId = args['set'] as int?;
      if (wordId != null && wordId >= 0) {
        final payload = (setId != null && setId >= 0)
            ? '{"word":$wordId,"set":$setId}'
            : '{"word":$wordId}';
        NotificationService.handleTapPayload(payload);
      }
    }
  }

  /// Reschedule alarms after a reboot. Reads saved interval from prefs.
  static Future<void> rescheduleAfterReboot() async {
    if (!await isSamsungDevice) return;
    final prefs = await SharedPreferences.getInstance();
    final enabled = prefs.getBool('notif_enabled') ?? true;
    if (!enabled) return;
    final intervalMinutes = prefs.getInt('notif_interval') ?? 15;
    await scheduleRepeating(intervalMinutes);
  }

  /// Pre-cache a fresh batch of words and schedule the first exact alarm.
  /// Returns true if scheduled, false if exact alarms are unavailable.
  static Future<bool> scheduleRepeating(int intervalMinutes) async {
    try {
      await _cacheNextWordBatch();
      await _channel.invokeMethod('scheduleRepeating', {
        'intervalMinutes': intervalMinutes,
      });
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Cancel all pending exact alarms.
  static Future<void> cancel() async {
    try {
      await _channel.invokeMethod('cancel');
    } catch (_) {}
  }

  // ── Word batch caching ─────────────────────────────────────────────

  /// Pick [_batchSize] random words from the database and cache them as a
  /// JSON list in SharedPreferences. Resets the batch index to 0.
  static Future<void> _cacheNextWordBatch() async {
    final db = AppDatabase();
    try {
      final prefs = await SharedPreferences.getInstance();
      final words = await db.getRandomWordBatch(limit: _batchSize);

      if (words.isEmpty) return;

      final batch = words.map((w) => {
        'term': w.term,
        'definition': w.definition,
        'wordId': w.id,
        'setId': w.setId,
      }).toList();

      await prefs.setString(_batchKey, jsonEncode(batch));
      await prefs.setInt(_indexKey, 0);
    } finally {
      await db.close();
    }
  }
}
