# kendi şortumuz: gövdenin üst kabuğundan (CC0) kesilip kumaş benzetimiyle oturtulur
import bpy,bmesh,os,sys,math
import numpy as np
from mathutils import Vector
P=dict(a.split('=') for a in sys.argv[1:]); p=lambda k,d: float(P.get(k,d))
bpy.ops.wm.open_mainfile(filepath=os.path.abspath('adam2.blend')); O=bpy.data.objects; b=O['govde']; S=bpy.context.scene
if 'sort' in O: O.remove(O['sort'])
Z=np.load('adam2.npz'); poz=Z['poz']; me=b.data
gi=b.vertex_groups['body'].index; gov={v.index for v in me.vertices if any(g.group==gi for g in v.groups)}
def grup(ad): 
    i=b.vertex_groups[ad].index; return {v.index for v in me.vertices if any(g.group==i and g.weight>.3 for g in v.groups)}
kol=set().union(*[grup(x+s) for x in('upperarm01.','upperarm02.','lowerarm01.','lowerarm02.','wrist.') for s in 'LR'])
ust,alt=p('ust',1.045),p('alt',.80)
sec=[q for q in me.polygons if all(v in gov and v not in kol and alt-.03<poz[v][2]<ust+.03 and abs(poz[v][0])<.30 for v in q.vertices)]
el=set().union(*[grup(f'{x}.{s}') for x in ['wrist']+[f'finger{i}-{j}' for i in range(1,6) for j in (1,2,3)]+[f'metacarpal{i}' for i in range(1,5)] for s in 'LR'])
sec=[q for q in sec if not any(v in el for v in q.vertices)]
ids=sorted({v for q in sec for v in q.vertices}); M={v:i for i,v in enumerate(ids)}
m=bpy.data.meshes.new('sort'); m.from_pydata([poz[i] for i in ids],[],[[M[v] for v in q.vertices] for q in sec]); m.update()
o=bpy.data.objects.new('sort',m); S.collection.objects.link(o)
bm=bmesh.new(); bm.from_mesh(m)
# en büyük parça
bm.verts.ensure_lookup_table(); kal=set(bm.verts); par=[]
while kal:
    st=[kal.pop()]; c=set(st)
    while st:
        x=st.pop()
        for e in x.link_edges:
            y=e.other_vert(x)
            if y in kal: kal.discard(y); c.add(y); st.append(y)
    par.append(c)
par.sort(key=len,reverse=True); print('PAR',[len(c) for c in par]); bmesh.ops.delete(bm,geom=[v for c in par[1:] for v in c],context='VERTS')
for z,n in((ust,(0,0,1)),(alt,(0,0,-1))):
    bmesh.ops.bisect_plane(bm,geom=list(bm.verts)+list(bm.edges)+list(bm.faces),plane_co=(0,0,z),plane_no=n,clear_outer=True)
bmesh.ops.smooth_laplacian_vert(bm,verts=[v for v in bm.verts if not v.is_boundary],lambda_factor=.0005,lambda_border=0,use_x=True,use_y=True,use_z=False,preserve_volume=False) if 0 else None
for _ in range(int(p('yum',12))):
    bmesh.ops.smooth_vert(bm,verts=[v for v in bm.verts if not v.is_boundary],factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.normal_update()
if sum((f.calc_center_median()-Vector((0,0,f.calc_center_median().z))).dot(f.normal) for f in bm.faces)<0: bmesh.ops.reverse_faces(bm,faces=bm.faces)
bm.normal_update()
for v in bm.verts:
    t=(ust-v.co.z)/(ust-alt); r=p('bol0',.006)+p('bol',.026)*min(1,max(0,(t-.12)/.6))**1.0; n=v.normal.copy(); n.z*=.2; v.co+=n*r
bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=int(p('kes',2)),use_grid_fill=True); bmesh.ops.triangulate(bm,faces=bm.faces,quad_method='BEAUTY'); bmesh.ops.join_triangles(bm,faces=bm.faces,angle_face_threshold=.7,angle_shape_threshold=.7)
bm.normal_update(); bm.to_mesh(m); bm.free(); print('SORT',len(m.vertices),len(m.polygons))
# kumaş
pin=o.vertex_groups.new(name='bel'); 
for v in m.vertices:
    d=(ust-v.co.z); w=1 if d<.018 else max(0,1-(d-.018)/.02)
    if w>0: pin.add([v.index],w,'REPLACE')
hx=[m2 for m2 in b.modifiers if m2.type=='MASK']
cb=b.modifiers.new('carp','COLLISION'); b.collision.thickness_outer=.003; b.collision.cloth_friction=8
c=o.modifiers.new('kumas','CLOTH'); s=c.settings; s.quality=8; s.mass=.18; s.tension_stiffness=12; s.compression_stiffness=12; s.shear_stiffness=4; s.bending_stiffness=p('egil',.35); s.vertex_group_mass='bel'; s.pin_stiffness=1; s.shrink_min=p('buz',-.06)
c.collision_settings.distance_min=.003; c.collision_settings.use_self_collision=True; c.collision_settings.self_distance_min=.002; c.collision_settings.collision_quality=3
N=int(p('kare',45)); S.frame_start=1; S.frame_end=N; c.point_cache.frame_start=1; c.point_cache.frame_end=N
for f in range(1,N+1): S.frame_set(f)
dg=bpy.context.evaluated_depsgraph_get(); e=o.evaluated_get(dg); mm=bpy.data.meshes.new_from_object(e); o.modifiers.clear(); o.data=mm; b.modifiers.remove(cb)
bm=bmesh.new(); bm.from_mesh(mm); kv=[v for v in bm.verts if v.is_boundary and v.co.z<.93]
for _ in range(40):
    y={v:sum((e.other_vert(v).co for e in v.link_edges if e.is_boundary),Vector())/max(1,sum(e.is_boundary for e in v.link_edges)) for v in kv}
    for v in kv: v.co=v.co.lerp(y[v],.5)
ic=[v for v in bm.verts if not v.is_boundary and v.co.z<.86]
for _ in range(4): bmesh.ops.smooth_vert(bm,verts=ic,factor=.4,use_axis_x=True,use_axis_y=True,use_axis_z=True)
bm.to_mesh(mm); bm.free()
z=np.array([v.co for v in mm.vertices]); print('SON',z.min(0),z.max(0))
for q in mm.polygons: q.use_smooth=True
so=o.modifiers.new('kalin','SOLIDIFY'); so.thickness=.0025; so.offset=1; ss=o.modifiers.new('alt','SUBSURF'); ss.levels=ss.render_levels=1
S.frame_set(1); bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(P.get('cik','adam3')+'.blend'))
