# yb1.py: kaslı ve ortalama kadın gövdesini heykelin duruşuna getirir, köşeleri yazar
import bas,bpy,math,os,sys
import numpy as np
from mathutils import Matrix,Vector
from bl_ext.user_default.mpfb.services.targetservice import TargetService as T
from bl_ext.user_default.mpfb.services.humanservice import HumanService as H
D=os.path.abspath('bres/extensions/user_default/mpfb/data/targets')
def yap(kas,ek={}):
    for o in list(bpy.data.objects): bpy.data.objects.remove(o)
    b=H.create_human(macro_detail_dict={'gender':0.,'age':.5,'muscle':kas,'weight':.42,'proportions':.75,'height':.5,'cupsize':.42,'firmness':.85,'race':{'asian':0.,'caucasian':1.,'african':0.}},scale=.1)
    for k,v in ek.items():
        for s in (('l','r') if '{}' in k else ('',)): T.load_target(b,f'{D}/{k.format(s)}.target.gz',weight=v)
    T.bake_targets(b); return b

EK={'legs/{}-upperleg-muscle-incr':.0}
from bl_ext.user_default.mpfb.services.humanservice import HumanService as H
def pozla(b):
    rig=H.add_builtin_rig(b,'default'); up=bpy.context.view_layer.update; up(); PB=rig.pose.bones
    def rotv(n,ax,deg):
        up(); q=PB[n]; h=q.matrix.translation.copy(); q.matrix=Matrix.Translation(h)@Matrix.Rotation(math.radians(deg),4,Vector(ax))@Matrix.Translation(-h)@q.matrix; up()
    def pos(n): up(); return PB[n].head.copy()
    def aim(n,c,h):
        d=(pos(c)-pos(n)).normalized(); h=Vector(h).normalized(); ax=d.cross(h); an=math.degrees(d.angle(h))
        if ax.length>1e-6: rotv(n,ax.normalized(),an)
    for s,g in(('L',1),('R',-1)):
        rotv('clavicle.'+s,(0,1,0),g*4); aim('upperarm01.'+s,'lowerarm01.'+s,(g*.118,-.005,-.27)); aim('lowerarm01.'+s,'wrist.'+s,(g*.105,-.068,-.215)); aim('wrist.'+s,'finger3-1.'+s,(g*.10,-.07,-.215))
        f=PB['foot.'+s].matrix.to_3x3().copy(); aim('upperleg01.'+s,'lowerleg01.'+s,(g*.022,.004,-.39)); aim('lowerleg01.'+s,'foot.'+s,(g*.018,.034,-.39)); up(); q=PB['foot.'+s]; q.matrix=Matrix.Translation(q.matrix.translation)@f.to_4x4(); up()
    cs=b.modifiers.new('duz','CORRECTIVE_SMOOTH'); cs.factor=.5; cs.iterations=6; cs.smooth_type='LENGTH_WEIGHTED'
    for m in b.modifiers:
        if m.type in('MASK','SUBSURF'): m.show_viewport=False
    up(); e=b.evaluated_get(bpy.context.evaluated_depsgraph_get()); me=e.to_mesh(); c=np.array([v.co for v in me.vertices]); e.to_mesh_clear(); return c
def grp(b,on):
    w=np.zeros(len(b.data.vertices)); ix={g.index for g in b.vertex_groups if g.name.startswith(on)}
    for v in b.data.vertices:
        for g in v.groups:
            if g.group in ix: w[v.index]+=g.weight
    return w
b=yap(.5); r0=np.array([v.co for v in b.data.vertices]); f=np.array([p.vertices[:] for p in b.data.polygons]); p0=pozla(b); el=grp(b,('wrist','finger','metacarpal')); ay=grp(b,('foot','toe')); onk=grp(b,('lowerarm',)); ust=grp(b,('upperarm',)); kafa=grp(b,('head','jaw','eye','orbic','levator','oris','risorius','temporalis','tongue','special'))
gr={g.index:g.name for g in b.vertex_groups if g.name.startswith(('body','helper','Joint','joint'))}
b=yap(.95,{'legs/{}-upperleg-muscle-incr':.6,'legs/{}-lowerleg-muscle-incr':.5,'arms/{}-upperarm-shoulder-muscle-incr':.3,'arms/{}-upperarm-muscle-incr':.2,'torso/torso-muscle-dorsi-incr':.3,'stomach/stomach-tone-incr':1.}); p1=pozla(b)
np.savez('yb/mhp.npz',rest=r0,avg=p0,kas=p1,f=f,el=el,ay=ay,onk=onk,ust=ust,kafa=kafa); print('ok',p0[:13380].min(0),p0[:13380].max(0),np.abs(p1-p0).max())
