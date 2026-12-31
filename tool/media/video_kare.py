"""Flow için başlangıç ve bitiş kareleri: iki kare aynı temiz stüdyoda durur, 1280x720.

  python tool/media/video_kare.py squat push_up ...   -> tool/media/cikti/video/flow_yukle/<hareket>_1.png, _2.png
"""
import sys,re,numpy as np
from pathlib import Path
from PIL import Image,ImageFilter
sys.path.insert(0,str(Path(__file__).parent)); sys.dont_write_bytecode=True
import uret
W,H=1280,720
def load(n,t):
    k,x,y=t[0]/1000,t[1]/1000,t[2]/1000; w,h=round(960*k),round(720*k); left,top=160+round(x*(960-w)),round(y*(720-h))
    im=Image.open(f'assets/evenly/exercises/{n}.webp').convert('RGB').resize((w,h),Image.LANCZOS)
    m=Image.open(f'assets/evenly/exercise_masks/{n}.webp').convert('L'); m=m.crop((0,0,m.width,m.height//2)).resize((w,h),Image.LANCZOS)
    return np.asarray(im,np.float32),np.asarray(m,np.float32)/255,left,top
def model(im,m):
    """Boş stüdyo: satır ortancası + yumuşak yatay ışık düşüşü."""
    far=np.asarray(Image.fromarray((m*255).astype('uint8')).filter(ImageFilter.MaxFilter(25)))<8
    h,w=m.shape; X=np.linspace(-1,1,w); row=np.zeros((h,3)); 
    for y in range(h):
        s=im[y][far[y]]; row[y]=np.percentile(s,72,axis=0) if len(s)>60 else np.nan
    for c in range(3):
        ok=~np.isnan(row[:,c]); row[:,c]=np.interp(np.arange(h),np.where(ok)[0],row[ok,c])
    k=np.ones(25)/25; row=np.stack([np.convolve(np.pad(row[:,c],12,'edge'),k,'valid') for c in range(3)],1)
    return row
def frames(i,order,t):
    A=[load(f'{i}{["","_b"][n]}',t[n]) for n in order]; R=[model(a[0],a[1]) for a in A]
    # ortak zemin: ilk karenin satır tonları, tüm genişliğe
    im,m,left,top=A[0]; r=R[0]; full=np.stack([np.interp(np.arange(H),np.arange(len(r))+top,r[:,c]) for c in range(3)],1)
    base=np.repeat(full[:,None],W,1); X=np.linspace(-1,1,W)[None,:,None]; base=base*(1-0.05*X**2)
    out=[]
    for (im,m,left,top),r in zip(A,R):
        h,w=m.shape; own=np.repeat(r[:,None],w,1)
        ratio=np.clip(im/np.maximum(own,1),0.3,1.0)            # yalnız gölge taşınır
        ratio=np.asarray(Image.fromarray((ratio.mean(2)*255).astype('uint8')).filter(ImageFilter.GaussianBlur(2)),np.float32)/255
        ratio=np.where(ratio>0.955,1,ratio/0.955)
        edge=np.minimum.reduce([np.arange(w)[None,:].repeat(h,0),(w-1-np.arange(w))[None,:].repeat(h,0)])/60; ratio=1-(1-ratio)*np.clip(edge,0,1)*np.clip(((np.arange(h)+top)/H-.62)/.1,0,1)[:,None]
        c=base.copy(); a=m[...,None]; box=c[top:top+h,left:left+w]; c[top:top+h,left:left+w]=im*a+box*ratio[...,None]*(1-a)
        c+=np.random.default_rng(1).normal(0,1.2,(H,W,1)); out.append(Image.fromarray(np.clip(c,0,255).astype('uint8')))
    return out
if __name__=='__main__':
    flip,scale=uret.second_first(),uret.scales(); D=Path('tool/media/cikti/video/flow_yukle'); D.mkdir(parents=True,exist_ok=True)
    for i in sys.argv[1:]:
        t=[*scale.get(i,[]),*[(1000,0,0)]*4]
        for c,f in enumerate(frames(i,(1,0) if i in flip else (0,1),t)): f.save(D/f'{i}_{c+1}.png')
