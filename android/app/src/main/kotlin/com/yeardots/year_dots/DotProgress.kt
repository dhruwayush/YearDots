package com.yeardots.year_dots

import java.util.Calendar
import java.util.GregorianCalendar
import java.util.Locale
import java.util.TimeZone

/** A calendar date without a time. [month] is 1-12. */
data class Day(val year: Int, val month: Int, val day: Int) {
    /** Days since 1970, counted in UTC so daylight saving can't shift it. */
    val epochDay: Int
        get() {
            val utc = GregorianCalendar(TimeZone.getTimeZone("UTC"))
            utc.clear()
            utc.set(year, month - 1, day)
            return Math.floorDiv(utc.timeInMillis, 86_400_000L).toInt()
        }

    /** The same date in another year. 29 February becomes the 28th if needed. */
    fun inYear(other: Int): Day {
        val isLeap = GregorianCalendar().isLeapYear(other)
        return Day(other, month, if (month == 2 && day == 29 && !isLeap) 28 else day)
    }

    companion object {
        fun today(): Day {
            val now = Calendar.getInstance()
            return Day(now.get(Calendar.YEAR), now.get(Calendar.MONTH) + 1, now.get(Calendar.DAY_OF_MONTH))
        }

        /** Parses "2026-12-31". */
        fun parse(text: String): Day {
            val (year, month, day) = text.split("-").map { it.toInt() }
            return Day(year, month, day)
        }
    }
}

data class Countdown(val title: String, val start: Day, val end: Day)

data class SpecialDay(val date: Day, val yearly: Boolean, val color: Int)

/**
 * Which dots to draw for a given day.
 *
 * Mirrored by lib/domain/logic/date_logic.dart for the in-app preview.
 */
class DotProgress(
    val heading: String,
    val totalDays: Int,
    /** 1-based dot for today; 0 or less before the start, past [totalDays] after the end. */
    val today: Int,
    /** Dot number to colour. */
    val specialDots: Map<Int, Int>,
) {
    val counter: String get() = "${today.coerceIn(0, totalDays)} / $totalDays"

    val status: String
        get() = when {
            today < 1 -> "starts in ${1 - today}"
            today > totalDays -> "finished"
            else -> "${totalDays - today} left"
        }

    companion object {
        fun calculate(settings: DotSettings, today: Day = Day.today()): DotProgress {
            val countdown = settings.countdown
            val start = countdown?.start ?: Day(today.year, 1, 1)
            val end = countdown?.end ?: Day(today.year, 12, 31)
            val totalDays = end.epochDay - start.epochDay + 1

            val specialDots = HashMap<Int, Int>()
            for (special in settings.specialDays) {
                val dates = if (special.yearly) {
                    (start.year..end.year).map { special.date.inYear(it) }
                } else {
                    listOf(special.date)
                }
                for (date in dates) {
                    val dot = date.epochDay - start.epochDay + 1
                    if (dot in 1..totalDays) specialDots[dot] = special.color
                }
            }

            return DotProgress(
                heading = countdown?.title?.uppercase() ?: monthNames()[today.month - 1],
                totalDays = totalDays,
                today = today.epochDay - start.epochDay + 1,
                specialDots = specialDots,
            )
        }

        /** Month names in the phone's language, as shown on the wallpaper. */
        fun monthNames(): List<String> = (0..11).map { month ->
            String.format(Locale.getDefault(), "%tB", GregorianCalendar(2026, month, 1)).uppercase()
        }
    }
}
