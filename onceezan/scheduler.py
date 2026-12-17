"""Ezan penceresi: önce ses kısılır, ezanda susulur, sonra ses açılır."""

from __future__ import annotations

import logging
import threading
from dataclasses import dataclass, replace
from datetime import date, datetime, time, timedelta

log = logging.getLogger("onceezan")


@dataclass(frozen=True)
class QuietWindow:
    prayer: str
    day: date
    fade_start: datetime
    quiet_start: datetime
    quiet_end: datetime
    fade_end: datetime

    @property
    def key(self) -> str:
        return f"{self.day.isoformat()}:{self.prayer}"


@dataclass(frozen=True)
class Plan:
    enabled: bool
    located: bool
    windows: tuple[QuietWindow, ...]


def build_windows(
    days: dict[date, dict[str, time]],
    *,
    enabled_prayers: dict[str, bool],
    fade_down_seconds: int,
    quiet_minutes: int,
    fade_up_seconds: int,
    skip: str | None = None,
) -> tuple[QuietWindow, ...]:
    windows: list[QuietWindow] = []
    for day, times in days.items():
        for prayer, clock in times.items():
            if not enabled_prayers.get(prayer, False):
                continue
            key = f"{day.isoformat()}:{prayer}"
            if skip and skip == key:
                continue
            start = datetime.combine(day, clock)
            quiet_end = start + timedelta(minutes=quiet_minutes)
            windows.append(
                QuietWindow(
                    prayer=prayer,
                    day=day,
                    fade_start=start - timedelta(seconds=fade_down_seconds),
                    quiet_start=start,
                    quiet_end=quiet_end,
                    fade_end=quiet_end + timedelta(seconds=fade_up_seconds),
                )
            )
    windows.sort(key=lambda item: item.fade_start)
    return tuple(_resolve_overlaps(windows))


def phase_at(window: QuietWindow, moment: datetime) -> str | None:
    if window.fade_start <= moment < window.quiet_start:
        return "down"
    if window.quiet_start <= moment < window.quiet_end:
        return "quiet"
    if window.quiet_end <= moment < window.fade_end:
        return "up"
    return None


def active_window(windows: tuple[QuietWindow, ...] | list[QuietWindow], moment: datetime):
    for window in windows:
        phase = phase_at(window, moment)
        if phase:
            return phase, window
    return None, None


def next_ezan(windows: tuple[QuietWindow, ...] | list[QuietWindow], moment: datetime) -> QuietWindow | None:
    for window in windows:
        if window.quiet_start > moment:
            return window
    return None


def _resolve_overlaps(windows: list[QuietWindow]) -> list[QuietWindow]:
    if not windows:
        return []
    resolved = [windows[0]]
    for window in windows[1:]:
        previous = resolved[-1]
        if window.fade_start >= previous.fade_end:
            resolved.append(window)
            continue
        if window.fade_start <= previous.quiet_end:
            resolved[-1] = replace(previous, quiet_end=window.fade_start, fade_end=window.fade_start)
        else:
            resolved[-1] = replace(previous, fade_end=window.fade_start)
        resolved.append(window)
    return resolved


class Scheduler(threading.Thread):
    """Uyku arasında uyanıp yalnızca sıradaki işi yapar."""

    def __init__(self, plan_provider, audio, on_status):
        super().__init__(name="onceezan-scheduler", daemon=True)
        self._plan_provider = plan_provider
        self._audio = audio
        self._on_status = on_status
        self._halt = threading.Event()
        self._wake = threading.Event()
        self._lock = threading.Lock()
        self._phase: str | None = None
        self._window: QuietWindow | None = None
        self._signature: tuple | None = None
        self._reported: tuple | None = None

    @property
    def busy(self) -> bool:
        with self._lock:
            return self._phase is not None

    @property
    def current_key(self) -> str | None:
        with self._lock:
            return None if self._window is None else self._window.key

    def wake(self) -> None:
        self._wake.set()

    def stop(self) -> None:
        self._halt.set()
        self._wake.set()

    def run(self) -> None:
        while not self._halt.is_set():
            try:
                self._tick()
            except Exception:
                log.exception("Zamanlayıcı adımı başarısız")
                self._wait(5)

    def _tick(self) -> None:
        now = datetime.now().replace(microsecond=0)
        plan: Plan = self._plan_provider(now)
        if not plan.located:
            self._clear_audio()
            self._report("Konumunu seçip Kaydet'e bas.", False, "Önce Ezan — konum gerekli")
            self._wait(5)
            return
        if not plan.enabled:
            self._clear_audio()
            self._report("Geçici olarak durduruldu", False, "Önce Ezan — durduruldu")
            self._wait(5)
            return
        phase, window = active_window(plan.windows, now)
        if self._audio.previewing and phase is None:
            self._wait(1)
            return
        signature = None if window is None else (window.key, phase)
        if signature != self._signature:
            previous = self._signature[1] if self._signature else None
            if phase is None and previous in ("down", "quiet"):
                self._audio.restore()
                self._report("Ses eski haline çıkıyor", False, "Önce Ezan — ses çıkıyor")
            elif phase is not None:
                self._enter(phase, window, now)
            self._signature = signature
            with self._lock:
                self._phase = phase
                self._window = window
        elif phase == "quiet":
            self._audio.hold_quiet()

        if phase == "down" and window is not None:
            self._wait_until(window.quiet_start, now)
        elif phase == "quiet" and window is not None:
            self._wait(min(4, max(0.5, (window.quiet_end - now).total_seconds())))
        elif phase == "up" and window is not None:
            self._wait_until(window.fade_end, now)
        else:
            self._audio.note_user_volume()
            upcoming = next_ezan(plan.windows, now)
            if upcoming is None:
                self._report("Bugün başka ezan yok", False, "Önce Ezan")
                self._wait(5)
            else:
                label = _label(upcoming.prayer)
                when = "bugün" if upcoming.day == now.date() else "yarın"
                clock = upcoming.quiet_start.strftime("%H:%M")
                self._report(
                    f"Sonraki: {label}, {when} {clock}",
                    False,
                    f"Önce Ezan — {label} {clock}",
                )
                self._wait_until(upcoming.fade_start, now, cap=5)

    def _enter(self, phase: str | None, window: QuietWindow | None, now: datetime) -> None:
        if phase is None or window is None:
            return
        label = _label(window.prayer)
        if phase == "down":
            remaining = (window.quiet_start - now).total_seconds()
            self._audio.fade_down(remaining)
            self._report(
                f"{label}: ses azalıyor",
                False,
                f"Önce Ezan — {label}, ses azalıyor",
            )
        elif phase == "quiet":
            self._audio.hold_quiet()
            self._report(
                f"{label}: şarkı durdu",
                True,
                f"Önce Ezan — {label}, şarkı durdu",
            )
        elif phase == "up":
            remaining = (window.fade_end - now).total_seconds()
            self._audio.fade_up(remaining)
            self._report("Ses eski haline çıkıyor", False, "Önce Ezan — ses çıkıyor")

    def _report(self, text: str, quiet: bool, tooltip: str) -> None:
        token = (text, quiet, tooltip)
        if token == self._reported:
            return
        self._reported = token
        self._on_status(text, quiet, tooltip)

    def _clear_audio(self) -> None:
        if self._signature is not None:
            self._audio.restore()
        self._signature = None
        with self._lock:
            self._phase = None
            self._window = None

    def _wait_until(self, moment: datetime, now: datetime, cap: float = 5) -> None:
        remaining = (moment - now).total_seconds()
        self._wait(min(cap, max(0.4, remaining)))

    def _wait(self, seconds: float) -> None:
        self._wake.wait(timeout=max(0.2, seconds))
        self._wake.clear()


def _label(prayer: str) -> str:
    from onceezan.prayer import prayer_label

    return prayer_label(prayer)
