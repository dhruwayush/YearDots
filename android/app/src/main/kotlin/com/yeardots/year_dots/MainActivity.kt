package com.yeardots.year_dots

import android.app.WallpaperManager
import android.appwidget.AppWidgetManager
import android.content.ComponentName
import android.content.Intent
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.yeardots.year_dots/native")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openLiveWallpaperPicker" -> result.success(openLiveWallpaperPicker())
                    "addWidget" -> result.success(addWidget())
                    "refreshWidgets" -> {
                        YearDotsWidget.updateAll(this)
                        result.success(null)
                    }
                    "monthNames" -> result.success(DotProgress.monthNames())
                    else -> result.notImplemented()
                }
            }
    }

    /** Opens our wallpaper's preview, or the list of wallpapers. False if neither exists. */
    private fun openLiveWallpaperPicker(): Boolean {
        val preview = Intent(WallpaperManager.ACTION_CHANGE_LIVE_WALLPAPER).putExtra(
            WallpaperManager.EXTRA_LIVE_WALLPAPER_COMPONENT,
            ComponentName(this, YearDotsWallpaperService::class.java)
        )
        val chooser = Intent(WallpaperManager.ACTION_LIVE_WALLPAPER_CHOOSER)
        return listOf(preview, chooser).any { runCatching { startActivity(it) }.isSuccess }
    }

    /** Asks the launcher to add the widget. False if this launcher can't. */
    private fun addWidget(): Boolean {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return false
        val manager = getSystemService(AppWidgetManager::class.java) ?: return false
        return manager.isRequestPinAppWidgetSupported &&
            manager.requestPinAppWidget(ComponentName(this, YearDotsWidget::class.java), null, null)
    }
}
