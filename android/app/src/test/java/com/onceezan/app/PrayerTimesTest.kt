package com.onceezan.app

import org.junit.Assert.assertEquals
import org.junit.Test

class PrayerTimesTest {
    @Test
    fun matchesWindowsFixtures() {
        val cases = listOf(
            Quad(41.0082, 28.9784, 2026, 12, 17, mapOf("fajr" to "06:44", "dhuhr" to "13:05", "asr" to "15:24", "maghrib" to "17:44", "isha" to "19:11")),
            Quad(41.0082, 28.9784, 2026, 12, 16, mapOf("fajr" to "06:43", "dhuhr" to "13:05", "asr" to "15:23", "maghrib" to "17:44", "isha" to "19:11")),
            Quad(41.0082, 28.9784, 2026, 6, 21, mapOf("fajr" to "03:24", "dhuhr" to "13:11", "asr" to "17:11", "maghrib" to "20:47", "isha" to "22:38")),
            Quad(38.5010, 43.3730, 2026, 12, 17, mapOf("fajr" to "05:42", "dhuhr" to "12:08", "asr" to "14:33", "maghrib" to "16:54", "isha" to "18:17")),
            Quad(36.8969, 30.7133, 2026, 6, 21, mapOf("fajr" to "03:46", "dhuhr" to "13:04", "asr" to "16:55", "maghrib" to "20:27", "isha" to "22:05")),
            Quad(39.9334, 32.8597, 2026, 12, 17, mapOf("fajr" to "06:27", "dhuhr" to "12:50", "asr" to "15:11", "maghrib" to "17:32", "isha" to "18:57")),
        )
        for (item in cases) {
            assertEquals(
                item.expected,
                PrayerTimes.calculate(item.lat, item.lon, item.year, item.month, item.day, 3.0),
            )
        }
    }

    private data class Quad(
        val lat: Double,
        val lon: Double,
        val year: Int,
        val month: Int,
        val day: Int,
        val expected: Map<String, String>,
    )
}
