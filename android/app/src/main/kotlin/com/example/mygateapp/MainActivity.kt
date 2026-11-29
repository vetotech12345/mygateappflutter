package com.example.mygateapp

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.graphics.Color
import android.media.AudioAttributes
import android.media.RingtoneManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createNotificationChannels(this)
    }

    companion object {
        /** SOS / emergency alerts: alarm sound, strong vibration, shown on the lock screen. */
        const val EMERGENCY_CHANNEL_ID = "emergency_alerts"

        /** Everything else (visitor approvals, deliveries, notices). Default channel in the manifest. */
        const val GATE_CHANNEL_ID = "gate_updates"

        /**
         * Push messages pick their channel by id: the backend must send
         * `android.notification.channel_id = "emergency_alerts"` for EMERGENCY_ALERT
         * pushes, otherwise they arrive on [GATE_CHANNEL_ID]. Creating an existing
         * channel again only updates its name, so this is safe on every start.
         */
        fun createNotificationChannels(context: Context) {
            if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
            val manager = context.getSystemService(NotificationManager::class.java) ?: return

            val alarm = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_ALARM)
                ?: RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
            val emergency = NotificationChannel(
                EMERGENCY_CHANNEL_ID,
                context.getString(R.string.channel_emergency_name),
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = context.getString(R.string.channel_emergency_description)
                setSound(
                    alarm,
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_ALARM)
                        .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                        .build(),
                )
                enableVibration(true)
                vibrationPattern = longArrayOf(0, 800, 400, 800, 400, 800)
                enableLights(true)
                lightColor = Color.RED
                lockscreenVisibility = android.app.Notification.VISIBILITY_PUBLIC
            }

            val gate = NotificationChannel(
                GATE_CHANNEL_ID,
                context.getString(R.string.channel_gate_name),
                NotificationManager.IMPORTANCE_HIGH,
            ).apply {
                description = context.getString(R.string.channel_gate_description)
                enableVibration(true)
            }

            manager.createNotificationChannels(listOf(emergency, gate))
        }
    }
}
