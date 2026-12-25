"""Arka plan: sisli vadi, alçak sabah güneşi; fotoğraftaki gibi odak dışı."""
import numpy as np
from PIL import Image, ImageFilter
from scipy.ndimage import gaussian_filter, gaussian_filter1d
W,H=1236,1320; r=np.random.default_rng(3)
def noise1(n,oct,seed):
    q=np.random.default_rng(seed); x=np.linspace(0,1,n); y=np.zeros(n)
    for o in range(oct):
        f=2**(o+1); k=q.normal(size=f+3); y+=np.interp(x*f,np.arange(f+3),k)/2**o
    return gaussian_filter1d(y,6)
def noise2(seed,s): return gaussian_filter(np.random.default_rng(seed).normal(size=(H,W)),s)
def smooth(a,b,x): t=np.clip((x-a)/(b-a),0,1); return t*t*(3-2*t)
yy=np.linspace(0,1,H)[:,None]; xx=np.linspace(0,1,W)[None]
top,mid,hor=np.array([15,29,23]),np.array([40,74,58]),np.array([158,182,148])
img=top+(mid-top)*smooth(0,0.45,yy)[...,None]; img=img+(hor-img)*(smooth(0.30,0.72,yy)*0.60)[...,None]; img=np.broadcast_to(img,(H,W,3)).copy()
sun=np.exp(-(((xx-0.66)/0.42)**2+((yy-0.58)/0.25)**2)); img+=sun[...,None]*np.array([88,74,34])*0.60
core=np.exp(-(((xx-0.66)/0.12)**2+((yy-0.585)/0.075)**2)); img+=core[...,None]*np.array([80,66,38])*0.6
cl=noise2(9,(10,90)); cl=cl/abs(cl).max(); img+=(np.clip(cl,0,1)*smooth(0.1,0.5,yy))[...,None]*np.array([34,36,26])*0.9
layers=[(0.590,0.060,(120,150,126),0,11,9),(0.640,0.055,(84,120,98),1,12,7),(0.700,0.050,(50,84,66),2,13,6),(0.765,0.045,(28,54,42),3,17,6)]
for y0,amp,c,k,seed,bl in layers:
    ridge=y0+noise1(W,3,seed)*amp*0.45; line=ridge.copy()
    if k>=1:
        q=np.random.default_rng(seed+50); peak=np.zeros(W); X=np.arange(W)
        for _ in range(int(900/(k+0.5))):
            cx=q.integers(-20,W+20); h=abs(q.normal(0.011,0.006))*(0.6+0.5*k); w=max(2.5,h*H*0.24); peak=np.maximum(peak,np.clip(1-np.abs(X-cx)/w,0,1)**0.9*h)
        line=line-peak
    m=gaussian_filter((yy>line[None]).astype(float),bl*0.55); depth=np.clip((yy-ridge[None])/0.17,0,1)**0.8
    fg=noise2(seed+90,(14,120)); fg=fg/abs(fg).max()
    fog=np.array([140,170,142])*(1-0.17*k); d=np.clip(depth*0.72+fg*0.22*smooth(0,0.4,depth),0,0.9)[...,None]
    col=np.array(c)[None,None]*(1-d)+fog*d+sun[...,None]*np.array([50,40,16])*(1-0.18*k)
    img=img*(1-m[...,None])+col*m[...,None]
img=gaussian_filter(img,(2.5,2.5,0)); img+=r.normal(scale=1.3,size=(H,W,1))
Image.fromarray(np.clip(img,0,255).astype('uint8')).save('back.png')
