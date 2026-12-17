package com.onceezan.app

import android.content.Context

class Prefs(context: Context) {
    private val prefs = context.applicationContext.getSharedPreferences(NAME, Context.MODE_PRIVATE)

    var mode: String
        get() = prefs.getString("mode", "") ?: ""
        set(value) = prefs.edit().putString("mode", value.take(16)).apply()

    var il: String
        get() = prefs.getString("il", "") ?: ""
        set(value) = prefs.edit().putString("il", value.take(40)).apply()

    var ilce: String
        get() = prefs.getString("ilce", "") ?: ""
        set(value) = prefs.edit().putString("ilce", value.take(40)).apply()

    var latitude: Double?
        get() = coord("lat", -90.0, 90.0)
        set(value) = putCoord("lat", value)

    var longitude: Double?
        get() = coord("lon", -180.0, 180.0)
        set(value) = putCoord("lon", value)

    val located: Boolean
        get() = latitude != null && longitude != null

    var fadeDownSeconds: Int
        get() = prefs.getInt("fade_down", 5).coerceIn(5, 180)
        set(value) = prefs.edit().putInt("fade_down", value.coerceIn(5, 180)).apply()

    var quietMinutes: Int
        get() = prefs.getInt("quiet", 2).coerceIn(1, 30)
        set(value) = prefs.edit().putInt("quiet", value.coerceIn(1, 30)).apply()

    var fadeUpSeconds: Int
        get() = prefs.getInt("fade_up", 5).coerceIn(5, 180)
        set(value) = prefs.edit().putInt("fade_up", value.coerceIn(5, 180)).apply()

    var enabled: Boolean
        get() = prefs.getBoolean("enabled", true)
        set(value) = prefs.edit().putBoolean("enabled", value).apply()

    var startOnBoot: Boolean
        get() = prefs.getBoolean("boot", true)
        set(value) = prefs.edit().putBoolean("boot", value).apply()

    var holding: Boolean
        get() = prefs.getBoolean("holding", false)
        set(value) = prefs.edit().putBoolean("holding", value).apply()

    var savedVolume: Int
        get() = prefs.getInt("saved_volume", -1)
        set(value) = prefs.edit().putInt("saved_volume", value).apply()

    fun prayerEnabled(key: String): Boolean = prefs.getBoolean("prayer_$key", true)

    fun setPrayerEnabled(key: String, enabled: Boolean) {
        if (key !in PrayerTimes.keys) return
        prefs.edit().putBoolean("prayer_$key", enabled).apply()
    }

    fun anyPrayerEnabled(): Boolean = PrayerTimes.keys.any { prayerEnabled(it) }

    private fun coord(name: String, low: Double, high: Double): Double? {
        val raw = prefs.getString(name, null) ?: return null
        val number = raw.toDoubleOrNull() ?: return null
        if (number !in low..high) return null
        return number
    }

    private fun putCoord(name: String, value: Double?) {
        val editor = prefs.edit()
        if (value == null || value.isNaN() || value.isInfinite()) {
            editor.remove(name)
        } else {
            editor.putString(name, value.toString())
        }
        editor.apply()
    }

    companion object {
        private const val NAME = "onceezan"
    }
}
