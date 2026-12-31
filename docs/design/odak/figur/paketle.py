# paketle.py <kare öneki> <net önek> <harita öneki> <çıktı> [yüz gölgesi .38]: uygulamanın okuduğu tek dosya (figure_pack.dart). Haritada kıyafetin üstü +16'dır; erkekte bu yalnız kalçadır (şort).
import sys,io,json,struct,zlib,numpy as np
from concurrent.futures import ProcessPoolExecutor
from PIL import Image
from birlestir import kes
kare,net,har,cikti=sys.argv[1:5]; YUZ=float(sys.argv[5]) if len(sys.argv)>5 else .38; MW,MH=286,606
# FocusRegion sırası: göğüs, omuz, kol, karın, sırt, bacak, kalça -> (harita dosyası, kanal)
SIRA=[(1,0),(1,1),(1,2),(2,0),(2,2),(2,1),(3,0)]
def resim(yol,kalite=80):
    a=np.asarray(Image.open(yol).convert('RGBA')).astype(np.float32)/255; H=a.shape[0]; z=1.89-(np.arange(H)/H*1.94)[:,None,None]
    t=np.clip((z-1.50)/.20,0,1); yuz=1-YUZ*t*t*(3-2*t); a=np.concatenate([np.clip(a[...,:3]*1.06,0,1)*yuz,a[...,3:]],-1).astype(np.float32)
    b=io.BytesIO(); Image.fromarray((kes(a,H)*255).astype(np.uint8)).save(b,'WEBP',quality=kalite,method=6); return b.getvalue()
def harita(ac):
    h=[np.asarray(Image.open(f'{har}{ac:03d}_h{j}.png').convert('RGBA')).astype(np.float32)/255 for j in(1,2,3)]; H=h[0].shape[0]; h=[kes(x,H) for x in h]
    kucuk=lambda x: np.asarray(Image.fromarray((x*255).astype(np.uint8)).resize((MW,MH),Image.BOX)).astype(np.float32)/255
    k=np.stack([kucuk(h[j-1][...,i]) for j,i in SIRA]); govde=kucuk(h[0][...,3]); ids=np.where(k.max(0)>.4,k.argmax(0)+1,np.where(govde>.5,8,0)).astype(np.uint8)
    kumas=(kucuk(h[2][...,1])>.5)|(ids==7); ids[(ids>0)&kumas]|=16; return zlib.compress(ids.tobytes(),9)
if __name__=='__main__':
    A=range(0,360,5); S=range(0,360,30)
    with ProcessPoolExecutor(4) as ex:
        f=list(ex.map(resim,[f'{kare}{a:03d}.png' for a in A])); s=list(ex.map(resim,[f'{net}{a:03d}.png' for a in S])); m=list(ex.map(harita,A))
    bas=json.dumps({'step':5,'mapWidth':MW,'mapHeight':MH,'frames':[len(x) for x in f],'sharp':[len(x) for x in s],'maps':[len(x) for x in m]},separators=(',',':')).encode()
    open(cikti,'wb').write(struct.pack('<I',len(bas))+bas+b''.join(f)+b''.join(s)+b''.join(m)); print('kare',sum(map(len,f))//1024,'net',sum(map(len,s))//1024,'harita',sum(map(len,m))//1024,'KB')
