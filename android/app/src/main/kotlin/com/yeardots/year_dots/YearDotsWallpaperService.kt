package com.yeardots.year_dots

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.graphics.Canvas
import android.service.wallpaper.WallpaperService
import android.view.SurfaceHolder

class YearDotsWallpaperService : WallpaperService() {
    override fun onCreateEngine(): Engine {
        return YearDotsEngine()
    }

    inner class YearDotsEngine : Engine() {
        private var surfaceHolder: SurfaceHolder? = null
        private var drawnDay: Day? = null
        private var isWatchingClock = false

        // The system sends TIME_TICK every minute, only to running apps and only
        // while the screen is on. We redraw only when the day has changed.
        private val clockReceiver = object : BroadcastReceiver() {
            override fun onReceive(context: Context, intent: Intent) {
                if (drawnDay != Day.today()) draw()
            }
        }

        override fun onVisibilityChanged(visible: Boolean) {
            if (visible) {
                startWatchingClock()
                draw()
            } else {
                stopWatchingClock()
            }
        }

        override fun onSurfaceChanged(holder: SurfaceHolder, format: Int, width: Int, height: Int) {
            surfaceHolder = holder
            super.onSurfaceChanged(holder, format, width, height)
            draw()
        }

        override fun onSurfaceDestroyed(holder: SurfaceHolder) {
            super.onSurfaceDestroyed(holder)
            surfaceHolder = null
        }

        override fun onDestroy() {
            stopWatchingClock()
            super.onDestroy()
        }

        private fun startWatchingClock() {
            if (isWatchingClock) return
            registerReceiver(clockReceiver, IntentFilter().apply {
                addAction(Intent.ACTION_TIME_TICK)
                addAction(Intent.ACTION_TIME_CHANGED)
                addAction(Intent.ACTION_TIMEZONE_CHANGED)
            })
            isWatchingClock = true
        }

        private fun stopWatchingClock() {
            if (!isWatchingClock) return
            unregisterReceiver(clockReceiver)
            isWatchingClock = false
        }

        private fun draw() {
            val holder = surfaceHolder ?: return
            var canvas: Canvas? = null
            try {
                canvas = holder.lockCanvas()
                if (canvas != null) {
                    val today = Day.today()
                    val settings = DotSettings.load(applicationContext)
                    DotRenderer(settings, DotProgress.calculate(settings, today))
                        .drawWallpaper(canvas, canvas.width.toFloat(), canvas.height.toFloat())
                    drawnDay = today
                }
            } finally {
                if (canvas != null) {
                    try {
                        holder.unlockCanvasAndPost(canvas)
                    } catch (e: Exception) {
                        e.printStackTrace()
                    }
                }
            }
        }
    }
}
