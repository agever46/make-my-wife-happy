#!/usr/bin/env python3
"""Cut the white background off the Gemini weapon concept images and write the 128 px HUD/shop icons.

Usage: python3 tools/make_weapon_icons.py   (run from the repo root; needs Pillow, numpy, scipy-free)
Reads docs/art-source/weapons/<id>_gemini_2026-12-08.jpg, writes assets/items/<id>.png (same names as the old placeholders).
"""
import numpy as np
from collections import deque
from PIL import Image, ImageFilter

SIZE = 128
MARGIN = 6


def cut(path):
    im = Image.open(path).convert("RGB")
    a = np.asarray(im).astype(int)
    near_white = (a.min(axis=2) >= 232)
    h, w = near_white.shape
    bg = np.zeros((h, w), bool)
    dq = deque()
    for x in range(w):
        for y in (0, h - 1):
            if near_white[y, x] and not bg[y, x]:
                bg[y, x] = True; dq.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if near_white[y, x] and not bg[y, x]:
                bg[y, x] = True; dq.append((y, x))
    while dq:
        y, x = dq.popleft()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w and near_white[ny, nx] and not bg[ny, nx]:
                bg[ny, nx] = True; dq.append((ny, nx))
    alpha = Image.fromarray(((~bg) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(1.2))
    out = im.convert("RGBA")
    out.putalpha(alpha)
    return out.crop(out.getbbox())


for wid in ("pistol", "shotgun", "smg", "rifle"):
    img = cut("docs/art-source/weapons/%s_gemini_2026-12-08.jpg" % wid)
    box = SIZE - 2 * MARGIN
    s = min(box / img.width, box / img.height)
    img = img.resize((max(1, round(img.width * s)), max(1, round(img.height * s))), Image.LANCZOS)
    canvas = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    canvas.paste(img, ((SIZE - img.width) // 2, (SIZE - img.height) // 2), img)
    canvas.save("assets/items/%s.png" % wid, optimize=True)
    print(wid, img.size)
