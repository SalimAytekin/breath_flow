# sacyap.py giren cik [k=v]: tel tel saç (geriye toplanmış at kuyruğu) ve kaş. Hepsi hesapla üretilir, dış dosya yok.
import bpy,sys,os,math
import numpy as np
from mathutils import Vector
from mathutils.bvhtree import BVHTree
P=dict(a.split('=') for a in sys.argv[3:]); p=lambda k,d: float(P.get(k,d)); rg=np.random.default_rng(7)
bpy.ops.wm.open_mainfile(filepath=os.path.abspath(sys.argv[1]+'.blend')); O=bpy.data.objects; b=O['govde']; S=bpy.context.scene
ss=lambda x,a,c:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(c-a),0,1))
for m in b.modifiers:
    if m.type=='SUBSURF': m.levels=2
bpy.context.view_layer.update(); e=b.evaluated_get(bpy.context.evaluated_depsgraph_get()); me=bpy.data.meshes.new_from_object(e)
V=np.array([v.co for v in me.vertices]); F=[q.vertices[:] for q in me.polygons]; bas=V[:,2]>1.36; F=[f for f in F if bas[f[0]]]
T=BVHTree.FromPolygons(V.tolist(),F)
bz=p('bas',.955); H=lambda q:(lambda q:q+(q-np.array([0,-.025,1.40]))*(bz-1))(np.asarray(q,float))   # heykel ölçüsünden küçültülmüş başa
C=H([0,-.040,1.52])
def yuzey(d):
    o=Vector(C); h,n,_,_=T.ray_cast(o+Vector(d)*.25,-Vector(d),.25)
    return (Vector(h)-o).length if h is not None else .09
# başın yarıçapı küre üstünde tabloya alınır (kulak atlanır, yumuşatılır)
NA,NB_=181,91; az=np.linspace(-math.pi,math.pi,NA); po=np.linspace(-math.pi/2,math.pi/2,NB_)
yon=lambda a,q: np.stack([np.sin(a)*np.cos(q),-np.cos(a)*np.cos(q),np.sin(q)],-1)
R=np.array([[yuzey(yon(a,q)) for q in po] for a in az])
R0=R.copy()
kx=np.abs(np.abs(az)-math.radians(92))<math.radians(26)
for i in np.where(kx)[0]:
    for j in range(NB_):
        if -.55<po[j]<.10: R[i,j]=min(R[i,j],.0745*bz/ max(.35,np.cos(po[j])*abs(np.sin(az[i]))) if abs(np.sin(az[i]))>.4 else R[i,j])
R1=np.minimum(R,R0)   # kulağın altındaki deri: tel kulaktan çıkmasın
def yum(R,n):
    for _ in range(n):
        Q=np.pad(R,((0,0),(1,1)),mode='edge'); Q=np.concatenate([Q[-2:-1],Q,Q[1:2]]); R=(Q[1:-1,1:-1]*2+Q[:-2,1:-1]+Q[2:,1:-1]+Q[1:-1,:-2]+Q[1:-1,2:])/6
    return R
Rs=yum(R,6)
def rad(d,R=Rs):
    a=np.arctan2(d[...,0],-d[...,1]); q=np.arcsin(np.clip(d[...,2],-1,1)); x=(a+math.pi)/(2*math.pi)*(NA-1); y=(q+math.pi/2)/math.pi*(NB_-1); i=np.clip(x.astype(int),0,NA-2); j=np.clip(y.astype(int),0,NB_-2); u,w=x-i,y-j
    return R[i,j]*(1-u)*(1-w)+R[i+1,j]*u*(1-w)+R[i,j+1]*(1-u)*w+R[i+1,j+1]*u*w
# saç çizgisi: açıya göre yükseklik (cm, heykel ölçüsü)
CZ=[(0,157.1),(10,157.2),(22,156.8),(32,155.7),(42,154.3),(52,152.9),(61,151.7),(68,150.5),(74,149.6),(79,148.8),(83,149.8),(90,150.0),(96,148.6),(102,146.8),(108,145.4),(114,144.7),(124,144.2),(140,143.8),(160,143.2),(180,143.6)]
ca,cz=zip(*CZ)
def cizgi(a): return np.interp(np.degrees(np.abs(a)),ca,H(np.stack([np.zeros(len(cz)),np.zeros(len(cz)),np.array(cz)/100],-1))[:,2])
n=int(p('tel',60000)); D=[]
while sum(map(len,D))<n:
    q=rg.normal(size=(20000,3)); q/=np.linalg.norm(q,axis=1)[:,None]; r=rad(q,R1); z=C[2]+q[:,2]*r; a=np.arctan2(q[:,0],-q[:,1]); g=z-cizgi(a)-.0012*np.sin(a*23)-.0008*np.sin(a*61+1)
    ol=np.clip((g+.0035*rg.random(len(g)))/p('seyrek',.018),0,1)**1.4; ol=np.where(np.abs(a)>1.9,np.clip(g/.02,0,1),ol); D.append(q[rg.random(len(q))<ol])
D=np.concatenate(D)[:n]; ro=rad(D,R1)
K0=H([p('kx',.0),p('ky',.040),p('kz',1.615)]); dk=(K0-C)/np.linalg.norm(K0-C); rk=float(rad(dk[None])[0]); K=C+dk*(rk+.010)
NS=14; t=np.linspace(0,1,NS); om=np.arccos(np.clip(D@dk,-1,1)); so=np.maximum(np.sin(om),1e-3)
W=[]
ag=np.arctan2(D[:,0],-D[:,1]); gk=np.arctan2(D@np.cross(dk,[1,0,0]),D[:,0]); gz=np.sin(gk*37+1.7*np.sin(gk*9))*.6+np.sin(gk*71+2.)*.4
der=rg.random(n)  # tutam derinliği
tut=np.floor(np.arctan2(D[:,0],-D[:,1])*30+rg.normal(size=n)*.9); faz=(tut*12.9898)%6.28
for i,s in enumerate(t):
    d=(np.sin((1-s)*om)/so)[:,None]*D+(np.sin(s*om)/so)[:,None]*dk; d/=np.linalg.norm(d,axis=1)[:,None]
    ust=np.maximum(0,d[:,2]); hac=(.0016+.0045*der+p('hacim',.015)*ust**1.5*(1-np.abs(d[:,0])*.5)+.0009*np.sin(faz+s*2.)+p('tarak',.0016)*gz)*ss(np.array([s]),0,.22)[0]+.0004
    r=rad(d)*(ss(np.array([s]),0,.12)[0])+rad(d,R1)*(1-ss(np.array([s]),0,.12)[0]); q=C+d*(np.maximum(r,rad(d,R0)*(np.abs(d[:,0])<.72))+hac)[:,None]; W.append(q)
W=np.stack(W,1)
# tokaya toplanma
tb=np.cross(dk,[1,0,0]); tb/=np.linalg.norm(tb); tx=np.array([1.,0,0]); u=rg.random(n)**.5*.0095; ta=np.arctan2((W[:,NS-3]-K)@tb,(W[:,NS-3]-K)@tx)+rg.normal(size=n)*.5; A=K+u[:,None]*(np.cos(ta)[:,None]*tx+np.sin(ta)[:,None]*tb)
for i,s in enumerate(t):
    w=ss(np.array([s]),.72,1.)[0]; W[:,i]=W[:,i]*(1-w)+A*w
# kuyruk
yan_=p('yan',.055); KP=np.array([K,K+dk*.022,K+dk*.05+np.array([yan_*.15,.012,-.004]),K+np.array([yan_*.45,.080,-.030]),K+np.array([yan_*.8,.092,-.095]),K+np.array([yan_*1.05,.080,-.17]),K+np.array([yan_*1.2,.066,-.25]),K+np.array([yan_*1.3,.060,-.325])])
def cr(P,m):
    P=np.vstack([2*P[0]-P[1],P,2*P[-1]-P[-2]]); o=[]
    for i in range(1,len(P)-2):
        for s in np.linspace(0,1,m,endpoint=False): o.append(.5*((2*P[i])+(-P[i-1]+P[i+1])*s+(2*P[i-1]-5*P[i]+4*P[i+1]-P[i+2])*s*s+(-P[i-1]+3*P[i]-3*P[i+1]+P[i+2])*s**3))
    return np.array(o+[P[-2]])
EG=cr(KP,40); L=np.r_[0,np.cumsum(np.linalg.norm(np.diff(EG,axis=0),axis=1))]; L/=L[-1]
NT=20; boy=.80+.20*rg.random(n)**.6; ku=rg.random(n)**.5; ta2=ta+rg.normal(size=n)*.3; tm=rg.integers(0,60,n); tf=rg.random(60)*6.28; tr=rg.normal(size=(60,2))*.35
Y=[]
for j in range(1,NT+1):
    s=boy*j/NT; c=np.stack([np.interp(s,L,EG[:,k]) for k in range(3)],-1); c2=np.stack([np.interp(np.minimum(s+.01,1),L,EG[:,k])-np.interp(np.maximum(s-.01,0),L,EG[:,k]) for k in range(3)],-1); c2/=np.linalg.norm(c2,axis=1)[:,None]
    e1=np.cross(c2,[0,1,0]); e1/=np.linalg.norm(e1,axis=1)[:,None]; e2=np.cross(c2,e1); rr=np.interp(s,[0,.05,.2,.45,.75,1.],[.0100,.0125,.026,.033,.026,.009]); top=ss(s,.35,1.)*.55
    ox,oy=ku*np.cos(ta2),ku*np.sin(ta2); ox=ox*(1-top)+tr[tm,0]*top; oy=oy*(1-top)+tr[tm,1]*top
    dl=.0018*np.sin(tf[tm]+s*9)*ss(s,.1,.4); Y.append(c+e1*((ox*rr)+dl)[:,None]+e2*(oy*rr*.8)[:,None])
W=np.concatenate([W,np.stack(Y,1)],1)
# uçuşan ince teller
k=rg.choice(n,int(p('ucus',260)),replace=False); fr=rg.normal(size=(len(k),1,3))*.0035; pf=np.r_[np.sin(np.linspace(0,1,NS)*3.14),np.linspace(0,1,NT)*1.6]; W[k]+=fr*pf[None,:,None]
yari=np.full(W.shape[:2],p('kalin',.00019)); yari*=np.interp(np.linspace(0,1,W.shape[1]),[0,.05,.8,1],[.12,1,1,.25])[None]
def egri(ad,W,r):
    c=bpy.data.hair_curves.new(ad); c.add_curves([W.shape[1]]*len(W)); c.position_data.foreach_set('vector',W.astype(np.float32).ravel()); a=c.attributes.get('radius') or c.attributes.new('radius','FLOAT','POINT'); a.data.foreach_set('value',r.astype(np.float32).ravel()); o=bpy.data.objects.new(ad,c); S.collection.objects.link(o); return o
for ad in('sac',): bpy.data.objects.remove(O[ad])
egri('sac',W,yari)
# toka
bpy.ops.mesh.primitive_torus_add(major_radius=.0108,minor_radius=.0032,location=K+dk*.004); tk=bpy.context.object; tk.name='toka'; tk.rotation_mode='QUATERNION'; tk.rotation_quaternion=Vector(dk).to_track_quat('Z','Y')
for q in tk.data.polygons: q.use_smooth=True
# kaş: hazır kaşın yerinden orta çizgi, üstüne tek tek tel
kv=np.array([v.co for v in O['kas'].data.vertices]); E=[]; SK=[]
Tm=T
for sg in(1,-1):
    a=kv[kv[:,0]*sg>0]; ax=np.abs(a[:,0]); x0,x1=ax.min(),ax.max(); xs=np.linspace(x0,x1,9); mid=[];gen=[]
    for x in xs:
        q=a[np.abs(ax-x)<(x1-x0)/9]; mid.append((q[:,2].min()+q[:,2].max())/2); gen.append((q[:,2].max()-q[:,2].min())/2)
    mid,gen=np.array(mid),np.array(gen); mid=mid+p('kasyay',.0012)*np.exp(-((xs-x0-(x1-x0)*.62)/((x1-x0)*.25))**2)+np.interp(xs,[x0,x0+(x1-x0)*.4],[p('kasic',.0003),0]); m=np.polyfit(xs,mid,3); nk=int(p('kastel',340))
    s=rg.random(nk)**.9; x=x0+(x1-x0)*(.02+.88*s); zc=np.polyval(m,x); g=np.interp(s,[0,.12,.35,.65,1],[.0016,.0027,.0027,.0019,.0007])*p('kaskalin',.85); z=zc+(rg.random(nk)*2-1)*g+p('kasyuk',.0012); eg_=np.polyval(np.polyder(m),x)
    an=np.arctan(eg_)+np.interp(s,[0,.15,.4,.7,1],[1.25,.75,.30,.05,-.05])-(z-zc)/g*np.interp(s,[0,.4,1],[.05,.35,.15])+rg.normal(size=nk)*.16; bo=np.interp(s,[0,.2,.6,1],[.0042,.0060,.0062,.0042])*(.8+.4*rg.random(nk))
    SK.append(s); pts=[]
    for j in range(6):
        w=j/5; aa=an*(1-.25*w); xx=x+np.cos(aa)*bo*w; zz=z+np.sin(aa)*bo*w; r=[]
        for q,y in zip(xx,zz):
            h,_,_,_=Tm.ray_cast(Vector((q*sg,-.4,y)),Vector((0,1,0)),.6); r.append((q*sg,h[1]-.0005-.0007*math.sin(w*2.6),y))
        pts.append(r)
    E.append(np.transpose(np.array(pts),(1,0,2)))
E=np.concatenate(E); bpy.data.objects.remove(O['kas']); egri('kas',E,np.full(E.shape[:2],p('kaskil',.00015))*np.array([.8,1,1,.9,.6,.25])[None]*np.repeat(np.interp(np.concatenate(SK),[0,.55,1],[1,1,.6])[:,None],6,1))
np.savez(sys.argv[2]+'_sac.npz',C=C,cz=np.array(cz),ca=np.array(ca),bz=bz,K=K)
bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(sys.argv[2]+'.blend')); print('tel',W.shape,E.shape)
