"""ChatGPT'den gelen hareket pozlarını uygulamaya alır.

PNG/JPG dosyalarını assets/evenly/exercises/ içine doğru adla koy
(ör. march_in_place_b.png). Bu betik hepsini 1440x1080 (4:3, gerekirse ortadan
kırparak) WebP'ye çevirir ve PNG/JPG'yi siler.
Çalıştır: python tool/content/import_exercise_frames.py
"""
import pathlib
from PIL import Image

DIR = pathlib.Path(__file__).resolve().parents[2] / "assets/evenly/exercises"
W, H = 1440, 1080

done = 0
for src in sorted([*DIR.glob("*.png"), *DIR.glob("*.jpg"), *DIR.glob("*.jpeg")]):
    im = Image.open(src).convert("RGB")
    w, h = im.size
    if w / h > W / H:  # fazla geniş: yanlardan kırp
        nw = round(h * W / H); im = im.crop(((w - nw) // 2, 0, (w - nw) // 2 + nw, h))
    else:  # fazla uzun: üstten/alttan kırp
        nh = round(w * H / W); im = im.crop((0, (h - nh) // 2, w, (h - nh) // 2 + nh))
    im = im.resize((W, H), Image.LANCZOS)
    out = src.with_suffix(".webp")
    im.save(out, "WEBP", quality=82, method=6)
    src.unlink()
    done += 1
    print(f"{src.name} -> {out.name}")
print(f"{done} görsel çevrildi")
