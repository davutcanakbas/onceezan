package com.onceezan.app

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.media.AudioManager
import android.os.Build
import android.os.Handler
import android.os.IBinder
import android.os.Looper
import androidx.core.app.NotificationCompat
import kotlin.math.roundToInt

class QuietService : Service() {
    private val handler = Handler(Looper.getMainLooper())
    private var generation = 0
    private var audio: AudioManager? = null
    private var savedVolume = -1
    private var holding = false
    private var resumed = false
    private var lastPause = 0L
    private var shown = ""

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        audio = getSystemService(AudioManager::class.java)
        val manager = getSystemService(NotificationManager::class.java)
        val channel = NotificationChannel(CHANNEL, getString(R.string.channel_name), NotificationManager.IMPORTANCE_LOW)
        channel.setSound(null, null)
        manager.createNotificationChannel(channel)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        val action = intent?.action
        if (action != Actions.QUIET && action != Actions.PREVIEW) {
            stopSelf()
            return START_NOT_STICKY
        }
        val notification = notification(getString(R.string.channel_name))
        if (Build.VERSION.SDK_INT >= 34) {
            startForeground(NOTIFICATION_ID, notification, ServiceInfo.FOREGROUND_SERVICE_TYPE_SPECIAL_USE)
        } else {
            startForeground(NOTIFICATION_ID, notification)
        }
        generation += 1
        val ticket = generation
        resumed = false
        if (action == Actions.PREVIEW) {
            val now = System.currentTimeMillis()
            val window = QuietWindow("preview", now, now + 5_000L, now + 9_000L, now + 14_000L)
            capture()
            tick(ticket, window, preview = true)
        } else {
            val window = Schedule.active(this, System.currentTimeMillis())
            if (window == null) {
                finish(ticket)
            } else {
                capture()
                tick(ticket, window, preview = false)
            }
        }
        return START_NOT_STICKY
    }

    override fun onDestroy() {
        handler.removeCallbacksAndMessages(null)
        super.onDestroy()
    }

    private fun tick(ticket: Int, window: QuietWindow, preview: Boolean) {
        if (ticket != generation) return
        val now = System.currentTimeMillis()
        if (!preview) {
            val live = Schedule.active(this, now)
            if (live == null || live.prayer != window.prayer) {
                finish(ticket)
                return
            }
        }
        if (now >= window.fadeEnd) {
            finish(ticket)
            return
        }
        when (window.phase(now)) {
            "down" -> {
                val span = (window.quietStart - window.fadeStart).coerceAtLeast(1L)
                val progress = ((now - window.fadeStart).toDouble() / span).coerceIn(0.0, 1.0)
                setLevel(savedVolume, 0, progress)
                show(getString(R.string.notif_down))
            }
            "quiet" -> {
                setStream(0)
                if (now - lastPause > 4_000L) {
                    MediaBridge.pausePlaying(this)
                    lastPause = now
                }
                show(getString(R.string.notif_quiet))
            }
            "up" -> {
                if (!resumed) {
                    MediaBridge.resume(this)
                    resumed = true
                }
                val span = (window.fadeEnd - window.quietEnd).coerceAtLeast(1L)
                val progress = ((now - window.quietEnd).toDouble() / span).coerceIn(0.0, 1.0)
                setLevel(0, savedVolume, progress)
                show(getString(R.string.notif_up))
            }
        }
        handler.postDelayed({ tick(ticket, window, preview) }, 400)
    }

    private fun finish(ticket: Int) {
        if (ticket != generation) return
        generation += 1
        if (savedVolume >= 0) setStream(savedVolume)
        if (!resumed) MediaBridge.resume(this)
        holding = false
        Prefs(this).holding = false
        stopForeground(STOP_FOREGROUND_REMOVE)
        Schedule.schedule(this, startIfInside = false)
        stopSelf()
    }

    private fun capture() {
        val manager = audio ?: return
        val prefs = Prefs(this)
        if (prefs.holding && prefs.savedVolume >= 0) {
            savedVolume = prefs.savedVolume
            holding = true
            return
        }
        if (holding && savedVolume >= 0) return
        savedVolume = manager.getStreamVolume(AudioManager.STREAM_MUSIC)
        holding = true
        prefs.savedVolume = savedVolume
        prefs.holding = true
    }

    private fun setLevel(start: Int, end: Int, progress: Double) {
        val eased = progress * progress * (3.0 - 2.0 * progress)
        setStream((start + (end - start) * eased).roundToInt())
    }

    private fun setStream(level: Int) {
        val manager = audio ?: return
        val max = manager.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
        manager.setStreamVolume(AudioManager.STREAM_MUSIC, level.coerceIn(0, max), 0)
    }

    private fun show(text: String) {
        if (text == shown) return
        shown = text
        getSystemService(NotificationManager::class.java).notify(NOTIFICATION_ID, notification(text))
    }

    private fun notification(text: String): Notification {
        return NotificationCompat.Builder(this, CHANNEL)
            .setSmallIcon(R.drawable.ic_notification)
            .setContentTitle(getString(R.string.app_name))
            .setContentText(text)
            .setOngoing(true)
            .setSilent(true)
            .setOnlyAlertOnce(true)
            .build()
    }

    companion object {
        private const val CHANNEL = "ezan"
        private const val NOTIFICATION_ID = 7

        fun start(context: Context, action: String) {
            if (action != Actions.QUIET && action != Actions.PREVIEW) return
            val intent = Intent(context, QuietService::class.java).setAction(action)
            context.startForegroundService(intent)
        }
    }
}
