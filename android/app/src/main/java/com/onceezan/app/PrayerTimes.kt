package com.onceezan.app

import java.util.Calendar
import java.util.TimeZone
import kotlin.math.PI
import kotlin.math.abs
import kotlin.math.acos
import kotlin.math.asin
import kotlin.math.atan
import kotlin.math.atan2
import kotlin.math.cos
import kotlin.math.floor
import kotlin.math.sin
import kotlin.math.tan

object PrayerTimes {
    val keys = listOf("fajr", "dhuhr", "asr", "maghrib", "isha")
    private const val fajrAngle = 18.0
    private const val ishaAngle = 17.0
    private const val asrFactor = 1.0
    private val offsets = mapOf(
        "fajr" to 0.0,
        "sunrise" to -7.0,
        "dhuhr" to 5.0,
        "asr" to 4.0,
        "sunset" to 7.0,
        "maghrib" to 7.0,
        "isha" to 0.0,
    )

    fun calculate(
        latitude: Double,
        longitude: Double,
        year: Int,
        month: Int,
        day: Int,
        tzHours: Double = timezoneHours(year, month, day),
    ): Map<String, String> {
        val julian = julian(year, month, day) - longitude / (15.0 * 24.0)
        val portion = mapOf(
            "fajr" to 5.0 / 24.0,
            "sunrise" to 6.0 / 24.0,
            "dhuhr" to 12.0 / 24.0,
            "asr" to 13.0 / 24.0,
            "sunset" to 18.0 / 24.0,
            "maghrib" to 18.0 / 24.0,
            "isha" to 18.0 / 24.0,
        )
        val times = prayerHours(latitude, julian, portion).toMutableMap()
        val shift = tzHours - longitude / 15.0
        for (key in times.keys) {
            times[key] = times.getValue(key) + shift
        }
        adjustHighLatitudes(times)
        times["maghrib"] = times.getValue("sunset")
        for ((key, minutes) in offsets) {
            times[key] = times.getValue(key) + minutes / 60.0
        }
        return keys.associateWith { formatHour(times.getValue(it)) }
    }

    fun timezoneHours(year: Int, month: Int, day: Int): Double {
        val zone = TimeZone.getDefault()
        val calendar = Calendar.getInstance(zone)
        calendar.set(year, month - 1, day, 12, 0, 0)
        calendar.set(Calendar.MILLISECOND, 0)
        return zone.getOffset(calendar.timeInMillis) / 3_600_000.0
    }

    private fun prayerHours(latitude: Double, julian: Double, portion: Map<String, Double>): Map<String, Double> {
        fun sunAngle(angle: Double, moment: Double, ccw: Boolean): Double {
            val declination = sunPosition(julian + moment).first
            val noon = midday(julian, moment)
            val denominator = cosD(declination) * cosD(latitude)
            if (abs(denominator) < 1e-12) return Double.NaN
            val cosine = (-sinD(angle) - sinD(declination) * sinD(latitude)) / denominator
            if (cosine < -1.0 || cosine > 1.0) return Double.NaN
            val hours = acosD(cosine) / 15.0
            return noon + if (ccw) -hours else hours
        }

        fun asr(moment: Double): Double {
            val declination = sunPosition(julian + moment).first
            val angle = -acotD(asrFactor + tanD(abs(latitude - declination)))
            return sunAngle(angle, moment, false)
        }

        return mapOf(
            "fajr" to sunAngle(fajrAngle, portion.getValue("fajr"), true),
            "sunrise" to sunAngle(0.833, portion.getValue("sunrise"), true),
            "dhuhr" to midday(julian, portion.getValue("dhuhr")),
            "asr" to asr(portion.getValue("asr")),
            "sunset" to sunAngle(0.833, portion.getValue("sunset"), false),
            "maghrib" to sunAngle(0.0, portion.getValue("maghrib"), false),
            "isha" to sunAngle(ishaAngle, portion.getValue("isha"), false),
        )
    }

    private fun adjustHighLatitudes(times: MutableMap<String, Double>) {
        val night = fixHour(times.getValue("sunrise") - times.getValue("sunset"))
        fun pull(value: Double, base: Double, angle: Double, ccw: Boolean): Double {
            val portion = night * angle / 60.0
            val gap = if (ccw) fixHour(base - value) else fixHour(value - base)
            if (value.isNaN() || gap > portion) {
                return base + if (ccw) -portion else portion
            }
            return value
        }
        times["fajr"] = pull(times.getValue("fajr"), times.getValue("sunrise"), fajrAngle, true)
        times["isha"] = pull(times.getValue("isha"), times.getValue("sunset"), ishaAngle, false)
        times["maghrib"] = pull(times.getValue("maghrib"), times.getValue("sunset"), 0.0, false)
    }

    private fun sunPosition(julianDay: Double): Pair<Double, Double> {
        val days = julianDay - 2_451_545.0
        val anomaly = fixAngle(357.529 + 0.98560028 * days)
        val meanLongitude = fixAngle(280.459 + 0.98564736 * days)
        val ecliptic = fixAngle(meanLongitude + 1.915 * sinD(anomaly) + 0.020 * sinD(2 * anomaly))
        val obliquity = 23.439 - 0.00000036 * days
        val rightAscension = atan2D(cosD(obliquity) * sinD(ecliptic), cosD(ecliptic)) / 15.0
        val equation = meanLongitude / 15.0 - fixHour(rightAscension)
        val declination = asinD(sinD(obliquity) * sinD(ecliptic))
        return declination to equation
    }

    private fun midday(julianDay: Double, moment: Double): Double {
        return fixHour(12.0 - sunPosition(julianDay + moment).second)
    }

    private fun formatHour(value: Double): String {
        if (value.isNaN()) return "--:--"
        val fixed = fixHour(value + 0.5 / 60.0)
        val hours = floor(fixed).toInt()
        val minutes = floor((fixed - hours) * 60.0).toInt()
        return "%02d:%02d".format(hours % 24, minutes)
    }

    private fun julian(year: Int, month: Int, day: Int): Double {
        var y = year
        var m = month
        if (m <= 2) {
            y -= 1
            m += 12
        }
        val century = floor(y / 100.0)
        val gregorian = 2 - century + floor(century / 4.0)
        return floor(365.25 * (y + 4716)) + floor(30.6001 * (m + 1)) + day + gregorian - 1524.5
    }

    private fun fixAngle(angle: Double) = fix(angle, 360.0)
    private fun fixHour(hour: Double) = fix(hour, 24.0)

    private fun fix(value: Double, span: Double): Double {
        if (value.isNaN()) return value
        var next = value - span * floor(value / span)
        if (next < 0) next += span
        return next
    }

    private fun sinD(degrees: Double) = sin(degrees * PI / 180.0)
    private fun cosD(degrees: Double) = cos(degrees * PI / 180.0)
    private fun tanD(degrees: Double) = tan(degrees * PI / 180.0)
    private fun asinD(value: Double) = asin(value) * 180.0 / PI
    private fun acosD(value: Double) = acos(value) * 180.0 / PI
    private fun atan2D(y: Double, x: Double) = atan2(y, x) * 180.0 / PI
    private fun acotD(value: Double) = atan(1.0 / value) * 180.0 / PI
}
