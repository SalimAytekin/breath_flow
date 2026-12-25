import bpy, sys, math, numpy as np, argparse, os
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import tree as T
ap = argparse.ArgumentParser()
ap.add_argument('--g', type=float, default=1); ap.add_argument('--out', default='o.png')
ap.add_argument('--w', type=int, default=700); ap.add_argument('--h', type=int, default=700)
ap.add_argument('--spp', type=int, default=48); ap.add_argument('--leaf', type=float, default=1)
ap.add_argument('--fresh', type=int, default=0)   # bu haftanın açık renkli yaprak kümeleri
ap.add_argument('--per', type=int, default=30); ap.add_argument('--pads', default=''); ap.add_argument('--stem', type=int, default=0); ap.add_argument('--bg', type=int, default=0)
a = ap.parse_args()
R = np.random.default_rng(5)

bpy.ops.wm.read_factory_settings(use_empty=True)
sc = bpy.context.scene

def mat(name):
    m = bpy.data.materials.new(name); m.use_nodes = True; return m, m.node_tree.nodes, m.node_tree.links

# ---------- ağaç ----------
if a.stem: a.g = 0.0
sk = T.skeleton()
p, q, kids, rad, pad, loc = T.grown(a.g, sk, [float(x) for x in a.pads.split(',')] if a.pads else None)
S = 0.30 + 0.70 * a.g ** 0.7                       # bütün boy
rad = rad * (1.55 + 0.45 * a.g)
z = p[:, 2]
flare = 1 + 0.95 * np.exp(-z / 0.16) ; rad = np.where(pad < 0, rad * flare, rad)
p[0, 2] = -0.10; p = p * S; rad = rad * S ** 0.8

ch = [[] for _ in p]
for i, x in enumerate(q):
    if x >= 0: ch[x].append(i)
chains = []; stack = [(0, None)]
while stack:
    s, pre = stack.pop(); c = [pre] if pre is not None else []; c.append(s)
    while ch[c[-1]]:
        k = sorted(ch[c[-1]], key=lambda i: -rad[i])
        for o in k[1:]: stack.append((o, c[-1]))
        c.append(k[0])
    chains.append(c)
cu = bpy.data.curves.new('dal', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = 1; cu.bevel_resolution = 3; cu.use_fill_caps = True
for c in chains:
    if len(c) < 2: continue
    xyz = p[c]; rr = rad[c].copy()
    if rr[0] > rr[1] * 1.6: rr[0] = rr[1] * 1.25     # yan dal, gövdenin kalınlığıyla başlamasın
    if len(c) > 3:
        for _ in range(2):
            m = xyz.copy(); m[1:-1] = (xyz[:-2] + 2 * xyz[1:-1] + xyz[2:]) / 4; xyz = m
    sp = cu.splines.new('NURBS' if len(c) > 3 else 'POLY'); sp.points.add(len(c) - 1)
    sp.points.foreach_set('co', np.c_[xyz, np.ones(len(c))].ravel()); sp.points.foreach_set('radius', rr)
    if sp.type == 'NURBS': sp.order_u = 3; sp.use_endpoint_u = True; sp.resolution_u = 3
wood = bpy.data.objects.new('dal', cu); sc.collection.objects.link(wood)
m, N, L = mat('kabuk'); b = N['Principled BSDF']; b.inputs['Roughness'].default_value = 0.85
tc = N.new('ShaderNodeTexCoord'); mp = N.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value = (14, 14, 3.2)
no = N.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value = 1.6; no.inputs['Detail'].default_value = 9; no.inputs['Roughness'].default_value = 0.68
cr = N.new('ShaderNodeValToRGB'); cr.color_ramp.elements[0].position = 0.36; cr.color_ramp.elements[1].position = 0.68
cr.color_ramp.elements[0].color = (0.030, 0.020, 0.013, 1); cr.color_ramp.elements[1].color = (0.20, 0.145, 0.095, 1)
bu = N.new('ShaderNodeBump'); bu.inputs['Strength'].default_value = 0.9; bu.inputs['Distance'].default_value = 0.03
L.new(tc.outputs['Object'], mp.inputs[0]); L.new(mp.outputs[0], no.inputs['Vector']); L.new(no.outputs[0], cr.inputs[0]); L.new(cr.outputs[0], b.inputs['Base Color'])
L.new(no.outputs[0], bu.inputs['Height']); L.new(bu.outputs[0], b.inputs['Normal']); cu.materials.append(m)

# ---------- yapraklar ----------
thin = np.where((rad < 0.03) & (pad >= 0) & (loc > 0.085))[0]
per = a.per
cen = p[thin]; crown = cen.mean(0) if len(cen) else np.array([0, 0, 1])
n = len(thin) * per; who = np.repeat(np.arange(len(thin)), per)
off = R.normal(size=(n, 3)); off /= np.linalg.norm(off, axis=1, keepdims=True); off *= (R.random((n, 1)) ** 0.5) * 0.125 * (0.6 + 0.4 * S)
pos = cen[who] + off
pcw = np.array([cen[pad[thin] == k].mean(0) if (pad[thin] == k).any() else crown for k in range(len(T.NAMES))])[np.maximum(pad[thin][who], 0)]
out = pos - pcw + np.array([0, 0, 0.12 * S]); out /= np.linalg.norm(out, axis=1, keepdims=True) + 1e-9
nrm = out * 0.75 + np.array([0, 0, 0.55]) + R.normal(scale=0.55, size=(n, 3)); nrm /= np.linalg.norm(nrm, axis=1, keepdims=True)
t = np.cross(nrm, R.normal(size=(n, 3))); t /= np.linalg.norm(t, axis=1, keepdims=True); bt = np.cross(nrm, t)
size = (0.056 * a.leaf * (0.75 + 0.25 * S)) * R.uniform(0.7, 1.25, n)
# Yaprak: 8 köşe, orta damardan katlı, ucu sivri.
prof = np.array([(0, 0, 0), (0.30, 0.25, 0.06), (0.62, 0.27, 0.07), (1.0, 0, -0.06), (0.62, -0.27, 0.07), (0.30, -0.25, 0.06), (0.33, 0, 0), (0.66, 0, -0.01)])
V = (pos[:, None] + size[:, None, None] * (prof[None, :, 0:1] * t[:, None] + prof[None, :, 1:2] * bt[:, None] + prof[None, :, 2:3] * nrm[:, None])).reshape(-1, 3)
fq = np.array([(0, 6, 1, 1), (6, 7, 2, 1), (7, 3, 2, 2), (0, 5, 6, 6), (5, 4, 7, 6), (4, 3, 7, 7)])
tri = np.array([(0, 6, 1), (6, 7, 2), (6, 2, 1), (7, 3, 2), (0, 5, 6), (5, 4, 7), (5, 7, 6), (4, 3, 7)])
F = (tri[None] + 8 * np.arange(n)[:, None, None]).reshape(-1, 3)
me = bpy.data.meshes.new('yaprak'); me.vertices.add(len(V)); me.vertices.foreach_set('co', V.ravel())
me.loops.add(F.size); me.loops.foreach_set('vertex_index', F.ravel()); me.polygons.add(len(F)); me.polygons.foreach_set('loop_start', np.arange(0, F.size, 3))
me.update(calc_edges=True); me.polygons.foreach_set('use_smooth', np.ones(len(F), bool))
# Renk: iç koyu, dış ve üst açık; küme küme ton farkı; taze yapraklar açık nane.
clus = R.random(len(thin)); 
pc = np.array([cen[pad[thin] == k].mean(0) if (pad[thin] == k).any() else crown for k in range(len(T.NAMES))]); ph = np.array([T.PADS[k][1][2] for k in T.NAMES]) * S
pk = pad[thin][who]; pk = np.where(pk < 0, 0, pk); h = np.clip((pos[:, 2] - pc[pk][:, 2]) / (1.5 * ph[pk]) + 0.45, 0, 1)
v = np.clip(0.62 * h + 0.18 * clus[who] + 0.20 * R.random(n), 0, 1)
dark, midc, lite = np.array([0.014, 0.066, 0.038]), np.array([0.058, 0.190, 0.098]), np.array([0.275, 0.530, 0.290])
col = np.where(v[:, None] < 0.5, dark + (midc - dark) * (v[:, None] * 2), midc + (lite - midc) * (v[:, None] * 2 - 1))
fresh_at = []
if a.fresh:
    # Bu haftanın taze yaprakları: yastıkların önde ve üstte görünen kümeleri.
    order = [1, 2, 0, 3, 4]
    for f in range(a.fresh):
        k = order[f % 5]; idx = np.where(pad[thin] == k)[0]
        if not len(idx): continue
        c = cen[idx]; score = (c[:, 2] - c[:, 2].mean()) * 0.9 - (c[:, 1] - c[:, 1].mean()) * 1.4 - 0.5 * abs(c[:, 0] - c[:, 0].mean()); top = c[int(score.argmax())]; fresh_at.append(top)
        near = np.linalg.norm(pos - top, axis=1) < 0.23 * S; col[near] = np.array([0.42, 0.72, 0.32]) * R.uniform(0.75, 1.1, (near.sum(), 1))
at = me.color_attributes.new('renk', 'FLOAT_COLOR', 'POINT'); at.data.foreach_set('color', np.repeat(np.c_[col, np.ones(n)], 8, axis=0).ravel())
leaf = bpy.data.objects.new('yaprak', me); sc.collection.objects.link(leaf)
m, N, L = mat('yaprak'); b = N['Principled BSDF']; vc = N.new('ShaderNodeVertexColor'); vc.layer_name = 'renk'
b.inputs['Roughness'].default_value = 0.42; b.inputs['Specular IOR Level'].default_value = 0.35; L.new(vc.outputs[0], b.inputs['Base Color'])
tr = N.new('ShaderNodeBsdfTranslucent'); hs = N.new('ShaderNodeHueSaturation'); hs.inputs['Value'].default_value = 1.9; hs.inputs['Hue'].default_value = 0.475
L.new(vc.outputs[0], hs.inputs['Color']); L.new(hs.outputs[0], tr.inputs[0])
mx = N.new('ShaderNodeMixShader'); mx.inputs[0].default_value = 0.42; L.new(b.outputs[0], mx.inputs[1]); L.new(tr.outputs[0], mx.inputs[2]); L.new(mx.outputs[0], N['Material Output'].inputs[0]); me.materials.append(m)

# ---------- tepe ve çimen ----------
RM = 1.25 * (0.35 + 0.65 * S); WX = 3.4 * RM; WY = 1.9 * RM
gn = 220; gx = np.linspace(-1, 1, gn); X, Y = np.meshgrid(gx, gx)
def relief(x, y): return 0.022 * (np.sin(x * 2.1 + 1) * np.cos(y * 2.6 + 2) + 0.6 * np.sin(x * 4.3 + 2.4) * np.cos(y * 3.7)) - 0.050 * x ** 2 - 0.085 * y ** 2 + 0.06 * np.exp(-(x ** 2 + y ** 2) / 0.10)
MZ = relief(X * 3.4, Y * 1.9); z0 = relief(0.0, 0.0); MV = np.c_[X.ravel() * WX, Y.ravel() * WY, ((MZ - z0) * RM).ravel() + 0.012]
ii = np.arange(gn * gn).reshape(gn, gn); FQ = np.stack([ii[:-1, :-1], ii[:-1, 1:], ii[1:, 1:], ii[1:, :-1]], -1).reshape(-1, 4)
gm = bpy.data.meshes.new('zemin'); gm.from_pydata(MV.tolist(), [], FQ.tolist()); gm.polygons.foreach_set('use_smooth', np.ones(len(FQ), bool))
go = bpy.data.objects.new('zemin', gm); sc.collection.objects.link(go)
m, N, L = mat('yosun'); b = N['Principled BSDF']; b.inputs['Roughness'].default_value = 0.95
no = N.new('ShaderNodeTexNoise'); no.inputs['Scale'].default_value = 5 / RM; no.inputs['Detail'].default_value = 8; cr = N.new('ShaderNodeValToRGB')
cr.color_ramp.elements[0].color = (0.006, 0.016, 0.010, 1); cr.color_ramp.elements[1].color = (0.022, 0.060, 0.030, 1); cr.color_ramp.elements[0].position = 0.35; cr.color_ramp.elements[1].position = 0.7
tc = N.new('ShaderNodeTexCoord'); L.new(tc.outputs['Object'], no.inputs['Vector']); L.new(no.outputs[0], cr.inputs[0]); L.new(cr.outputs[0], b.inputs['Base Color']); gm.materials.append(m)
gc = 90000; bx, by = R.uniform(-3.4, 3.4, gc), R.uniform(-1.9, 1.9, gc)
base = np.c_[bx * RM, by * RM, (relief(bx, by) - z0) * RM + 0.008]
clump = 0.5 + 0.5 * np.sin(bx * 5 + 1 + np.sin(by * 4)) * np.cos(by * 6 + 2); ang = R.random(gc) * 6.28
hh = RM * R.uniform(0.028, 0.075, gc) * (0.5 + 0.9 * clump) * (0.62 + 0.38 * np.clip(np.hypot(bx, by) / 0.5, 0, 1)); lean = R.normal(scale=0.45, size=(gc, 2)); wd = RM * 0.0034
sd = np.c_[np.cos(ang), np.sin(ang), np.zeros(gc)] * wd
mid = base + np.c_[lean * hh[:, None] * 0.35, hh * 0.6]; tp = base + np.c_[lean * hh[:, None], hh]
GV = np.stack([base - sd, base + sd, mid - sd * 0.7, mid + sd * 0.7, tp], 1).reshape(-1, 3)
GF = (np.array([(0, 1, 3), (0, 3, 2), (2, 3, 4)])[None] + 5 * np.arange(gc)[:, None, None]).reshape(-1, 3)
me = bpy.data.meshes.new('cimen'); me.vertices.add(len(GV)); me.vertices.foreach_set('co', GV.ravel()); me.loops.add(GF.size); me.loops.foreach_set('vertex_index', GF.ravel())
me.polygons.add(len(GF)); me.polygons.foreach_set('loop_start', np.arange(0, GF.size, 3)); me.update(calc_edges=True)
gcC = np.array([0.020, 0.075, 0.038]) + R.random((gc, 1)) ** 2 * np.array([0.075, 0.150, 0.070]); at = me.color_attributes.new('renk', 'FLOAT_COLOR', 'POINT'); at.data.foreach_set('color', np.repeat(np.c_[gcC, np.ones(gc)], 5, axis=0).ravel())
me.materials.append(bpy.data.materials['yaprak']); sc.collection.objects.link(bpy.data.objects.new('cimen', me))

# ---------- ışık ----------
w = bpy.data.worlds.new('w'); sc.world = w; w.use_nodes = True; w.node_tree.nodes['Background'].inputs[0].default_value = (0.38, 0.62, 0.52, 1); w.node_tree.nodes['Background'].inputs[1].default_value = 0.55
def sun(rot, e, c, ang):
    l = bpy.data.lights.new('s', 'SUN'); l.energy = e; l.color = c; l.angle = ang; o = bpy.data.objects.new('s', l); o.rotation_euler = [math.radians(x) for x in rot]; sc.collection.objects.link(o)
sun((66, 0, 206), 9.0, (1.0, 0.87, 0.62), 0.05)     # arkadan sabah güneşi (kenar ışığı)
sun((46, 0, -42), 2.3, (0.93, 1.0, 0.92), 0.3)     # önden yumuşak dolgu
# ---------- kamera ----------
Ht = p[:, 2].max() + 0.16; W = max(abs(p[:, 0]).max() * 2 + 0.35, 0.9 * Ht)
cam = bpy.data.cameras.new('c'); cam.lens = 85; cam.sensor_width = 36; cam.sensor_fit = 'HORIZONTAL'; co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
asp = a.w / a.h; GB = 0.17                         # karenin altındaki zemin payı
frame = max(W * 1.06, Ht / (1 - GB - 0.03) * asp); dist = frame / (36 / 85); el = math.radians(4.0)
fh = frame / asp; mid = fh * (0.5 - GB)
co.location = (0.0, -dist * math.cos(el), mid + dist * math.sin(el)); co.rotation_euler = (math.pi / 2 - el, 0, 0)

sc.render.engine = 'CYCLES'; cy = sc.cycles; cy.device = 'CPU'; cy.samples = a.spp; cy.use_adaptive_sampling = True; cy.adaptive_threshold = 0.03
cy.use_denoising = True; cy.denoiser = 'OPENIMAGEDENOISE'; cy.max_bounces = 6; cy.transparent_max_bounces = 4
sc.render.threads_mode = 'FIXED'; sc.render.threads = 4
sc.render.film_transparent = True; sc.render.resolution_x = a.w; sc.render.resolution_y = a.h; sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'
sc.view_settings.view_transform = 'AgX'; sc.view_settings.look = 'AgX - Medium High Contrast'; sc.view_settings.exposure = 0.35
sc.render.filepath = os.path.abspath(a.out); bpy.ops.render.render(write_still=True); print('leaves', n, 'thin', len(thin))
import json
from bpy_extras.object_utils import world_to_camera_view as w2c
from mathutils import Vector
bpy.context.view_layer.update()
def scr(v): q_ = w2c(sc, co, Vector(v)); return [round(q_.x, 4), round(1 - q_.y, 4)]
json.dump({'pads': {nm: scr(cen[pad[thin] == k].mean(0)) for k, nm in enumerate(T.NAMES) if (pad[thin] == k).any()}, 'fresh': [scr(v) for v in fresh_at], 'trunk': scr([0, 0, 0.45 * S])}, open(a.out[:-4] + '.json', 'w'))
