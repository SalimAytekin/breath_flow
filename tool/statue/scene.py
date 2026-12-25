"""Taş atölyesi: sayfanın koyu yeşili, tepeden ışık, sağdan sıcaklık, havada toz."""
import sys, numpy as np
from PIL import Image, ImageFilter
W, H = 1236, 1320
y, x = np.mgrid[0:H, 0:W]; u, v = x / W, y / H
g = lambda cx, cy, sx, sy: np.exp(-(((u - cx) / sx) ** 2 + ((v - cy) / sy) ** 2))
b = np.array([20, 36, 29.]) * (1 - .25 * v[..., None]) + np.zeros((H, W, 3))
cone = np.exp(-((u - (.16 + .42 * v)) / (.05 + .24 * v)) ** 2) * np.clip(1.15 - v, 0, 1) ** .8
b += cone[..., None] * np.array([46, 66, 54.]) * .75 + g(.66, .62, .34, .30)[..., None] * np.array([80, 52, 26.]) * .62 + g(.5, .45, .42, .45)[..., None] * np.array([18, 34, 26.])
n = Image.fromarray((np.random.default_rng(3).random((14, 12)) * 255).astype('uint8')).resize((W, H), 3).filter(ImageFilter.GaussianBlur(40)); b *= (.86 + .28 * np.asarray(n)[..., None] / 255)
r = np.random.default_rng(8); d = np.zeros((H, W))
for _ in range(120):
    cx, cy, s, a = r.uniform(0, W), r.uniform(0, H * .9), r.uniform(1, 4.5), r.uniform(.1, .7); x0, y0 = int(cx), int(cy); k = 16; ys, xs = slice(max(0, y0 - k), y0 + k), slice(max(0, x0 - k), x0 + k)
    d[ys, xs] += a * np.exp(-((x[ys, xs] - cx) ** 2 + (y[ys, xs] - cy) ** 2) / (2 * s * s))
b += (d * (.25 + cone + .5 * g(.66, .55, .4, .4)))[..., None] * np.array([120, 118, 88.])
b += np.random.default_rng(1).normal(0, 1.1, (H, W, 1))
Image.fromarray(np.clip(b, 0, 255).astype('uint8')).save('scene.png')
