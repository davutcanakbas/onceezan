import unittest

from onceezan.audio import fade_scalar


class FadeTests(unittest.TestCase):
    def test_endpoints_and_downward_curve(self):
        self.assertAlmostEqual(fade_scalar(0.8, 0.0, 0.0), 0.8, places=3)
        self.assertEqual(fade_scalar(0.8, 0.0, 1.0), 0.0)
        previous = fade_scalar(0.8, 0.0, 0.0)
        for step in range(1, 11):
            current = fade_scalar(0.8, 0.0, step / 10)
            self.assertLessEqual(current, previous + 1e-9)
            previous = current

    def test_fade_up_reaches_the_saved_level(self):
        self.assertEqual(fade_scalar(0.0, 0.64, 0.0), 0.0)
        self.assertAlmostEqual(fade_scalar(0.0, 0.64, 1.0), 0.64, places=3)
        previous = 0.0
        for step in range(1, 11):
            current = fade_scalar(0.0, 0.64, step / 10)
            self.assertGreaterEqual(current, previous - 1e-9)
            previous = current


if __name__ == "__main__":
    unittest.main()
