import unittest
from datetime import date, datetime, time

from onceezan.scheduler import active_window, build_windows, next_ezan, phase_at


class SchedulerTests(unittest.TestCase):
    def setUp(self):
        self.day = date(2026, 12, 17)
        self.days = {
            self.day: {
                "fajr": time(6, 44),
                "dhuhr": time(13, 5),
                "asr": time(15, 24),
                "maghrib": time(17, 44),
                "isha": time(19, 11),
            }
        }

    def _windows(self, **overrides):
        options = dict(
            days=self.days,
            enabled_prayers={key: True for key in self.days[self.day]},
            fade_down_seconds=90,
            quiet_minutes=6,
            fade_up_seconds=50,
        )
        options.update(overrides)
        return build_windows(**options)

    def test_fade_starts_before_ezan_and_silence_covers_the_call(self):
        window = next(item for item in self._windows() if item.prayer == "dhuhr")
        self.assertEqual(window.quiet_start, datetime(2026, 12, 17, 13, 5))
        self.assertEqual(window.fade_start, datetime(2026, 12, 17, 13, 3, 30))
        self.assertEqual(window.quiet_end, datetime(2026, 12, 17, 13, 11))
        self.assertEqual(window.fade_end, datetime(2026, 12, 17, 13, 11, 50))

    def test_phases(self):
        window = next(item for item in self._windows() if item.prayer == "dhuhr")
        self.assertEqual(phase_at(window, datetime(2026, 12, 17, 13, 4)), "down")
        self.assertEqual(phase_at(window, datetime(2026, 12, 17, 13, 5)), "quiet")
        self.assertEqual(phase_at(window, datetime(2026, 12, 17, 13, 11)), "up")
        self.assertIsNone(phase_at(window, datetime(2026, 12, 17, 13, 12)))

    def test_disabled_and_skipped_prayers_are_left_out(self):
        enabled = {key: key != "asr" for key in self.days[self.day]}
        windows = self._windows(enabled_prayers=enabled, skip="2026-12-17:fajr")
        names = [item.prayer for item in windows]
        self.assertNotIn("asr", names)
        self.assertNotIn("fajr", names)
        self.assertIn("dhuhr", names)

    def test_next_ezan_and_active_window(self):
        windows = self._windows()
        moment = datetime(2026, 12, 17, 13, 6)
        phase, window = active_window(windows, moment)
        self.assertEqual(phase, "quiet")
        self.assertEqual(window.prayer, "dhuhr")
        upcoming = next_ezan(windows, moment)
        self.assertEqual(upcoming.prayer, "asr")

    def test_stop_joins_without_clobbering_thread_stop(self):
        from onceezan.scheduler import Plan, Scheduler

        scheduler = Scheduler(
            lambda now: Plan(enabled=False, located=False, windows=()),
            audio=None,
            on_status=lambda *args: None,
        )
        scheduler.start()
        scheduler.stop()
        scheduler.join(timeout=2)
        self.assertFalse(scheduler.is_alive())


if __name__ == "__main__":
    unittest.main()
