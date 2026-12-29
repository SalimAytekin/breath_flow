# birlestir.py <kaynak öneki> <hedef klasör> <açı> [durum...]; durum: _ g go gos k
import sys,os,numpy as np
from PIL import Image,ImageFilter
K=.93; AD={'g':(1,0),'o':(1,1),'c':(1,2),'n':(2,0),'b':(2,1),'s':(2,2),'k':(3,0)}
def bl(q,z): return np.asarray(Image.fromarray((np.clip(q,0,1)*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(z))).astype(np.float32)/255
def kes(a,H):
    ppm=H/1.94; W=a.shape[1]; w=860/K/1000*ppm; h=1820/K/1000*ppm; x0=int(round(W/2-w/2)); y0=int(round((1.89-1.715/K)*ppm)); w,h=int(round(w)),int(round(h))
    o=np.zeros((h,w,4),np.float32); ye=min(H,y0+h); o[:ye-y0]=a[y0:ye,x0:x0+w]; return o
def yap(on,hed,ac,durum,maske=None):
    a=np.asarray(Image.open(f'{on}{ac:03d}.png').convert('RGBA')).astype(np.float32)/255; H,W=a.shape[:2]; c,al=a[...,:3],a[...,3:]; z=1.89-(np.arange(H)/H*1.94)[:,None,None]
    ss=lambda x,p,q:(lambda t:t*t*(3-2*t))(np.clip((x-p)/(q-p),0,1)); yuz=1-.38*ss(z,1.50,1.70); c=np.clip(c*1.06,0,1)
    hs={}
    for d in durum:
        if d=='_': o=c*yuz
        else:
            m=np.zeros((H,W),np.float32)
            for k in d:
                j,i=AD[k]
                if j not in hs: hs[j]=np.asarray(Image.open(f'{maske or on}{ac:03d}_h{j}.png').convert('RGB').resize((W,H),Image.BICUBIC)).astype(np.float32)/255
                m=np.maximum(m,hs[j][...,i])
            f=H/1200; M=bl(m,1.6*f)[...,None]; kn=np.clip(bl(m,7*f)*1.3,0,1)[...,None]*(1-M); L=(c@np.array((.3,.59,.11),np.float32))[...,None]
            dim=(c*.60+L*.40*np.array((.80,1.,.92)))*.45*yuz; lit=np.clip(c**.94*1.12,0,1)
            if 'k' in d: lit=np.where(L<.30,np.clip(c*1.9+np.array((.02,.07,.05)),0,1),lit)
            o=dim*(1-M)+lit*M+np.array((.20,.78,.50))*kn*.38
        r=kes(np.concatenate([np.clip(o,0,1),al],-1).astype(np.float32),H); Image.fromarray((r*255).astype(np.uint8)).save(f'{hed}/{ac:03d}_{d if d!="_" else ""}.png',compress_level=1)
if __name__=='__main__':
    from concurrent.futures import ProcessPoolExecutor
    on,hed=sys.argv[1:3]; os.makedirs(hed,exist_ok=True)
