"""Tepsi simgesi. Küçük boyutta da seçilsin diye sade tutuldu."""

from __future__ import annotations

from pathlib import Path

from PIL import Image, ImageDraw

GREEN = (27, 67, 50, 255)
GOLD = (232, 196, 110, 255)


def draw_icon(quiet: bool = False) -> Image.Image:
    size = 64
    image = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(image)
    background = (122, 84, 48, 255) if quiet else GREEN
    foreground = GREEN if quiet else GOLD
    draw.ellipse((1, 1, 62, 62), fill=background)
    draw.ellipse((14, 10, 52, 52), fill=foreground)
    cover = (24, 6, 64, 46) if not quiet else (22, 8, 62, 48)
    draw.ellipse(cover, fill=background)
    if quiet:
        draw.rounded_rectangle((27, 30, 33, 48), radius=2, fill=foreground)
    else:
        draw.ellipse((42, 16, 49, 23), fill=foreground)
    return image


def save_ico(path: Path) -> None:
    image = draw_icon(False)
    image.save(
        path,
        format="ICO",
        sizes=[(16, 16), (24, 24), (32, 32), (48, 48), (64, 64)],
    )
