"""Generates the Android launcher icons, adaptive icon layers, splash logo and
Play Store icon from the same dirham-inspired mark used in the app
(lib/ui/widgets/app_logo.dart).

Run from the repository root:  python3 tool/make_icons.py
Requires Pillow. The generated PNGs are committed, so this only needs to be
re-run if the design changes.
"""
import math
import os

from PIL import Image, ImageDraw

EMERALD = (14, 107, 79)
EMERALD_DEEP = (10, 59, 45)
GOLD = (201, 165, 78)
GOLD_SOFT = (233, 215, 166)
SS = 4  # supersampling factor

RES = "android/app/src/main/res"
DENSITIES = {"mdpi": 1, "hdpi": 1.5, "xhdpi": 2, "xxhdpi": 3, "xxxhdpi": 4}


def bezier(p0, p1, p2, p3, n=120):
    pts = []
    for i in range(n + 1):
        t = i / n
        mt = 1 - t
        x = mt**3 * p0[0] + 3 * mt**2 * t * p1[0] + 3 * mt * t**2 * p2[0] + t**3 * p3[0]
        y = mt**3 * p0[1] + 3 * mt**2 * t * p1[1] + 3 * mt * t**2 * p2[1] + t**3 * p3[1]
        pts.append((x, y))
    return pts


def thick_polyline(d, pts, width, color):
    r = width / 2
    for a, b in zip(pts, pts[1:]):
        d.line([a, b], fill=color, width=int(width))
    for p in pts:
        d.ellipse([p[0] - r, p[1] - r, p[0] + r, p[1] + r], fill=color)


def draw_mark(d, ox, oy, s):
    """Draws the mark inside the square (ox, oy, s)."""
    stroke = s * 0.085
    left, top, bottom = ox + s * 0.36, oy + s * 0.26, oy + s * 0.74
    h = bottom - top
    thick_polyline(d, [(left, top), (left, bottom)], stroke, GOLD)
    curve = bezier((left, top), (left + h * 0.95, top), (left + h * 0.95, bottom), (left, bottom))
    thick_polyline(d, curve, stroke, GOLD)
    bar = stroke * 0.8
    for fy in (0.44, 0.56):
        y = oy + s * fy
        thick_polyline(d, [(ox + s * 0.24, y), (ox + s * 0.73, y)], bar, GOLD_SOFT)


def gradient(size):
    img = Image.new("RGB", (size, size), EMERALD)
    px = img.load()
    for y in range(size):
        for x in range(size):
            t = min(1.0, (x + y) / (2 * size) * 1.2)
            px[x, y] = tuple(int(EMERALD[i] + (EMERALD_DEEP[i] - EMERALD[i]) * t) for i in range(3))
    return img


def render(size, shape, mark_scale=1.0, background=True):
    big = size * SS
    img = Image.new("RGBA", (big, big), (0, 0, 0, 0))
    if background:
        bg = gradient(big // 4).resize((big, big), Image.BILINEAR).convert("RGBA")
        mask = Image.new("L", (big, big), 0)
        md = ImageDraw.Draw(mask)
        if shape == "circle":
            md.ellipse([0, 0, big - 1, big - 1], fill=255)
        elif shape == "rounded":
            md.rounded_rectangle([0, 0, big - 1, big - 1], radius=int(big * 0.22), fill=255)
        else:
            md.rectangle([0, 0, big, big], fill=255)
        img.paste(bg, (0, 0), mask)
    d = ImageDraw.Draw(img)
    s = big * mark_scale
    off = (big - s) / 2
    draw_mark(d, off, off, s)
    return img.resize((size, size), Image.LANCZOS)


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, optimize=True)


def main():
    for name, f in DENSITIES.items():
        legacy = int(48 * f)
        save(render(legacy, "rounded"), f"{RES}/mipmap-{name}/ic_launcher.png")
        save(render(legacy, "circle"), f"{RES}/mipmap-{name}/ic_launcher_round.png")
        # Adaptive foreground: 108dp canvas, content kept inside the 66dp safe zone.
        fg = int(108 * f)
        save(render(fg, None, mark_scale=0.62, background=False),
             f"{RES}/mipmap-{name}/ic_launcher_foreground.png")
        # Splash logo (Android 12+ splash icon is 240dp with a 160dp circle mask).
        splash = int(240 * f)
        save(render(splash, None, mark_scale=0.6, background=False),
             f"{RES}/drawable-{name}/splash_logo.png")
        # Pre-Android 12 splash: logo on a rounded emerald tile.
        tile = int(120 * f)
        save(render(tile, "rounded"), f"{RES}/drawable-{name}/launch_logo.png")
    save(render(512, "square"), "store/play_store_icon_512.png")
    print("Icons generated.")


if __name__ == "__main__":
    main()
