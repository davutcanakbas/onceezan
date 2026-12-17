package com.onceezan.app

import android.app.AlarmManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.media.AudioManager
import android.os.Build
import java.time.LocalDate
import java.time.ZoneId

data class QuietWindow(
    val prayer: String,
    val fadeStart: Long,
    val quietStart: Long,
    val quietEnd: Long,
    val fadeEnd: Long,
) {
    fun phase(now: Long): String? = when {
        now < fadeStart || now >= fadeEnd -> null
        now < quietStart -> "down"
        now < quietEnd -> "quiet"
        else -> "up"
    }
}

object Actions {
    const val QUIET = "com.onceezan.app.action.QUIET"
    const val PREVIEW = "com.onceezan.app.action.PREVIEW"
}

object Schedule {
    fun windows(context: Context, now: Long): List<QuietWindow> {
        val prefs = Prefs(context)
        val latitude = prefs.latitude ?: return emptyList()
        val longitude = prefs.longitude ?: return emptyList()
        if (!prefs.enabled) return emptyList()
        val zone = ZoneId.systemDefault()
        val today = LocalDate.now(zone)
        val built = ArrayList<QuietWindow>()
        for (offset in 0..1) {
            val date = today.plusDays(offset.toLong())
            val times = PrayerTimes.calculate(
                latitude,
                longitude,
                date.year,
                date.monthValue,
                date.dayOfMonth,
            )
            for (key in PrayerTimes.keys) {
                if (!prefs.prayerEnabled(key)) continue
                val quietStart = clockMillis(date, times[key] ?: continue, zone) ?: continue
                val fadeStart = quietStart - prefs.fadeDownSeconds * 1000L
                val quietEnd = quietStart + prefs.quietMinutes * 60_000L
                val fadeEnd = quietEnd + prefs.fadeUpSeconds * 1000L
                built.add(QuietWindow(key, fadeStart, quietStart, quietEnd, fadeEnd))
            }
        }
        return resolveOverlaps(built.sortedBy { it.fadeStart })
    }

    fun active(context: Context, now: Long): QuietWindow? {
        return windows(context, now).firstOrNull { it.phase(now) != null }
    }

    fun schedule(context: Context, startIfInside: Boolean = true) {
        val alarm = context.getSystemService(AlarmManager::class.java) ?: return
        val pending = pending(context)
        val prefs = Prefs(context)
        if (!prefs.enabled || !prefs.located) {
            alarm.cancel(pending)
            return
        }
        val now = System.currentTimeMillis()
        val upcoming = windows(context, now)
        val current = upcoming.firstOrNull { it.phase(now) != null }
        if (startIfInside && current != null) {
            QuietService.start(context, Actions.QUIET)
        }
        val trigger = upcoming.firstOrNull { it.fadeStart > now }?.fadeStart?.coerceAtLeast(now + 1_000L)
        if (trigger == null) {
            alarm.cancel(pending)
            return
        }
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S && !alarm.canScheduleExactAlarms()) {
            alarm.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, trigger, pending)
        } else {
            alarm.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, trigger, pending)
        }
    }

    fun recover(context: Context) {
        val prefs = Prefs(context)
        if (!prefs.holding) return
        if (active(context, System.currentTimeMillis()) != null) {
            QuietService.start(context, Actions.QUIET)
            return
        }
        val saved = prefs.savedVolume
        if (saved >= 0) {
            val audio = context.getSystemService(AudioManager::class.java)
            val max = audio.getStreamMaxVolume(AudioManager.STREAM_MUSIC)
            audio.setStreamVolume(AudioManager.STREAM_MUSIC, saved.coerceIn(0, max), 0)
        }
        prefs.holding = false
        MediaBridge.forget()
    }

    private fun pending(context: Context): PendingIntent {
        val intent = Intent(context, AlarmReceiver::class.java).setAction(Actions.QUIET)
        return PendingIntent.getBroadcast(
            context,
            42,
            intent,
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
        )
    }

    private fun clockMillis(date: LocalDate, clock: String, zone: ZoneId): Long? {
        if (clock.length != 5 || clock[2] != ':') return null
        val hour = clock.substring(0, 2).toIntOrNull() ?: return null
        val minute = clock.substring(3, 5).toIntOrNull() ?: return null
        if (hour !in 0..23 || minute !in 0..59) return null
        return date.atTime(hour, minute).atZone(zone).toInstant().toEpochMilli()
    }

    private fun resolveOverlaps(windows: List<QuietWindow>): List<QuietWindow> {
        if (windows.isEmpty()) return windows
        val resolved = ArrayList<QuietWindow>()
        resolved.add(windows.first())
        for (window in windows.drop(1)) {
            val previous = resolved.last()
            if (window.fadeStart >= previous.fadeEnd) {
                resolved.add(window)
                continue
            }
            val cut = if (window.fadeStart <= previous.quietEnd) window.fadeStart else window.fadeStart
            resolved[resolved.lastIndex] = if (window.fadeStart <= previous.quietEnd) {
                previous.copy(quietEnd = cut, fadeEnd = cut)
            } else {
                previous.copy(fadeEnd = window.fadeStart)
            }
            resolved.add(window)
        }
        return resolved
    }
}
