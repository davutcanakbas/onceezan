import unittest
from pathlib import Path
from tempfile import TemporaryDirectory

from onceezan.config import Settings, load_settings, save_settings


class ConfigTests(unittest.TestCase):
    def test_roundtrip_and_clamps(self):
        with TemporaryDirectory() as folder:
            path = Path(folder) / "ayarlar.json"
            settings = Settings(
                il="İstanbul",
                ilce="Kadıköy",
                lat=40.99,
                lon=29.03,
                fade_down_seconds=999,
                quiet_minutes=1,
                location_mode="manual",
            )
            save_settings(settings, path)
            loaded = load_settings(path)
            self.assertEqual(loaded.il, "İstanbul")
            self.assertEqual(loaded.ilce, "Kadıköy")
            self.assertEqual(loaded.fade_down_seconds, 180)
            self.assertEqual(loaded.quiet_minutes, 3)
            self.assertTrue(loaded.located)
            self.assertTrue(loaded.prayers["asr"])


if __name__ == "__main__":
    unittest.main()
