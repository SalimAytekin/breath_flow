"""Hareket görsellerinden kişi/ekipman maskesi ve gölge haritası üretir.

Çıktı (assets/evenly/exercise_masks, 720×1080 gri): üst yarı kişi, ekipman ve minder;
alt yarı fotoğraftaki gerçek yer gölgesi (beyaz: gölge yok). Oynatıcı yalnız stüdyo
zeminini yeşile boyar ve gölgeyi belirginleştirir; fotoğrafların kendisi değişmez.
Kişinin kapladığı alan da player_picture_bounds.dart dosyasına yazılır.
Yeni bir hareket görseli eklenince çalıştırılır:

    pip install numpy opencv-python-headless onnxruntime
    python tool/exercise_masks.py <isnet-general-use.onnx yolu> [kare adı ...]

Ardından tool/exercise_frame_scale.py çalıştırılır: kare ölçeklerini hesaplar ve
player_picture_bounds.dart dosyasını ölçeklenmiş karelere göre yeniden yazar.

Model (Apache-2.0, uygulamaya girmez):
https://github.com/danielgatis/rembg/releases/download/v0.0.0/isnet-general-use.onnx
"""
import glob
import os
import sys

import cv2
import numpy as np

SRC, OUT = "assets/evenly/exercises", "assets/evenly/exercise_masks"
BOUNDS = "lib/features/body/ui/player_picture_bounds.dart"
SIZE = (720, 540)

# Minder üstünde yapılan hareketler: minder zemine karışmasın, hep kendi grisiyle görünsün.
MATS = """barbell_floor_press barbell_glute_bridge bicycle_crunch bird_dog cat_cow childs_pose dead_bug
dumbbell_floor_press dumbbell_glute_bridge dumbbell_lying_triceps_extension floor_to_stand glute_bridge hamstring_walkout
hip_flexor_stretch leg_raise open_book pelvic_tilt plank prone_elbow_row seated_towel_row side_plank side_plank_straight
single_leg_glute_bridge superman""".split()

# Kısa saçlı erkek modelin hareketleri: saç temizliği gerekmez, siyah plakayı saç sanıp çubuğu siler.
SHORT_HAIR = ("barbell", "dumbbell", "goblet", "hammer_curl", "concentration_curl", "farmer", "push_up", "close_grip_push_up", "decline_push_up", "pike_push_up", "shoulder_tap")


def predict(session, img):
    h, w = img.shape[:2]
    pad = 60  # kenara değen el ve ayaklar kaybolmasın
    big = cv2.copyMakeBorder(img, pad, pad, pad, pad, cv2.BORDER_REPLICATE)
    x = cv2.resize(big, (1024, 1024), interpolation=cv2.INTER_AREA)[:, :, ::-1].astype(np.float32) / 255 - 0.5
    y = session.run(None, {session.get_inputs()[0].name: x.transpose(2, 0, 1)[None]})[0][0, 0]
    y = (y - y.min()) / (y.max() - y.min() + 1e-6)
    return cv2.resize(y, (big.shape[1], big.shape[0]))[pad : pad + h, pad : pad + w]


def clear_hair(img, m):
    """Saç telleri arasında kalan gri zemini maskeden çıkarır."""
    f = img.astype(np.float32) / 255
    ground = f[m < 0.02]
    if not len(ground):
        return m
    blurred = cv2.GaussianBlur(np.where(m[..., None] < 0.02, f, 0), (0, 0), 40)
    weight = cv2.GaussianBlur((m < 0.02).astype(np.float32), (0, 0), 40)[..., None]
    local = np.where(weight > 0.02, blurred / np.maximum(weight, 1e-4), np.median(ground, axis=0))
    lum = f.mean(2)
    hair = (lum < 0.30) & (f[..., 2] - f[..., 0] > 0.03) & (m > 0.5)  # koyu ve sıcak
    hair = cv2.morphologyEx(hair.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3)))
    near = cv2.GaussianBlur(cv2.dilate(hair, np.ones((15, 15))).astype(np.float32), (0, 0), 3)
    neutral = np.clip(1.6 - (f.max(2) - f.min(2)) / 0.05, 0, 1)
    alpha = np.clip((np.abs(f - local).max(2) - 0.02) / 0.16, 0, 1)
    return m * (1 - near * neutral * (1 - alpha))


def ground_ratio(f, m):
    """Zemin pikselinin, çevresindeki boş zemine göre parlaklığı (1: gölgesiz)."""
    lum = f.mean(2)
    free = ((cv2.dilate(m, np.ones((9, 9))) < 0.05) & (lum > 0.42)).astype(np.float32)
    blur = lambda a: cv2.GaussianBlur(a, (0, 0), sigmaX=120, sigmaY=14)
    return lum / np.maximum(blur(lum * free) / np.maximum(blur(free), 1e-3), 0.2)


def base(name):
    return name[:-2] if name[-2:] in ("_b", "_c", "_d") else name


def add_mat(f, m):
    """Maskenin zemin sandığı minder parçalarını ekler."""
    r = cv2.GaussianBlur(ground_ratio(f, m), (0, 0), 1)
    dark = ((r < 0.84) & (f.max(2) - f.min(2) < 0.07)).astype(np.uint8)
    dark[: int(SIZE[1] * 0.5)] = 0
    both = (dark | (m > 0.5)).astype(np.uint8)
    both = cv2.morphologyEx(both, cv2.MORPH_CLOSE, np.ones((5, 5)))
    n, lab, stat, _ = cv2.connectedComponentsWithStats(both)
    keep = np.isin(lab, [i for i in range(1, n) if stat[i, 4] > 500]) & ((dark > 0) | (m > 0.5))
    add = cv2.morphologyEx((keep & (m <= 0.5)).astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3)))
    add = cv2.morphologyEx((add | (m > 0.5)).astype(np.uint8), cv2.MORPH_CLOSE, np.ones((7, 7)))
    add = cv2.dilate(add, np.array([[0, 1, 0], [0, 1, 0], [0, 0, 0]], np.uint8))  # alt kenardaki ince çizgi mindere aittir
    low = np.arange(SIZE[1])[:, None] > SIZE[1] * 0.5
    return np.where(low, np.maximum(m, cv2.GaussianBlur(add.astype(np.float32), (0, 0), 0.8)), m)


def shadow(f, m):
    """Fotoğraftaki yer gölgesi, güçlendirilmiş. Duvar ve fon dokusu dışarıda kalır."""
    h = SIZE[1]
    r = np.where(m > 0.4, 1, ground_ratio(f, m))
    dark = np.clip((0.965 - r) / 0.45, 0, 1) ** 0.75
    rows = np.where((m > 0.5).sum(1) > 3)[0]
    foot = rows.max() / h if len(rows) else 0.9
    y = np.linspace(0, 1, h)[:, None]
    dark = dark * np.clip((y - (foot - 0.24)) / 0.12, 0, 1)
    # Gölge kişinin altına da sürer: maskenin kenarında açık çizgi kalmasın.
    near = cv2.GaussianBlur(dark, (0, 0), 5)
    seen = cv2.GaussianBlur((m <= 0.4).astype(np.float32), (0, 0), 5)
    dark = np.where(m > 0.4, near / np.maximum(seen, 0.15), dark)
    return cv2.GaussianBlur(np.clip(dark, 0, 1), (0, 0), 1.6)


def finish(name, img, m):
    """[m] 0–1. Sonuç: üstte maske, altta gölge haritası."""
    h, w = m.shape
    if name.startswith("doorway_chest_stretch"):  # beyaz kapı kasası zemindir
        f = img.astype(np.float32) / 255
        white = (f.min(2) > 0.62) & (f.max(2) - f.min(2) < 0.06)
        white[int(h * 0.80) :] = False
        white = cv2.dilate(white.astype(np.uint8), np.ones((9, 9))).astype(bool)
        m = np.where(white, 0, m)
    small = cv2.resize(img, SIZE, interpolation=cv2.INTER_AREA)
    f = small.astype(np.float32) / 255
    m = cv2.resize(m, SIZE, interpolation=cv2.INTER_AREA)
    if not name.startswith(SHORT_HAIR):
        m = clear_hair(small, m)
    if base(name) in MATS:
        m = add_mat(f, m)
    shade = shadow(f, m)
    # Fotoğrafın kenarında kesilen gövde ya da direk sert çizgiyle bitmesin.
    for turn in range(4):  # üst, sonra döndürülerek diğer kenarlar
        r = np.rot90(m, turn).copy()
        cut = cv2.GaussianBlur((r[1] > 0.5).astype(np.float32)[None], (31, 1), 0)[0]
        if cut.max() > 0.2:
            band = int(r.shape[0] * (0.16 if cut.mean() > 0.12 else 0.07))
            t = np.linspace(0, 1, band)[:, None]
            ramp = t * t * (3 - 2 * t)
            r[:band] *= 1 - (1 - ramp) * np.clip(cut * 1.6, 0, 1)[None]
        m = np.rot90(r, -turn)
    return (np.clip(np.vstack([m, 1 - shade * 0.86]), 0, 1) * 255).astype(np.uint8)


def write_bounds():
    """Bütün pozların birlikte kapladığı alan (binde): sol, üst, sağ, alt."""
    box = {}
    for p in sorted(glob.glob(f"{OUT}/*.webp")):
        m = cv2.imread(p, 0)[: SIZE[1]] > 100
        m = cv2.morphologyEx(m.astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3)))
        ys, xs = np.where(m.any(1))[0], np.where(m.any(0))[0]
        b = [xs[0] / SIZE[0], ys[0] / SIZE[1], (xs[-1] + 1) / SIZE[0], (ys[-1] + 1) / SIZE[1]]
        k = base(os.path.basename(p)[:-5])
        o = box.get(k, [1, 1, 0, 0])
        box[k] = [min(o[0], b[0]), min(o[1], b[1]), max(o[2], b[2]), max(o[3], b[3])]
    with open(BOUNDS, "w") as out:
        out.write("// tool/exercise_masks.py üretir; elle değiştirilmez.\n")
        out.write("/// Hareketin bütün pozlarında kişi, ekipman ve minderin kapladığı alan (binde): sol, üst, sağ, alt.\n")
        out.write("const playerPictureBounds = <String, (int, int, int, int)>{\n")
        for k, b in box.items():
            out.write(f"  '{k}': ({', '.join(str(round(v * 1000)) for v in b)}),\n")
        out.write("};\n")


def main():
    import onnxruntime as ort

    names = sys.argv[2:] or [os.path.basename(p)[:-5] for p in sorted(glob.glob(f"{SRC}/*.webp"))]
    session = ort.InferenceSession(sys.argv[1])
    os.makedirs(OUT, exist_ok=True)
    for n in names:
        img = cv2.imread(f"{SRC}/{n}.webp")
        cv2.imwrite(f"{OUT}/{n}.webp", finish(n, img, predict(session, img)), [cv2.IMWRITE_WEBP_QUALITY, 82])
        print(n)
    write_bounds()


if __name__ == "__main__":
    main()
