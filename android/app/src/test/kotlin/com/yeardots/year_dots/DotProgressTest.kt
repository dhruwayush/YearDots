package com.yeardots.year_dots

import android.content.Context
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.RuntimeEnvironment
import org.robolectric.annotation.Config

// test/date_logic_test.dart checks the same cases for the in-app preview.
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
class DotProgressTest {
    private val pink = 0xFFFF4081.toInt()

    private fun at(today: Day, settings: DotSettings = DotSettings()) =
        DotProgress.calculate(settings, today).run { Triple(heading, counter, status) }

    @Test
    fun year() {
        assertEquals(Triple("JANUARY", "1 / 365", "364 left"), at(Day(2026, 1, 1)))
        assertEquals(Triple("DECEMBER", "365 / 365", "0 left"), at(Day(2026, 12, 31)))
        assertEquals(Triple("DECEMBER", "366 / 366", "0 left"), at(Day(2028, 12, 31)))
    }

    @Test
    fun countdown() {
        val settings = DotSettings(countdown = Countdown("Exam", Day(2026, 12, 25), Day(2027, 1, 3)))
        assertEquals(Triple("EXAM", "0 / 10", "starts in 2"), at(Day(2026, 12, 23), settings))
        assertEquals(Triple("EXAM", "1 / 10", "9 left"), at(Day(2026, 12, 25), settings))
        assertEquals(Triple("EXAM", "10 / 10", "0 left"), at(Day(2027, 1, 3), settings))
        assertEquals(Triple("EXAM", "10 / 10", "finished"), at(Day(2027, 1, 4), settings))
    }

    @Test
    fun specialDays() {
        fun dots(date: Day, yearly: Boolean, countdown: Countdown? = null) = DotProgress.calculate(
            DotSettings(countdown = countdown, specialDays = listOf(SpecialDay(date, yearly, pink))),
            Day(2026, 6, 1)
        ).specialDots

        assertEquals(mapOf(10 to pink), dots(Day(1990, 1, 10), yearly = true))
        assertEquals(emptyMap<Int, Int>(), dots(Day(1990, 1, 10), yearly = false))
        assertEquals(mapOf(10 to pink), dots(Day(2026, 1, 10), yearly = false))
        assertEquals(mapOf(59 to pink), dots(Day(2024, 2, 29), yearly = true))
        val long = Countdown("", Day(2026, 1, 1), Day(2027, 12, 31))
        assertEquals(mapOf(10 to pink, 375 to pink), dots(Day(1990, 1, 10), yearly = true, countdown = long))
    }

    @Test
    fun readsWhatTheAppSaved() {
        val context: Context = RuntimeEnvironment.getApplication()
        val prefs = context.getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE)
        // Flutter saves whole numbers as Long.
        prefs.edit()
            .putString("flutter.theme_id", "custom")
            .putLong("flutter.theme_background", 0xFFE3F4EC)
            .putLong("flutter.theme_color", 0xFF00796B)
            .putLong("flutter.theme_dot_position", 2)
            .putLong("flutter.theme_dot_size", 0)
            .putBoolean("flutter.theme_show_text", false)
            .putBoolean("flutter.countdown_on", true)
            .putString("flutter.countdown", """{"title":"Trip","start":"2026-12-20","end":"2026-12-29"}""")
            .putString(
                "flutter.special_days",
                """[{"name":"Dad","date":"1960-12-25","yearly":true,"color":4294918273}]"""
            )
            .commit()

        val settings = DotSettings.load(context)
        assertEquals(0xFFE3F4EC.toInt(), settings.background)
        assertEquals(0x66000000, settings.dotPassed)
        assertEquals(Triple(2, 0.6f, false), Triple(settings.position, settings.scale, settings.showText))
        assertEquals(15, settings.columns)
        assertEquals(Countdown("Trip", Day(2026, 12, 20), Day(2026, 12, 29)), settings.countdown)
        assertEquals(listOf(SpecialDay(Day(1960, 12, 25), true, pink)), settings.specialDays)

        // After Reset, values left behind are ignored.
        prefs.edit().putString("flutter.theme_id", "default").putString("flutter.countdown", "junk").commit()
        val reset = DotSettings.load(context)
        assertEquals(DotSettings().background, reset.background)
        assertEquals(null, reset.countdown)
    }
}
