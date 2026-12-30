# yb3.py: MakeHuman gövdesini heykelin (Blender, CC0) yüzeyine oturtur; örgü ve doku yerleşimi aynı kalır
import numpy as np,scipy.sparse as sp,scipy.sparse.linalg as sl
from scipy.spatial import cKDTree
S,DY=.982,-.017
Z=np.load('yb/mhp.npz'); H=np.load('yb/hk.npz'); M0=np.load('yb/mh0.npz')
hv=H['v']*S+[0,DY,0]; hf=H['f']; v0=Z['avg'].astype(float); rest=Z['rest'].astype(float); F=Z['f']; NB=13380
F=F[(F<NB).all(1)]
def nor(v,f):
    n=np.cross(v[f[:,2]]-v[f[:,0]],v[f[:,3]]-v[f[:,1]]); o=np.zeros_like(v)
    for i in range(4): np.add.at(o,f[:,i],n)
    return o/np.maximum(np.linalg.norm(o,axis=1),1e-12)[:,None]
hn=nor(hv,hf); hf4=hf.copy(); q=hf[:,3]==hf[:,0]
print('üçgen',q.sum())
T=cKDTree(hv)
# ışın: önden (x,z) ya da yandan (y,z) bakınca ilk görülen nokta
def isin(v,n,a,z,yan=False,r=.004):
    k=np.where((np.abs(v[:,1 if yan else 0]-a)<r)&(np.abs(v[:,2]-z)<r)&(((n[:,0]>.1) if yan else (n[:,1]<-.05))))[0]
    if not len(k): k=np.where((np.abs(v[:,1 if yan else 0]-a)<2.5*r)&(np.abs(v[:,2]-z)<2.5*r))[0]
    c=v[k]; on=c[:,0].max() if yan else c[:,1].min(); k=k[(np.abs(c[:,0]-on) if yan else np.abs(c[:,1]-on))<.008]; c=v[k]; w=np.exp(-(((c[:,1 if yan else 0]-a)**2+(c[:,2]-z)**2)/(r*.5)**2)); w/=w.sum()
    p=(c*w[:,None]).sum(0); p[1 if yan else 0]=a; p[2]=z; return p
px=lambda X,Y,zc,yan=0: ((-.04 if yan else 0)+(X-500)/3571.4,zc+(500-Y)/3571.4)
ON=[((579,435),(566,441)),((661,434),(648,437)),((621,412),(607,421)),((621,447),(607,455)),((598,417),(584,428)),((645,419),(630,425)),((600,446),(586,452)),((643,445),(628,449)), # göz
 ((560,575),(553,565)),((590,679),(577,655)),((695,725),(667,725)),((545,667),(536,645)),((500,672),(500,650))]  # burun kanadı, ağız köşesi, çene altı, dudak arası
ORTA=[((44,537),(76,532)),((138,405),(138,410)),((93,596),(124,598)),((81,640),(116,627)),((90,703),(139,675)),((125,740),(163,708)),((127,775),(162,735)),((170,832),(205,794)),((305,850),(325,797)),((180,215),(160,210)),((135,330),(137,345))]
YAN=[((500,433),(500,421)),((445,621),(468,596)),((549,500),(543,490)),((455,560),(466,545))]
L=[];R=[]
mv=M0['v'][:NB].astype(float); mn=nor(mv,F); hv0=H['v'].astype(float); hn0=hn
def ekle(a,b): L.append(b); R.append(a*S+np.array([0,DY,0]))
for h,m in ON:
    a=isin(hv0,hn0,*px(*h,1.515)); b=isin(mv,mn,*px(*m,1.485),r=.006)
    for g in ((1,-1) if h[0]!=500 else (1,)): ekle(a*[g,1,1],b*[g,1,1])
for h,m in ORTA:
    a,b=px(*h,1.515,1),px(*m,1.485,1); ekle(np.array([0,a[0],a[1]]),np.array([0,b[0],b[1]]))
for h,m in YAN:
    a=isin(hv0,hn0,*px(*h,1.515,1),yan=True); b=isin(mv,mn,*px(*m,1.485,1),yan=True,r=.006)
    for g in(1,-1): ekle(a*[g,1,1],b*[g,1,1])
L,R=np.array(L),np.array(R)
# yüz noktaları dinlenme duruşunda alındı: duruşlu gövdede baş aynı yerde
bas=np.abs(v0[:NB]-rest[:NB]).max(1); print('baş kayması',bas[(rest[:NB,2]>1.42)].max())
# gövde noktaları: göbek, kasık, omuz, diz; silüetten
def gobek(v,n,z0,z1):
    k=(np.abs(v[:,0])<.012)&(v[:,2]>z0)&(v[:,2]<z1)&(v[:,1]<0); zs=np.arange(z0,z1,.004); y=np.array([v[k&(np.abs(v[:,2]-z)<.004)][:,1].max() if (k&(np.abs(v[:,2]-z)<.004)).any() else -9 for z in zs]); s=np.array([np.median(y[max(0,i-6):i+7]) for i in range(len(y))]); i=np.argmax(y-s); return np.array([0,s[i],zs[i]]),(y-s)[i]
print('göbek',gobek(hv,hn,.9,1.08),gobek(v0[:NB],None,.9,1.08))
def kasik(v): k=(np.abs(v[:,0])<.004)&(v[:,2]<.95); i=np.argmin(np.where(k,v[:,2],9)); return v[i]
print('kasık',kasik(hv),kasik(v0[:NB]))
a,b=np.array([0,-.1446,.973]),np.array([0,-.130,.980]); L=np.vstack([L,b,kasik(v0[:NB])]); R=np.vstack([R,a,kasik(hv)])
el,ay=Z['el'][:NB].clip(0,1),Z['ay'][:NB].clip(0,1)
# el ve ayak yerinde kalsın diye çapalar
# kollar kendi örgüsünden kalır (heykelin kolu başka uzunlukta); omuzdan kola yumuşak geçiş
xk=np.abs(v0[:NB,0]); omz=np.array([.157,-.021,1.275]); dir_=np.array([.118,-.005,-.27]); lu=np.linalg.norm(dir_); dir_/=lu; q_=v0[:NB].copy(); q_[:,0]=xk; tu=((q_-omz)@dir_)/.236
kolt=np.clip((tu-.12)/.55,0,1); kolt=kolt*kolt*(3-2*kolt)*np.clip(Z['ust'][:NB]+Z['onk'][:NB]+el,0,1); kolt=np.maximum(kolt,np.maximum(el,Z['onk'][:NB].clip(0,1)))
E=np.concatenate([np.where(kolt>.97)[0][::60],np.where(ay>.95)[0][::60]]); 
# gövde kesitlerinden kaba eşleme: her yükseklikte önü, arkası, yanı
def kesit(v,z,x0,x1):
    s=v[(np.abs(v[:,2]-z)<.012)&(v[:,0]>x0)&(v[:,0]<x1)]; return None if len(s)<4 else (s[:,0].min(),s[:,0].max(),s[:,1].min(),s[:,1].max())
Lg,Rg=[],[]
for z in np.arange(.14,.72,.05):
    a,b=kesit(hv,z,.0,.24),kesit(v0[:NB],z,.0,.24); ca,cb=[np.array([(c[0]+c[1])/2,(c[2]+c[3])/2,z]) for c in(a,b)]
    for g in(1,-1): Lg.append(cb*[g,1,1]); Rg.append(ca*[g,1,1])
for x in():
    f=lambda v:(lambda s:(s.min(0)+s.max(0))/2)(v[(np.abs(v[:,0]-x)<.01)&(v[:,2]<1.36)&(v[:,2]>1.02-(x-.2)*2.6)]); a,b=f(hv),f(v0[:NB])
    for g in(1,-1): Lg.append(b*[g,1,1]); Rg.append(a*[g,1,1])
LL=np.vstack([L,Lg,v0[E]]); RR=np.vstack([R,Rg,v0[E]])
def rbf(L,D,x,lam):
    K=np.linalg.norm(L[:,None]-L[None],axis=2); P=np.c_[np.ones(len(L)),L]; A=np.block([[K+lam*np.eye(len(L)),P],[P.T,np.zeros((4,4))]]); c=np.linalg.solve(A,np.vstack([D,np.zeros((4,3))])); return np.concatenate([np.linalg.norm(q[:,None]-L[None],axis=2)@c[:len(L)]+np.c_[np.ones(len(q)),q]@c[len(L):] for q in np.array_split(x,20)])
lam=np.zeros(len(LL)); lam[len(L):]=.02
K=rbf(LL,RR-LL,v0,np.diag(lam).diagonal()*1.); v=v0+K; print('rbf en çok',np.abs(K).max())
# yakın nokta + düzgün yayılım
e=np.unique(np.sort(np.concatenate([F[:,[0,1]],F[:,[1,2]],F[:,[2,3]],F[:,[3,0]]]),1),axis=0)
W=sp.coo_matrix((np.ones(len(e)),(e[:,0],e[:,1])),shape=(NB,NB)); W=W+W.T; Lp=sp.diags(np.asarray(W.sum(1)).ravel())-W
tut=np.maximum(kolt,ay)
# kulak: yalnız kaba yerleşim (kıvrımları kendi örgüsünden)
# kulak kendi örgüsünden gelir: dört noktayla yerine konur, kökü çevreye karışır
kul=((np.abs(v0[:NB,0])>.0690)&(v0[:NB,2]>1.455)&(v0[:NB,2]<1.513)&(v0[:NB,1]>-.058)&(v0[:NB,1]<-.020)); kl=np.where(kul)[0]
# yalnız yanaktan taşan kısım: kulak kepçesi
hedK=np.zeros((NB,3)); ny=len(YAN)*2
for g in(1,-1):
    a=np.array([L[t] for t in range(len(L)) if abs(L[t][0])>.06 and L[t][0]*g>0 and L[t][1]>-.07 and L[t][2]>1.45][-4:]); r=np.array([R[t] for t in range(len(L)) if abs(L[t][0])>.06 and L[t][0]*g>0 and L[t][1]>-.07 and L[t][2]>1.45][-4:])
    ca,cr=a.mean(0),r.mean(0); sc=np.sqrt(((r-cr)[:,1:]**2).sum()/((a-ca)[:,1:]**2).sum()); print('kulak ölçek',sc,cr-ca); m=kl[v0[kl,0]*g>0]; hedK[m]=(v0[m]-ca)*min(sc,1.08)+cr
kd_=((np.abs(v0[:NB,0])>.066)&(v0[:NB,2]>1.45)&(v0[:NB,2]<1.518)&(v0[:NB,1]>-.064)&(v0[:NB,1]<-.012)); print('kulak',kul.sum(),kd_.sum())
ic=isn=None
lmI=cKDTree(v0[:NB]).query(L)[1]
for it,la in enumerate([60,40,25,15,10,6,4,2.5,1.5,1.,.7,.5,.35,.25,.18,.12]):
    n=nor(v[:NB],F); d,i=T.query(v[:NB],k=6); sc=(hn[i]*n[:,None]).sum(2); sc=np.where(sc>.2,d/np.maximum(sc,.2),9); j=np.argmin(sc,1); r=np.arange(NB); i=i[r,j]; ok=sc[r,j]<9
    p=hv[i]; q=v[:NB]-((v[:NB]-p)*hn[i]).sum(1)[:,None]*hn[i]; q=np.where((np.linalg.norm(q-p,axis=1)<.004)[:,None],q,p); D=q-v[:NB]; dm=np.linalg.norm(D,axis=1); esik=max(.05*.75**it,.006); w=(ok&(dm<esik)).astype(float)*(1-tut)
    w[kd_]=0; D[kul]=(hedK-v[:NB])[kul]; w[kul]=.6
    A=sp.diags(w)+la*Lp+sp.diags(tut*1.+1e-6); B=D*w[:,None]; X=sl.splu(A.tocsc()).solve(B); v[:NB]+=X
    if it%3==0 or it==15: print(it,la,'ort mm',(dm[w>.5].mean()*1000).round(3),'kullanılan',int((w>.5).sum()))
# yardımcı noktalar: yakındaki gövde noktalarının farkıyla
dd=v[:NB]-(v0+K)[:NB]; kt=cKDTree((v0+K)[:NB]); d,i=kt.query((v0+K)[NB:],k=12); w=1/(d+.004)**2; w/=w.sum(1)[:,None]; v[NB:]=(v0+K)[NB:]+(dd[i]*w[...,None]).sum(1)
np.savez('yb/oturan.npz',kulak=kd_,kepce=kul,v=v,v0=v0,kas=Z['kas']-Z['avg'],F=F,gL=H['gL']*S+[0,DY,0],gR=H['gR']*S+[0,DY,0])
