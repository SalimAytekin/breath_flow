import bas,bpy,math,os,sys
import numpy as np
from mathutils import Matrix,Vector
from bl_ext.user_default.mpfb.services.targetservice import TargetService as T
from bl_ext.user_default.mpfb.services.humanservice import HumanService as H
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
A=os.path.abspath('paket/veri'); D=os.path.abspath('bres/extensions/user_default/mpfb/data/targets')
P=dict(a.split('=') for a in sys.argv[1:]); p=lambda k,d: float(P.get(k,d))
mac={'gender':1.0,'age':.52,'muscle':1.0,'weight':.46,'proportions':.95,'height':.56,'cupsize':.5,'firmness':.5,'race':{'asian':0.,'caucasian':1.,'african':0.}}
b=H.create_human(macro_detail_dict=mac,scale=.1)
X={'torso/torso-vshape-incr':.35,'torso/torso-muscle-pectoral-incr':.7,'torso/measure-waist-circ-decr':.12,'torso/measure-hips-circ-decr':.25,'torso/torso-muscle-dorsi-incr':.45,'stomach/stomach-tone-incr':.8,'stomach/stomach-pregnant-decr':.3,
 'arms/{}-upperarm-shoulder-muscle-incr':p('omuz',.12),'arms/{}-upperarm-muscle-incr':.45,'arms/{}-lowerarm-muscle-incr':.35,'arms/{}-upperarm-scale-vert-incr':p('ustkol',.30),'arms/{}-lowerarm-scale-vert-incr':p('altkol',.22),
 'legs/{}-upperleg-muscle-incr':1.0,'legs/{}-upperleg-scale-horiz-incr':.35,'legs/{}-upperleg-scale-depth-incr':.2,'legs/{}-lowerleg-muscle-incr':.9,'legs/measure-lowerleg-height-decr':.25,'legs/measure-upperleg-height-decr':.2,'buttocks/buttocks-volume-incr':.3,'neck/neck-scale-horiz-incr':.15,'hands/{}-hand-fingers-distance-decr':p('ara',.5)}
for k,v in X.items():
    for s in (('l','r') if '{}' in k else ('',)): T.load_target(b,f'{D}/{k.format(s)}.target.gz',weight=v)
E={'eyebrows-{}-inner-up':p('ki',.45),'eyebrows-{}-extern-up':p('kd',.2),'mouth-corner-puller':p('gul',.3),'eye-{}-slit':p('kis',0)}
for k,v in E.items():
    for s in (('left','right') if '{}' in k else ('',)):
        if v: T.load_target(b,f'{D}/expression/units/caucasian/{k.format(s)}.target.gz',weight=v)
for k,v in {'eyebrows/eyebrows-angle-up':p('ka',0),'eyebrows/eyebrows-angle-down':p('kad',0),'eyebrows/eyebrows-trans-up':p('ku',0),'mouth/mouth-angles-up':p('ma',0),'mouth/mouth-scale-horiz-incr':p('mh',.2),'chin/chin-jaw-drop-decr':0,'forehead/forehead-trans-backward':0}.items():
    if v: T.load_target(b,f'{D}/{k}.target.gz',weight=v)
T.bake_targets(b)
rig=H.add_builtin_rig(b,'default')
sac=H.add_mhclo_asset(f'{A}/hair/'+P.get('sac','short02')+'/'+P.get('sac','short02')+'.mhclo',b,asset_type='Hair',subdiv_levels=1); kas=H.add_mhclo_asset(f'{A}/eyebrows/'+P.get('kas','eyebrow001')+'/'+P.get('kas','eyebrow001')+'.mhclo',b,asset_type='Eyebrows',subdiv_levels=1)
ey=H.add_mhclo_asset(f'{A}/eyes/high-poly/high-poly.mhclo',b,asset_type='Eyes',subdiv_levels=1)
sac.name='sac'; kas.name='kas'; b.name='govde'; ey.name='goz'; rig.name='iskelet'
rest=np.array([v.co for v in b.data.vertices])
up=bpy.context.view_layer.update; up(); PB=rig.pose.bones
def rotv(n,ax,deg):
    up(); q=PB[n]; h=q.matrix.translation.copy(); q.matrix=Matrix.Translation(h)@Matrix.Rotation(math.radians(deg),4,Vector(ax))@Matrix.Translation(-h)@q.matrix; up()
def pos(n): up(); return PB[n].head.copy()
def aim(n,c,hedef,w=1.):
    d=(pos(c)-pos(n)).normalized(); h=Vector(hedef).normalized(); ax=d.cross(h); an=math.degrees(d.angle(h))
    if ax.length>1e-6: rotv(n,ax.normalized(),an*w)
def elx(s,g):
    w,i2,i3,i5=[pos(x+'.'+s) for x in('wrist','finger2-1','finger3-1','finger5-1')]; yon=(i3-w).normalized(); en=(i5-i2).normalized(); return yon,en,(yon.cross(en)*g).normalized()
for s,g in(('L',1),('R',-1)):
    rotv('clavicle.'+s,(0,1,0),g*p('klav',1)); rotv('shoulder01.'+s,(0,1,0),g*p('omzp',3))
    aim('upperarm01.'+s,'lowerarm01.'+s,(g*p('ux',.24),p('uy',.05),-1)); aim('lowerarm01.'+s,'wrist.'+s,(g*p('ax',.10),p('ay',-.20),-1)); aim('wrist.'+s,'finger3-1.'+s,(g*p('ex',.0),p('ey',-.20),-1))
    # avuç dışa bakan yüzü: dışa ve biraz öne
    for bn,wt in(('lowerarm01.',.35),('lowerarm02.',.55),('wrist.',1.)):
        yon,en,nor=elx(s,g); h=Vector((g*p('nx',.85),-p('ny',.5),0)); h=(h-yon*h.dot(yon)).normalized(); an=math.degrees(math.atan2(nor.cross(h).dot(yon),nor.dot(h))); rotv(bn+s,yon if bn=='wrist.' else (pos('wrist.'+s)-pos('lowerarm01.'+s)).normalized(),an*wt)
    yon,en,nor=elx(s,g)
    if s=='L': print('EL',yon,en,nor)
    # parmakları birbirine yaklaştır
    ort=(pos('finger3-2.'+s)-pos('finger3-1.'+s)).normalized()
    for f in(2,4,5):
        d=(pos(f'finger{f}-2.{s}')-pos(f'finger{f}-1.{s}')).normalized(); pr=lambda v:(v-nor*v.dot(nor)).normalized(); an=math.degrees(math.atan2(pr(d).cross(pr(ort)).dot(nor),pr(d).dot(pr(ort)))); rotv(f'finger{f}-1.{s}',nor,an*p('yakin',.65))
    for f,(a1,a2,a3) in {2:(8,16,8),3:(12,20,10),4:(15,23,12),5:(17,24,13)}.items():
        for j,de in((1,a1),(2,a2),(3,a3)): 
            yon,en,nor=elx(s,g); rotv(f'finger{f}-{j}.{s}',en,de*p('kivir',1)*g)
    yon,en,nor=elx(s,g); d=(pos('finger1-2.'+s)-pos('finger1-1.'+s)).normalized(); h=(yon*p('b1',1.)-en*p('b2',.38)-nor*p('b3',.35)); aim('finger1-1.'+s,'finger1-2.'+s,h,p('bw',.75)); aim('finger1-2.'+s,'finger1-3.'+s,yon-nor*.22-en*.08,p('bw',.75))
    rotv('upperleg01.'+s,(0,1,0),g*p('bacak',3.2)); rotv('foot.'+s,(0,1,0),-g*p('bacak',3.2)*.8)
# dondur
cs=b.modifiers.new('duz','CORRECTIVE_SMOOTH'); cs.factor=.5; cs.iterations=int(p('duz',8)); cs.smooth_type='LENGTH_WEIGHTED'; cs.use_only_smooth=False
for m in b.modifiers:
    if m.type=='MASK': m.show_viewport=False
def dondur(o):
    ss=[m for m in o.modifiers if m.type=='SUBSURF']
    for m in ss: m.show_viewport=False
    up(); dg=bpy.context.evaluated_depsgraph_get(); e=o.evaluated_get(dg); me=e.to_mesh(); M=o.matrix_world; c=np.array([M@v.co for v in me.vertices]); e.to_mesh_clear(); assert len(c)==len(o.data.vertices),(o.name,len(c),len(o.data.vertices))
    for m in list(o.modifiers):
        if m.type in('ARMATURE','CORRECTIVE_SMOOTH') or m.name.startswith('Delete'): o.modifiers.remove(m)
        elif m.type=='SUBSURF': m.show_viewport=True
    o.parent=None; o.matrix_world=Matrix.Identity(4); o.data.vertices.foreach_set('co',c.ravel()); o.data.update(); return c
C={o.name:dondur(o) for o in (b,sac,kas,ey)}
for m in b.modifiers: 
    if m.type=='MASK': m.show_viewport=True
bpy.data.objects.remove(rig); np.savez(P.get('ad','adam2')+'.npz',rest=rest,poz=C['govde']); print('BOY',C['govde'][:13380].min(0),C['govde'][:13380].max(0))
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(P.get('ad','adam2')+'.blend'))
