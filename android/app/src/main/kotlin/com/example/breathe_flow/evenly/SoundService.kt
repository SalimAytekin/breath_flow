package com.breathflow.app.evenly

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager
import android.util.Log
import androidx.core.app.NotificationCompat
import androidx.core.app.ServiceCompat
import com.breathflow.app.MainActivity
import com.breathflow.app.R

/**
 * Uyku ve ortam sesleri çalarken uygulamayı ayakta tutar: ekran kapanınca ya da
 * başka uygulamaya geçilince ses kesilmez, uyku zamanlayıcısı çalışmaya devam eder.
 * Sesi kendisi çalmaz (just_audio çalar); yalnız bildirimi ve uyanık kalmayı yönetir.
 */
class SoundService : Service() {

    private var wakeLock: PowerManager.WakeLock? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent == null || intent.action == ACTION_STOP) {
            onStopRequested?.invoke()
            stopSelf()
            return START_NOT_STICKY
        }
        try {
            ServiceCompat.startForeground(
                this,
                NOTIFICATION_ID,
                notification(intent),
                if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) ServiceInfo.FOREGROUND_SERVICE_TYPE_MEDIA_PLAYBACK else 0,
            )
            if (wakeLock == null) {
                wakeLock = (getSystemService(Context.POWER_SERVICE) as PowerManager)
                    .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "evenly:sound")
                    .apply {
                        setReferenceCounted(false)
                        acquire(MAX_MS)
                    }
            }
        } catch (e: Exception) {
            // Servis açılamazsa ses yine çalar; yalnız arka planda kesilebilir.
            Log.w(TAG, "startForeground", e)
            stopSelf()
        }
        return START_NOT_STICKY
    }

    /** Uygulama son kullanılanlardan kapatılınca ses de biter; bildirim kalmaz. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        stopSelf()
        super.onTaskRemoved(rootIntent)
    }

    override fun onDestroy() {
        wakeLock?.let { if (it.isHeld) it.release() }
        wakeLock = null
        super.onDestroy()
    }

    private fun notification(intent: Intent): Notification {
        val channelName = intent.getStringExtra(EXTRA_CHANNEL) ?: "Evenly"
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(CHANNEL_ID, channelName, NotificationManager.IMPORTANCE_LOW).apply {
                setShowBadge(false)
            }
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).createNotificationChannel(channel)
        }
        val flags = PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE
        val open = PendingIntent.getActivity(
            this,
            0,
            Intent(this, MainActivity::class.java).addFlags(Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP),
            flags,
        )
        val stop = PendingIntent.getService(this, 1, Intent(this, SoundService::class.java).setAction(ACTION_STOP), flags)
        return NotificationCompat.Builder(this, CHANNEL_ID)
            .setSmallIcon(R.drawable.ic_stat_evenly)
            .setContentTitle(intent.getStringExtra(EXTRA_TITLE) ?: "Evenly")
            .setContentText(intent.getStringExtra(EXTRA_TEXT))
            .setContentIntent(open)
            .setOngoing(true)
            .setSilent(true)
            .setShowWhen(false)
            .setCategory(NotificationCompat.CATEGORY_TRANSPORT)
            .setVisibility(NotificationCompat.VISIBILITY_PUBLIC)
            .addAction(0, intent.getStringExtra(EXTRA_STOP) ?: "Stop", stop)
            .build()
    }

    companion object {
        private const val TAG = "SoundService"
        private const val NOTIFICATION_ID = 4201
        private const val CHANNEL_ID = "evenly_sounds"
        private const val ACTION_STOP = "com.breathflow.app.evenly.SOUND_STOP"
        private const val EXTRA_CHANNEL = "channel"
        private const val EXTRA_TITLE = "title"
        private const val EXTRA_TEXT = "text"
        private const val EXTRA_STOP = "stop"

        /** Unutulan bir ses pili bitirmesin: en çok 10 saat uyanık tutulur. */
        private const val MAX_MS = 10L * 60 * 60 * 1000

        /** Bildirimdeki "Durdur": sesi durduran Flutter tarafıdır. */
        var onStopRequested: (() -> Unit)? = null

        fun start(context: Context, args: Map<*, *>): Boolean = try {
            // Uygulama öndeyken çağrılır; startService burada yeterli ve hemen
            // ardından gelen durdurma isteğinde çökme olmaz.
            context.startService(
                Intent(context, SoundService::class.java)
                    .putExtra(EXTRA_CHANNEL, args["channel"] as? String)
                    .putExtra(EXTRA_TITLE, args["title"] as? String)
                    .putExtra(EXTRA_TEXT, args["text"] as? String)
                    .putExtra(EXTRA_STOP, args["stop"] as? String)
            )
            true
        } catch (e: Exception) {
            Log.w(TAG, "start", e)
            false
        }

        fun stop(context: Context) {
            context.stopService(Intent(context, SoundService::class.java))
        }
    }
}
