"""Tepsi simgesi, ayar penceresi ve ezan zamanlayıcısı."""

from __future__ import annotations

import ctypes
import logging
import logging.handlers
import os
import subprocess
import sys
import threading
import time
from datetime import date, datetime, timedelta
from datetime import time as clock_time
from pathlib import Path

import tkinter as tk

from PIL import ImageTk
from pystray import Icon, Menu, MenuItem

from onceezan import __version__
from onceezan.audio import AudioEngine
from onceezan.config import (
    cache_path,
    load_settings,
    log_path,
    save_settings,
    set_windows_startup,
)
from onceezan.iconutil import draw_icon
from onceezan.location_win import get_location
from onceezan.places import Places
from onceezan.prayer import TimesService, prayer_label
from onceezan.scheduler import Plan, Scheduler, build_windows, next_ezan
from onceezan.ui import SettingsWindow

log = logging.getLogger("onceezan")
_ERROR_ALREADY_EXISTS = 183


def main() -> None:
    if sys.platform != "win32":
        raise SystemExit("Önce Ezan yalnızca Windows üzerinde çalışır.")
    _enable_dpi()
    setup_logging()
    log.info("Önce Ezan %s açılıyor", __version__)
    instance = _claim_single_instance()
    if instance is None:
        return
    try:
        app = App(instance)
    except Exception as exc:
        log.exception("Açılamadı")
        ctypes.windll.user32.MessageBoxW(None, f"Önce Ezan açılmadı.\n\n{exc}", "Önce Ezan", 0x10)
        return
    app.run()


class App:
    def __init__(self, instance):
        self._instance = instance
        self.settings = load_settings()
        self.places = Places.load(Path(__file__).resolve().parent / "data" / "places.json")
        self.times = TimesService(cache_path())
        self.status_text = "Başlatılıyor"
        self._quitting = False
        self._icon_quiet = False
        self._fetching = False
        self._fetch_lock = threading.Lock()
        self._last_fetch = 0.0

        self.root = tk.Tk()
        self.root.withdraw()
        self.root.report_callback_exception = self._tk_error
        self.ui = SettingsWindow(self.root, self, self.places)
        self._placed = False
        self._icon_image = ImageTk.PhotoImage(draw_icon(False).resize((32, 32)))
        self.root.iconphoto(True, self._icon_image)

        self.audio = AudioEngine(self.settings.remembered_volume, self._remember_volume)
        self.scheduler = Scheduler(self._plan, self.audio, self._on_status)
        self.icon = Icon("onceezan", draw_icon(False), "Önce Ezan", self._menu())
        self.icon.run_detached()
        self.scheduler.start()
        threading.Thread(target=self._watch_show_event, name="onceezan-show", daemon=True).start()
        if self.settings.located:
            self._start_refresh(False)
        else:
            self.show()

    def run(self) -> None:
        self.root.mainloop()

    def show(self) -> None:
        self.ui.load(self._view())
        if not self._placed:
            self.ui.place_on_screen()
            self._placed = True
        self.root.deiconify()
        self.root.lift()
        self.root.attributes("-topmost", True)
        self.root.after(300, lambda: self.root.attributes("-topmost", False))
        self.root.focus_force()

    def hide(self) -> None:
        self.root.withdraw()
        if self.icon and not self.settings.hint_shown:
            self.icon.notify(
                "Saatin yanındaki gizli simgelerde duruyor. Ayarlar için simgeye çift tıkla.",
                "Önce Ezan",
            )
            self.settings.hint_shown = True
            save_settings(self.settings)

    def quit(self) -> None:
        if self._quitting:
            os._exit(0)
        self._quitting = True
        log.info("Kapanıyor")
        threading.Thread(target=self._force_exit, name="onceezan-exit", daemon=True).start()
        try:
            self.scheduler.stop()
            self.scheduler.join(timeout=2)
        except Exception:
            log.exception("Zamanlayıcı kapanmadı")
        try:
            self.audio.shutdown()
        except Exception:
            log.exception("Ses kapanmadı")
        try:
            self.icon.visible = False
            self.icon.stop()
        except Exception:
            log.exception("Simge kapanmadı")
        try:
            self.root.destroy()
        except Exception:
            log.exception("Pencere kapanmadı")
        os._exit(0)

    def _force_exit(self) -> None:
        time.sleep(3)
        os._exit(0)

    def locate(self) -> None:
        self.ui.set_locate_enabled(False)
        self.ui.set_status("Konum izni bekleniyor...")
        threading.Thread(target=self._locate_worker, name="onceezan-location", daemon=True).start()

    def preview(self) -> None:
        if not self.audio.available:
            self.ui.set_status(self.audio.error or "Ses denetimi kullanılamıyor.")
            return
        if self.scheduler.busy:
            self.ui.set_status("Şu an ezan vakti. Bitince deneyebilirsin.")
            return
        self.ui.set_status("Deneme. Ses azalacak, şarkı duracak, sonra eski sesine çıkacak.")
        self.audio.preview()

    def refresh_times(self) -> None:
        if not self.settings.located:
            self.ui.set_status("Önce konumu kaydet.")
            return
        if not self._start_refresh(True):
            self.ui.set_status("Vakitler zaten güncelleniyor...")
            return
        self.ui.set_status("Vakitler güncelleniyor...")

    def save(self, form: dict) -> None:
        if not any(form["prayers"].values()):
            self.ui.set_status("En az bir ezan açık kalsın.")
            return
        if form["mode"] == "gps" and form["gps_lat"] is not None and form["gps_lon"] is not None:
            latitude = float(form["gps_lat"])
            longitude = float(form["gps_lon"])
            il = form["il"]
            ilce = form["ilce"]
            mode = "gps"
        else:
            district = self.places.find(form["il"], form["ilce"])
            if district is None:
                self.ui.set_status("Listeden bir il ve ilçe seç.")
                return
            latitude = district.lat
            longitude = district.lon
            il = district.il
            ilce = district.ilce
            mode = "manual"

        self.settings.location_mode = mode
        self.settings.il = il
        self.settings.ilce = ilce
        self.settings.lat = latitude
        self.settings.lon = longitude
        self.settings.fade_down_seconds = form["fade_down_seconds"]
        self.settings.quiet_minutes = form["quiet_minutes"]
        self.settings.fade_up_seconds = form["fade_up_seconds"]
        self.settings.prayers = form["prayers"]
        self.settings.start_with_windows = form["start_with_windows"]
        self.settings.enabled = True
        save_settings(self.settings)
        set_windows_startup(self.settings.start_with_windows)
        _create_desktop_shortcut()
        self.scheduler.wake()
        self._start_refresh(False)
        self.ui.load(self._view())
        where = f"{ilce}, {il}" if il and ilce else "seçilen konum"
        self.ui.set_status(f"Kaydedildi ({where}). {self._next_label()}")

    def skip(self) -> None:
        if self.scheduler.busy and self.scheduler.current_key:
            self.settings.skip = self.scheduler.current_key
            text = "Bu ezan geçildi, ses açılıyor."
        else:
            upcoming = next_ezan(self._make_plan(datetime.now()).windows, datetime.now())
            if upcoming is None:
                self.ui.set_status("Atlanacak ezan yok.")
                return
            self.settings.skip = upcoming.key
            text = f"{prayer_label(upcoming.prayer)} ezanı atlanacak."
        save_settings(self.settings)
        self.scheduler.wake()
        self.ui.set_status(text)

    def toggle_enabled(self) -> None:
        self.settings.enabled = not self.settings.enabled
        save_settings(self.settings)
        self.scheduler.wake()
        self._refresh_menu()

    def _locate_worker(self) -> None:
        result = get_location()
        self.root.after(0, lambda: self._locate_done(result))

    def _locate_done(self, result) -> None:
        self.ui.set_locate_enabled(True)
        if not result.ok:
            if result.reason == "denied":
                self.ui.set_status("Konum izni verilmedi. İl ve ilçe seçebilirsin.")
            else:
                self.ui.set_status("Konum alınamadı. İl ve ilçe seçebilirsin. Windows konum ayarı kapalı olabilir.")
            return
        district = self.places.nearest(result.lat, result.lon)
        if district is None:
            self.ui.set_status("Konum alındı ama yakın ilçe bulunamadı. Listeden seç.")
            return
        self.ui.set_gps(result.lat, result.lon, district.il, district.ilce)
        self.ui.set_status(f"Konum alındı: {district.label}. Kaydet'e bas.")

    def _plan(self, now: datetime) -> Plan:
        self._maybe_refresh()
        return self._make_plan(now)

    def _make_plan(self, now: datetime) -> Plan:
        settings = self.settings
        if not settings.located:
            return Plan(settings.enabled, False, ())
        days = {}
        for offset in (-1, 0, 1):
            day = now.date() + timedelta(days=offset)
            raw = self.times.day_times(day, settings.lat, settings.lon)
            parsed = {}
            for key, value in raw.items():
                try:
                    parsed[key] = _parse_clock(value)
                except ValueError:
                    continue
            days[day] = parsed
        windows = build_windows(
            days,
            enabled_prayers=settings.prayers,
            fade_down_seconds=settings.fade_down_seconds,
            quiet_minutes=settings.quiet_minutes,
            fade_up_seconds=settings.fade_up_seconds,
            skip=self._active_skip(now),
        )
        return Plan(settings.enabled, True, windows)

    def _active_skip(self, now: datetime) -> str | None:
        skip = self.settings.skip
        if not skip or ":" not in skip:
            return None
        try:
            day = date.fromisoformat(skip.split(":", 1)[0])
        except ValueError:
            return None
        if day < now.date() - timedelta(days=1):
            self.settings.skip = None
            save_settings(self.settings)
            return None
        return skip

    def _view(self) -> dict:
        times = {}
        source = ""
        if self.settings.located:
            times = self.times.day_times(date.today(), self.settings.lat, self.settings.lon)
            source = "Diyanet vakitleri" if self.times.source == "diyanet" else "Çevrimdışı hesap"
        return {
            "settings": self.settings,
            "times": times,
            "source": source,
            "next_text": self._next_label() if self.settings.located else "",
        }

    def _next_label(self) -> str:
        now = datetime.now()
        upcoming = next_ezan(self._make_plan(now).windows, now)
        if upcoming is None:
            return "Bugün başka ezan yok"
        when = "bugün" if upcoming.day == now.date() else "yarın"
        return f"Sonraki: {prayer_label(upcoming.prayer)}, {when} {upcoming.quiet_start:%H:%M}"

    def _maybe_refresh(self) -> None:
        if not self.settings.located:
            return
        today = date.today()
        latitude, longitude = self.settings.lat, self.settings.lon
        if self.times.has_remote(today, latitude, longitude) and self.times.has_remote(
            today + timedelta(days=1), latitude, longitude
        ):
            return
        if time.monotonic() - self._last_fetch < 1800:
            return
        self._start_refresh(False)

    def _start_refresh(self, force: bool) -> bool:
        if not self.settings.located:
            return False
        with self._fetch_lock:
            if self._fetching:
                return False
            self._fetching = True
        threading.Thread(
            target=self._refresh_worker,
            args=(force,),
            name="onceezan-times",
            daemon=True,
        ).start()
        return True

    def _refresh_worker(self, force: bool) -> None:
        ok = False
        try:
            ok = self.times.ensure_remote(
                date.today(),
                self.settings.lat,
                self.settings.lon,
                force=force,
            )
        except Exception:
            log.exception("Vakitler indirilemedi")
        finally:
            with self._fetch_lock:
                self._fetching = False
            self._last_fetch = time.monotonic()
        self.root.after(0, lambda: self._after_refresh(force, ok))

    def _after_refresh(self, force: bool, ok: bool) -> None:
        if self._quitting:
            return
        self.scheduler.wake()
        try:
            self.ui.show_times(self._view())
        except tk.TclError:
            return
        if not force:
            return
        if self.times.source == "diyanet":
            self.ui.set_status("Vakitler güncellendi. " + self._next_label())
        else:
            self.ui.set_status("Bağlantı kurulamadı. Vakitler bu bilgisayarda hesaplandı.")

    def _on_status(self, text: str, quiet: bool, tooltip: str) -> None:
        self.root.after(0, lambda text=text, quiet=quiet, tooltip=tooltip: self._apply_status(text, quiet, tooltip))

    def _apply_status(self, text: str, quiet: bool, tooltip: str) -> None:
        if self._quitting:
            return
        self.status_text = text
        try:
            self.ui.set_status(text)
        except tk.TclError:
            return
        if self.icon is None:
            return
        self.icon.title = tooltip[:120]
        if quiet != self._icon_quiet:
            self._icon_quiet = quiet
            self.icon.icon = draw_icon(quiet)
        self._refresh_menu()

    def _remember_volume(self, value: float) -> None:
        if self.settings.remembered_volume is not None and abs(self.settings.remembered_volume - value) < 0.03:
            return
        self.settings.remembered_volume = value
        save_settings(self.settings)

    def _menu(self) -> Menu:
        return Menu(
            MenuItem("Ayarlar", lambda icon, item: self.root.after(0, self.show), default=True),
            MenuItem(lambda item: self.status_text, lambda icon, item: None, enabled=False),
            Menu.SEPARATOR,
            MenuItem("Şimdi dene", lambda icon, item: self.root.after(0, self.preview)),
            MenuItem(self._skip_label, lambda icon, item: self.root.after(0, self.skip)),
            MenuItem(
                "Açık",
                lambda icon, item: self.root.after(0, self.toggle_enabled),
                checked=lambda item: self.settings.enabled,
            ),
            Menu.SEPARATOR,
            MenuItem("Çıkış", lambda icon, item: self.root.after(0, self.quit)),
        )

    def _skip_label(self, _item=None) -> str:
        if self.scheduler.busy:
            return "Bu ezanı geç, sesi aç"
        return "Bir sonraki ezanı atla"

    def _refresh_menu(self) -> None:
        try:
            self.icon.update_menu()
        except Exception:
            pass

    def _watch_show_event(self) -> None:
        kernel32, _mutex, event = self._instance
        while not self._quitting:
            result = kernel32.WaitForSingleObject(event, 500)
            if result == 0 and not self._quitting:
                self.root.after(0, self.show)

    def _tk_error(self, exc_type, exc, tb) -> None:
        log.error("Arayüz hatası", exc_info=(exc_type, exc, tb))


def setup_logging() -> None:
    handler = logging.handlers.RotatingFileHandler(log_path(), maxBytes=200_000, backupCount=1, encoding="utf-8")
    handler.setFormatter(logging.Formatter("%(asctime)s %(levelname)s %(message)s"))
    logger = logging.getLogger("onceezan")
    logger.setLevel(logging.INFO)
    logger.handlers.clear()
    logger.addHandler(handler)
    if Path(sys.executable).name.lower() == "python.exe":
        stream = logging.StreamHandler()
        stream.setFormatter(handler.formatter)
        logger.addHandler(stream)


def _enable_dpi() -> None:
    try:
        ctypes.windll.shcore.SetProcessDpiAwareness(1)
    except Exception:
        try:
            ctypes.windll.user32.SetProcessDPIAware()
        except Exception:
            pass


def _claim_single_instance():
    kernel32 = ctypes.WinDLL("kernel32", use_last_error=True)
    kernel32.CreateMutexW.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_wchar_p]
    kernel32.CreateMutexW.restype = ctypes.c_void_p
    kernel32.CreateEventW.argtypes = [ctypes.c_void_p, ctypes.c_int, ctypes.c_int, ctypes.c_wchar_p]
    kernel32.CreateEventW.restype = ctypes.c_void_p
    kernel32.SetEvent.argtypes = [ctypes.c_void_p]
    kernel32.SetEvent.restype = ctypes.c_int
    kernel32.WaitForSingleObject.argtypes = [ctypes.c_void_p, ctypes.c_uint32]
    kernel32.WaitForSingleObject.restype = ctypes.c_uint32

    mutex = kernel32.CreateMutexW(None, False, "Local\\OnceEzan.Mutex")
    already = ctypes.get_last_error() == _ERROR_ALREADY_EXISTS
    event = kernel32.CreateEventW(None, False, False, "Local\\OnceEzan.Show")
    if already:
        if event:
            kernel32.SetEvent(event)
        return None
    return kernel32, mutex, event


def _create_desktop_shortcut() -> None:
    if not getattr(sys, "frozen", False):
        return
    desktop = _desktop_dir()
    if desktop is None:
        return
    link = desktop / "Önce Ezan.lnk"
    if link.exists():
        return
    exe = Path(sys.executable).resolve()
    script = "\n".join(
        [
            "$shell = New-Object -ComObject WScript.Shell",
            f"$shortcut = $shell.CreateShortcut('{_ps(link)}')",
            f"$shortcut.TargetPath = '{_ps(exe)}'",
            f"$shortcut.WorkingDirectory = '{_ps(exe.parent)}'",
            "$shortcut.Description = 'Ezan vaktinde bilgisayar sesini kis'",
            "$shortcut.Save()",
        ]
    )
    path = log_path().parent / "kisayol.ps1"
    path.write_bytes(b"\xef\xbb\xbf" + script.encode("utf-8"))
    startup = subprocess.STARTUPINFO()
    startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    startup.wShowWindow = 0
    subprocess.run(
        ["powershell", "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", str(path)],
        startupinfo=startup,
        creationflags=subprocess.CREATE_NO_WINDOW,
        check=False,
    )


def _desktop_dir() -> Path | None:
    buffer = ctypes.create_unicode_buffer(260)
    result = ctypes.windll.shell32.SHGetFolderPathW(None, 0x0010, None, 0, buffer)
    if result == 0 and buffer.value:
        return Path(buffer.value)
    fallback = Path.home() / "Desktop"
    return fallback if fallback.is_dir() else None


def _ps(path: Path) -> str:
    return str(path).replace("'", "''")


def _parse_clock(value: str) -> clock_time:
    hour, minute = value.split(":")
    return clock_time(int(hour), int(minute))

