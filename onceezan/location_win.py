"""Windows konum izni. İzin verilmezse çağıran il ve ilçe sorar."""

from __future__ import annotations

import logging
import subprocess
from dataclasses import dataclass

log = logging.getLogger("onceezan")

_SCRIPT = r"""
$ErrorActionPreference = 'Stop'
try {
    Add-Type -AssemblyName System.Device
    $watcher = New-Object System.Device.Location.GeoCoordinateWatcher
    $watcher.Start()
    $limit = (Get-Date).AddSeconds(20)
    while ($watcher.Status.ToString() -ne 'Ready' -and $watcher.Permission.ToString() -ne 'Denied' -and (Get-Date) -lt $limit) {
        Start-Sleep -Milliseconds 250
    }
    if ($watcher.Permission.ToString() -eq 'Denied') {
        Write-Output 'DENIED'
        exit 0
    }
    if ($watcher.Status.ToString() -ne 'Ready' -or $watcher.Position.Location.IsUnknown) {
        Write-Output 'UNAVAILABLE'
        exit 0
    }
    $culture = [Globalization.CultureInfo]::InvariantCulture
    $lat = $watcher.Position.Location.Latitude.ToString($culture)
    $lon = $watcher.Position.Location.Longitude.ToString($culture)
    Write-Output ('OK {0} {1}' -f $lat, $lon)
} catch {
    Write-Output 'ERROR'
}
"""


@dataclass(frozen=True)
class LocationResult:
    ok: bool
    lat: float | None = None
    lon: float | None = None
    reason: str = ""


def get_location() -> LocationResult:
    startup = subprocess.STARTUPINFO()
    startup.dwFlags |= subprocess.STARTF_USESHOWWINDOW
    startup.wShowWindow = 0
    try:
        completed = subprocess.run(
            ["powershell", "-NoProfile", "-STA", "-Command", _SCRIPT],
            capture_output=True,
            text=True,
            timeout=30,
            startupinfo=startup,
            creationflags=subprocess.CREATE_NO_WINDOW,
        )
    except (OSError, subprocess.TimeoutExpired) as exc:
        log.warning("Konum alınamadı: %s", exc)
        return LocationResult(False, reason="unavailable")

    line = ""
    for candidate in reversed(completed.stdout.splitlines()):
        if candidate.strip():
            line = candidate.strip()
            break
    if line == "DENIED":
        return LocationResult(False, reason="denied")
    if line.startswith("OK "):
        parts = line.split()
        if len(parts) == 3:
            try:
                return LocationResult(True, float(parts[1]), float(parts[2]))
            except ValueError:
                pass
    log.info("Konum yanıtı: %s", line or completed.stderr.strip())
    return LocationResult(False, reason="unavailable")
