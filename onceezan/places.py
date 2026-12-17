"""Türkiye il ve ilçe listesi."""

from __future__ import annotations

import json
import math
from dataclasses import dataclass
from pathlib import Path

_ORDER = {char: index for index, char in enumerate("abcçdefgğhıijklmnoöprsştuüvyz")}


def tr_lower(text: str) -> str:
    return text.replace("İ", "i").replace("I", "ı").lower()


def tr_sort_key(text: str) -> tuple[int, ...]:
    return tuple(_ORDER.get(char, 100 + ord(char)) for char in tr_lower(text))


@dataclass(frozen=True)
class District:
    il: str
    ilce: str
    lat: float
    lon: float

    @property
    def label(self) -> str:
        return f"{self.ilce}, {self.il}"


class Places:
    def __init__(self, districts: list[District]):
        self.districts = districts
        grouped: dict[str, list[District]] = {}
        for district in districts:
            grouped.setdefault(district.il, []).append(district)
        for name in grouped:
            grouped[name].sort(key=lambda item: tr_sort_key(item.ilce))
        self.by_il = grouped
        self.iller = sorted(grouped, key=tr_sort_key)

    @classmethod
    def load(cls, path: Path) -> Places:
        raw = json.loads(path.read_text(encoding="utf-8"))
        districts = [
            District(item["il"], item["ilce"], float(item["lat"]), float(item["lon"]))
            for item in raw
        ]
        return cls(districts)

    def ilceler(self, il: str) -> list[str]:
        return [item.ilce for item in self.by_il.get(il, [])]

    def find(self, il: str, ilce: str) -> District | None:
        wanted_il = tr_lower(il.strip())
        wanted_ilce = tr_lower(ilce.strip())
        for province, districts in self.by_il.items():
            if tr_lower(province) != wanted_il:
                continue
            for district in districts:
                if tr_lower(district.ilce) == wanted_ilce:
                    return district
        return None

    def nearest(self, latitude: float, longitude: float) -> District | None:
        if not self.districts:
            return None
        best: District | None = None
        best_distance = float("inf")
        lat_scale = math.cos(math.radians(latitude))
        for district in self.districts:
            north = (district.lat - latitude) * 111.0
            east = (district.lon - longitude) * 111.0 * lat_scale
            distance = north * north + east * east
            if distance < best_distance:
                best_distance = distance
                best = district
        return best
