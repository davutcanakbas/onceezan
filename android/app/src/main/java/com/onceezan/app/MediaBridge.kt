package com.onceezan.app

import android.content.ComponentName
import android.content.Context
import android.media.session.MediaController
import android.media.session.MediaSession
import android.media.session.MediaSessionManager
import android.media.session.PlaybackState
import android.service.notification.NotificationListenerService
import android.service.notification.StatusBarNotification

/**
 * Bildirim yazısını, başlığını ve uygulamayı kaydetmez.
 * Yalnızca çalan oturumu durdurur, sonra aynı oturumu sürdürür.
 */
class MediaBridge : NotificationListenerService() {
    override fun onNotificationPosted(sbn: StatusBarNotification?) = Unit

    override fun onNotificationRemoved(sbn: StatusBarNotification?) = Unit

    companion object {
        private val paused = LinkedHashSet<MediaSession.Token>()

        fun pausePlaying(context: Context) {
            for (controller in sessions(context)) {
                if (controller.playbackState?.state != PlaybackState.STATE_PLAYING) continue
                controller.transportControls.pause()
                paused.add(controller.sessionToken)
            }
        }

        fun resume(context: Context) {
            for (controller in sessions(context)) {
                if (controller.sessionToken !in paused) continue
                if (controller.playbackState?.state == PlaybackState.STATE_PAUSED) {
                    controller.transportControls.play()
                }
            }
            paused.clear()
        }

        fun forget() {
            paused.clear()
        }

        private fun sessions(context: Context): List<MediaController> {
            val manager = context.getSystemService(MediaSessionManager::class.java) ?: return emptyList()
            val component = ComponentName(context, MediaBridge::class.java)
            return try {
                manager.getActiveSessions(component)
            } catch (_: SecurityException) {
                emptyList()
            }
        }
    }
}
