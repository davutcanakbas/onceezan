"""Ayar penceresi. Kapatılınca uygulama tepside kalır."""

from __future__ import annotations

import tkinter as tk
from datetime import datetime, timedelta
from tkinter import ttk

from onceezan.places import Places
from onceezan.prayer import PRAYERS, prayer_label

_BG = "#f7f4ee"
_GREEN = "#1b4332"
_MUTED = "#5c675f"


class SettingsWindow:
    def __init__(self, root: tk.Tk, app, places: Places):
        self.root = root
        self.app = app
        self.places = places
        self._updating = False
        self._times: dict[str, str] = {}
        self.mode = "manual"
        self.gps_lat: float | None = None
        self.gps_lon: float | None = None
        self._build()

    def _build(self) -> None:
        root = self.root
        root.title("Önce Ezan")
        root.configure(bg=_BG)
        root.protocol("WM_DELETE_WINDOW", self.app.hide)
        root.bind("<Unmap>", self._on_unmap)

        header = tk.Frame(root, bg=_GREEN)
        header.pack(fill="x")
        self.status_var = tk.StringVar(value="Konumunu seçip Kaydet'e bas.")
        tk.Label(
            root,
            textvariable=self.status_var,
            bg="#e7efe9",
            fg=_GREEN,
            anchor="w",
            padx=16,
            pady=8,
        ).pack(fill="x", side="bottom")
        tk.Label(
            header,
            text="Önce Ezan",
            bg=_GREEN,
            fg="white",
            font=("Segoe UI", 18, "bold"),
            anchor="w",
        ).pack(fill="x", padx=18, pady=(14, 0))
        tk.Label(
            header,
            text="Ezandan 5 saniye önce ses azalır. Ezan anında şarkı durur. Bitince 5 saniyede eski sesine çıkar.",
            bg=_GREEN,
            fg="#d7efe4",
            font=("Segoe UI", 9),
            anchor="w",
            justify="left",
            wraplength=520,
        ).pack(fill="x", padx=18, pady=(2, 14))

        shell = tk.Frame(root, bg=_BG)
        shell.pack(fill="both", expand=True)
        self._canvas = tk.Canvas(shell, highlightthickness=0, bg=_BG, borderwidth=0)
        self._scrollbar = ttk.Scrollbar(shell, orient="vertical", command=self._canvas.yview)
        self._canvas.pack(side="left", fill="both", expand=True)
        body = ttk.Frame(self._canvas, padding=(16, 12, 16, 8))
        self._body_window = self._canvas.create_window((0, 0), window=body, anchor="nw")
        body.columnconfigure(0, weight=1)
        body.bind("<Configure>", self._fit_scroll)
        self._canvas.bind("<Configure>", self._stretch_body)
        self._canvas.bind_all("<MouseWheel>", self._on_wheel)

        self._section(body, 0, "Konum")
        location = ttk.Frame(body)
        location.grid(row=1, column=0, sticky="ew")
        self.locate_button = ttk.Button(location, text="Konumumu kullan", command=self.app.locate)
        self.locate_button.grid(row=0, column=0, sticky="w")
        ttk.Label(location, text="İzin vermezsen il ve ilçe seç.", foreground=_MUTED).grid(
            row=0, column=1, padx=(10, 0), sticky="w"
        )
        ttk.Label(location, text="İl").grid(row=1, column=0, sticky="w", pady=(10, 0))
        ttk.Label(location, text="İlçe").grid(row=1, column=1, sticky="w", padx=(10, 0), pady=(10, 0))
        self.il_var = tk.StringVar()
        self.ilce_var = tk.StringVar()
        self.il_combo = ttk.Combobox(location, textvariable=self.il_var, values=self.places.iller, width=22, state="readonly")
        self.ilce_combo = ttk.Combobox(location, textvariable=self.ilce_var, width=22, state="readonly")
        self.il_combo.grid(row=2, column=0, sticky="w")
        self.ilce_combo.grid(row=2, column=1, sticky="w", padx=(10, 0))
        self.il_combo.bind("<<ComboboxSelected>>", self._on_il)
        self.ilce_combo.bind("<<ComboboxSelected>>", self._on_ilce)
        location.columnconfigure(1, weight=1)

        self._section(body, 2, "Bugünün vakitleri")
        times = ttk.Frame(body)
        times.grid(row=3, column=0, sticky="ew", pady=(0, 4))
        self.time_labels: dict[str, ttk.Label] = {}
        self.time_titles: dict[str, ttk.Label] = {}
        for column, (key, label) in enumerate(PRAYERS):
            times.columnconfigure(column, weight=1)
            title = ttk.Label(times, text=label, foreground=_MUTED)
            title.grid(row=0, column=column, sticky="w")
            value = ttk.Label(times, text="--:--", font=("Segoe UI", 12, "bold"))
            value.grid(row=1, column=column, sticky="w")
            self.time_titles[key] = title
            self.time_labels[key] = value
        self.source_var = tk.StringVar(value="")
        ttk.Label(body, textvariable=self.source_var, foreground=_MUTED).grid(row=4, column=0, sticky="w")
        self.hint_var = tk.StringVar(value="Konum seçilince vakitler burada görünür.")
        ttk.Label(body, textvariable=self.hint_var, wraplength=520, justify="left").grid(
            row=5, column=0, sticky="w", pady=(2, 8)
        )

        self._section(body, 6, "Süreler")
        controls = ttk.Frame(body)
        controls.grid(row=7, column=0, sticky="ew")
        self.fade_down_var = tk.StringVar(value="5")
        self.quiet_var = tk.StringVar(value="2")
        self.fade_up_var = tk.StringVar(value="5")
        self._spin(controls, 0, "Ezandan önce", self.fade_down_var, 5, 180, "sn")
        self._spin(controls, 1, "Şarkı durur", self.quiet_var, 1, 30, "dk")
        self._spin(controls, 2, "Eski sese çıkış", self.fade_up_var, 5, 180, "sn")

        self._section(body, 9, "Hangi ezanlar")
        checks = ttk.Frame(body)
        checks.grid(row=10, column=0, sticky="w")
        self.prayer_vars = {key: tk.BooleanVar(value=True) for key, _label in PRAYERS}
        for column, (key, label) in enumerate(PRAYERS):
            ttk.Checkbutton(
                checks,
                text=label,
                variable=self.prayer_vars[key],
                command=self._update_hint,
            ).grid(row=0, column=column, padx=(0, 10), pady=(0, 8))

        self.startup_var = tk.BooleanVar(value=True)
        ttk.Checkbutton(body, text="Bilgisayar açılınca arkada çalışsın", variable=self.startup_var).grid(
            row=11, column=0, sticky="w"
        )

        buttons = ttk.Frame(body)
        buttons.grid(row=12, column=0, sticky="ew", pady=(12, 4))
        ttk.Button(buttons, text="Şimdi dene", command=self.app.preview).pack(side="left")
        ttk.Button(buttons, text="Vakitleri güncelle", command=self.app.refresh_times).pack(side="left", padx=8)
        ttk.Button(buttons, text="Kaydet", command=self._save).pack(side="right")

        for variable in (self.fade_down_var, self.quiet_var, self.fade_up_var):
            variable.trace_add("write", lambda *_args: self._update_hint())

    def place_on_screen(self) -> None:
        self.root.update_idletasks()
        box = self._canvas.bbox("all") or (0, 0, 560, 680)
        self._canvas.configure(width=max(560, box[2] - box[0]), height=box[3] - box[1])
        self.root.update_idletasks()
        width = max(self.root.winfo_reqwidth(), 560)
        height = self.root.winfo_reqheight()
        screen_w = self.root.winfo_screenwidth()
        screen_h = self.root.winfo_screenheight()
        if height > screen_h - 90:
            height = screen_h - 90
        x = max(0, (screen_w - width) // 2)
        y = max(0, (screen_h - height) // 2 - 24)
        self.root.geometry(f"{width}x{height}+{x}+{y}")
        self.root.minsize(540, 520)
        self.root.update_idletasks()
        self._fit_scroll()

    def load(self, view: dict) -> None:
        settings = view["settings"]
        self._updating = True
        try:
            self.mode = settings.location_mode or "manual"
            self.gps_lat = settings.lat if self.mode == "gps" else None
            self.gps_lon = settings.lon if self.mode == "gps" else None
            if settings.il in self.places.iller:
                self.il_var.set(settings.il)
                self._fill_ilce(settings.ilce)
            self.fade_down_var.set(str(settings.fade_down_seconds))
            self.quiet_var.set(str(settings.quiet_minutes))
            self.fade_up_var.set(str(settings.fade_up_seconds))
            for key, _label in PRAYERS:
                self.prayer_vars[key].set(bool(settings.prayers.get(key, True)))
            self.startup_var.set(settings.start_with_windows)
        finally:
            self._updating = False
        self.show_times(view)

    def show_times(self, view: dict) -> None:
        self._times = dict(view.get("times") or {})
        for key, _label in PRAYERS:
            self.time_labels[key].configure(text=self._times.get(key, "--:--"))
        source = view.get("source") or ""
        nxt = view.get("next_text") or ""
        self.source_var.set(" · ".join(part for part in (source, nxt) if part))
        self._paint_prayers()
        self._update_hint()

    def set_status(self, text: str) -> None:
        self.status_var.set(text)

    def set_locate_enabled(self, enabled: bool) -> None:
        self.locate_button.state(["!disabled"] if enabled else ["disabled"])

    def set_gps(self, latitude: float, longitude: float, il: str, ilce: str) -> None:
        self._updating = True
        try:
            self.mode = "gps"
            self.gps_lat = latitude
            self.gps_lon = longitude
            if il in self.places.iller:
                self.il_var.set(il)
                self._fill_ilce(ilce)
        finally:
            self._updating = False

    def read_form(self) -> dict:
        return {
            "mode": self.mode,
            "il": self.il_var.get().strip(),
            "ilce": self.ilce_var.get().strip(),
            "gps_lat": self.gps_lat,
            "gps_lon": self.gps_lon,
            "fade_down_seconds": self._number(self.fade_down_var, 5, 5, 180),
            "quiet_minutes": self._number(self.quiet_var, 2, 1, 30),
            "fade_up_seconds": self._number(self.fade_up_var, 5, 5, 180),
            "prayers": {key: bool(variable.get()) for key, variable in self.prayer_vars.items()},
            "start_with_windows": bool(self.startup_var.get()),
        }

    def _save(self) -> None:
        self.app.save(self.read_form())

    def _on_il(self, _event=None) -> None:
        if self._updating:
            return
        self.mode = "manual"
        self._fill_ilce("")
        self._update_hint()

    def _on_ilce(self, _event=None) -> None:
        if self._updating:
            return
        self.mode = "manual"

    def _fill_ilce(self, preferred: str) -> None:
        names = self.places.ilceler(self.il_var.get())
        self.ilce_combo["values"] = names
        if preferred in names:
            self.ilce_var.set(preferred)
        elif names:
            self.ilce_var.set(names[0])
        else:
            self.ilce_var.set("")

    def _on_unmap(self, event) -> None:
        if event.widget is self.root and self.root.state() == "iconic":
            self.root.after(0, self.app.hide)

    def _section(self, parent, row: int, text: str) -> None:
        ttk.Label(parent, text=text, font=("Segoe UI", 11, "bold")).grid(
            row=row, column=0, sticky="w", pady=(8 if row else 0, 4)
        )

    def _spin(self, parent, column: int, caption: str, variable: tk.StringVar, low: int, high: int, unit: str) -> None:
        frame = ttk.Frame(parent)
        frame.grid(row=0, column=column, sticky="w", padx=(0, 16))
        ttk.Label(frame, text=caption).grid(row=0, column=0, columnspan=2, sticky="w")
        ttk.Spinbox(frame, from_=low, to=high, textvariable=variable, width=5).grid(row=1, column=0, sticky="w")
        ttk.Label(frame, text=unit, foreground=_MUTED).grid(row=1, column=1, padx=(4, 0), sticky="w")

    def _update_hint(self) -> None:
        self._paint_prayers()
        upcoming = self._next_clock()
        if upcoming is None:
            if not self._times:
                self.hint_var.set("Konum seçilince vakitler burada görünür.")
            else:
                self.hint_var.set("Bugün için seçili ezan kalmadı.")
            return
        label, start = upcoming
        fade = self._number(self.fade_down_var, 5, 5, 180)
        quiet = self._number(self.quiet_var, 2, 1, 30)
        rise = self._number(self.fade_up_var, 5, 5, 180)
        begin = start - timedelta(seconds=fade)
        reopen = start + timedelta(minutes=quiet)
        done = reopen + timedelta(seconds=rise)
        when = "Yarın " if start.date() != datetime.now().date() else ""
        self.hint_var.set(
            f"{when}{label}: {begin:%H:%M:%S} ses azalır, "
            f"{start:%H:%M} şarkı durur, {reopen:%H:%M} açılır, "
            f"{done:%H:%M:%S} eski ses."
        )

    def _fit_scroll(self, _event=None) -> None:
        self._canvas.update_idletasks()
        box = self._canvas.bbox("all")
        if not box:
            return
        self._canvas.configure(scrollregion=box)
        content_height = box[3] - box[1]
        if content_height > self._canvas.winfo_height() + 2:
            self._scrollbar.pack(side="right", fill="y")
        else:
            self._scrollbar.pack_forget()
            self._canvas.yview_moveto(0)

    def _stretch_body(self, event) -> None:
        self._canvas.itemconfigure(self._body_window, width=event.width)
        self._fit_scroll()

    def _on_wheel(self, event) -> None:
        if self._scrollbar.winfo_ismapped():
            self._canvas.yview_scroll(int(-event.delta / 120), "units")

    def _next_clock(self):
        now = datetime.now()
        best = None
        for day_offset in (0, 1):
            day = now + timedelta(days=day_offset)
            for key, _label in PRAYERS:
                if not self.prayer_vars[key].get():
                    continue
                clock = self._times.get(key)
                if not clock or len(clock) < 4:
                    continue
                hour, minute = clock.split(":")
                moment = day.replace(hour=int(hour), minute=int(minute), second=0, microsecond=0)
                if moment <= now:
                    continue
                if best is None or moment < best[1]:
                    best = (prayer_label(key), moment)
        return best

    def _paint_prayers(self) -> None:
        for key, _label in PRAYERS:
            color = _GREEN if self.prayer_vars[key].get() else "#9aa39c"
            self.time_labels[key].configure(foreground=color)

    def _number(self, variable: tk.StringVar, default: int, low: int, high: int) -> int:
        try:
            value = int(float(str(variable.get()).replace(",", ".")))
        except (TypeError, ValueError, tk.TclError):
            return default
        return max(low, min(high, value))
