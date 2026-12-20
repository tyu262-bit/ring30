#!/usr/bin/env python3
"""Derive every Ring30 platform icon asset from the 1024x1024 master icon.

Usage:
    python3 tools/generate_icon.py

The master icon (assets/icon/ring30_icon.png, 1024x1024 opaque RGB) is the single
source of truth. The script reads it and regenerates:

    assets/icon/ring30_icon_background.png   1024x1024 opaque gradient, reconstructed
                                             from the master's own background (degree-4
                                             polynomial fit per channel)
    assets/icon/ring30_icon_foreground.png   1024x1024 RGBA transparent adaptive foreground:
                                             the subject is cut out from the master and
                                             scaled/centred inside Android's 66/108 safe zone
    assets/icon/ring30_icon_monochrome.png   1024x1024 white silhouette (Android 13+ themed
                                             icons), same placement as the foreground
    assets/icon/ring30_icon_preview.png      512x512 preview used in docs
    web/icon.png                             512x512 site icon (favicon / landing page)
    android/.../mipmap-*/ic_launcher*.png     legacy + adaptive layers at 5 densities
    ios/.../AppIcon.appiconset/*.png         full App Store icon set (opaque, exact sizes)
    ios/.../LaunchImage.imageset/*.png       rounded launch image

Requires Python 3 + Pillow + numpy.
"""
from __future__ import annotations

import os
from collections import deque

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SIZE = 1024  # master size in px
SAFE_RATIO = 66.0 / 108.0  # Android adaptive icon safe-zone diameter / canvas


def smoothstep(lo: float, hi: float, x: np.ndarray) -> np.ndarray:
    t = np.clip((x - lo) / (hi - lo), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def dilate(mask: np.ndarray, radius: int) -> np.ndarray:
    img = Image.fromarray((mask.astype(np.uint8)) * 255, "L")
    return np.array(img.filter(ImageFilter.MaxFilter(2 * radius + 1))) > 127


def erode(mask: np.ndarray, radius: int) -> np.ndarray:
    img = Image.fromarray((mask.astype(np.uint8)) * 255, "L")
    return np.array(img.filter(ImageFilter.MinFilter(2 * radius + 1))) > 127


def components(mask: np.ndarray) -> tuple[np.ndarray, list[int]]:
    """4-connected component labels and sizes (indexed by label, sizes[0] = 0)."""
    h, w = mask.shape
    labels = np.zeros((h, w), np.int32)
    sizes = [0]
    cur = 0
    for y0, x0 in zip(*np.where(mask)):
        y0 = int(y0)
        x0 = int(x0)
        if labels[y0, x0]:
            continue
        cur += 1
        labels[y0, x0] = cur
        q = deque([(y0, x0)])
        n = 0
        while q:
            y, x = q.popleft()
            n += 1
            for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not labels[ny, nx]:
                    labels[ny, nx] = cur
                    q.append((ny, nx))
        sizes.append(n)
    return labels, sizes


def fill_holes(mask: np.ndarray) -> np.ndarray:
    """Return mask with every background region not reachable from the border filled."""
    h, w = mask.shape
    outside = np.zeros((h, w), bool)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if not mask[y, x] and not outside[y, x]:
                outside[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if not mask[y, x] and not outside[y, x]:
                outside[y, x] = True
                q.append((y, x))
    while q:
        y, x = q.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w and not mask[ny, nx] and not outside[ny, nx]:
                outside[ny, nx] = True
                q.append((ny, nx))
    return ~outside


def fit_background(rgb: np.ndarray, deg: int = 4) -> np.ndarray:
    """Smooth polynomial fit of the master's background gradient (per channel)."""
    h, w, _ = rgb.shape
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    xn = xx / (w - 1) * 2 - 1
    yn = yy / (h - 1) * 2 - 1
    cols = []
    for i in range(deg + 1):
        for j in range(deg + 1 - i):
            cols.append((xn ** i) * (yn ** j))
    a_all = np.stack(cols, axis=-1)
    sel = np.ones((h, w), bool)
    pred = np.zeros_like(rgb)
    for _ in range(6):
        a = a_all[sel]
        for c in range(3):
            coef, *_ = np.linalg.lstsq(a, rgb[..., c][sel], rcond=None)
            pred[..., c] = a_all @ coef
        res = np.abs(rgb - pred).max(axis=2)
        sel = res < 8
    return np.clip(pred, 0, 255)


def save_png(img: Image.Image, path: str) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.save(path, "PNG", optimize=True)


def build_adaptive_layers(master: Image.Image):
    """Cut the subject out of the master -> (background RGB, foreground RGBA, monochrome RGBA)."""
    rgb = np.array(master.convert("RGB")).astype(np.float32)
    h, w, _ = rgb.shape
    assert (h, w) == (SIZE, SIZE), f"master must be {SIZE}x{SIZE}, got {w}x{h}"

    # 1. Background = smooth gradient fitted to the master's background.
    bg = fit_background(rgb)
    mag = np.sqrt(((rgb - bg) ** 2).sum(axis=2))

    # 2. Subject mask: pixels that differ from the background, minus tiny noise specks.
    labels, sizes = components(mag > 4.5)
    keep_ids = [i for i in range(1, len(sizes)) if sizes[i] >= 1000]
    mask_keep = np.isin(labels, keep_ids)

    # 3. Soft alpha: full opacity inside the subject, feathered where the glow fades out.
    w_img = Image.fromarray((mask_keep.astype(np.uint8)) * 255, "L").filter(ImageFilter.GaussianBlur(4.0))
    support_w = np.clip(np.array(w_img).astype(np.float32) / 255.0 * 2.0, 0.0, 1.0)
    alpha = smoothstep(2.5, 6.0, mag) * support_w

    # 4. Geometry: centre the subject's bounding box and fit it inside the 66/108 safe-zone circle.
    solid = alpha > 0.5
    ys, xs = np.where(solid)
    x0, x1, y0, y1 = int(xs.min()), int(xs.max()), int(ys.min()), int(ys.max())
    cx, cy = (x0 + x1) / 2.0, (y0 + y1) / 2.0
    yy, xx = np.mgrid[0:SIZE, 0:SIZE].astype(np.float32)
    r_max = np.sqrt((xx - cx) ** 2 + (yy - cy) ** 2)[alpha > 0.02].max()
    safe_r = SIZE * (SAFE_RATIO / 2.0)
    scale = min(1.0, safe_r / r_max)
    new = int(round(SIZE * scale))
    offx = int(round(SIZE / 2 - cx * scale))
    offy = int(round(SIZE / 2 - cy * scale))

    # RGB keeps the master pixels everywhere so resampling never bleeds black at edges.
    rgba = np.dstack([rgb, alpha * 255.0]).astype(np.uint8)
    fg_small = Image.fromarray(rgba, "RGBA").resize((new, new), Image.LANCZOS)
    foreground = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    foreground.paste(fg_small, (offx, offy))

    # 5. Monochrome silhouette: crisp object shapes only (no soft glow halo).
    lum_src = rgb @ np.array([0.2126, 0.7152, 0.0722], np.float32)
    lum_bg = bg @ np.array([0.2126, 0.7152, 0.0722], np.float32)
    dark = lum_src < (lum_bg - 10.0)

    shape = mag > 95.0
    lab2, sz2 = components(shape)
    shape = np.isin(lab2, [i for i in range(1, len(sz2)) if sz2[i] >= 150])
    shape = erode(dilate(shape, 2), 2)  # close small nicks on edges

    # Fill interior holes: small ones, or dark object details (sound hole, fretboard, bridge).
    outside = ~fill_holes(shape)
    hole_labels, hole_sizes = components(~shape & ~outside)
    fill = np.zeros(shape.shape, bool)
    for k in range(1, len(hole_sizes)):
        hm = hole_labels == k
        if hole_sizes[k] < 700 or dark[hm].mean() > 0.5:
            fill |= hm
    shape |= fill

    # Drop the ground shadow: large dark regions outside the object silhouette.
    sh_labels, sh_sizes = components(dark & ~shape)
    big_shadow = np.zeros(shape.shape, bool)
    for k in range(1, len(sh_sizes)):
        if sh_sizes[k] > 400:
            big_shadow |= sh_labels == k
    silhouette = shape & ~big_shadow
    lab3, sz3 = components(silhouette)
    silhouette = np.isin(lab3, [i for i in range(1, len(sz3)) if sz3[i] >= 150])

    sil_small = Image.fromarray((silhouette.astype(np.uint8)) * 255, "L").resize((new, new), Image.LANCZOS)
    sil_canvas = Image.new("L", (SIZE, SIZE), 0)
    sil_canvas.paste(sil_small, (offx, offy))
    sil_canvas = sil_canvas.filter(ImageFilter.GaussianBlur(0.8))
    monochrome = Image.new("RGBA", (SIZE, SIZE), (255, 255, 255, 0))
    monochrome.putalpha(sil_canvas)

    background = Image.fromarray(bg.astype(np.uint8), "RGB")
    return background, foreground, monochrome


def main() -> None:
    assets = os.path.join(ROOT, "assets", "icon")
    master_path = os.path.join(assets, "ring30_icon.png")
    master = Image.open(master_path).convert("RGB")
    assert master.size == (SIZE, SIZE), f"master must be {SIZE}x{SIZE}"
    # Normalise the master on disk to opaque RGB (no alpha, optimised PNG).
    save_png(master, master_path)

    background, foreground, monochrome = build_adaptive_layers(master)
    save_png(background, os.path.join(assets, "ring30_icon_background.png"))
    save_png(foreground, os.path.join(assets, "ring30_icon_foreground.png"))
    save_png(monochrome, os.path.join(assets, "ring30_icon_monochrome.png"))

    # Preview (docs) + web icon (favicon / landing page)
    preview = master.resize((512, 512), Image.LANCZOS)
    save_png(preview, os.path.join(assets, "ring30_icon_preview.png"))
    save_png(preview, os.path.join(ROOT, "web", "icon.png"))

    # --- Android mipmaps ------------------------------------------------------
    res = os.path.join(ROOT, "android", "app", "src", "main", "res")
    legacy = {"mdpi": 48, "hdpi": 72, "xhdpi": 96, "xxhdpi": 144, "xxxhdpi": 192}
    adaptive = {"mdpi": 108, "hdpi": 162, "xhdpi": 216, "xxhdpi": 324, "xxxhdpi": 432}
    for dpi, px in legacy.items():
        save_png(master.resize((px, px), Image.LANCZOS), os.path.join(res, f"mipmap-{dpi}", "ic_launcher.png"))
    for dpi, px in adaptive.items():
        save_png(foreground.resize((px, px), Image.LANCZOS), os.path.join(res, f"mipmap-{dpi}", "ic_launcher_foreground.png"))
        save_png(background.resize((px, px), Image.LANCZOS), os.path.join(res, f"mipmap-{dpi}", "ic_launcher_background.png"))
        save_png(monochrome.resize((px, px), Image.LANCZOS), os.path.join(res, f"mipmap-{dpi}", "ic_launcher_monochrome.png"))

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
        save_png(master.resize((px, px), Image.LANCZOS), os.path.join(appicon_dir, name))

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
        mask = Image.new("L", (side, side), 0)
        ImageDraw.Draw(mask).rounded_rectangle([0, 0, side - 1, side - 1], radius=int(side * 0.24), fill=255)
        canvas.paste(logo, ((w - side) // 2, (h - side) // 2), mask)
        save_png(canvas, os.path.join(launch_dir, name))

    print("Ring30 icons generated from", os.path.relpath(master_path, ROOT))
    for p in (
        os.path.join(assets, "ring30_icon.png"),
        os.path.join(assets, "ring30_icon_foreground.png"),
        os.path.join(assets, "ring30_icon_background.png"),
        os.path.join(assets, "ring30_icon_monochrome.png"),
        os.path.join(assets, "ring30_icon_preview.png"),
        os.path.join(ROOT, "web", "icon.png"),
    ):
        with Image.open(p) as im:
            print(" ", os.path.relpath(p, ROOT), im.size, im.mode)


if __name__ == "__main__":
    main()
