package com.alzhil.sms_proxy_app

import android.Manifest
import android.app.*
import android.content.*
import android.os.*
import android.telephony.SmsManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "com.sms_proxy/sms")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "init" -> {
                        if (Build.VERSION.SDK_INT >= 23)
                            requestPermissions(arrayOf(Manifest.permission.SEND_SMS), 1)
                        val i = Intent(this, KeepAliveService::class.java)
                        if (Build.VERSION.SDK_INT >= 26) startForegroundService(i) else startService(i)
                        result.success(null)
                    }
                    "send" -> send(call.argument<String>("to")!!, call.argument<String>("body")!!, result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun send(to: String, body: String, result: MethodChannel.Result) {
        try {
            val sms = if (Build.VERSION.SDK_INT >= 31) getSystemService(SmsManager::class.java)
                      else @Suppress("DEPRECATION") SmsManager.getDefault()
            val parts = sms.divideMessage(body)
            val action = "SMS_SENT_" + System.nanoTime()
            var left = parts.size
            var ok = true
            val receiver = object : BroadcastReceiver() {
                override fun onReceive(c: Context, i: Intent) {
                    if (resultCode != Activity.RESULT_OK) ok = false
                    if (--left == 0) {
                        unregisterReceiver(this)
                        if (ok) result.success(true) else result.error("SMS", "send failed", null)
                    }
                }
            }
            if (Build.VERSION.SDK_INT >= 33)
                registerReceiver(receiver, IntentFilter(action), Context.RECEIVER_NOT_EXPORTED)
            else registerReceiver(receiver, IntentFilter(action))
            val pi = PendingIntent.getBroadcast(this, 0, Intent(action).setPackage(packageName),
                if (Build.VERSION.SDK_INT >= 23) PendingIntent.FLAG_IMMUTABLE else 0)
            sms.sendMultipartTextMessage(to, null, parts, ArrayList(List(parts.size) { pi }), null)
        } catch (e: Exception) {
            result.error("SMS", e.message, null)
        }
    }
}

class KeepAliveService : Service() {
    override fun onBind(i: Intent?): IBinder? = null
    override fun onStartCommand(i: Intent?, flags: Int, id: Int): Int {
        val b = if (Build.VERSION.SDK_INT >= 26) {
            getSystemService(NotificationManager::class.java).createNotificationChannel(
                NotificationChannel("gw", "Gateway", NotificationManager.IMPORTANCE_LOW))
            Notification.Builder(this, "gw")
        } else Notification.Builder(this)
        startForeground(1, b.setContentTitle("الظل . IT - البوابة تعمل")
            .setSmallIcon(android.R.drawable.stat_notify_chat).build())
        return START_NOT_STICKY
    }
}
