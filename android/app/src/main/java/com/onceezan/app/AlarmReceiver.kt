package com.onceezan.app

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent

class AlarmReceiver : BroadcastReceiver() {
    override fun onReceive(context: Context, intent: Intent?) {
        if (intent?.action != Actions.QUIET) return
        QuietService.start(context.applicationContext, Actions.QUIET)
    }
}
