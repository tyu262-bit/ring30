#!/usr/bin/env python3
"""Generate the Ring30 icon and all platform icon assets.

Usage:
    python3 tools/generate_icon.py

Outputs:
    assets/icon/ring30_icon.png              1024x1024 opaque master icon
    assets/icon/ring30_icon_foreground.png   1024x1024 transparent adaptive foreground
    assets/icon/ring30_icon_background.png   1024x1024 gradient adaptive background
    assets/icon/ring30_icon_monochrome.png   1024x1024 white silhouette (Android 13+ themed icons)
    assets/icon/ring30_icon_preview.png      512x512 preview used in docs
    android/.../mipmap-*/ic_launcher*.png    legacy + adaptive icon bitmaps
    ios/.../AppIcon.appiconset/*.png         App Store icon set
    ios/.../LaunchImage.imageset/*.png       launch images
"""
from __future__ import annotations

import math
import os
import shutil

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SS = 4  # supersampling factor for crisp edges
SIZE = 1024  # logical icon size in pixels
W = SIZE * SS

# Brand palette (emerald -> teal)
C_TOP_LEFT = (24, 222, 166)      # #18DEA6
C_BOTTOM_RIGHT = (10, 140, 147)  # #0A8C93
C_DEEP = (8, 110, 122)           # #086E7A

FONT_CANDIDATES = [
    "/workspace/.cache/pkgcheck/shared_preferences-2.5.6/extension/devtools/build/assets/packages/devtools_app_shared/fonts/Roboto/Roboto-Black.ttf",
    "/workspace/.cache/pkgcheck/shared_preferences-2.5.6/extension/devtools/build/assets/packages/devtools_app_shared/fonts/Roboto/Roboto-Bold.ttf",
    "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
    "/usr/local/lib/python3.12/site-packages/matplotlib/mpl-data/fonts/ttf/DejaVuSans-Bold.ttf",
]


def find_font() -> str:
    for path in FONT_CANDIDATES:
        if os.path.exists(path):
            return path
    raise SystemExit("No bold font found for icon generation")


def gradient_array(size: int) -> np.ndarray:
    """Diagonal emerald -> teal gradient with a soft radial glow, as RGBA float array."""
    y, x = np.mgrid[0:size, 0:size].astype(np.float32) / float(size - 1)
    # Diagonal ramp 0..1 from top-left to bottom-right
    t = np.clip((x * 0.72 + y * 0.28), 0.0, 1.0)
    # Smooth ease for a richer band in the middle
    t = t * t * (3 - 2 * t) * 0.35 + t * 0.65
    tl = np.array(C_TOP_LEFT, dtype=np.float32)
    br = np.array(C_BOTTOM_RIGHT, dtype=np.float32)
    rgb = tl[None, None, :] * (1 - t[..., None]) + br[None, None, :] * t[..., None]

    # Subtle depth toward the bottom edge
    v = np.clip((y - 0.55) / 0.45, 0.0, 1.0)[..., None]
    deep = np.array(C_DEEP, dtype=np.float32)[None, None, :]
    rgb = rgb * (1 - 0.22 * v) + deep * (0.22 * v)

    # Soft white radial glow behind the emblem
    cx = cy = 0.5
    r = np.sqrt((x - cx) ** 2 + (y - cy) ** 2)
    glow = np.clip(1.0 - r / 0.46, 0.0, 1.0) ** 2.2 * 0.20
    rgb = rgb * (1 - glow[..., None]) + 255.0 * glow[..., None]

    alpha = np.full((size, size, 1), 255.0, dtype=np.float32)
    return np.concatenate([np.clip(rgb, 0, 255), alpha], axis=2).astype(np.uint8)


def draw_emblem(base: int, scale: float = 1.0, color=(255, 255, 255)) -> Image.Image:
    """Draw the soundwave ring + '30' emblem on a transparent RGBA layer.

    base: canvas size (px). scale: 1.0 = emblem as designed for a 1024 master icon.
    """
    layer = Image.new("RGBA", (base, base), (0, 0, 0, 0))
    draw = ImageDraw.Draw(layer)
    cx = cy = base / 2.0
    u = (base / float(SIZE)) * scale  # 1 design unit -> px

    # --- Soundwave ring -----------------------------------------------------
    bars = 48
    ring_radius = 338.0 * u
    bar_width = 25.0 * u
    base_len = 20.0 * u
    amp = 96.0 * u

    for i in range(bars):
        theta = (i / bars) * 2 * math.pi - math.pi / 2
        # Lively, asymmetric equalizer profile made of three harmonics
        w = (
            0.52 * abs(math.sin(3 * theta + 0.55))
            + 0.30 * abs(math.sin(7 * theta + 0.2))
            + 0.18 * abs(math.sin(11 * theta + 0.9))
        )
        # Make the top/bottom slightly taller, like a swinging sound wave
        w = 0.35 + 0.65 * w
        length = base_len + amp * w
        r_in = ring_radius - length / 2.0
        r_out = ring_radius + length / 2.0
        dx, dy = math.cos(theta), math.sin(theta)
        p1 = (cx + dx * r_in, cy + dy * r_in)
        p2 = (cx + dx * r_out, cy + dy * r_out)
        # Round-capped radial bar
        draw.line([p1, p2], fill=color + (238,), width=int(round(bar_width)))
        for (px, py) in (p1, p2):
            r = bar_width / 2.0
            draw.ellipse([px - r, py - r, px + r, py + r], fill=color + (238,))

    # --- Center "30" --------------------------------------------------------
    font_path = find_font()
    font_size = int(round(272 * u))
    font = ImageFont.truetype(font_path, font_size)
    text = "30"
    # Measure with anchor "mm" for true visual centering
    tx, ty = cx, cy - 10 * u
    # Soft shadow
    shadow = Image.new("RGBA", (base, base), (0, 0, 0, 0))
    sdraw = ImageDraw.Draw(shadow)
    sdraw.text((tx, ty + 10 * u), text, font=font, fill=(4, 60, 66, 120), anchor="mm")
    shadow = shadow.filter(ImageFilter.GaussianBlur(radius=12 * u))
    layer = Image.alpha_composite(layer, shadow)
    draw = ImageDraw.Draw(layer)
    draw.text((tx, ty), text, font=font, fill=color + (255,), anchor="mm")

    return layer


def compose_master(base: int, emblem_scale: float = 1.0, with_bg: bool = True) -> Image.Image:
    if with_bg:
        bg = Image.fromarray(gradient_array(base), mode="RGBA")
    else:
        bg = Image.new("RGBA", (base, base), (0, 0, 0, 0))
    emblem = draw_emblem(base, scale=emblem_scale)
    return Image.alpha_composite(bg, emblem)


def save_png(img: Image.Image, path: str, *, opaque: bool = False) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    out = img
    if opaque and out.mode != "RGB":
        bg = Image.new("RGB", out.size, C_BOTTOM_RIGHT)
        bg.paste(out, mask=out.split()[-1])
        out = bg
    out.save(path, "PNG", optimize=True)


def main() -> None:
    assets = os.path.join(ROOT, "assets", "icon")

    # --- Master assets (supersampled then downscaled) ------------------------
    master_ss = compose_master(W, emblem_scale=1.0)
    master = master_ss.resize((SIZE, SIZE), Image.LANCZOS)
    save_png(master, os.path.join(assets, "ring30_icon.png"), opaque=True)

    # Adaptive foreground: motif inside Android's 66/108 safe zone (~61%)
    fg_ss = draw_emblem(W, scale=0.765)
    fg = fg_ss.resize((SIZE, SIZE), Image.LANCZOS)
    save_png(fg, os.path.join(assets, "ring30_icon_foreground.png"))

    bg = Image.fromarray(gradient_array(SIZE), mode="RGBA")
    save_png(bg, os.path.join(assets, "ring30_icon_background.png"), opaque=True)

    mono_ss = draw_emblem(W, scale=0.765)
    mono = mono_ss.resize((SIZE, SIZE), Image.LANCZOS)
    save_png(mono, os.path.join(assets, "ring30_icon_monochrome.png"))

    preview = master.resize((512, 512), Image.LANCZOS)
    save_png(preview, os.path.join(assets, "ring30_icon_preview.png"), opaque=True)

    # --- Android mipmaps ------------------------------------------------------
    res = os.path.join(ROOT, "android", "app", "src", "main", "res")
    legacy = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    adaptive = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}
    for dpi, px in legacy.items():
        save_png(master.resize((px, px), Image.LANCZOS), os.path.join(res, f"mipmap-{dpi}", "ic_launcher.png"), opaque=True)
    for dpi, px in adaptive.items():
        save_png(fg.resize((px, px), Image.LANCZOS), os.path.join(res, f"mipmap-{dpi}", "ic_launcher_foreground.png"))
        save_png(bg.resize((px, px), Image.LANCZOS), os.path.join(res, f"mipmap-{dpi}", "ic_launcher_background.png"), opaque=True)
        save_png(mono.resize((px, px), Image.LANCZOS), os.path.join(res, f"mipmap-{dpi}", "ic_launcher_monochrome.png"))

    # --- iOS AppIcon set ------------------------------------------------------
    appicon_dir = os.path.join(ROOT, "ios", "Runner", "Assets.xcassets", "AppIcon.appiconset")
    ios_icons = {
        "Icon-App-20x20@1x.png": 20, "Icon-App-20x20@2x.png": 40, "Icon-App-20x20@3x.png": 60,
        "Icon-App-29x29@1x.png": 29, "Icon-App-29x29@2x.png": 58, "Icon-App-29x29@3x.png": 87,
        "Icon-App-40x40@1x.png": 40, "Icon-App-40x40@2x.png": 80, "Icon-App-40x40@3x.png": 120,
        "Icon-App-60x60@2x.png": 120, "Icon-App-60x60@3x.png": 180,
        "Icon-App-76x76@1x.png": 76, "Icon-App-76x76@2x.png": 152,
        "Icon-App-83.5x83.5@2x.png": 167,
        "Icon-App-1024x1024@1x.png": 1024,
    }
    for name, px in ios_icons.items():
        save_png(master.resize((px, px), Image.LANCZOS), os.path.join(appicon_dir, name), opaque=True)

    # --- iOS LaunchImage ------------------------------------------------------
    launch_dir = os.path.join(ROOT, "ios", "Runner", "Assets.xcassets", "LaunchImage.imageset")
    for name, (w, h) in {
        "LaunchImage.png": (168, 185),
        "LaunchImage@2x.png": (336, 370),
        "LaunchImage@3x.png": (504, 555),
    }.items():
        canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        side = int(min(w, h) * 0.62)
        logo = master.resize((side, side), Image.LANCZOS)
        # Rounded mask
        mask = Image.new("L", (side, side), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, side - 1, side - 1], radius=int(side * 0.24), fill=255)
        canvas.paste(logo, ((w - side) // 2, (h - side) // 2), mask)
        save_png(canvas, os.path.join(launch_dir, name))

    print("Ring30 icons generated:")
    for p in [
        os.path.join(assets, "ring30_icon.png"),
        os.path.join(assets, "ring30_icon_foreground.png"),
        os.path.join(assets, "ring30_icon_background.png"),
        os.path.join(assets, "ring30_icon_monochrome.png"),
    ]:
        with Image.open(p) as im:
            print(" ", os.path.relpath(p, ROOT), im.size, im.mode)


if __name__ == "__main__":
    main()
