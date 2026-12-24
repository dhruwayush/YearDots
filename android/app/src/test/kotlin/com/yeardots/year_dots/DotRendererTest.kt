package com.yeardots.year_dots

import android.graphics.Bitmap
import android.graphics.Canvas
import org.junit.Assert.assertEquals
import org.junit.Test
import org.junit.runner.RunWith
import org.robolectric.RobolectricTestRunner
import org.robolectric.annotation.Config
import org.robolectric.annotation.GraphicsMode

/** Draws for real and measures the pixels. */
@RunWith(RobolectricTestRunner::class)
@Config(sdk = [34])
@GraphicsMode(GraphicsMode.Mode.NATIVE)
class DotRendererTest {
    private val day = Day(2026, 1, 20)

    private fun wallpaper(position: Int, scale: Float, columns: Int = 15): Bitmap {
        val settings = DotSettings(
            background = 0xFF000000.toInt(), showText = false, isSquare = true,
            position = position, scale = scale, columns = columns
        )
        val bitmap = Bitmap.createBitmap(1080, 2340, Bitmap.Config.ARGB_8888)
        DotRenderer(settings, DotProgress.calculate(settings, day))
            .drawWallpaper(Canvas(bitmap), 1080f, 2340f)
        return bitmap
    }

    /** First and last row that have dots. */
    private fun Bitmap.dotRows(): Pair<Int, Int> {
        val pixels = IntArray(width * height).also { getPixels(it, 0, width, 0, 0, width, height) }
        val used = (0 until height).filter { y ->
            (0 until width).any { x -> pixels[y * width + x] != 0xFF000000.toInt() }
        }
        return used.first() to used.last()
    }

    // The grid sizes are the ones test/screens_test.dart checks for the preview.
    // Dots fill 70% of a cell's width, so they start a little inside the grid.
    private fun assertRows(gridTop: Double, gridHeight: Double, actual: Pair<Int, Int>) {
        val cellHeight = gridHeight / 25
        val inset = cellHeight / 2 - cellHeight / 1.15 * 0.35
        assertEquals(gridTop + inset, actual.first.toDouble(), 1.5)
        assertEquals(gridTop + gridHeight - inset, actual.second.toDouble(), 1.5)
    }

    @Test
    fun placesDotsLikeThePreview() {
        assertRows(351.0, 1638.0, wallpaper(position = 1, scale = 1f).dotRows())
        assertRows(351.0, 1638 * 0.6, wallpaper(position = 0, scale = 0.6f).dotRows())
        assertRows(1170 - 1638 * 0.3, 1638 * 0.6, wallpaper(position = 1, scale = 0.6f).dotRows())
        assertRows(1989 - 1638 * 0.6, 1638 * 0.6, wallpaper(position = 2, scale = 0.6f).dotRows())
    }
}
