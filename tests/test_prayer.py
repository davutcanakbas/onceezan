import unittest
from datetime import date

from onceezan.prayer import calculate_prayer_times, fetch_month, parse_calendar


class PrayerTests(unittest.TestCase):
    def test_matches_diyanet_method_for_several_cities(self):
        cases = [
            (
                41.0082,
                28.9784,
                date(2026, 12, 17),
                {"fajr": "06:44", "dhuhr": "13:05", "asr": "15:24", "maghrib": "17:44", "isha": "19:11"},
            ),
            (
                41.0082,
                28.9784,
                date(2026, 12, 16),
                {"fajr": "06:43", "dhuhr": "13:05", "asr": "15:23", "maghrib": "17:44", "isha": "19:11"},
            ),
            (
                41.0082,
                28.9784,
                date(2026, 6, 21),
                {"fajr": "03:24", "dhuhr": "13:11", "asr": "17:11", "maghrib": "20:47", "isha": "22:38"},
            ),
            (
                38.5010,
                43.3730,
                date(2026, 12, 17),
                {"fajr": "05:42", "dhuhr": "12:08", "asr": "14:33", "maghrib": "16:54", "isha": "18:17"},
            ),
            (
                36.8969,
                30.7133,
                date(2026, 6, 21),
                {"fajr": "03:46", "dhuhr": "13:04", "asr": "16:55", "maghrib": "20:27", "isha": "22:05"},
            ),
            (
                39.9334,
                32.8597,
                date(2026, 12, 17),
                {"fajr": "06:27", "dhuhr": "12:50", "asr": "15:11", "maghrib": "17:32", "isha": "18:57"},
            ),
        ]
        for latitude, longitude, day, expected in cases:
            with self.subTest(day=day, latitude=latitude):
                self.assertEqual(calculate_prayer_times(latitude, longitude, day, tz_hours=3), expected)

    def test_fetch_rejects_coordinates_outside_earth(self):
        self.assertIsNone(fetch_month(2026, 12, 120.0, 29.0))
        self.assertIsNone(fetch_month(1990, 12, 41.0, 29.0))

    def test_parse_calendar_strips_timezone_suffix(self):
        payload = {
            "data": [
                {
                    "timings": {
                        "Fajr": "06:44 (TRT)",
                        "Dhuhr": "13:05",
                        "Asr": "15:24",
                        "Maghrib": "17:44",
                        "Isha": "19:11",
                    },
                    "date": {"gregorian": {"date": "17-12-2026"}},
                }
            ]
        }
        self.assertEqual(
            parse_calendar(payload),
            {"2026-12-17": {"fajr": "06:44", "dhuhr": "13:05", "asr": "15:24", "maghrib": "17:44", "isha": "19:11"}},
        )


if __name__ == "__main__":
    unittest.main()
