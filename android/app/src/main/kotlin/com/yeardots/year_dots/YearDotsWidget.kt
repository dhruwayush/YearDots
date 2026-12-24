package com.yeardots.year_dots

import android.app.AlarmManager
import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.graphics.Bitmap
import android.graphics.Canvas
import android.os.Bundle
import android.widget.RemoteViews
import java.util.Calendar

/** Home screen widget with the same dots as the wallpaper. */
class YearDotsWidget : AppWidgetProvider() {

    override fun onReceive(context: Context, intent: Intent) {
        when (intent.action) {
            ACTION_NEW_DAY,
            Intent.ACTION_TIME_CHANGED,
            Intent.ACTION_TIMEZONE_CHANGED,
            Intent.ACTION_LOCALE_CHANGED -> updateAll(context)
            else -> super.onReceive(context, intent)
        }
    }

    // Also called after a restart, which is what sets the alarm again.
    override fun onUpdate(context: Context, manager: AppWidgetManager, ids: IntArray) = updateAll(context)

    override fun onAppWidgetOptionsChanged(
        context: Context, manager: AppWidgetManager, id: Int, options: Bundle
    ) = update(context, manager, id)

    override fun onDisabled(context: Context) {
        context.getSystemService(AlarmManager::class.java).cancel(newDayIntent(context))
    }

    companion object {
        private const val ACTION_NEW_DAY = "com.yeardots.year_dots.NEW_DAY"

        fun updateAll(context: Context) {
            val manager = AppWidgetManager.getInstance(context) ?: return
            val ids = manager.getAppWidgetIds(ComponentName(context, YearDotsWidget::class.java))
            if (ids.isEmpty()) return
            ids.forEach { update(context, manager, it) }
            scheduleNewDay(context)
        }

        private fun update(context: Context, manager: AppWidgetManager, id: Int) {
            val metrics = context.resources.displayMetrics
            val options = manager.getAppWidgetOptions(id)
            // In portrait the widget is as wide as the minimum and as tall as the maximum.
            fun pixels(option: String, fallback: Int, limit: Int): Int {
                val dp = options.getInt(option).takeIf { it > 0 } ?: fallback
                return (dp * metrics.density).toInt().coerceAtMost(limit)
            }
            val width = pixels(AppWidgetManager.OPTION_APPWIDGET_MIN_WIDTH, 250, metrics.widthPixels)
            val height = pixels(AppWidgetManager.OPTION_APPWIDGET_MAX_HEIGHT, 110, metrics.heightPixels)

            val settings = DotSettings.load(context)
            val progress = DotProgress.calculate(settings)
            val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
            DotRenderer(settings, progress)
                .drawWidget(Canvas(bitmap), width.toFloat(), height.toFloat(), 20 * metrics.density)

            val views = RemoteViews(context.packageName, R.layout.year_dots_widget)
            views.setImageViewBitmap(R.id.dots, bitmap)
            views.setContentDescription(R.id.dots, "${progress.heading}, ${progress.counter}, ${progress.status}")
            views.setOnClickPendingIntent(
                R.id.dots,
                PendingIntent.getActivity(
                    context, 0, Intent(context, MainActivity::class.java), PendingIntent.FLAG_IMMUTABLE
                )
            )
            manager.updateAppWidget(id, views)
        }

        /** Redraws within 10 minutes of midnight, or when the phone next wakes up. */
        private fun scheduleNewDay(context: Context) {
            val midnight = Calendar.getInstance().apply {
                add(Calendar.DAY_OF_YEAR, 1)
                set(Calendar.HOUR_OF_DAY, 0)
                set(Calendar.MINUTE, 0)
                set(Calendar.SECOND, 0)
                set(Calendar.MILLISECOND, 0)
            }
            context.getSystemService(AlarmManager::class.java)
                .setWindow(AlarmManager.RTC, midnight.timeInMillis, 10 * 60 * 1000L, newDayIntent(context))
        }

        private fun newDayIntent(context: Context): PendingIntent = PendingIntent.getBroadcast(
            context, 0,
            Intent(context, YearDotsWidget::class.java).setAction(ACTION_NEW_DAY),
            PendingIntent.FLAG_IMMUTABLE or PendingIntent.FLAG_UPDATE_CURRENT
        )
    }
}
