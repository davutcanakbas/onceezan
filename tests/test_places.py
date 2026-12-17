import unittest
from pathlib import Path

from onceezan.places import Places, tr_sort_key


class PlacesTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.places = Places.load(Path(__file__).resolve().parents[1] / "onceezan" / "data" / "places.json")

    def test_dataset_covers_provinces_and_districts(self):
        self.assertGreaterEqual(len(self.places.iller), 81)
        self.assertGreater(len(self.places.districts), 900)
        self.assertLess(tr_sort_key("Çanakkale"), tr_sort_key("Denizli"))
        self.assertLess(tr_sort_key("Iğdır"), tr_sort_key("İstanbul"))

    def test_nearest_district_for_kadikoy(self):
        district = self.places.nearest(40.990, 29.030)
        self.assertIsNotNone(district)
        self.assertEqual(district.il, "İstanbul")
        self.assertEqual(district.ilce, "Kadıköy")

    def test_find_is_tolerant_of_typing(self):
        district = self.places.find("istanbul", "kadıköy")
        self.assertIsNotNone(district)
        self.assertEqual(district.ilce, "Kadıköy")


if __name__ == "__main__":
    unittest.main()
