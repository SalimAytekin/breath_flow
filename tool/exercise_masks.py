"""Hareket görsellerinden kişi/ekipman maskesi üretir (assets/evenly/exercise_masks).

Oynatıcı bu maskeyle yalnız stüdyo zeminini yeşile boyar; fotoğrafların kendisi değişmez.
Yeni bir hareket görseli eklenince çalıştırılır:

    pip install numpy opencv-python-headless onnxruntime
    python tool/exercise_masks.py <isnet-general-use.onnx yolu> [kare adı ...]

Model (Apache-2.0, uygulamaya girmez):
https://github.com/danielgatis/rembg/releases/download/v0.0.0/isnet-general-use.onnx
"""
import glob
import os
import sys

import cv2
import numpy as np

SRC, OUT = "assets/evenly/exercises", "assets/evenly/exercise_masks"
SIZE = (720, 540)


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


def finish(name, img, m):
    """Kenar düzeltmeleri; [m] 0–1."""
    h, w = m.shape
    if name.startswith("doorway_chest_stretch"):  # beyaz kapı kasası zemindir
        f = img.astype(np.float32) / 255
        white = (f.min(2) > 0.62) & (f.max(2) - f.min(2) < 0.06)
        white[int(h * 0.80) :] = False
        white = cv2.dilate(white.astype(np.uint8), np.ones((9, 9))).astype(bool)
        m = np.where(white, 0, m)
    m = clear_hair(cv2.resize(img, SIZE, interpolation=cv2.INTER_AREA), cv2.resize(m, SIZE, interpolation=cv2.INTER_AREA))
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
    return (np.clip(m, 0, 1) * 255).astype(np.uint8)


def main():
    import onnxruntime as ort

    names = sys.argv[2:] or [os.path.basename(p)[:-5] for p in sorted(glob.glob(f"{SRC}/*.webp"))]
    session = ort.InferenceSession(sys.argv[1])
    os.makedirs(OUT, exist_ok=True)
    for n in names:
        img = cv2.imread(f"{SRC}/{n}.webp")
        cv2.imwrite(f"{OUT}/{n}.webp", finish(n, img, predict(session, img)), [cv2.IMWRITE_WEBP_QUALITY, 82])
        print(n)


if __name__ == "__main__":
    main()
