package com.onceezan.app

import android.app.Application

class OnceApp : Application() {
    override fun onCreate() {
        super.onCreate()
        Schedule.recover(this)
        Schedule.schedule(this)
    }
}
