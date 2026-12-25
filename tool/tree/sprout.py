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

S = 0.30
H = {1: 0.17, 2: 0.27, 3: 0.40}[a.stem]; pairs = a.stem
u = np.linspace(0, 1, 24); sx = 0.05 * H * np.sin(u * 3.6) ; stemP = np.c_[sx, 0.02 * H * np.cos(u * 3), u * H * 1.0]; stemP[0, 2] = -0.02
cu = bpy.data.curves.new('sap', 'CURVE'); cu.dimensions = '3D'; cu.bevel_depth = 1; cu.bevel_resolution = 5; sp = cu.splines.new('POLY'); sp.points.add(23)
sp.points.foreach_set('co', np.c_[stemP, np.ones(24)].ravel()); sp.points.foreach_set('radius', np.linspace(0.0062, 0.0036, 24) * (0.75 + 0.25 * a.stem))
sc.collection.objects.link(bpy.data.objects.new('sap', cu))
m, N, L = mat('sap'); b = N['Principled BSDF']; b.inputs['Base Color'].default_value = (0.20, 0.36, 0.16, 1); b.inputs['Roughness'].default_value = 0.5; b.inputs['Subsurface Weight'].default_value = 0.25; b.inputs['Subsurface Radius'].default_value = (0.01, 0.02, 0.008); b.inputs['Subsurface Scale'].default_value = 0.4; cu.materials.append(m)
def leafmesh(at, yaw, pitch, ln, wd, droop, fold, tone):
    nu, nv = 40, 15; U, Vv = np.meshgrid(np.linspace(0, 1, nu), np.linspace(-1, 1, nv), indexing='ij')
    hw = wd * np.sin(np.pi * U ** 0.82) ** 0.80 * (1 - 0.25 * U); x = U * ln; y = Vv * hw
    zz = fold * np.abs(Vv) ** 1.3 * hw + 0.10 * ln * np.sin(U * np.pi * 0.5) - droop * ln * U ** 2.2 + 0.006 * ln * np.sin(U * 26) * Vv ** 2
    vein = 0.012 * ln * np.exp(-(Vv * hw / (0.010 * ln)) ** 2) + 0.004 * ln * np.clip(np.cos((U * 9.0 - np.abs(Vv) * 1.5) * 2 * np.pi), 0.6, 1)
    zz = zz - vein * 0.9; pts = np.stack([x, y, zz], -1).reshape(-1, 3)
    cp, spi = math.cos(pitch), math.sin(pitch); pts = pts @ np.array([[cp, 0, spi], [0, 1, 0], [-spi, 0, cp]])
    cy_, sy_ = math.cos(yaw), math.sin(yaw); pts = pts @ np.array([[cy_, sy_, 0], [-sy_, cy_, 0], [0, 0, 1]]) + at
    ii = np.arange(nu * nv).reshape(nu, nv); fq = np.stack([ii[:-1, :-1], ii[1:, :-1], ii[1:, 1:], ii[:-1, 1:]], -1).reshape(-1, 4)
    me = bpy.data.meshes.new('l'); me.from_pydata(pts.tolist(), [], fq.tolist()); me.polygons.foreach_set('use_smooth', np.ones(len(fq), bool))
    base = np.array([0.060, 0.230, 0.095]) * (1 - tone) + np.array([0.260, 0.520, 0.230]) * tone
    v = (np.exp(-(Vv * hw / (0.014 * ln)) ** 2) * 0.55 + 0.20 * np.clip(np.cos((U * 9.0 - np.abs(Vv) * 1.5) * 2 * np.pi), 0.75, 1)).reshape(-1, 1)
    c = base * (0.80 + 0.35 * U.reshape(-1, 1)) + v * np.array([0.16, 0.22, 0.12]); at_ = me.color_attributes.new('renk', 'FLOAT_COLOR', 'POINT'); at_.data.foreach_set('color', np.c_[c, np.ones(len(c))].ravel())
    ob = bpy.data.objects.new('l', me); sc.collection.objects.link(ob); me.materials.append(bpy.data.materials['yaprak']); return ob
m, N, L = mat('yaprak'); b = N['Principled BSDF']; vc = N.new('ShaderNodeVertexColor'); vc.layer_name = 'renk'; b.inputs['Roughness'].default_value = 0.38; L.new(vc.outputs[0], b.inputs['Base Color'])
tr = N.new('ShaderNodeBsdfTranslucent'); hs = N.new('ShaderNodeHueSaturation'); hs.inputs['Value'].default_value = 1.7; hs.inputs['Hue'].default_value = 0.48; L.new(vc.outputs[0], hs.inputs['Color']); L.new(hs.outputs[0], tr.inputs[0])
mx = N.new('ShaderNodeMixShader'); mx.inputs[0].default_value = 0.45; L.new(b.outputs[0], mx.inputs[1]); L.new(tr.outputs[0], mx.inputs[2]); L.new(mx.outputs[0], N['Material Output'].inputs[0])
ends = []
for lv in range(pairs):
    f = 1 - 0.30 * (pairs - 1 - lv); at = stemP[int(23 * f)]; yaw = -0.42 + lv * 1.25; big = {1: 0.135, 2: 0.15, 3: 0.165}[a.stem] * (1.0 if lv < pairs - 1 or pairs == 1 else 0.80)
    for sgn in (0, math.pi):
        leafmesh(at, yaw + sgn + 0.1, 0.30 - 0.10 * (pairs - 1 - lv) + (0.14 if sgn else 0), big * (1 if not sgn else 0.9), big * 0.36, 0.20 + 0.10 * (pairs - 1 - lv), 0.16, 0.25 + 0.5 * f)
p = np.r_[stemP, [[big * 0.95, 0, H * 1.0], [-big * 0.95, 0, H * 1.0], [0, 0, H + big * 0.42]]]

# ---------- tepe ve çimen ----------
RM = 0.30; WX = 3.4 * RM; WY = 1.9 * RM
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
Ht = p[:, 2].max() + 0.02; W = 0.42 if a.stem == 1 else 0.50
cam = bpy.data.cameras.new('c'); cam.lens = 85; cam.sensor_width = 36; cam.sensor_fit = 'HORIZONTAL'; co = bpy.data.objects.new('c', cam); sc.collection.objects.link(co); sc.camera = co
asp = a.w / a.h; GB = 0.26                         # karenin altındaki zemin payı
frame = max(W * 1.06, Ht / (1 - GB - 0.03) * asp); dist = frame / (36 / 85); el = math.radians(13)
fh = frame / asp; mid = fh * (0.5 - GB)
cam.dof.use_dof = True; cam.dof.focus_distance = dist; cam.dof.aperture_fstop = 1.6
co.location = (0.0, -dist * math.cos(el), mid + dist * math.sin(el)); co.rotation_euler = (math.pi / 2 - el, 0, 0)

sc.render.engine = 'CYCLES'; cy = sc.cycles; cy.device = 'CPU'; cy.samples = a.spp; cy.use_adaptive_sampling = True; cy.adaptive_threshold = 0.03
cy.use_denoising = True; cy.denoiser = 'OPENIMAGEDENOISE'; cy.max_bounces = 6; cy.transparent_max_bounces = 4
sc.render.threads_mode = 'FIXED'; sc.render.threads = 4
sc.render.film_transparent = True; sc.render.resolution_x = a.w; sc.render.resolution_y = a.h; sc.render.image_settings.file_format = 'PNG'; sc.render.image_settings.color_mode = 'RGBA'
sc.view_settings.view_transform = 'AgX'; sc.view_settings.look = 'AgX - Medium High Contrast'; sc.view_settings.exposure = 0.35
sc.render.filepath = os.path.abspath(a.out); bpy.ops.render.render(write_still=True); print('leaves', pairs * 2)
