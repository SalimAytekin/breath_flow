"""Evenly ağacı: gövde, beş ana dal, her dalın ucunda bir yaprak yastığı.
Her düğümün doğum zamanı (0..1) var; büyüme oranı g ile budanır. Deterministik."""
import numpy as np
from scipy.spatial import cKDTree
STEP = 0.075
# ad: (merkez, yarıçaplar, gövdeden ayrılma yüksekliği, doğum, dolma süresi)
PADS = {
    'tepe':  ((0.22, 0.05, 3.02), (0.92, 0.80, 0.56), 1.45, -0.12, 0.72),
    'solust':((-0.86, 0.10, 2.52), (0.80, 0.72, 0.46), 1.20, -0.02, 0.80),
    'sag':   ((1.32, 0.00, 2.12), (0.86, 0.74, 0.44), 1.02, 0.04, 0.84),
    'sol':   ((-1.52, -0.10, 1.66), (0.74, 0.66, 0.38), 0.86, 0.16, 0.80),
    'on':    ((0.30, -0.62, 2.22), (0.62, 0.52, 0.36), 1.12, 0.28, 0.70),
}
NAMES = list(PADS)

def _unit(v): return v / (np.linalg.norm(v, axis=-1, keepdims=True) + 1e-9)

def skeleton(seed=4):
    r = np.random.default_rng(seed)
    P, par, born, pad = [np.zeros(3)], [-1], [0.0], [-1]
    top = 1.45
    while P[-1][2] < top:                       # gövde
        z = P[-1][2]; d = _unit(np.array([0.34 * np.cos(z * 2.6 + 0.5), 0.12 * np.sin(z * 2.2), 1.0]))
        P.append(P[-1] + d * STEP); par.append(len(P) - 2); born.append(0.05 * P[-1][2] / top); pad.append(-1)
    trunk = np.array(P)
    for k, (name, (c, a, zf, t0, dur)) in enumerate(PADS.items()):
        c, a = np.array(c), np.array(a)
        j = int(np.argmin(abs(trunk[:, 2] - zf))); s = trunk[j]; e = c - np.array([0, 0, a[2] * 0.75])
        n = max(4, int(np.linalg.norm(e - s) / STEP * 1.08))
        side = np.array([e[0] - s[0], e[1] - s[1], 0]) ; ctrl = s + side * 0.55 + np.array([0, 0, (e[2] - s[2]) * 0.22])
        u = np.linspace(0, 1, n + 1)[1:, None]; path = (1 - u) ** 2 * s + 2 * u * (1 - u) * ctrl + u ** 2 * e
        wob = np.cumsum(r.normal(scale=0.012, size=path.shape), 0); path += wob * np.sin(np.pi * u)
        last = j; local = []
        for m, q in enumerate(path):
            P.append(q); par.append(last); last = len(P) - 1; pad.append(k); local.append(last); born.append(t0 + 0.10 * dur * (m + 1) / n)
        # yastığın içinde uzay kolonizasyonu
        A = []
        while len(A) < 620:
            d = _unit(r.normal(size=3)); d[2] = abs(d[2]) if r.random() < 0.8 else d[2] * 0.5
            A.append(c + d * a * r.random() ** (1 / 2.4))
        A = np.array(A); live = np.ones(len(A), bool); start = local[-max(3, n // 3):]; ids = list(start); it = 0; new_all = []
        while live.any() and it < 60:
            it += 1; t = cKDTree(np.array([P[i] for i in ids])); ix = np.where(live)[0]; dist, near = t.query(A[ix]); acc = {}
            for q, nn in zip(ix, near):
                acc[nn] = acc.get(nn, 0) + _unit(A[q] - P[ids[nn]])
            added = 0
            for nn, v in list(acc.items()):
                i = ids[nn]; v = _unit(v) + r.normal(scale=0.2, size=3); pd = _unit(P[i] - P[par[i]]); v = _unit(v + 0.6 * pd); q = P[i] + v * STEP * 0.92
                if t.query(q)[0] < STEP * 0.42: continue
                P.append(q); par.append(i); pad.append(k); born.append(it); ids.append(len(P) - 1); new_all.append(len(P) - 1); added += 1
            if not added: break
            dist, _ = cKDTree(np.array([P[i] for i in ids])).query(A[ix]); live[ix[dist < 0.115]] = False
        top_it = max(born[i] for i in new_all)
        for i in new_all: born[i] = t0 + dur * (0.10 + 0.90 * (born[i] / top_it) ** 0.8)
    return np.array(P), np.array(par), np.array(born), np.array(pad)

def grown(g, sk, fk=None):
    """Her dal kendi gövde noktasından küçük başlar, boyu ve yastığı birlikte büyür."""
    P, par, born, pad = sk
    P = P.copy(); th = 0.40 + 0.60 * min(1, g / 0.8) ** 0.85; base_tr = pad < 0
    dz = np.interp(P[:, 2], [0, 1.5, 9], [0, 1.5 * (th - 1), 1.5 * (th - 1)]); P[:, 2] += np.where(base_tr, P[:, 2] * (th - 1), 0)
    P[base_tr, 0] *= 0.55 + 0.45 * th
    f = np.zeros(len(NAMES)); att = np.zeros((len(NAMES), 3)); top = 0.42 + 0.58 * min(1, g / 0.55) ** 0.8
    Q = P * np.array([1, 1, 1.0]); trunk = pad < 0
    # genç gövde kısadır
    zmax = P[trunk][:, 2].max()
    Q[trunk] = P[trunk] * np.array([1, 1, 1])
    keep = trunk.copy()
    for k, (n, (c, a, zf, t0, dur)) in enumerate(PADS.items()):
        x = np.clip((g - t0) / dur, 0, 1) if fk is None else fk[k]; f[k] = x; m = pad == k; j0 = par[np.where(m)[0][0]]; at = P[j0]; at0 = sk[0][j0]
        if x <= 0: continue
        sc = 0.30 + 0.70 * x ** 0.75
        Q[m] = at + (P[m] - at0) * np.array([sc, sc, sc ** 0.9])
        loc = (born[m] - t0) / dur                       # 0..1 yerel doğum
        keep[np.where(m)[0][loc <= 0.22 + 0.78 * x ** 0.8 + 1e-6]] = True
    idx = np.where(keep)[0]; remap = -np.ones(len(P), int); remap[idx] = np.arange(len(idx))
    p = Q[idx].copy(); q = np.array([remap[a] if a >= 0 else -1 for a in par[idx]]); kids = np.zeros(len(p), int)
    for a in q[q >= 0]: kids[a] += 1
    e = 2.35; s = np.zeros(len(p))
    for i in range(len(p) - 1, -1, -1):
        s[i] += (0.0082 ** e) if kids[i] == 0 else 0.0012 ** e
        if q[i] >= 0: s[q[i]] += s[i]
    loc = np.zeros(len(P)); 
    for k, (n, (c, a, zf, t0, dur)) in enumerate(PADS.items()): loc[pad == k] = (born[pad == k] - t0) / dur
    return p, q, kids, s ** (1 / e), pad[idx], loc[idx]
