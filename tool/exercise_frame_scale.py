"""Aynı hareketin karelerinde kişinin ölçeğini eşitler (oynatıcıda "zoom" hissi olmasın).

Üretilmiş fotoğraflarda kişi kareden kareye farklı büyüklükte çıkabiliyor (ör. squat'ta çömelen
kişi ayaktakinden %28 büyük). Fotoğraflar değişmez: her kare için bir ölçek ve sabit kalacak temas
noktası (zemin çizgisi, ayak/el/minder bandının ortası) hesaplanır; oynatıcı kareyi çizerken
uygular. Ölçek yalnız küçültür (≤1), oranlar korunur, esnetme ve kırpma yoktur.

Ölçek: MediaPipe Pose ile kol, önkol, uyluk, baldır, gövde ve ayak segment uzunluklarının kareler
arası oranlarının medyanı. Güvenilmeyen durumda kare olduğu gibi kalır:
  - 6'dan az ortak segment ya da oranların yayılımı (IQR) %15'ten büyük,
  - minderli harekette minder boyu oranı beden oranından %5'ten fazla farklı,
  - kareler arası fark %4'ten küçük (göze görünmez).

Ayrıca player_picture_bounds.dart, ölçeklenmiş karelere göre yeniden yazılır. exercise_masks.py
her çalıştığında ardından bu da çalıştırılır:

    pip install numpy opencv-python-headless mediapipe
    python tool/exercise_frame_scale.py <pose_landmarker_heavy.task yolu>

Model (Apache-2.0, uygulamaya girmez):
https://storage.googleapis.com/mediapipe-models/pose_landmarker/pose_landmarker_heavy/float16/latest/pose_landmarker_heavy.task
"""
import glob
import math
import os
import sys

import cv2
import numpy as np

SRC, MSK = "assets/evenly/exercises", "assets/evenly/exercise_masks"
FRAMES = "lib/features/body/ui/player_picture_frames.dart"
BOUNDS = "lib/features/body/ui/player_picture_bounds.dart"
MIN_DIFF, MAX_SPREAD, MIN_SEGMENTS, MAT_TOLERANCE = 0.04, 0.15, 6, 0.05

# Kol, önkol, uyluk, baldır, gövde (omuz-kalça), ayak (topuk-parmak, bilek-parmak); iki yan.
SEGMENTS = [(11, 13), (12, 14), (13, 15), (14, 16), (23, 25), (24, 26), (25, 27), (26, 28),
            (11, 23), (12, 24), (29, 31), (30, 32), (27, 31), (28, 32)]

MATS = set("""barbell_floor_press barbell_glute_bridge bicycle_crunch bird_dog cat_cow childs_pose dead_bug
dumbbell_floor_press dumbbell_glute_bridge dumbbell_lying_triceps_extension floor_to_stand glute_bridge hamstring_walkout
hip_flexor_stretch leg_raise open_book pelvic_tilt plank prone_elbow_row seated_towel_row side_plank side_plank_straight
single_leg_glute_bridge superman""".split())


def base(name):
    return name[:-2] if name[-2:] in ("_b", "_c", "_d") else name


def frames_of(ex):
    return [n for n in (ex, ex + "_b", ex + "_c", ex + "_d") if os.path.exists(f"{SRC}/{n}.webp")]


def mask(name, level=128):
    m = cv2.imread(f"{MSK}/{name}.webp", 0)
    return m[: m.shape[0] // 2] > level


def landmarks(model):
    import mediapipe as mp
    from mediapipe.tasks.python import BaseOptions, vision

    det = vision.PoseLandmarker.create_from_options(vision.PoseLandmarkerOptions(
        base_options=BaseOptions(model_asset_path=model), running_mode=vision.RunningMode.IMAGE,
        num_poses=1, min_pose_detection_confidence=0.3))
    out = {}
    for p in sorted(glob.glob(f"{SRC}/*.webp")):
        rgb = np.ascontiguousarray(cv2.cvtColor(cv2.imread(p), cv2.COLOR_BGR2RGB))
        r = det.detect(mp.Image(image_format=mp.ImageFormat.SRGB, data=rgb))
        if r.pose_landmarks:
            h, w = rgb.shape[:2]
            out[os.path.basename(p)[:-5]] = [(l.x * w, l.y * h, l.visibility) for l in r.pose_landmarks[0]]
    return out


def ratio(lm, ref, other):
    """ref'teki kişinin other'dakine göre büyüklüğü: (medyan, IQR, segment sayısı)."""
    if ref not in lm or other not in lm:
        return None

    def lengths(n):
        p = lm[n]
        return {s: math.dist(p[s[0]][:2], p[s[1]][:2]) for s in SEGMENTS if p[s[0]][2] > 0.5 and p[s[1]][2] > 0.5}

    a, b = lengths(ref), lengths(other)
    r = np.array([a[s] / b[s] for s in a if s in b and a[s] > 8 and b[s] > 8])
    if len(r) < 3:
        return None
    return float(np.median(r)), float(np.percentile(r, 75) - np.percentile(r, 25)), len(r)


def mat_width(name):
    m = mask(name)
    g = np.where(m.sum(1) > 3)[0].max() + 1
    xs = np.where(m[g - 8 : g - 2].any(0))[0]
    return xs.max() - xs.min()


def anchor(name):
    """Sabit kalan temas noktası (0–1): zemin çizgisi ve en alttaki bandın yatay ortası."""
    m = mask(name)
    h, w = m.shape
    rows = np.where(m.sum(1) > 3)[0]
    top, g = rows.min(), rows.max() + 1
    xs = np.where(m[max(top, g - max(4, int(0.04 * (g - top)))) : g])[1]
    return xs.mean() / w, g / h


def fit(lm):
    """Hareket -> her kare için (ölçek, çapa x, zemin y); düzeltme gerekmeyen hareket yok."""
    out, skipped = {}, []
    names = sorted({base(os.path.basename(p)[:-5]) for p in glob.glob(f"{SRC}/*.webp")})
    for ex in names:
        fr = frames_of(ex)
        if len(fr) < 2:
            continue
        sizes, why = [1.0], None
        for f in fr[1:]:
            r = ratio(lm, fr[0], f)
            if r is None or r[2] < MIN_SEGMENTS or r[1] / r[0] > MAX_SPREAD:
                why = "ölçüm zayıf"
                break
            if ex in MATS and abs(mat_width(fr[0]) / mat_width(f) / r[0] - 1) > MAT_TOLERANCE:
                why = "minder ile beden oranı çelişiyor"
                break
            sizes.append(r[0])
        if why:
            skipped.append((ex, why))
            continue
        scales = [s / max(sizes) for s in sizes]
        if max(scales) / min(scales) - 1 < MIN_DIFF:
            continue
        out[ex] = [(s, *anchor(n)) for n, s in zip(fr, scales)]
    return out, skipped


def place(box, t):
    """Kare içindeki kutuyu (0–1) ölçekli karedeki yerine taşır."""
    if t is None:
        return box
    s, ax, gy = t
    l, tp, r, b = box
    return [ax + (l - ax) * s, gy + (tp - gy) * s, ax + (r - ax) * s, gy + (b - gy) * s]


def write(table):
    with open(FRAMES, "w", encoding="utf-8") as out:
        out.write("// tool/exercise_frame_scale.py üretir; elle değiştirilmez.\n")
        out.write("/// Kare başına ölçek ve sabit temas noktası (binde): ölçek, çapa x, zemin y.\n")
        out.write("/// Listede olmayan hareketin kareleri olduğu gibi çizilir.\n")
        out.write("const playerPictureFrames = <String, List<(int, int, int)>>{\n")
        for ex, ts in table.items():
            out.write(f"  '{ex}': [{', '.join(f'({round(s * 1000)}, {round(a * 1000)}, {round(g * 1000)})' for s, a, g in ts)}],\n")
        out.write("};\n")
    box, first = {}, {}
    for p in sorted(glob.glob(f"{MSK}/*.webp")):
        n = os.path.basename(p)[:-5]
        m = cv2.morphologyEx(mask(n, 100).astype(np.uint8), cv2.MORPH_OPEN, np.ones((3, 3)))  # exercise_masks.py ile aynı eşik
        h, w = m.shape
        ys, xs = np.where(m.any(1))[0], np.where(m.any(0))[0]
        k = base(n)
        fr = frames_of(k)
        t = table[k][fr.index(n)] if k in table and n in fr else None
        b = place([xs[0] / w, ys[0] / h, (xs[-1] + 1) / w, (ys[-1] + 1) / h], t)
        if n == k:
            first[k] = b[1]
        o = box.get(k, [1, 1, 0, 0])
        box[k] = [min(o[0], b[0]), min(o[1], b[1]), max(o[2], b[2]), max(o[3], b[3])]
    with open(BOUNDS, "w", encoding="utf-8") as out:
        out.write("// tool/exercise_masks.py ve tool/exercise_frame_scale.py üretir; elle değiştirilmez.\n")
        out.write("/// Hareketin bütün pozlarında (ölçeklenmiş) kişi, ekipman ve minderin kapladığı alan (binde): sol, üst, sağ, alt.\n")
        out.write("const playerPictureBounds = <String, (int, int, int, int)>{\n")
        for k, b in box.items():
            out.write(f"  '{k}': ({', '.join(str(round(v * 1000)) for v in b)}),\n")
        out.write("};\n\n")
        out.write("/// İlk pozda en üst nokta (baş, el ya da ekipman; binde). Duran fotoğraf buna göre yerleşir.\n")
        out.write("const playerPictureFirstTop = <String, int>{\n")
        for k, v in first.items():
            out.write(f"  '{k}': {round(v * 1000)},\n")
        out.write("};\n")


def main():
    table, skipped = fit(landmarks(sys.argv[1]))
    write(table)
    print(f"{len(table)} hareket ölçeklendi")
    for ex, why in skipped:
        print(f"  dokunulmadı: {ex} ({why})")


if __name__ == "__main__":
    main()
