package com.wordblitz.app

import android.app.AlarmManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.SharedPreferences
import android.os.Build
import androidx.core.app.NotificationCompat
import org.json.JSONArray

/**
 * Fires on exact alarm from AlarmManager. Reads the next word from a
 * pre-cached batch in SharedPreferences (written by the Dart side via
 * AlarmService._cacheNextWordBatch()). Shows the notification, advances
 * the batch index, and schedules the next exact alarm via
 * setExactAndAllowWhileIdle — chaining exact alarms that survive Doze
 * on Samsung / One UI devices.
 */
class AlarmReceiver : BroadcastReceiver() {

    companion object {
        const val CHANNEL_ID = "wordblitz_alarm"
        const val CHANNEL_NAME = "Vocabulary Alarms"
        const val NOTIF_ID = 1001
        const val PREFS_NAME = "FlutterSharedPreferences"
        const val KEY_BATCH = "flutter.cached_alarm_batch"
        const val KEY_INDEX = "flutter.cached_alarm_index"
        const val KEY_INTERVAL = "flutter.notif_interval"
        const val KEY_ENABLED = "flutter.notif_enabled"
        const val KEY_START_H = "flutter.notif_start_h"
        const val KEY_START_M = "flutter.notif_start_m"
        const val KEY_END_H = "flutter.notif_end_h"
        const val KEY_END_M = "flutter.notif_end_m"

        /** Check if notifications should fire now (enabled + within quiet hours). */
        private fun shouldFire(context: Context): Boolean {
            val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val enabled = prefs.getBoolean(KEY_ENABLED, true)
            if (!enabled) return false

            val calendar = java.util.Calendar.getInstance()
            val nowMinutes = calendar.get(java.util.Calendar.HOUR_OF_DAY) * 60 +
                    calendar.get(java.util.Calendar.MINUTE)

            val startH = prefs.getInt(KEY_START_H, 7)
            val startM = prefs.getInt(KEY_START_M, 0)
            val endH = prefs.getInt(KEY_END_H, 23)
            val endM = prefs.getInt(KEY_END_M, 45)

            val startMinutes = startH * 60 + startM
            val endMinutes = if (endH == 0 && endM == 0) 24 * 60 else endH * 60 + endM

            return nowMinutes >= startMinutes && nowMinutes < endMinutes
        }

        /**
         * Reads the next word from the cached batch, shows it as a
         * notification, and advances the index. Returns true if a word
         * was shown, false if the batch is exhausted.
         */
        fun showNextFromBatch(context: Context): Boolean {
            val prefs: SharedPreferences =
                context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

            val batchJson = prefs.getString(KEY_BATCH, null) ?: return false
            val index = prefs.getInt(KEY_INDEX, 0)

            val batch: JSONArray
            try {
                batch = JSONArray(batchJson)
            } catch (_: Exception) {
                return false
            }

            if (index >= batch.length()) return false

            val entry = batch.getJSONObject(index)
            val term = entry.optString("term", null)
            val definition = entry.optString("definition", null)
            val wordId = entry.optInt("wordId", -1)
            val setId = entry.optInt("setId", -1)

            if (term.isNullOrEmpty() || definition.isNullOrEmpty()) return false

            showNotification(context, term, definition, wordId, setId)

            // Advance index for next alarm
            prefs.edit().putInt(KEY_INDEX, index + 1).apply()

            return true
        }

        /** Display the word notification via Android NotificationManager. */
        private fun showNotification(
            context: Context,
            term: String,
            definition: String,
            wordId: Int,
            setId: Int
        ) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE)
                    as NotificationManager

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    CHANNEL_NAME,
                    NotificationManager.IMPORTANCE_HIGH
                )
                manager.createNotificationChannel(channel)
            }

            val tapIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or
                        Intent.FLAG_ACTIVITY_CLEAR_TOP
                putExtra("word_id", wordId)
                putExtra("set_id", setId)
            }
            val tapPending = PendingIntent.getActivity(
                context,
                0,
                tapIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val notification = NotificationCompat.Builder(context, CHANNEL_ID)
                .setSmallIcon(android.R.drawable.ic_dialog_info)
                .setContentTitle(term)
                .setContentText(definition)
                .setStyle(NotificationCompat.BigTextStyle().bigText(definition))
                .setContentIntent(tapPending)
                .setAutoCancel(true)
                .setPriority(NotificationCompat.PRIORITY_HIGH)
                .build()

            manager.notify(NOTIF_ID, notification)
        }

        /**
         * Schedule the next exact alarm. Called after showing this
         * alarm's notification so the chain continues. Stops chaining
         * when the batch is exhausted (showNextFromBatch returned false).
         */
        fun scheduleNext(context: Context) {
            val prefs: SharedPreferences =
                context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
            val intervalMinutes = prefs.getInt(KEY_INTERVAL, 15)

            val alarmManager =
                context.getSystemService(Context.ALARM_SERVICE) as AlarmManager

            val intent = Intent(context, AlarmReceiver::class.java)
            val pendingIntent = PendingIntent.getBroadcast(
                context,
                0,
                intent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val triggerAtMillis =
                System.currentTimeMillis() + (intervalMinutes * 60 * 1000L)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
                if (alarmManager.canScheduleExactAlarms()) {
                    alarmManager.setExactAndAllowWhileIdle(
                        AlarmManager.RTC_WAKEUP,
                        triggerAtMillis,
                        pendingIntent
                    )
                }
            } else if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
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
        }
    }

    override fun onReceive(context: Context, intent: Intent) {
        val prefs = context.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)
        val enabled = prefs.getBoolean(KEY_ENABLED, true)
        if (!enabled) return

        if (intent.action == Intent.ACTION_BOOT_COMPLETED) {
            scheduleNext(context)
            return
        }

        if (!shouldFire(context)) {
            // Outside quiet hours — still schedule next alarm so the chain doesn't die.
            scheduleNext(context)
            return
        }
        val shown = showNextFromBatch(context)
        if (shown) {
            scheduleNext(context)
        }
    }
}
