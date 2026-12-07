"""Ekran görüntülerini (PNG) alttaki boş zemini kırparak JPEG'e çevirir.

Çalıştırma: python tool/screenshots/to_jpg.py   (Pillow gerekir)
"""
import glob
import os

from PIL import Image

DIR = os.path.join(os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__)))), "docs", "design", "screens")

for f in sorted(glob.glob(os.path.join(DIR, "*.png"))):
    im = Image.open(f).convert("RGB")
    w, h = im.size
    px = im.load()
    bg = px[5, h - 5]
    bottom = h
    for y in range(h - 1, 0, -8):
        if any(abs(px[x, y][0] - bg[0]) + abs(px[x, y][1] - bg[1]) > 12 for x in range(0, w, 6)):
            bottom = min(h, y + 60)
            break
    im.crop((0, 0, w, bottom)).save(f[:-4] + ".jpg", quality=82, optimize=True)
    os.remove(f)
    print(os.path.basename(f[:-4]) + ".jpg")
