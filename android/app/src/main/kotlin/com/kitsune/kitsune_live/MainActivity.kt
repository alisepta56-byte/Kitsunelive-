package com.kitsune.kitsune_live

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.PictureInPictureParams
import android.content.Context
import android.content.pm.PackageManager
import android.content.Intent
import android.media.AudioManager
import android.os.Build
import android.os.Bundle
import android.provider.Settings
import android.util.Rational
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object { var sedangLive = false; var kodeUndangan: String? = null }
    private var saluran: MethodChannel? = null
    private fun layarTetapNyala(nyala: Boolean) {
        if (nyala) {
            window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            val lp = window.attributes
            lp.screenBrightness = 1f
            window.attributes = lp
        } else {
            window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            val lp = window.attributes
            lp.screenBrightness = -1f
            window.attributes = lp
        }
    }


    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        saluran = MethodChannel(flutterEngine.dartExecutor.binaryMessenger,
            "kitsune/perangkat")
        saluran?.setMethodCallHandler { call, result ->
            when (call.method) {
                "androidId" -> result.success(Settings.Secure.getString(
                    contentResolver, Settings.Secure.ANDROID_ID))
                "mulaiLiveService" -> {
                        layarTetapNyala(true)
                    sedangLive = false
                    val i = Intent(this, LiveService::class.java)
                    if (Build.VERSION.SDK_INT >= 26)
                        startForegroundService(i) else startService(i)
                    result.success(true)
                }
                "berhentiLiveService" -> {
                        layarTetapNyala(false)
                    sedangLive = false
                    stopService(Intent(this, LiveService::class.java))
                    result.success(true)
                }
                "ambilKodeUndangan" -> {
                    val kd = kodeUndangan
                    kodeUndangan = null
                    result.success(kd)
                }
                "aturPiP" -> {
                    sedangLive = call.arguments == true
                        layarTetapNyala(sedangLive)
                    result.success(true)
                }
                "terangLayar" -> {
val nilai=(call.arguments as? Number)?.toFloat() ?: -1f
val lp=window.attributes
lp.screenBrightness=if(nilai<0f) -1f else nilai.coerceIn(0f,1f)
window.attributes=lp
result.success(true)
}
"aturJalurVolume" -> {
volumeControlStream = if (call.arguments == true) AudioManager.STREAM_VOICE_CALL else AudioManager.STREAM_MUSIC
result.success(true)
}
else -> result.notImplemented()
            }
        }
    }

    private fun tangkapUndangan(i: Intent?) {
        val data = i?.data ?: return
        if (data.scheme == "kitsunelive") kodeUndangan = data.getQueryParameter("kode")
    }

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        tangkapUndangan(intent)
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        tangkapUndangan(intent)
        saluran?.invokeMethod("kodeUndangan", kodeUndangan)
    }

    override fun onUserLeaveHint() {
        super.onUserLeaveHint()
        if (sedangLive && Build.VERSION.SDK_INT >= 26) {
            try {
                enterPictureInPictureMode(
                    PictureInPictureParams.Builder()
                        .setAspectRatio(Rational(9, 16)).build())
            } catch (_: Exception) {}
        }
    }
}
