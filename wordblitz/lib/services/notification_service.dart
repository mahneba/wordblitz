import 'dart:async';
import 'dart:convert';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:wordblitz/data/db/database.dart';
import 'package:wordblitz/services/alarm_service.dart';
import 'package:workmanager/workmanager.dart';

class NotificationService {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static const _channelId = 'wordblitz_words';
  static const _channelName = 'Vocabulary Words';
  static const _notifId = 1;

  // Word ID tapped from a notification. Consumed once by HomeScreen.
  static int? _pendingWordId;
  static int? _pendingSetId;
  static (int?, int?) consumePendingWordAndSetId() {
    final wordId = _pendingWordId;
    final setId = _pendingSetId;
    _pendingWordId = null;
    _pendingSetId = null;
    return (wordId, setId);
  }

  /// Stream that emits a word ID whenever the user taps a notification while
  /// the app is already running. HomeScreen subscribes to this so it reacts
  /// immediately, bypassing the lifecycle-ordering race condition on Android.
  static final _tapController = StreamController<(int, int?)>.broadcast();
  static Stream<(int, int?)> get wordTapStream => _tapController.stream;

  static void _onNotificationTapped(NotificationResponse response) {
    handleTapPayload(response.payload);
  }

  /// Processes a raw notification payload string.
  static void handleTapPayload(String? payload) {
    if (payload != null) {
      try {
        final map = _parsePayload(payload);
        final wordId = map['word'] as int?;
        final setId = map['set'] as int?;
        if (wordId != null) {
          _pendingWordId = wordId;
          _pendingSetId = setId;
          _tapController.add((wordId, setId));
        }
      } catch (_) {
        // fallback: old payload (just wordId as string)
        final id = int.tryParse(payload);
        if (id != null) {
          _pendingWordId = id;
          _pendingSetId = null;
          _tapController.add((id, null));
        }
      }
    }
  }

  static Map<String, dynamic> _parsePayload(String payload) {
    // Try to parse as JSON, fallback to legacy format
    if (payload.startsWith('{')) {
      return Map<String, dynamic>.from(
        (jsonDecode(payload) as Map),
      );
    } else {
      return {'word': int.parse(payload)};
    }
  }

  /// Full init for the foreground app — registers tap callback, checks
  /// launch-from-notification, and requests POST_NOTIFICATIONS permission.
  static Future<void> init() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTapped,
    );
    // Cold-start: app was killed when user tapped the notification.
    final launchDetails = await _plugin.getNotificationAppLaunchDetails();
    if (launchDetails?.didNotificationLaunchApp == true) {
      final payload = launchDetails?.notificationResponse?.payload;
      // Reuse handleTapPayload so JSON payloads (and legacy int payloads) are
      // both parsed correctly into _pendingWordId / _pendingSetId.
      if (payload != null) handleTapPayload(payload);
    }
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  /// Lightweight init for background Workmanager isolates — no tap callback
  /// (no Activity present, navigation is impossible from a background isolate).
  static Future<void> initBackground() async {
    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    await _plugin.initialize(settings);
  }

  static Future<void> showWordNotification(WordPair word) async {
    final details = NotificationDetails(
      android: AndroidNotificationDetails(
        _channelId,
        _channelName,
        importance: Importance.high,
        priority: Priority.high,
        styleInformation: BigTextStyleInformation(word.definition),
        ongoing: false,
        autoCancel: true,
      ),
    );
    // Payload carries both word and set ID as JSON.
    final payload = '{"word":${word.id},"set":${word.setId}}';
    await _plugin.show(
      _notifId,
      word.term,
      word.definition,
      details,
      payload: payload,
    );
  }

  /// Schedule periodic background task via WorkManager.
  ///
  /// Set [keepExisting] to `true` when called at app startup so that an
  /// already-running task is not cancelled and its timer not reset.
  static Future<void> schedulePeriodicTask({
    int intervalMinutes = 15,
    bool keepExisting = false,
  }) async {
    // Samsung / Doze workaround: prefer exact alarms, fall back to WorkManager if denied
    if (await AlarmService.isSamsungDevice) {
      final scheduled = await scheduleAlarmFallback(intervalMinutes);
      if (scheduled) return;
    }

    if (!keepExisting) {
      await Workmanager().cancelByUniqueName('word_task');
    }
    await Workmanager().registerPeriodicTask(
      'word_task',
      'send_word_notification',
      frequency: Duration(minutes: intervalMinutes),
      constraints: Constraints(networkType: NetworkType.notRequired),
      existingWorkPolicy: keepExisting
          ? ExistingPeriodicWorkPolicy.keep
          : ExistingPeriodicWorkPolicy.replace,
    );
  }

  /// Use AlarmManager exact alarms instead of WorkManager (Samsung fallback).
  static Future<bool> scheduleAlarmFallback(int intervalMinutes) async {
    return AlarmService.scheduleRepeating(intervalMinutes);
  }

  static Future<void> cancelAll() async {
    await Workmanager().cancelAll();
    await AlarmService.cancel();
    await _plugin.cancelAll();
  }
}
