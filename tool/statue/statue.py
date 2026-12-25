"""Taştan çıkan heykel. --c bacak,karın,göğüs,sırt,kol,baş (0 ham taş, 1 bitmiş)."""
import bpy, sys, math, argparse, numpy as np
from scipy.spatial import cKDTree
from scipy.ndimage import gaussian_filter, map_coordinates
from skimage.measure import marching_cubes
a = argparse.ArgumentParser(); A = a.add_argument
A('--body', default='body_male.npz'); A('--c', default='1,1,1,1,1,1'); A('--out', default='o.png'); A('--w', type=int, default=700); A('--h', type=int, default=900)
A('--spp', type=int, default=24); A('--rot', type=float, default=0); A('--hot', default=''); A('--chips', type=int, default=0); A('--grid', type=float, default=.0075); A('--cut', type=float, default=.5); A('--top', type=int, default=0); A('--seed', type=int, default=5)
a = a.parse_args(); REG = ['leg', 'core', 'chest', 'back', 'arm', 'head']; C = dict(zip(REG, map(float, a.c.split(','))))
hot = [r for r in a.hot.split(',') if r]; rnd = np.random.default_rng(a.seed)
d = np.load(a.body); f = [[i for i in q if i >= 0] for q in d['f'].tolist()]
bpy.ops.wm.read_factory_settings(use_empty=True); sc = bpy.context.scene
def noise3(shape, n, amp=1.0):
    g = rnd.normal(size=(n, n, n)); return g
def dense(co, faces, lev):
    me = bpy.data.meshes.new('t'); me.from_pydata(co.tolist(), [], faces); o = bpy.data.objects.new('t', me); sc.collection.objects.link(o)
    m = o.modifiers.new('s', 'SUBSURF'); m.levels = lev; dg = bpy.context.evaluated_depsgraph_get(); e = o.evaluated_get(dg).to_mesh()
    v = np.empty(len(e.vertices) * 3); e.vertices.foreach_get('co', v); q = [tuple(p.vertices) for p in e.polygons]; bpy.data.objects.remove(o); return v.reshape(-1, 3), q
V, Q = dense(d['v'], f, 2); R, _ = dense(d['rest'], f, 2)
at = {k: dense(np.c_[d[k], d[k], d[k]], f, 2)[0][:, 0] for k in ('leg', 'arm', 'clav', 'torso', 'core', 'head')}
def normals(v):
    me = bpy.data.meshes.new('n'); me.from_pydata(v.tolist(), [], Q); n = np.empty(len(v) * 3); me.vertex_normals.foreach_get('vector', n); return n.reshape(-1, 3)
N = normals(V)
st = lambda x, lo, hi: (lambda t: t * t * (3 - 2 * t))(np.clip((x - lo) / (hi - lo), 0, 1))
# şort: kalçadan uyluk ortasına, kıvrımlı ince bir kat
H = R[:, 2].max(); rz = R[:, 2] / H; near = (at['arm'] < .2)
sh = st(rz, .400, .404) * (1 - st(rz, .585, .589)) * near
fold = np.sin(R[:, 2] * 95 + 4 * np.sin(R[:, 0] * 26) + 3 * np.sin(R[:, 1] * 21)) * np.exp(-((rz - .50) / .035) ** 2)
band = st(rz, .572, .574) * (1 - st(rz, .585, .589)) * near
disp = sh * (.0085 + .0022 * fold) + band * .0025
# saç: kısa, yontulmuş tutamlar
top = at['head'] * st(R[:, 2] / H - (.948 + .33 * (-R[:, 1] - .03) * (R[:, 1] < -.03) - .42 * np.clip(R[:, 1] + .03, 0, .2)), 0, .004)
ears = np.abs(R[:, 0]) > .083; top[ears] = 0
hair = .006 + .0022 * np.sin(R[:, 0] * 260 + 5 * np.sin(R[:, 1] * 60) + 60 * R[:, 2]) * np.sin(R[:, 1] * 150 + 3 * np.sin(R[:, 0] * 80))
disp = disp + top * hair
from scipy.sparse import coo_matrix, diags
E = np.array([(q[i], q[(i + 1) % len(q)]) for q in Q for i in range(len(q))]); L_ = coo_matrix((np.ones(len(E) * 2), (np.r_[E[:, 0], E[:, 1]], np.r_[E[:, 1], E[:, 0]])), shape=(len(V),) * 2).tocsr(); L_.data[:] = 1; L_ = diags(1 / np.asarray(L_.sum(1)).ravel()) @ L_
def soft(x, k):
    for _ in range(k): x = x * .4 + (L_ @ x) * .6
    return x
hand = np.array([0.0]) ; tip = st(np.abs(R[:, 0]), .40, .46)
gain = soft(np.clip((1 - .75 * np.exp(-((rz - .59) / .035) ** 2)) * (1 - at['head'] * st(rz, .87, .90)) * (1 - tip) * st(rz, .05, .09), 0, 1), 20)
s1, s2 = soft(V, 26), soft(V, 260)
V = V + (V - s1) * (1.15 * gain)[:, None] + (s1 - s2) * (a.cut * gain)[:, None]
V = V + N * (top * hair)[:, None]; N = normals(V)
# bölge alanları
front = st(-N[:, 1], -.25, .25)
w = {'leg': at['leg'] + at['core'] * (1 - st(rz, .50, .56)), 'core': at['core'] * st(rz, .50, .56), 'arm': at['arm'] + at['clav'] * .3, 'head': at['head']}
tor = at['torso'] + at['clav'] * .7; ab = 1 - st(rz, .665, .70)
w['core'] = w['core'] + tor * ab * front; w['chest'] = tor * (1 - ab) * front; w['back'] = (tor + w['core'] * .0) * (1 - front)
# taş: gövdeye uzaklık + kırık yüzeyler
g = a.grid; lo = np.array([-.52, -.40, -.06]); hi = np.array([.52, .40, 1.90]); n = np.ceil((hi - lo) / g).astype(int)
ax = [lo[i] + g * np.arange(n[i]) for i in range(3)]; G = np.stack(np.meshgrid(*ax, indexing='ij'), -1); P = G.reshape(-1, 3).astype(np.float32)
tree = cKDTree(V); step = max(1, 1); dist, ix = tree.query(P, workers=4)
sd = np.where(((P - V[ix]) * N[ix]).sum(1) < 0, -dist, dist).reshape(tuple(n))
# şort: bacak ve kalçayı saran kumaş (girintiler kapanır), bel ve paça kesik
from scipy.ndimage import distance_transform_edt as edt
keep_ = np.flatnonzero((at['arm'] < .15) & (rz > .30) & (rz < .70)); kt = cKDTree(V[keep_]); kd, ki = kt.query(P, workers=4); ki = keep_[ki]
ks = np.where(((P - V[ki]) * N[ki]).sum(1) < 0, -kd, kd).reshape(tuple(n)); zz = P[:, 2].reshape(tuple(n)); xx = P[:, 0].reshape(tuple(n)); yy = P[:, 1].reshape(tuple(n)); top_, hem = .588 * H, .385 * H
flare = np.clip((.52 * H - zz) / (.52 * H - hem), 0, 1); I = edt(ks < .036) * g
fold = np.sin(np.arctan2(yy + .04, np.abs(xx) - .10) * 9 + 6 * zz) * flare + .6 * np.sin(zz * 120 + 14 * np.abs(xx) + 9 * yy) * np.exp(-((zz - .51 * H) / .05) ** 2)
sho = gaussian_filter(.021 - I, 1.0) - .013 * flare - .0032 * fold
belt = np.exp(-((zz - top_ + .016) / .010) ** 8) * .0035
sho = np.maximum(np.maximum(sho - belt, zz - top_), hem - zz + .25 * (np.abs(xx) - .1))
sd = np.minimum(sd, sho); shv, shf, _, _ = marching_cubes(np.where(ks > .2, .1, sho), 0); shv = shv * g + lo
if a.top:  # kadın heykelde spor üstü: göğsü saran kumaş ve iki askı
    k2 = np.flatnonzero((at['arm'] < .35) & (rz > .62) & (rz < .90)); t2 = cKDTree(V[k2]); d2, i2 = t2.query(P, workers=4); i2 = k2[i2]
    s2_ = np.where(((P - V[i2]) * N[i2]).sum(1) < 0, -d2, d2).reshape(tuple(n)); I2 = edt(s2_ < .030) * g; cloth = gaussian_filter(.0215 - I2, 1.0)
    band_ = np.maximum(zz - (.785 * H + .02 * np.clip(np.abs(xx) / .12, 0, 1)), .690 * H - zz); strap = np.maximum(np.abs(np.abs(xx) - .072) - .017, np.maximum(.76 * H - zz, zz - .88 * H))
    hem2 = np.exp(-((zz - .696 * H) / .009) ** 8) * .003
    topc = np.maximum(np.where(s2_ > .1, .1, cloth) - hem2, np.maximum(np.minimum(band_, strap), np.abs(xx) - .175)); sd = np.minimum(sd, topc); tv, tf_, _, _ = marching_cubes(topc, 0); tv = tv * g + lo
cv = np.zeros(len(P)); tw = np.zeros(len(P)) + 1e-6
for k in REG: cv += w[k][ix] * C[k]; tw += w[k][ix]
cv = gaussian_filter((cv / tw).reshape(tuple(n)), .028 / g)
def facets(cells, tilt, seed):
    r = np.random.default_rng(seed); s = r.uniform(lo, hi, (cells, 3)); nn = r.normal(size=(cells, 3)); nn /= np.linalg.norm(nn, axis=1)[:, None]
    _, i = cKDTree(s).query(P, workers=4); return (r.uniform(-1, 1, cells)[i] * .5 + ((P - s[i]) * nn[i]).sum(1) * tilt).reshape(tuple(n))
big, mid, fine = facets(260, 9, 1), facets(2600, 22, 2), facets(16000, 44, 3)
cv = np.clip(cv + .035 * big + .02 * mid, 0, 1); left = 1 - cv
off = .30 * left ** 1.6 - .019 + (.034 * big + .014 * mid) * np.clip(left * 5, 0, 1) + .0035 * fine * np.clip(left * 6, 0, 1)
# ham blok: köşeleri kırık dikdörtgen kütle
q = np.stack([np.abs(P[:, 0]) - (.375 - .035 * P[:, 2] / 1.8), np.abs(P[:, 1] + .06) - (.265 - .03 * P[:, 2] / 1.8), np.abs(P[:, 2] - .88) - .955], 1)
blk = q.max(1)
for nx, ny, nz, dd in [(.8, -.25, .55, 1.215), (-.75, -.2, .63, 1.31), (.1, -.72, .69, 1.36), (-.7, -.7, .1, .43), (.72, -.68, .05, .415), (.7, .7, .1, .43), (-.7, .7, .0, .40), (-.5, -.35, -.79, .16), (.05, .75, .66, 1.36)]:
    v = np.array([nx, ny, nz]); v /= np.linalg.norm(v); blk = np.maximum(blk, P @ v - dd)
blk = blk.reshape(tuple(n)) + .012 * big + .009 * mid + .0025 * fine
rock = np.maximum(blk, sd - off)
# kaide: ayaklar hep taşın içinde
bz = P[:, 2].reshape(tuple(n)); rr = np.sqrt((P[:, 0] / .36) ** 2 + ((P[:, 1] + .06) / .27) ** 2).reshape(tuple(n))
base = np.maximum(bz - (.085 + .05 * (1 - rr) + .022 * big + .012 * mid), blk); rock = np.minimum(rock, base)
rock[[0, -1]] = 1; rock[:, [0, -1]] = 1; rock[:, :, [0, -1]] = 1
rv, rf, _, _ = marching_cubes(rock, 0); rcv = map_coordinates(left, rv.T, order=1); rv = rv * g + lo
_, ri = tree.query(rv); print('rock', rv.shape)
def add(name, v, faces, mat, smooth, attr=None):
    me = bpy.data.meshes.new(name); me.from_pydata(v.tolist(), [], faces if isinstance(faces, list) else faces.tolist())
    for k, x in (attr or {}).items(): t = me.attributes.new(k, 'FLOAT', 'POINT'); t.data.foreach_set('value', x.astype(np.float32))
    if smooth: me.shade_smooth()
    me.materials.append(mat); o = bpy.data.objects.new(name, me); sc.collection.objects.link(o); return o
def stone(name, col, rough, bump, scale, hotc, vein=0.0):
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; b = t.nodes['Principled BSDF']; L = t.links.new; nd = t.nodes.new
    tc = nd('ShaderNodeTexCoord'); n1 = nd('ShaderNodeTexNoise'); n1.inputs['Scale'].default_value = scale; n1.inputs['Detail'].default_value = 9; n1.inputs['Roughness'].default_value = .62; L(tc.outputs['Object'], n1.inputs['Vector'])
    r = nd('ShaderNodeValToRGB'); r.color_ramp.elements[0].position = .32; r.color_ramp.elements[1].position = .72
    r.color_ramp.elements[0].color = (*[c * .62 for c in col], 1); r.color_ramp.elements[1].color = (*[min(1, c * 1.25) for c in col], 1); L(n1.outputs['Fac'], r.inputs['Fac'])
    vn = nd('ShaderNodeTexNoise'); vn.inputs['Scale'].default_value = 3.1; vn.inputs['Detail'].default_value = 6; vn.inputs['Distortion'].default_value = 1.6; L(tc.outputs['Object'], vn.inputs['Vector'])
    vr = nd('ShaderNodeValToRGB'); e = vr.color_ramp.elements; e[0].position = .485; e[0].color = (0, 0, 0, 1); e[1].position = .515; e[1].color = (0, 0, 0, 1); k = e.new(.5); k.color = (1, 1, 1, 1); L(vn.outputs['Fac'], vr.inputs['Fac'])
    mx = nd('ShaderNodeMix'); mx.data_type = 'RGBA'; L(vr.outputs['Color'], mx.inputs['Factor']); L(r.outputs['Color'], mx.inputs['A']); mx.inputs['B'].default_value = (.80, .84, .76, 1)
    mf = nd('ShaderNodeMath'); mf.operation = 'MULTIPLY'; mf.inputs[1].default_value = vein; L(vr.outputs['Color'], mf.inputs[0]); L(mf.outputs[0], mx.inputs['Factor'])
    L(mx.outputs['Result'], b.inputs['Base Color']); b.inputs['Roughness'].default_value = rough
    bp = nd('ShaderNodeBump'); bp.inputs['Strength'].default_value = bump; bp.inputs['Distance'].default_value = .01; n2 = nd('ShaderNodeTexNoise'); n2.inputs['Scale'].default_value = scale * 6; n2.inputs['Detail'].default_value = 8; L(tc.outputs['Object'], n2.inputs['Vector']); L(n2.outputs['Fac'], bp.inputs['Height']); L(bp.outputs['Normal'], b.inputs['Normal'])
    h = nd('ShaderNodeAttribute'); h.attribute_name = 'hot'; hm = nd('ShaderNodeMath'); hm.operation = 'MULTIPLY'; hm.inputs[1].default_value = hotc; L(h.outputs['Fac'], hm.inputs[0]); b.inputs['Emission Color'].default_value = (1, .40, .10, 1); L(hm.outputs[0], b.inputs['Emission Strength'])
    if name == 'body': b.inputs['Subsurface Weight'].default_value = .12; b.inputs['Subsurface Radius'].default_value = (.02, .02, .014); b.inputs['Coat Weight'].default_value = .12; b.inputs['Coat Roughness'].default_value = .28
    return m
mb, mr = stone('body', (.62, .61, .50), .40, .04, 7, .5, .10), stone('rock', (.125, .150, .128), .86, .6, 9, 1.5, .05)
add('sort', shv, shf[:, ::-1], mb, True, {'hot': np.zeros(len(shv))})
if a.top:
    add('ust', tv, tf_[:, ::-1], mb, True, {'hot': np.zeros(len(tv))})
    hc = V[at['head'] > .9]; tp = hc[:, 2].max(); u_, v_ = np.mgrid[0:2 * math.pi:49j, 0:math.pi:25j]; r_ = .040 * (1 + .05 * np.sin(5 * u_ + 7 * v_))
    bp_ = np.stack([r_ * np.cos(u_) * np.sin(v_), r_ * np.sin(u_) * np.sin(v_), r_ * .9 * np.cos(v_)], -1).reshape(-1, 3) + np.array([hc[:, 0].mean() - .02, hc[:, 1].max() - .012, tp - .055])
    add('topuz', bp_, [(i * 25 + j, i * 25 + j + 1, (i + 1) * 25 + j + 1, (i + 1) * 25 + j) for i in range(48) for j in range(24)], mb, True, {'hot': np.zeros(len(bp_))})
hv = sum((w[k] for k in hot), np.zeros(len(V)))
add('body', V, Q, mb, True, {'hot': hv * .0})
# sıcak bölge: taşla bedenin buluştuğu taze kesik
rsd = map_coordinates(sd, ((rv - lo) / g).T, order=1); hr = hv[ri] * np.clip(1 - np.abs(rsd) / .016, 0, 1) ** 1.4 * (rcv < .55) if hot else np.zeros(len(rv))
add('rock', rv, rf[:, ::-1], mr, False, {'hot': hr})
# kaidenin çevresinde ve havada kırıklar
def chip(p, s, h):
    v = rnd.normal(size=(9, 3)); v /= np.linalg.norm(v, axis=1)[:, None]; v *= np.array([1, .75, .5]) * s * rnd.uniform(.7, 1.1, (9, 1))
    from scipy.spatial import ConvexHull
    add('c', v + p, ConvexHull(v).simplices, mr, False, {'hot': np.full(9, h)})
for i in range(70):
    t = rnd.uniform(0, 2 * math.pi); q = rnd.uniform(1.0, 1.6); s = .006 + .022 * rnd.random() ** 2.5; chip(np.array([.37 * q * math.cos(t), -.06 + .30 * q * math.sin(t), -.05 + s * .4]), s, 0)
if a.chips:
    sel = np.flatnonzero((hr > .15) & (V[ri][:, 1] < .05))
    for i in rnd.choice(sel, a.chips):
        o = rv[i] - V[ri[i]]; o = np.array([rv[i][0] * 1.6, -.7, .3]) + rnd.normal(size=3) * .55; o /= np.linalg.norm(o); r = rnd.random() ** 1.4
        chip(rv[i] + o * (.03 + .34 * r) + np.array([0, 0, -.12 * r * r]), .005 + .017 * rnd.random() ** 2 * (1.3 - r), .55 * (1 - r))
piv = bpy.data.objects.new('p', None); sc.collection.objects.link(piv)
for o in list(sc.objects):
    if o.type == 'MESH': o.parent = piv
piv.rotation_euler.z = math.radians(a.rot)
gm = stone('floor', (.030, .046, .037), .55, .25, 5, 0)
ft = gm.node_tree; o_ = ft.nodes['Material Output']; ms = ft.nodes.new('ShaderNodeMixShader'); tr = ft.nodes.new('ShaderNodeBsdfTransparent'); tcg = ft.nodes.new('ShaderNodeTexCoord'); le = ft.nodes.new('ShaderNodeVectorMath'); le.operation = 'LENGTH'; mr_ = ft.nodes.new('ShaderNodeMapRange'); mr_.interpolation_type = 'SMOOTHSTEP'
mr_.inputs['From Min'].default_value = .55; mr_.inputs['From Max'].default_value = 1.9; ft.links.new(tcg.outputs['Object'], le.inputs[0]); ft.links.new(le.outputs['Value'], mr_.inputs['Value']); ft.links.new(mr_.outputs['Result'], ms.inputs['Fac']); ft.links.new(ft.nodes['Principled BSDF'].outputs[0], ms.inputs[1]); ft.links.new(tr.outputs[0], ms.inputs[2]); ft.links.new(ms.outputs[0], o_.inputs['Surface'])
me = bpy.data.meshes.new('f'); me.from_pydata([(-9, -9, -.055), (9, -9, -.055), (9, 9, -.055), (-9, 9, -.055)], [], [(0, 1, 2, 3)]); me.materials.append(gm); fl = bpy.data.objects.new('f', me); sc.collection.objects.link(fl)
def area(loc, tgt, e, s, col):
    l = bpy.data.objects.new('l', bpy.data.lights.new('l', 'AREA')); l.data.energy = e; l.data.size = s; l.data.color = col; l.location = loc; sc.collection.objects.link(l)
    from mathutils import Vector
    l.rotation_euler = (Vector(tgt) - Vector(loc)).to_track_quat('-Z', 'Y').to_euler()
area((-2.3, -.75, 3.3), (0, 0, 1.0), 115, .35, (1, .95, .86)); area((2.1, 1.7, 2.0), (0, 0, 1.0), 120, .7, (1, .62, .32)); area((-2.2, 1.6, 1.4), (0, 0, .9), 45, 1.0, (.50, 1, .76)); area((1.8, -2.6, .9), (0, 0, .8), 5, 2.2, (.6, .95, .8))
wd = bpy.data.worlds.new('w'); sc.world = wd; wd.use_nodes = True; wd.node_tree.nodes['Background'].inputs[0].default_value = (.010, .018, .014, 1)
cam = bpy.data.objects.new('c', bpy.data.cameras.new('c')); cam.data.lens = 85; cam.data.sensor_width = 36; cam.location = (0, -6.2, 1.10); cam.rotation_euler = (math.radians(88.0), 0, 0); sc.collection.objects.link(cam); sc.camera = cam
cam.data.lens = 85 * (a.h / a.w) * .86 if a.h > a.w else 85 * 1.16
sc.render.engine = 'CYCLES'; cy = sc.cycles; cy.samples = a.spp; cy.use_denoising = True; cy.use_adaptive_sampling = True; cy.max_bounces = 5; sc.render.film_transparent = True
sc.view_settings.view_transform = 'AgX'; sc.view_settings.look = 'AgX - Medium High Contrast'; sc.view_settings.exposure = .05
sc.render.resolution_x = a.w; sc.render.resolution_y = a.h; sc.render.filepath = a.out; bpy.ops.render.render(write_still=True)
