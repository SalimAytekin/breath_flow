# yb2.py: başları yan yana kil olarak çizer (yüz noktaları için). ızgara PIL ile
import bas,bpy,math,os,sys
import numpy as np
from mathutils import Vector
from bl_ext.user_default.mpfb.services.humanservice import HumanService as H
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
b=H.create_human(macro_detail_dict={'gender':0.,'age':.5,'muscle':.5,'weight':.42,'proportions':.75,'height':.5,'cupsize':.42,'firmness':.85,'race':{'asian':0.,'caucasian':1.,'african':0.}},scale=.1)
from bl_ext.user_default.mpfb.services.targetservice import TargetService as T
T.bake_targets(b)
A=os.path.abspath('paket/veri'); ey=H.add_mhclo_asset(f'{A}/eyes/high-poly/high-poly.mhclo',b,asset_type='Eyes',subdiv_levels=0)
np.savez('yb/mh0.npz',v=np.array([v.co for v in b.data.vertices]),f=np.array([p.vertices[:] for p in b.data.polygons]),goz=np.array([v.co for v in ey.data.vertices]))
with bpy.data.libraries.load('blenderkafa/kadin_h.blend') as (a,q): q.objects=['kadin_h2','goz_L','goz_R']
h=q.objects[0]
np.savez('yb/hk.npz',v=np.array([v.co for v in h.data.vertices]),f=np.array([list(p.vertices)+[p.vertices[0]]*(4-len(p.vertices)) for p in h.data.polygons]),gL=np.array([v.co for v in q.objects[1].data.vertices]),gR=np.array([v.co for v in q.objects[2].data.vertices]))
S=bpy.context.scene
for o in q.objects: S.collection.objects.link(o)
me=b.data
import bmesh
bm=bmesh.new(); bm.from_mesh(me); bm.verts.ensure_lookup_table(); bmesh.ops.delete(bm,geom=[v for v in bm.verts if v.index>=13380],context='VERTS'); m=bpy.data.meshes.new('mh'); bm.to_mesh(m); mh=bpy.data.objects.new('mh',m); S.collection.objects.link(mh); mh.modifiers.new('s','SUBSURF').levels=1; mh.modifiers['s'].render_levels=1; b.hide_render=True
def mt(o,c):
    x=bpy.data.materials.new('k'); x.use_nodes=True; B=x.node_tree.nodes['Principled BSDF']; B.inputs['Base Color'].default_value=(*c,1); o.data.materials.clear(); o.data.materials.append(x)
    for p in o.data.polygons: p.use_smooth=True
mt(h,(.55,.4,.33)); mt(mh,(.55,.4,.33)); [mt(o,(.8,.8,.8)) for o in (ey,*q.objects[1:])]
def area(loc,tgt,sz,e):
    l=bpy.data.lights.new('a','AREA'); l.size=sz; l.energy=e; o=bpy.data.objects.new('a',l); S.collection.objects.link(o); o.location=loc; o.rotation_euler=(Vector(tgt)-Vector(loc)).to_track_quat('-Z','Y').to_euler()
area((-1.5,-1.7,2.6),(0,0,1.4),.8,90); area((1.9,-2.4,1.3),(0,0,1.4),1.8,25)
w=bpy.data.worlds.new('w'); w.use_nodes=True; w.node_tree.nodes['Background'].inputs[0].default_value=(.1,.1,.1,1); S.world=w
c=bpy.data.cameras.new('c'); co=bpy.data.objects.new('c',c); S.collection.objects.link(co); S.camera=co; c.type='ORTHO'; c.ortho_scale=.28
R=S.render; R.engine='CYCLES'; S.cycles.samples=8; S.cycles.use_denoising=True; R.resolution_x=R.resolution_y=1000
for ad,grp,zc in (('hk',q.objects,1.515),('mh',(mh,ey),1.485)):
    for o in (*q.objects,mh,ey): o.hide_render=o not in grp
    for vw,loc,rot in (('on',(0,-2,zc),(90,0,0)),('yan',(2,-.04,zc),(90,0,90))):
        co.location=loc; co.rotation_euler=[math.radians(x) for x in rot]; R.filepath=os.path.abspath(f'yb/{ad}_{vw}.png'); bpy.ops.render.render(write_still=True)
