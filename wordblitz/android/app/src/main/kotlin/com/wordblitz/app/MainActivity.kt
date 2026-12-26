package com.wordblitz.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.annotation.NonNull
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private val ALARM_CHANNEL = "com.wordblitz.app/alarm"
    private var alarmChannel: MethodChannel? = null
    private var pendingTap: Map<String, Int>? = null

    override fun configureFlutterEngine(@NonNull flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        extractAlarmTap(intent)?.let { pendingTap = it }

        val channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, ALARM_CHANNEL)
        alarmChannel = channel
        channel.setMethodCallHandler { call, result ->
                when (call.method) {
                    "isSamsungDevice" -> {
                        val manufacturer = Build.MANUFACTURER
                        result.success(
                            manufacturer.equals("samsung", ignoreCase = true)
                        )
                    }
                    "scheduleRepeating" -> {
                        val intervalMinutes =
                            call.argument<Int>("intervalMinutes") ?: 15
                        val ok = scheduleFirstAlarm(intervalMinutes)
                        if (ok) {
                            result.success(null)
                        } else {
                            result.error(
                                "EXACT_ALARM_DENIED",
                                "SCHEDULE_EXACT_ALARM permission not granted",
                                null
                            )
                        }
                    }
                    "cancel" -> {
                        cancelAlarms()
                        result.success(null)
                    }
                    "consumeInitialAlarmTap" -> {
                        result.success(pendingTap)
                        pendingTap = null
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        extractAlarmTap(intent)?.let { tap ->
            if (alarmChannel != null) {
                alarmChannel?.invokeMethod("onAlarmNotificationTap", tap)
            } else {
                pendingTap = tap
            }
        }
    }

    private fun extractAlarmTap(intent: Intent?): Map<String, Int>? {
        if (intent == null) return null
        val wordId = intent.getIntExtra("word_id", -1)
        if (wordId < 0) return null
        val setId = intent.getIntExtra("set_id", -1)
        return mapOf("word" to wordId, "set" to setId)
    }

    /**
     * Schedule the first exact alarm. Returns false if scheduling was
     * blocked (Android 12+ without SCHEDULE_EXACT_ALARM permission) so
     * the Dart side can fall back to WorkManager.
     */
    private fun scheduleFirstAlarm(intervalMinutes: Int): Boolean {
        val alarmManager =
            getSystemService(Context.ALARM_SERVICE) as AlarmManager

        // Android 12+: exact alarms require user-granted permission
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            if (!alarmManager.canScheduleExactAlarms()) {
                return false
            }
        }

        val intent = Intent(this, AlarmReceiver::class.java)

        val pendingIntent = PendingIntent.getBroadcast(
            this, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )

        val triggerAtMillis =
            System.currentTimeMillis() + (intervalMinutes * 60 * 1000L)

        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            alarmManager.setExactAndAllowWhileIdle(
                AlarmManager.RTC_WAKEUP,
                triggerAtMillis,
                pendingIntent
            )
        } else {
            alarmManager.setExact(
                AlarmManager.RTC_WAKEUP,
                triggerAtMillis,
                pendingIntent
            )
        }
        return true
    }

    private fun cancelAlarms() {
        val alarmManager =
            getSystemService(Context.ALARM_SERVICE) as AlarmManager
        val intent = Intent(this, AlarmReceiver::class.java)
        val pendingIntent = PendingIntent.getBroadcast(
            this, 0, intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        )
        alarmManager.cancel(pendingIntent)
    }
}
