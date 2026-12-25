package com.wordblitz.app

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Context.MODE_PRIVATE
import android.content.Intent
import android.widget.RemoteViews

class WordWidgetProvider : AppWidgetProvider() {

    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray
    ) {
        for (widgetId in appWidgetIds) {
            updateWidget(context, appWidgetManager, widgetId)
        }
    }

    companion object {
        // home_widget 0.9.0 always stores data under this fixed name on Android.
        // setAppGroupId() is a no-op on Android (iOS-only); data is never stored
        // under the group-id string.
        private const val PREFS_NAME = "HomeWidgetPreferences"

        fun updateWidget(
            context: Context,
            appWidgetManager: AppWidgetManager,
            widgetId: Int
        ) {
            // Read directly from SharedPreferences — avoids any version-specific
            // dependency on the home_widget plugin's internal API.
            val prefs = context.getSharedPreferences(PREFS_NAME, MODE_PRIVATE)
            val term = prefs.getString("term", "WordBlitz ⚡") ?: "WordBlitz ⚡"
            val definition = prefs.getString("definition", "Tap to study") ?: "Tap to study"

            // Tap the widget to open the app
            val launchIntent = Intent(context, MainActivity::class.java).apply {
                flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_CLEAR_TOP
            }
            val pendingIntent = PendingIntent.getActivity(
                context,
                0,
                launchIntent,
                PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
            )

            val views = RemoteViews(context.packageName, R.layout.word_widget).apply {
                setTextViewText(R.id.widget_term, term)
                setTextViewText(R.id.widget_definition, definition)
                setOnClickPendingIntent(R.id.widget_root, pendingIntent)
            }

            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
