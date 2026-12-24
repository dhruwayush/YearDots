package com.yeardots.year_dots

import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import kotlin.math.ceil
import kotlin.math.min
import kotlin.math.sqrt

/** Draws the dots for the live wallpaper and the home screen widget. */
class DotRenderer(private val settings: DotSettings, private val progress: DotProgress) {

    /**
     * Mirrored by lib/presentation/painters/wallpaper_painter.dart (the in-app
     * preview). Keep the proportions in the two files equal.
     */
    fun drawWallpaper(canvas: Canvas, width: Float, height: Float) {
        canvas.drawColor(settings.background)

        // Short countdowns get fewer columns, so they don't end up as one thin line.
        val columns = min(settings.columns, ceil(sqrt(progress.totalDays * 1.5)).toInt())
        val rows = ceil(progress.totalDays / columns.toFloat())

        var cellWidth = width * 0.80f * settings.scale / columns
        var cellHeight = cellWidth * 1.15f
        val maxHeight = height * 0.70f * settings.scale
        if (rows * cellHeight > maxHeight) {
            cellHeight = maxHeight / rows
            cellWidth = cellHeight / 1.15f
        }

        // The top and bottom 15% are kept free for text.
        val left = (width - columns * cellWidth) / 2
        val spare = height * 0.70f - rows * cellHeight
        val top = height * 0.15f + spare * settings.position / 2f
        drawDots(canvas, left, top, columns, cellWidth, cellHeight)

        if (settings.showText) drawWallpaperText(canvas, width, height)
    }

    private fun drawWallpaperText(canvas: Canvas, width: Float, height: Float) {
        val large = width * 0.05f
        val small = width * 0.035f

        val headingPaint = textPaint(large, settings.textSecondary)
        val headingWidth = headingPaint.measureText(progress.heading)
        if (headingWidth > width * 0.9f) headingPaint.textSize *= width * 0.9f / headingWidth
        headingPaint.textAlign = Paint.Align.CENTER
        canvas.drawText(progress.heading, width / 2, height * 0.07f + large, headingPaint)

        val counterPaint = textPaint(large, settings.dotToday, Typeface.BOLD)
        val statusPaint = textPaint(small, DotSettings.withAlpha(settings.textSecondary, 0.8f))
        val status = "   ${progress.status}"
        val counterWidth = counterPaint.measureText(progress.counter)
        val x = (width - counterWidth - statusPaint.measureText(status)) / 2
        canvas.drawText(progress.counter, x, height * 0.93f, counterPaint)
        canvas.drawText(status, x + counterWidth, height * 0.93f, statusPaint)
    }

    /** Fills a card of any shape, choosing the columns that give the largest dots. */
    fun drawWidget(canvas: Canvas, width: Float, height: Float, cornerRadius: Float) {
        val background = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = settings.background }
        canvas.drawRoundRect(RectF(0f, 0f, width, height), cornerRadius, cornerRadius, background)

        val padding = min(width, height) * 0.1f
        val innerWidth = width - padding * 2
        var top = padding

        if (settings.showText) {
            val statusPaint = textPaint(min(height * 0.11f, width * 0.05f), settings.dotToday, Typeface.BOLD)
            statusPaint.letterSpacing = 0.05f
            val headingPaint = textPaint(statusPaint.textSize, settings.textSecondary)
            headingPaint.letterSpacing = 0.1f

            val room = innerWidth - statusPaint.measureText(progress.status) - padding / 2
            val headingWidth = headingPaint.measureText(progress.heading)
            if (headingWidth > room) headingPaint.textSize *= room / headingWidth

            val baseline = padding + statusPaint.textSize * 0.8f
            canvas.drawText(progress.heading, padding, baseline, headingPaint)
            statusPaint.textAlign = Paint.Align.RIGHT
            canvas.drawText(progress.status, width - padding, baseline, statusPaint)
            top += statusPaint.textSize * 1.6f
        }

        val innerHeight = height - padding - top
        fun rowsFor(columns: Int) = ceil(progress.totalDays / columns.toFloat())
        fun cellFor(columns: Int) = min(innerWidth / columns, innerHeight / rowsFor(columns))
        val columns = (1..progress.totalDays).maxByOrNull { cellFor(it) } ?: return
        val cell = cellFor(columns)
        val left = (width - columns * cell) / 2
        drawDots(canvas, left, top + (innerHeight - rowsFor(columns) * cell) / 2, columns, cell, cell)
    }

    private fun drawDots(
        canvas: Canvas, left: Float, top: Float, columns: Int, cellWidth: Float, cellHeight: Float
    ) {
        val radius = cellWidth * 0.35f
        val paint = Paint(Paint.ANTI_ALIAS_FLAG)

        for (day in 1..progress.totalDays) {
            val special = progress.specialDots[day]
            paint.color = when {
                day == progress.today -> settings.dotToday
                special != null && day < progress.today -> DotSettings.withAlpha(special, 0.5f)
                special != null -> special
                day < progress.today -> settings.dotPassed
                else -> settings.dotFuture
            }

            val x = left + ((day - 1) % columns + 0.5f) * cellWidth
            val y = top + ((day - 1) / columns + 0.5f) * cellHeight
            if (settings.isSquare) {
                val corner = radius * 0.4f
                canvas.drawRoundRect(x - radius, y - radius, x + radius, y + radius, corner, corner, paint)
            } else {
                canvas.drawCircle(x, y, radius, paint)
            }
        }
    }

    private fun textPaint(size: Float, color: Int, style: Int = Typeface.NORMAL) =
        Paint(Paint.ANTI_ALIAS_FLAG).apply {
            textSize = size
            this.color = color
            typeface = Typeface.create("sans-serif", style)
            letterSpacing = 0.2f
        }
}
