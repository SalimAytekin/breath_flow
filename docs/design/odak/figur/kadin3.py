import bas,bpy,math,os,sys
import numpy as np
from mathutils import Matrix,Vector
from bl_ext.user_default.mpfb.services.targetservice import TargetService as T
from bl_ext.user_default.mpfb.services.humanservice import HumanService as H
for o in list(bpy.data.objects): bpy.data.objects.remove(o)
A=os.path.abspath('paket/veri'); D=os.path.abspath('bres/extensions/user_default/mpfb/data/targets')
P=dict(a.split('=') for a in sys.argv[1:]); p=lambda k,d: float(P.get(k,d))
mac={'gender':0.0,'age':p('yas',.5),'muscle':.5,'weight':.42,'proportions':.75,'height':.5,'cupsize':.42,'firmness':.85,'race':{'asian':0.,'caucasian':1.,'african':0.}}
b=H.create_human(macro_detail_dict=mac,scale=.1)
T.bake_targets(b)
Q=np.load('yb/oturan.npz'); kd=Q['kas'].copy(); nb=13380
# kaslı gövdenin farkı eklenir: kol, bacak, sırt ayrı ayrı ayarlanır
zz=Q['v'][:,2]; xx=np.abs(Q['v'][:,0]); ss_=lambda x,a,c:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(c-a),0,1))
kol_=ss_(xx,.13,.17)*(zz>.6); bac=1-ss_(zz,.70,.84); bas_=ss_(zz,1.33,1.40)*(1-kol_)
kat=p('kgov',.45)*(1-kol_)*(1-bac)+p('kkol',.45)*kol_*(1-bac)+p('kbac',.5)*bac; kat*=1-bas_; kat[nb:]*=.0
v=Q['v']+kd*kat[:,None]
# orantı: ince kol, küçük baş, uzun bacak (gövde yerinde kalır, ayak aşağı iner)
JN={g.index:g.name for g in b.vertex_groups if g.name.startswith('joint-')}; jv={}
for q in b.data.vertices:
    for g in q.groups:
        if g.group in JN: jv.setdefault(JN[g.group],[]).append(q.index)
J=lambda n: v[jv['joint-'+n]].mean(0)
for s,g in(('l',1),('r',-1)):
    A_,B_,C_=J(s+'-shoulder'),J(s+'-elbow'),J(s+'-hand'); m=(v[:,0]*g>.10)&(v[:,2]>.6)
    def ek(q,A,B):
        d=B-A; t=((q-A)@d)/(d@d); return t,A+np.clip(t,0,1.35)[:,None]*d
    q=v[m]; t1,c1=ek(q,A_,B_); t2,c2=ek(q,B_,C_); w2=ss_(t1,.92,1.08); c=c1*(1-w2)[:,None]+c2*w2[:,None]
    tt=np.where(t1<1,t1,1+t2); f=np.interp(tt,[-.1,.12,.45,.85,1.1,1.35,1.8,2.05,2.4],[1,p('k0',.95),p('k1',.90),p('k2',.86),p('k3',.88),p('k4',.90),p('k5',.95),p('k6',.92),p('k6',.92)]); f=1+(f-1)*ss_(np.abs(q[:,0]),.125,.17)
    v[m]=c+(q-c)*f[:,None]
for s,g in(('l',1),('r',-1)):
    A_,B_,C_=J(s+'-upper-leg'),J(s+'-knee'),J(s+'-ankle'); m=(v[:,0]*g>.0)&(v[:,2]<.70)&(np.abs(v[:,0])<.23)
    q=v[m]; t1,c1=ek(q,A_,B_); t2,c2=ek(q,B_,C_); w2=ss_(t1,.95,1.05); tt=np.where(t1<1,t1,1+np.clip(t2,0,1.3)); c=c1*(1-w2)[:,None]+(B_+np.clip(t2,0,1)[:,None]*(C_-B_))*w2[:,None]
    f=np.interp(tt,[.3,.6,.9,1.08,1.3,1.6,1.85,2.0,2.15],[p('b0',.97),p('b1',.96),p('b2',.95),p('b3',.93),p('b4',.92),p('b5',.91),p('b6',.91),p('b7',.94),p('b8',.95)])
    f=1+(f-1)*ss_(-q[:,2],-.70,-.62); d=(q-c)*(f-1)[:,None]; ayk=ss_(-q[:,2],-.07,-.03); d[:,2]*=1-ayk; v[m]=q+d
bv=p('boyunince',.95); gz=v[:,2]; m=(np.abs(v[:,0])<.09); wn=ss_(gz,1.325,1.365)*(1-ss_(gz,1.40,1.43)); v[m,0]*=(1+(bv-1)*wn)[m]
bs=p('bas',.955); wb=ss_(v[:,2],1.365,1.43)*(np.abs(v[:,0])<.12); cb=np.array([0,-.025,1.40]); v+=(v-cb)*((bs-1)*wb)[:,None]
kz=.80; ub=p('uzunbacak',1.05); m=v[:,2]<kz; d=kz-v[m,2]; v[m,2]=kz-(d+(ub-1)*d*ss_(d,0,.12))
gz=v[:,2]; m=(np.abs(v[:,0])<.16)|(gz>1.25); v[:,0]*=1+(p('omuzdar',.97)-1)*ss_(gz,1.10,1.24)*(1-ss_(gz,1.40,1.44)); be=np.exp(-((gz-1.05)/.055)**2); v[m,0]*=(1-p('belince',.025)*be)[m]; v[m,1]=(v[:,1]*(1-p('belince',.025)*.5*be))[m]
ka=np.exp(-((gz-.815)/.075)**2)*(np.abs(v[:,0])<.2); v[:,0]*=1+p('kalcaen',.0)*ka*ss_(np.abs(v[:,0]),.05,.14)
arka=np.exp(-((gz-.80)/.06)**2)*ss_(v[:,1],.0,.06)*(np.abs(v[:,0])<.2); v[:,1]+=p('kalcaarka',.008)*arka
b.data.vertices.foreach_set('co',v.astype(np.float32).ravel()); b.data.update()
AY=[x.split(':') for x in P.get('hedef','').split(',') if x]   # ince ayar: hedef=torso/measure-waist-circ-decr=.3,...
for k,v_ in AY:
    for s in (('l','r') if '{}' in k else ('',)): T.load_target(b,f'{D}/{k.format(s)}.target.gz',weight=float(v_))
if AY: T.bake_targets(b)
rig=H.add_builtin_rig(b,'default')
sac=H.add_mhclo_asset(f'{A}/hair/'+P.get('sac','ponytail01')+'/'+P.get('sac','ponytail01')+'.mhclo',b,asset_type='Hair',subdiv_levels=1); kas=H.add_mhclo_asset(f'{A}/eyebrows/'+P.get('kas','eyebrow001')+'/'+P.get('kas','eyebrow001')+'.mhclo',b,asset_type='Eyebrows',subdiv_levels=1)
ey=H.add_mhclo_asset(f'{A}/eyes/high-poly/high-poly.mhclo',b,asset_type='Eyes',subdiv_levels=1)
kir=H.add_mhclo_asset(f'{A}/eyelashes/'+P.get('kir','eyelashes02')+'/'+P.get('kir','eyelashes02')+'.mhclo',b,asset_type='Eyelashes',subdiv_levels=1); kir.name='kir'

gv=np.load('yb/mh0.npz')['goz'].astype(float); G=np.array([v.co for v in ey.data.vertices]); assert len(gv)==len(G)
for sg,ad in((1,'gL'),(-1,'gR')):   # göz küresi heykeldeki yere ve boya
    m=gv[:,0]*sg>0; a=gv[m]; c=(a.min(0)+a.max(0))/2; r=(a.max(0)-a.min(0))[0]/2; h=cb+(Q[ad]-cb)*bs; ch=(h.min(0)+h.max(0))/2; rh=(h.max(0)-h.min(0))[0]/2; G[m]=(a-c)*rh/r*p('gozb',1.)+ch
ey.data.vertices.foreach_set('co',G.astype(np.float32).ravel()); ey.data.update()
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
    aim('upperarm01.'+s,'lowerarm01.'+s,(g*p('ux',.20),p('uy',.05),-1)); aim('lowerarm01.'+s,'wrist.'+s,(g*p('ax',.10),p('ay',-.20),-1)); aim('wrist.'+s,'finger3-1.'+s,(g*p('ex',.0),p('ey',-.20),-1))
    # avuç dışa bakan yüzü: dışa ve biraz öne
    for bn,wt in(('lowerarm01.',.35),('lowerarm02.',.55),('wrist.',1.)):
        yon,en,nor=elx(s,g); h=Vector((g*p('nx',.85),-p('ny',.5),0)); h=(h-yon*h.dot(yon)).normalized(); an=math.degrees(math.atan2(nor.cross(h).dot(yon),nor.dot(h))); print('BURGU',s,bn,round(an,1)); rotv(bn+s,yon if bn=='wrist.' else (pos('wrist.'+s)-pos('lowerarm01.'+s)).normalized(),an*wt)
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
C={o.name:dondur(o) for o in (b,sac,kas,ey,kir)}
for m in b.modifiers: 
    if m.type=='MASK': m.show_viewport=True
bpy.data.objects.remove(rig); np.savez(P.get('ad','kadin2')+'.npz',rest=rest,poz=C['govde']); print('BOY',C['govde'][:13380].min(0),C['govde'][:13380].max(0))
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(P.get('ad','kadin2')+'.blend'))
