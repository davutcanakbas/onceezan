"""Ayarlar, uygulama klasörü ve Windows ile başlatma."""

from __future__ import annotations

import json
import logging
import os
import sys
import winreg
from dataclasses import dataclass, field
from pathlib import Path

from onceezan.prayer import PRAYERS

log = logging.getLogger("onceezan")

APP_DIR_NAME = "OnceEzan"
RUN_VALUE = "OnceEzan"


def app_dir() -> Path:
    base = Path(os.environ.get("APPDATA") or Path.home())
    path = base / APP_DIR_NAME
    path.mkdir(parents=True, exist_ok=True)
    return path


def config_path() -> Path:
    return app_dir() / "ayarlar.json"


def cache_path() -> Path:
    return app_dir() / "vakitler.json"


def log_path() -> Path:
    return app_dir() / "onceezan.log"


@dataclass
class Settings:
    location_mode: str = ""
    il: str = ""
    ilce: str = ""
    lat: float | None = None
    lon: float | None = None
    fade_down_seconds: int = 5
    quiet_minutes: int = 4
    fade_up_seconds: int = 5
    prayers: dict[str, bool] = field(default_factory=lambda: {key: True for key, _label in PRAYERS})
    start_with_windows: bool = True
    enabled: bool = True
    skip: str | None = None
    remembered_volume: float | None = None
    hint_shown: bool = False

    @property
    def located(self) -> bool:
        return self.lat is not None and self.lon is not None

    def to_dict(self) -> dict:
        return {
            "version": 1,
            "location_mode": self.location_mode,
            "il": self.il,
            "ilce": self.ilce,
            "lat": self.lat,
            "lon": self.lon,
            "fade_down_seconds": self.fade_down_seconds,
            "quiet_minutes": self.quiet_minutes,
            "fade_up_seconds": self.fade_up_seconds,
            "prayers": self.prayers,
            "start_with_windows": self.start_with_windows,
            "enabled": self.enabled,
            "skip": self.skip,
            "remembered_volume": self.remembered_volume,
            "hint_shown": self.hint_shown,
        }

    @classmethod
    def from_dict(cls, data: dict) -> Settings:
        prayers = {key: True for key, _label in PRAYERS}
        incoming = data.get("prayers")
        if isinstance(incoming, dict):
            for key, _label in PRAYERS:
                if key in incoming:
                    prayers[key] = bool(incoming[key])
        lat = _coord(data.get("lat"), -90.0, 90.0)
        lon = _coord(data.get("lon"), -180.0, 180.0)
        if lat is None or lon is None:
            lat = None
            lon = None
        remembered = _float_or_none(data.get("remembered_volume"))
        if remembered is not None:
            remembered = min(1.0, max(0.0, remembered))
        skip = data.get("skip")
        return cls(
            location_mode=str(data.get("location_mode") or ""),
            il=str(data.get("il") or ""),
            ilce=str(data.get("ilce") or ""),
            lat=lat,
            lon=lon,
            fade_down_seconds=_clamp(data.get("fade_down_seconds"), 5, 5, 180),
            quiet_minutes=_clamp(data.get("quiet_minutes"), 4, 3, 30),
            fade_up_seconds=_clamp(data.get("fade_up_seconds"), 5, 5, 180),
            prayers=prayers,
            start_with_windows=bool(data.get("start_with_windows", True)),
            enabled=bool(data.get("enabled", True)),
            skip=str(skip) if skip else None,
            remembered_volume=remembered,
            hint_shown=bool(data.get("hint_shown", False)),
        )


def load_settings(path: Path | None = None) -> Settings:
    target = path or config_path()
    try:
        data = json.loads(_read_capped(target, 256_000))
    except (OSError, json.JSONDecodeError, ValueError):
        return Settings()
    if not isinstance(data, dict):
        return Settings()
    return Settings.from_dict(data)


def save_settings(settings: Settings, path: Path | None = None) -> None:
    target = path or config_path()
    target.parent.mkdir(parents=True, exist_ok=True)
    temporary = target.with_suffix(".tmp")
    temporary.write_text(json.dumps(settings.to_dict(), ensure_ascii=False, indent=2), encoding="utf-8")
    temporary.replace(target)


def launch_command() -> str:
    if getattr(sys, "frozen", False):
        return f'"{Path(sys.executable).resolve()}"'
    python = Path(sys.executable)
    pythonw = python.with_name("pythonw.exe")
    runner = pythonw if pythonw.exists() else python
    script = Path(__file__).resolve().parents[1] / "OnceEzan.pyw"
    if not script.exists():
        script = Path(sys.argv[0]).resolve()
    return f'"{runner}" "{script}"'


def set_windows_startup(enabled: bool) -> None:
    try:
        key = winreg.OpenKey(
            winreg.HKEY_CURRENT_USER,
            r"Software\Microsoft\Windows\CurrentVersion\Run",
            0,
            winreg.KEY_SET_VALUE,
        )
    except OSError:
        log.exception("Başlangıç kaydı açılamadı")
        return
    with key:
        if enabled:
            winreg.SetValueEx(key, RUN_VALUE, 0, winreg.REG_SZ, launch_command())
        else:
            try:
                winreg.DeleteValue(key, RUN_VALUE)
            except FileNotFoundError:
                pass


def _clamp(value, default: int, low: int, high: int) -> int:
    try:
        number = int(value)
    except (TypeError, ValueError):
        return default
    return max(low, min(high, number))


def _float_or_none(value) -> float | None:
    if value is None or value == "":
        return None
    try:
        number = float(value)
    except (TypeError, ValueError):
        return None
    if number != number or number in (float("inf"), float("-inf")):
        return None
    return number


def _coord(value, low: float, high: float) -> float | None:
    number = _float_or_none(value)
    if number is None or not (low <= number <= high):
        return None
    return number


def _read_capped(path: Path, limit: int) -> str:
    with path.open("r", encoding="utf-8") as handle:
        text = handle.read(limit + 1)
    if len(text) > limit:
        raise ValueError("ayar dosyası beklenenden büyük")
    return text
