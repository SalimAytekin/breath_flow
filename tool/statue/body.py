"""Heykelin bedeni: MakeHuman temel ağı (CC0) + kas ayarları + duruş. Çıktı: npz."""
import sys, json, gzip, numpy as np
D = 'an/anny/data/mpfb2/'
sex = sys.argv[1] if len(sys.argv) > 1 else 'male'
V, F, grp = [], [], None
for l in open(D + '3dobjs/base.obj'):
    p = l.split()
    if not p: continue
    if p[0] == 'v': V.append([float(x) for x in p[1:4]])
    elif p[0] == 'g': grp = p[1]
    elif p[0] == 'f': F.append((grp, [int(x.split('/')[0]) - 1 for x in p[1:]]))
V = np.array(V)
def target(path, w):
    for l in gzip.open(D + 'targets/' + path + '.target.gz', 'rt'):
        p = l.split()
        if len(p) == 4 and p[0][0] != '#': V[int(p[0])] += w * np.array([float(x) for x in p[1:]])
T = lambda n, w: target(n, w)
s = sex
T(f'macrodetails/caucasian-{s}-young', 0.6); T(f'macrodetails/asian-{s}-young', 0.2); T(f'macrodetails/african-{s}-young', 0.2)
m = 1.12 if s == 'male' else 0.75
T(f'macrodetails/universal-{s}-young-maxmuscle-averageweight', m * .8); T(f'macrodetails/universal-{s}-young-averagemuscle-averageweight', (1 - m) * .8)
T(f'macrodetails/universal-{s}-young-maxmuscle-minweight', m * .2); T(f'macrodetails/universal-{s}-young-averagemuscle-minweight', (1 - m) * .2)
if s == 'male':
    for side in 'lr': T(f'arms/{side}-upperarm-shoulder-muscle-incr', .55)
R = json.load(open(D + 'rigs/standard/rig.game_engine.json')); R = R.get('bones', R)
W = json.load(open(D + 'rigs/standard/weights.game_engine.json'))['weights']
G = json.load(open(D + 'mesh_metadata/basemesh_vertex_groups.json'))
def cube(n):
    ids = [i for a, b in G[n] for i in range(a, b + 1)]
    return V[ids].mean(0)
def joint(b, e):
    d = R[b][e]
    return cube(d['cube_name']) if d.get('strategy') == 'CUBE' else None
names = list(R); par = {n: R[n]['parent'] for n in names}
head = {n: joint(n, 'head') for n in names}
print({n: None if head[n] is None else head[n].round(2).tolist() for n in ['pelvis', 'spine_02', 'spine_03', 'neck_01', 'head', 'upperarm_l', 'lowerarm_l', 'hand_l', 'thigh_l', 'calf_l', 'foot_l']})
def rot(axis, deg):
    a = np.array(axis, float); a /= np.linalg.norm(a); t = np.radians(deg); K = np.array([[0, -a[2], a[1]], [a[2], 0, -a[0]], [-a[1], a[0], 0]])
    return np.eye(3) + np.sin(t) * K + (1 - np.cos(t)) * K @ K
# x: kişinin solu, y: yukarı, z: öne. Hafif ağırlık aktarımı, omuzlar geride, baş ufka.
FS = float(sys.argv[2]) if len(sys.argv) > 2 else 1
X, Y, Z = [1, 0, 0], [0, 1, 0], [0, 0, 1]
P = {
    'pelvis': rot(Z, 2.5), 'spine_01': rot(Z, -2.5), 'spine_02': rot(Z, -2.5) @ rot(X, -2), 'spine_03': rot(X, -3) @ rot(Y, -3),
    'neck_01': rot(Y, 8) @ rot(X, 2), 'head': rot(Y, 12) @ rot(X, -4),
    'clavicle_l': rot(Z, -2) , 'clavicle_r': rot(Z, 2),
    'upperarm_l': rot(Z, -27) @ rot(X, 8), 'upperarm_r': rot(Z, 29) @ rot(X, 4),
    'lowerarm_l': rot(X, 22) @ rot(Y, -10), 'lowerarm_r': rot(X, 26) @ rot(Y, 10),
    'hand_l': rot(Z, -4), 'hand_r': rot(Z, 4),
    'thigh_l': rot(Z, -3.5) @ rot(X, -9), 'calf_l': rot(X, 14), 'thigh_r': rot(Z, 2.0) @ rot(X, 2),
}
for side in 'lr':
    for f in ['index', 'middle', 'ring', 'pinky']:
        for k, a in (('01', 58), ('02', 72), ('03', 48)): P[f'{f}_{k}_{side}'] = None, a * (1 if side == 'l' else -1) * FS
for side, q in (('l', 1), ('r', -1)):
    P[f'thumb_01_{side}'] = rot(Y, 28 * q) @ rot(Z, -18 * q); P[f'thumb_02_{side}'] = rot(Z, -38 * q) @ rot(Y, 15 * q); P[f'thumb_03_{side}'] = rot(Z, -30 * q)
M = {}
def mat(n):
    if n in M: return M[n]
    p = par[n]; A = mat(p) if p else np.eye(4)
    r = P.get(n)
    if head[n] is None: M[n] = A; return A
    if isinstance(r, tuple):  # parmak: bilek–parmak düzlemine dik eksende kapanır
        side = n[-1]; d = head[f'middle_01_{side}'] - head[f'hand_{side}']; e = head[f'pinky_01_{side}'] - head[f'index_01_{side}']
        r = rot(e / np.linalg.norm(e), r[1] if side == 'r' else r[1])
    L = np.eye(4)
    if r is not None: L[:3, :3] = r; L[:3, 3] = head[n] - r @ head[n]
    M[n] = A @ L; return M[n]
acc = np.zeros((len(V), 4, 4)); tot = np.zeros(len(V)); reg = {n: np.zeros(len(V)) for n in names}
for n in names:
    m4 = mat(n)
    for i, w in W.get(n, []): acc[i] += w * m4; tot[i] += w; reg[n][i] += w
ok = tot > 0; acc[ok] /= tot[ok][:, None, None]; acc[~ok] = np.eye(4)
rest = V.copy()
V = np.einsum('nij,nj->ni', acc, np.c_[V, np.ones(len(V))])[:, :3]
keep = [f for g, f in F if g in ('body', 'helper-l-eye', 'helper-r-eye')]
used = np.unique(np.concatenate([np.array(f) for f in keep])); idx = -np.ones(len(V), int); idx[used] = range(len(used))
faces = [[int(idx[i]) for i in f] for f in keep]
z = lambda A: np.c_[A[:, 0], -A[:, 2], A[:, 1]] * 0.1
Pz, Rz = z(V)[used], z(rest)[used]
S = lambda *p: sum(reg[n] for n in names if n.startswith(p))[used]
low = Pz[:, 2].min(); Pz[:, 2] -= low; Rz[:, 2] -= Rz[:, 2].min()
np.savez(f'body_{sex}.npz', v=Pz, rest=Rz, f=np.array([f if len(f) == 4 else f + [-1] for f in faces]),
         leg=S('thigh', 'calf', 'foot', 'ball'), arm=S('upperarm', 'lowerarm', 'hand', 'index', 'middle', 'ring', 'pinky', 'thumb'), clav=S('clavicle'),
         torso=S('spine_03', 'spine_02'), core=S('pelvis', 'spine_01'), head=S('head', 'neck'))
print(Pz.shape, Pz.min(0).round(3), Pz.max(0).round(3))
