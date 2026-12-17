"""Diyanet namaz vakitleri.

Yayınlanan Diyanet cetveli, fecir 18° ve yatsı 17° açılarıyla ve standart
gölge katsayısıyla (ikindi) hesaplanan vakte küçük dakika düzeltmeleri
uygulanınca çıkar. Bu düzeltmeler Aladhan yöntem 13 ile aynıdır ve İstanbul
için resmi cetvelle en fazla bir dakika oynar.

İnternet varsa ayın vakitleri bir kez indirilip saklanır. Yoksa aynı hesap
bu bilgisayarda yapılır.
"""

from __future__ import annotations

import json
import math
import urllib.error
import urllib.parse
import urllib.request
from datetime import date, datetime, timedelta
from pathlib import Path

PRAYERS: tuple[tuple[str, str], ...] = (
    ("fajr", "Sabah"),
    ("dhuhr", "Öğle"),
    ("asr", "İkindi"),
    ("maghrib", "Akşam"),
    ("isha", "Yatsı"),
)
PRAYER_LABELS = dict(PRAYERS)

FAJR_ANGLE = 18.0
ISHA_ANGLE = 17.0
ASR_FACTOR = 1.0
OFFSETS_MINUTES = {
    "fajr": 0,
    "sunrise": -7,
    "dhuhr": 5,
    "asr": 4,
    "sunset": 7,
    "maghrib": 7,
    "isha": 0,
}

_KEYS = ("fajr", "sunrise", "dhuhr", "asr", "sunset", "maghrib", "isha")


def prayer_label(key: str) -> str:
    return PRAYER_LABELS.get(key, key)


def timezone_hours(day: date) -> float:
    """Bilgisayar saat diliminin o gün öğlenki saat farkı."""
    local_noon = datetime(day.year, day.month, day.day, 12, 0)
    offset = local_noon.astimezone().utcoffset()
    if offset is None:
        return 3.0
    return offset.total_seconds() / 3600.0


def calculate_prayer_times(
    latitude: float,
    longitude: float,
    day: date,
    tz_hours: float | None = None,
) -> dict[str, str]:
    """Beş vakit için yerel saat, 'SS:DD' biçiminde."""
    if tz_hours is None:
        tz_hours = timezone_hours(day)
    julian = _julian(day.year, day.month, day.day) - longitude / (15.0 * 24.0)
    portion = {
        "fajr": 5 / 24,
        "sunrise": 6 / 24,
        "dhuhr": 12 / 24,
        "asr": 13 / 24,
        "sunset": 18 / 24,
        "maghrib": 18 / 24,
        "isha": 18 / 24,
    }
    times = _prayer_times(latitude, julian, portion)
    shift = tz_hours - longitude / 15.0
    for key in times:
        times[key] += shift
    _adjust_high_latitudes(times)
    times["maghrib"] = times["sunset"]
    for key, minutes in OFFSETS_MINUTES.items():
        times[key] += minutes / 60.0
    return {key: _format_hour(times[key]) for key, _label in PRAYERS}


def parse_calendar(payload: dict) -> dict[str, dict[str, str]]:
    """Aladhan aylık yanıtını ISO gün -> vakit sözlüğüne çevirir."""
    days: dict[str, dict[str, str]] = {}
    for item in payload.get("data") or []:
        gregorian = ((item.get("date") or {}).get("gregorian") or {}).get("date") or ""
        parts = str(gregorian).split("-")
        if len(parts) != 3:
            continue
        iso = f"{int(parts[2]):04d}-{int(parts[1]):02d}-{int(parts[0]):02d}"
        timings = item.get("timings") or {}
        parsed: dict[str, str] = {}
        for key, source in (
            ("fajr", "Fajr"),
            ("dhuhr", "Dhuhr"),
            ("asr", "Asr"),
            ("maghrib", "Maghrib"),
            ("isha", "Isha"),
        ):
            raw = timings.get(source)
            if not raw:
                continue
            clock = str(raw).split(" ", 1)[0][:5]
            if len(clock) == 5 and clock[2] == ":":
                parsed[key] = clock
        if len(parsed) == 5:
            days[iso] = parsed
    return days


class _AladhanRedirect(urllib.request.HTTPRedirectHandler):
    """Vakit sunucusundan başka bir adrese veya şifresiz bağlantıya gitme."""

    def redirect_request(self, req, fp, code, msg, headers, newurl):
        parsed = urllib.parse.urlparse(newurl)
        host = (parsed.hostname or "").lower()
        if parsed.scheme != "https" or host != "api.aladhan.com":
            return None
        return super().redirect_request(req, fp, code, msg, headers, newurl)


_OPENER = urllib.request.build_opener(_AladhanRedirect)


def fetch_month(year: int, month: int, latitude: float, longitude: float) -> dict[str, dict[str, str]] | None:
    if not (2000 <= year <= 2100 and 1 <= month <= 12):
        return None
    if not (-90.0 <= latitude <= 90.0 and -180.0 <= longitude <= 180.0):
        return None
    url = (
        "https://api.aladhan.com/v1/calendar/"
        f"{year}/{month}?latitude={latitude:.5f}&longitude={longitude:.5f}&method=13"
    )
    request = urllib.request.Request(url, headers={"User-Agent": "OnceEzan/1.0", "Accept": "application/json"})
    try:
        with _OPENER.open(request, timeout=12) as response:
            final = urllib.parse.urlparse(response.geturl())
            if final.scheme != "https" or (final.hostname or "").lower() != "api.aladhan.com":
                return None
            payload = json.loads(response.read(1_048_576).decode("utf-8"))
    except (urllib.error.URLError, TimeoutError, json.JSONDecodeError, OSError, ValueError):
        return None
    if payload.get("code") not in (200, "200"):
        return None
    days = parse_calendar(payload)
    return days or None


class TimesService:
    """Günlük vakitler. İndirilen ay önbellekte durur, yoksa hesaplanır."""

    def __init__(self, cache_path: Path):
        self.cache_path = cache_path
        self.source = "hesap"
        self._cache = self._read()

    def has_remote(self, day: date, latitude: float, longitude: float) -> bool:
        return self._cached_day(day, latitude, longitude) is not None

    def day_times(self, day: date, latitude: float, longitude: float) -> dict[str, str]:
        cached = self._cached_day(day, latitude, longitude)
        if cached is not None:
            self.source = "diyanet"
            return cached
        self.source = "hesap"
        return calculate_prayer_times(latitude, longitude, day)

    def ensure_remote(self, day: date, latitude: float, longitude: float, force: bool = False) -> bool:
        changed = False
        probes = (day - timedelta(days=1), day, day + timedelta(days=1))
        seen: set[str] = set()
        for probe in probes:
            month_key = f"{probe.year:04d}-{probe.month:02d}"
            if month_key in seen:
                continue
            seen.add(month_key)
            if not force and self._month_ready(month_key, latitude, longitude):
                continue
            downloaded = fetch_month(probe.year, probe.month, latitude, longitude)
            if not downloaded:
                continue
            self._store_month(latitude, longitude, month_key, downloaded)
            changed = True
            force = False
        if changed:
            self.source = "diyanet"
        return changed

    def _cached_day(self, day: date, latitude: float, longitude: float) -> dict[str, str] | None:
        if not self._same_place(latitude, longitude):
            return None
        month = self._cache.get("months", {}).get(f"{day.year:04d}-{day.month:02d}", {})
        times = month.get(day.isoformat())
        if isinstance(times, dict) and len(times) == 5:
            return {key: str(times[key]) for key, _label in PRAYERS}
        return None

    def _month_ready(self, month_key: str, latitude: float, longitude: float) -> bool:
        if not self._same_place(latitude, longitude):
            return False
        month = self._cache.get("months", {}).get(month_key)
        return isinstance(month, dict) and len(month) >= 28

    def _same_place(self, latitude: float, longitude: float) -> bool:
        try:
            return abs(float(self._cache.get("lat")) - latitude) < 0.02 and abs(
                float(self._cache.get("lon")) - longitude
            ) < 0.02
        except (TypeError, ValueError):
            return False

    def _store_month(self, latitude: float, longitude: float, month_key: str, days: dict[str, dict[str, str]]) -> None:
        if not self._same_place(latitude, longitude):
            self._cache = {"lat": round(latitude, 5), "lon": round(longitude, 5), "months": {}}
        self._cache.setdefault("months", {})[month_key] = days
        self._write()

    def _read(self) -> dict:
        try:
            with self.cache_path.open("r", encoding="utf-8") as handle:
                text = handle.read(2_000_000)
            if len(text) >= 2_000_000:
                return {}
            data = json.loads(text)
        except (OSError, json.JSONDecodeError, ValueError):
            return {}
        return data if isinstance(data, dict) else {}

    def _write(self) -> None:
        self.cache_path.parent.mkdir(parents=True, exist_ok=True)
        temporary = self.cache_path.with_suffix(".tmp")
        temporary.write_text(json.dumps(self._cache, ensure_ascii=False), encoding="utf-8")
        temporary.replace(self.cache_path)


def _julian(year: int, month: int, day: int) -> float:
    if month <= 2:
        year -= 1
        month += 12
    century = math.floor(year / 100)
    gregorian = 2 - century + math.floor(century / 4)
    return (
        math.floor(365.25 * (year + 4716))
        + math.floor(30.6001 * (month + 1))
        + day
        + gregorian
        - 1524.5
    )


def _prayer_times(latitude: float, julian: float, portion: dict[str, float]) -> dict[str, float]:
    def sun_angle(angle: float, moment: float, direction: str | None = None) -> float:
        declination = _sun_position(julian + moment)[0]
        noon = _midday(julian, moment)
        cosine = (
            -_sin(angle) - _sin(declination) * _sin(latitude)
        ) / (_cos(declination) * _cos(latitude))
        try:
            hours = _arccos(cosine) / 15.0
        except ValueError:
            return float("nan")
        return noon + (-hours if direction == "ccw" else hours)

    def asr(moment: float) -> float:
        declination = _sun_position(julian + moment)[0]
        angle = -_arccot(ASR_FACTOR + _tan(abs(latitude - declination)))
        return sun_angle(angle, moment)

    return {
        "fajr": sun_angle(FAJR_ANGLE, portion["fajr"], "ccw"),
        "sunrise": sun_angle(0.833, portion["sunrise"], "ccw"),
        "dhuhr": _midday(julian, portion["dhuhr"]),
        "asr": asr(portion["asr"]),
        "sunset": sun_angle(0.833, portion["sunset"]),
        "maghrib": sun_angle(0.0, portion["maghrib"]),
        "isha": sun_angle(ISHA_ANGLE, portion["isha"]),
    }


def _adjust_high_latitudes(times: dict[str, float]) -> None:
    night = _fix_hour(times["sunrise"] - times["sunset"])

    def pull(value: float, base: float, angle: float, direction: str | None = None) -> float:
        portion = night * angle / 60.0
        gap = _fix_hour(base - value) if direction == "ccw" else _fix_hour(value - base)
        if math.isnan(value) or gap > portion:
            return base + (-portion if direction == "ccw" else portion)
        return value

    times["fajr"] = pull(times["fajr"], times["sunrise"], FAJR_ANGLE, "ccw")
    times["isha"] = pull(times["isha"], times["sunset"], ISHA_ANGLE)
    times["maghrib"] = pull(times["maghrib"], times["sunset"], 0.0)


def _sun_position(julian: float) -> tuple[float, float]:
    days = julian - 2451545.0
    anomaly = _fix_angle(357.529 + 0.98560028 * days)
    mean_longitude = _fix_angle(280.459 + 0.98564736 * days)
    ecliptic = _fix_angle(mean_longitude + 1.915 * _sin(anomaly) + 0.020 * _sin(2 * anomaly))
    obliquity = 23.439 - 0.00000036 * days
    right_ascension = _arctan2(_cos(obliquity) * _sin(ecliptic), _cos(ecliptic)) / 15.0
    equation = mean_longitude / 15.0 - _fix_hour(right_ascension)
    declination = _arcsin(_sin(obliquity) * _sin(ecliptic))
    return declination, equation


def _midday(julian: float, moment: float) -> float:
    equation = _sun_position(julian + moment)[1]
    return _fix_hour(12.0 - equation)


def _format_hour(value: float) -> str:
    if math.isnan(value):
        return "--:--"
    value = _fix_hour(value + 0.5 / 60.0)
    hours = math.floor(value)
    minutes = math.floor((value - hours) * 60.0)
    return f"{int(hours) % 24:02d}:{int(minutes):02d}"


def _fix_angle(angle: float) -> float:
    return _fix(angle, 360.0)


def _fix_hour(hour: float) -> float:
    return _fix(hour, 24.0)


def _fix(value: float, span: float) -> float:
    if math.isnan(value):
        return value
    value -= span * math.floor(value / span)
    return value + span if value < 0 else value


def _sin(degrees: float) -> float:
    return math.sin(math.radians(degrees))


def _cos(degrees: float) -> float:
    return math.cos(math.radians(degrees))


def _tan(degrees: float) -> float:
    return math.tan(math.radians(degrees))


def _arcsin(value: float) -> float:
    return math.degrees(math.asin(value))


def _arccos(value: float) -> float:
    return math.degrees(math.acos(value))


def _arctan2(y: float, x: float) -> float:
    return math.degrees(math.atan2(y, x))


def _arccot(value: float) -> float:
    return math.degrees(math.atan(1.0 / value))
