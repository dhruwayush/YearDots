package com.yeardots.year_dots

import android.content.Context
import android.graphics.Color
import org.json.JSONArray
import org.json.JSONObject

/**
 * What the user chose in the app. Written by home_viewmodel.dart, which must
 * use the same keys and defaults.
 */
class DotSettings(
    val background: Int = Color.parseColor("#0F172A"),
    val dotToday: Int = Color.parseColor("#13C8EC"),
    val text: Int = Color.WHITE,
    val showText: Boolean = true,
    val isSquare: Boolean = false,
    val columns: Int = 15,
    /** 0 = top, 1 = middle, 2 = bottom. */
    val position: Int = 1,
    val scale: Float = 1f,
    val countdown: Countdown? = null,
    val specialDays: List<SpecialDay> = emptyList(),
) {
    // Dots that aren't highlighted are see-through black or white, whichever
    // shows up on the background.
    private val ink = if (Color.luminance(background) > 0.5f) Color.BLACK else Color.WHITE
    val dotPassed: Int = withAlpha(ink, 0.4f)
    val dotFuture: Int = withAlpha(ink, 0.1f)
    val textSecondary: Int = withAlpha(text, 0.6f)

    companion object {
        private val SCALES = floatArrayOf(0.6f, 0.8f, 1f)

        fun load(context: Context): DotSettings {
            val prefs = context
                .getSharedPreferences("FlutterSharedPreferences", Context.MODE_PRIVATE).all
            val defaults = DotSettings()

            // "default" can sit next to values left over from an older theme.
            val isCustom = (prefs["flutter.theme_id"] ?: "default") != "default"
            fun int(key: String): Int? =
                if (isCustom) (prefs["flutter.$key"] as? Number)?.toInt() else null

            return DotSettings(
                background = int("theme_background") ?: defaults.background,
                dotToday = int("theme_color") ?: defaults.dotToday,
                text = int("theme_text_color") ?: defaults.text,
                showText = !isCustom || prefs["flutter.theme_show_text"] as? Boolean ?: true,
                isSquare = int("theme_style") == 1,
                columns = int("theme_grid_columns") ?: defaults.columns,
                position = int("theme_dot_position") ?: defaults.position,
                scale = SCALES.getOrNull(int("theme_dot_size") ?: 2) ?: defaults.scale,
                countdown = if (prefs["flutter.countdown_on"] == true) {
                    parseCountdown(prefs["flutter.countdown"] as? String)
                } else {
                    null
                },
                specialDays = parseSpecialDays(prefs["flutter.special_days"] as? String),
            )
        }

        private fun parseCountdown(json: String?): Countdown? = runCatching {
            val o = JSONObject(json!!)
            Countdown(o.getString("title"), Day.parse(o.getString("start")), Day.parse(o.getString("end")))
        }.getOrNull()?.takeIf { it.end.epochDay >= it.start.epochDay }

        private fun parseSpecialDays(json: String?): List<SpecialDay> = runCatching {
            val array = JSONArray(json!!)
            (0 until array.length()).map { i ->
                val o = array.getJSONObject(i)
                SpecialDay(Day.parse(o.getString("date")), o.getBoolean("yearly"), o.getLong("color").toInt())
            }
        }.getOrDefault(emptyList())

        /** [color] with its opacity multiplied by [alpha]. */
        fun withAlpha(color: Int, alpha: Float): Int = Color.argb(
            (Color.alpha(color) * alpha).toInt(), Color.red(color), Color.green(color), Color.blue(color)
        )
    }
}
