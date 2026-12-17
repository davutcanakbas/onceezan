"""Ana sesi desibel cinsinden yavaşça kısar, mümkünse çalan medyayı durdurur."""

from __future__ import annotations

import asyncio
import ctypes
import logging
import math
import queue
import threading
import time

log = logging.getLogger("onceezan")

try:
    import comtypes
    from pycaw.pycaw import AudioUtilities, IAudioMeterInformation
except Exception:  # pragma: no cover - paket eksikse uygulama yine açılır
    comtypes = None
    AudioUtilities = None
    IAudioMeterInformation = None

try:
    from winrt.windows.media.control import (
        GlobalSystemMediaTransportControlsSessionManager,
        GlobalSystemMediaTransportControlsSessionPlaybackStatus,
    )
except Exception:  # pragma: no cover
    GlobalSystemMediaTransportControlsSessionManager = None
    GlobalSystemMediaTransportControlsSessionPlaybackStatus = None

# Klavyedeki oynat/duraklat tuşu. Basınca çalan durur, tekrar basınca devam eder.
VK_MEDIA_PLAY_PAUSE = 0xB3
KEYEVENTF_EXTENDEDKEY = 0x0001
KEYEVENTF_KEYUP = 0x0002


def fade_scalar(start: float, end: float, t: float) -> float:
    """DJ potu gibi: ses şiddeti desibelde düz gider, başı ve sonu yumuşaktır."""
    start = min(1.0, max(0.0, start))
    end = min(1.0, max(0.0, end))
    t = min(1.0, max(0.0, t))
    if t <= 0.0:
        return start
    if t >= 1.0:
        return end
    eased = t * t * (3.0 - 2.0 * t)
    start_db = -60.0 if start <= 1e-4 else 20.0 * math.log10(start)
    end_db = -60.0 if end <= 1e-4 else 20.0 * math.log10(end)
    return min(1.0, max(0.0, 10 ** ((start_db + (end_db - start_db) * eased) / 20.0)))


class AudioEngine:
    def __init__(self, remembered: float | None = None, on_remember=None):
        self._remembered = remembered if remembered and remembered > 0.02 else None
        self._on_remember = on_remember
        self._queue: queue.Queue = queue.Queue()
        self._lock = threading.Lock()
        self._generation = 0
        self._latest: tuple | None = None
        self._working = False
        self._endpoint = None
        self._holding = False
        self._saved_scalar = 0.5
        self._saved_mute = False
        self._paused_media = False
        self._previewing = False
        self.available = False
        self.error = ""
        self._thread = threading.Thread(target=self._run, name="onceezan-audio", daemon=True)
        self._thread.start()

    @property
    def previewing(self) -> bool:
        return self._previewing

    def fade_down(self, seconds: float) -> None:
        self._submit(("down", max(0.0, seconds)))

    def hold_quiet(self) -> None:
        self._submit(("quiet",))

    def fade_up(self, seconds: float) -> None:
        self._submit(("up", max(0.0, seconds)))

    def restore(self) -> None:
        self._submit(("restore",))

    def preview(self) -> None:
        self._submit(("preview",))

    def note_user_volume(self) -> None:
        with self._lock:
            if self._working or self._latest is not None or self._previewing:
                return
            self._latest = (self._generation, ("note",))
            self._queue.put(True)

    def shutdown(self) -> None:
        self._submit(("shutdown",))
        self._thread.join(timeout=5)

    def _submit(self, command: tuple) -> None:
        with self._lock:
            self._generation += 1
            self._latest = (self._generation, command)
            self._queue.put(True)

    def _run(self) -> None:
        if comtypes is None or AudioUtilities is None:
            self.error = "Ses denetimi kurulamadı."
            return
        comtypes.CoInitialize()
        try:
            self._endpoint = AudioUtilities.GetSpeakers().EndpointVolume
            self.available = True
        except Exception:
            log.exception("Ses cihazı açılmadı")
            self.error = "Ses cihazı bulunamadı."
            comtypes.CoUninitialize()
            return
        try:
            while True:
                self._queue.get()
                with self._lock:
                    item = self._latest
                    self._latest = None
                    self._working = True
                if item is None:
                    with self._lock:
                        self._working = False
                    continue
                generation, command = item
                try:
                    if self._execute(generation, command):
                        break
                except Exception:
                    log.exception("Ses komutu başarısız: %s", command[0])
                finally:
                    with self._lock:
                        self._working = False
        finally:
            comtypes.CoUninitialize()

    def _execute(self, generation: int, command: tuple) -> bool:
        kind = command[0]
        if kind == "shutdown":
            self._finish(generation, quick=True)
            return True
        if not self.available:
            return False
        if kind == "down":
            self._capture()
            self._remember_playback()
            self._fade(generation, 0.0, command[1])
            if generation == self._generation:
                self._set(0.0)
                self._pause_playing()
        elif kind == "quiet":
            self._capture()
            self._remember_playback()
            self._set(0.0)
            self._pause_playing()
        elif kind == "up":
            self._capture()
            self._resume()
            if self._fade(generation, self._saved_scalar, command[1]):
                self._finish_level()
        elif kind == "restore":
            self._finish(generation, quick=False)
        elif kind == "preview":
            self._run_preview(generation)
        elif kind == "note":
            self._note()
        return False

    def _run_preview(self, generation: int) -> None:
        self._previewing = True
        try:
            self._capture()
            self._remember_playback()
            if not self._fade(generation, 0.0, 5):
                return
            self._set(0.0)
            self._pause_playing()
            if not self._sleep(generation, 4):
                return
            self._resume()
            if not self._fade(generation, self._saved_scalar, 5):
                return
            self._finish_level()
        finally:
            self._previewing = False

    def _finish(self, generation: int, quick: bool) -> None:
        if not self._holding:
            return
        self._resume()
        duration = 1.2 if quick else 2.0
        if self._fade(generation, self._saved_scalar, duration):
            self._finish_level()

    def _finish_level(self) -> None:
        if self._saved_mute and self._endpoint is not None:
            self._endpoint.SetMute(1, None)
        self._paused_media = False
        self._holding = False

    def _capture(self) -> None:
        if self._holding or self._endpoint is None:
            return
        scalar = self._get()
        muted = bool(self._endpoint.GetMute())
        if scalar < 0.02 and self._remembered:
            scalar = self._remembered
        elif scalar >= 0.02:
            self._remembered = scalar
            if self._on_remember:
                self._on_remember(scalar)
        self._saved_scalar = scalar
        self._saved_mute = muted
        self._holding = True
        if muted:
            self._endpoint.SetMute(0, None)

    def _note(self) -> None:
        if self._holding or self._endpoint is None:
            return
        scalar = self._get()
        if scalar < 0.02:
            return
        if self._remembered is not None and abs(self._remembered - scalar) < 0.03:
            return
        self._remembered = scalar
        if self._on_remember:
            self._on_remember(scalar)

    def _fade(self, generation: int, target: float, seconds: float) -> bool:
        if self._endpoint is None:
            return False
        if seconds <= 0.05:
            self._set(target)
            return generation == self._generation
        start = self._get()
        began = time.monotonic()
        while generation == self._generation:
            elapsed = time.monotonic() - began
            progress = min(1.0, elapsed / seconds)
            self._set(fade_scalar(start, target, progress))
            if progress >= 1.0:
                self._set(target)
                return True
            time.sleep(min(0.08, max(0.01, seconds - elapsed)))
        return False

    def _sleep(self, generation: int, seconds: float) -> bool:
        end = time.monotonic() + seconds
        while generation == self._generation:
            remaining = end - time.monotonic()
            if remaining <= 0:
                return True
            time.sleep(min(0.05, remaining))
        return False

    def _get(self) -> float:
        return float(self._endpoint.GetMasterVolumeLevelScalar())

    def _set(self, value: float) -> None:
        self._endpoint.SetMasterVolumeLevelScalar(min(1.0, max(0.0, float(value))), None)

    def _remember_playback(self) -> None:
        """Ses henüz kısılmadan bak. Kısılınca hoparlör susar, parça yine de akar."""
        if self._paused_media:
            return
        if self._smtc_playing() or self._audible():
            log.info("Çalan medya var, ezanda durdurulacak")

    def _pause_playing(self) -> None:
        if self._producing_sound() < 0.02:
            return
        self._tap_media_key()
        time.sleep(0.55)
        if self._producing_sound() >= 0.02:
            self._tap_media_key()
            time.sleep(0.55)
        if self._producing_sound() < 0.02:
            self._paused_media = True
            log.info("Duraklatma tuşuna basıldı")

    def _resume(self) -> None:
        if not self._paused_media:
            return
        if self._producing_sound() < 0.02:
            self._tap_media_key()
            log.info("Oynatma tuşuna basıldı")
        self._paused_media = False

    def _tap_media_key(self) -> None:
        user32 = ctypes.windll.user32
        user32.keybd_event(VK_MEDIA_PLAY_PAUSE, 0, KEYEVENTF_EXTENDEDKEY, 0)
        user32.keybd_event(VK_MEDIA_PLAY_PAUSE, 0, KEYEVENTF_EXTENDEDKEY | KEYEVENTF_KEYUP, 0)

    def _producing_sound(self) -> float:
        """Hoparlör kısık olsa bile parçanın kendi sesi. Durmuşsa sıfırdır."""
        if AudioUtilities is None or IAudioMeterInformation is None:
            return 0.0
        loudest = 0.0
        try:
            sessions = AudioUtilities.GetAllSessions()
        except Exception:
            log.exception("Ses oturumları okunamadı")
            return 0.0
        for _ in range(4):
            for session in sessions:
                if session.Process is None:
                    continue
                try:
                    loudest = max(
                        loudest,
                        float(session._ctl.QueryInterface(IAudioMeterInformation).GetPeakValue()),
                    )
                except Exception:
                    continue
            if loudest >= 0.02:
                break
            time.sleep(0.05)
        return loudest

    def _smtc_playing(self) -> bool:
        if GlobalSystemMediaTransportControlsSessionManager is None:
            return False
        try:
            return asyncio.run(self._any_playing())
        except Exception:
            log.exception("Çalan medya bakılamadı")
            return False

    async def _any_playing(self) -> bool:
        manager = await GlobalSystemMediaTransportControlsSessionManager.request_async()
        playing = GlobalSystemMediaTransportControlsSessionPlaybackStatus.PLAYING
        for session in manager.get_sessions():
            try:
                if session.get_playback_info().playback_status == playing:
                    return True
            except Exception:
                continue
        return False

    def _audible(self) -> bool:
        if AudioUtilities is None or IAudioMeterInformation is None or self._endpoint is None:
            return False
        if self._get() < 0.02:
            return False
        loudest = 0.0
        try:
            sessions = AudioUtilities.GetAllSessions()
        except Exception:
            log.exception("Ses oturumları okunamadı")
            return False
        for session in sessions:
            if session.Process is None:
                continue
            try:
                loudest = max(
                    loudest,
                    float(session._ctl.QueryInterface(IAudioMeterInformation).GetPeakValue()),
                )
            except Exception:
                continue
        return loudest >= 0.02
