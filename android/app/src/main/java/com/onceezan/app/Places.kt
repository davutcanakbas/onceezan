package com.onceezan.app

import android.content.Context
import org.json.JSONArray
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.sin
import kotlin.math.sqrt

data class District(val il: String, val ilce: String, val lat: Double, val lon: Double)

object Places {
    fun load(context: Context): List<District> {
        val text = context.assets.open("places.json").bufferedReader(Charsets.UTF_8).use { it.readText() }
        val array = JSONArray(text)
        val list = ArrayList<District>(array.length())
        for (index in 0 until array.length()) {
            val item = array.optJSONObject(index) ?: continue
            val il = item.optString("il").trim().take(40)
            val ilce = item.optString("ilce").trim().take(40)
            if (il.isEmpty() || ilce.isEmpty() || item.isNull("lat") || item.isNull("lon")) continue
            val lat = item.optDouble("lat", Double.NaN)
            val lon = item.optDouble("lon", Double.NaN)
            if (lat !in -90.0..90.0 || lon !in -180.0..180.0) continue
            list.add(District(il, ilce, lat, lon))
        }
        return list
    }

    fun nearest(districts: List<District>, lat: Double, lon: Double): District? {
        return districts.minByOrNull { distance(lat, lon, it.lat, it.lon) }
    }

    private fun distance(lat1: Double, lon1: Double, lat2: Double, lon2: Double): Double {
        val radius = 6371.0
        val dLat = Math.toRadians(lat2 - lat1)
        val dLon = Math.toRadians(lon2 - lon1)
        val a = sin(dLat / 2) * sin(dLat / 2) +
            cos(Math.toRadians(lat1)) * cos(Math.toRadians(lat2)) * sin(dLon / 2) * sin(dLon / 2)
        return radius * 2 * atan2(sqrt(a), sqrt(1 - a))
    }
}
