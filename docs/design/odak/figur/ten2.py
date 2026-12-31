# ten2.py: ten dokusu tek renge yaklaştırılır (kızarık diz ve koltuk altı gider), yüzde yalnız çok geniş renk farkı düzeltilir -> cilt_k.png
import numpy as np,sys
from PIL import Image,ImageFilter,ImageDraw
P=dict(a.split('=') for a in sys.argv[1:]); p=lambda k,d: float(P.get(k,d))
lin=lambda c: np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4); srg=lambda c: np.where(c<=.0031308,c*12.92,1.055*np.clip(c,0,None)**(1/2.4)-.055)
T=lin(np.asarray(Image.open('paket/veri/skins/'+P.get('cilt','young_caucasian_female2/young_lightskinned_female_diffuse2.png')).convert('RGB')).astype(np.float64)/255)
u=np.load('yb/uv.npz'); mk=Image.new('L',(2048,2048)); d=ImageDraw.Draw(mk)
for q in u['uv']: d.polygon([(x*2048,(1-y)*2048) for x,y in q],fill=255)
M=np.asarray(mk).astype(np.float64)/255
from scipy.ndimage import gaussian_filter
def bl(a,r): return gaussian_filter(a.astype(np.float32),r).astype(np.float64)
def mb(r,W): 
    w=bl(W,r)+1e-6; return np.stack([bl(T[...,k]*W,r)/w for k in range(3)],-1)
hed=lin(np.array([p('r',205),p('g',163),p('b',138)])/255)
yy,xx=np.mgrid[0:2048,0:2048]; yuz=np.clip(1.35-(((xx-1745)/165)**2+((yy-1060)/215)**2)**1.5,0,1); yuz=yuz*yuz*(3-2*yuz); lum=T@np.array([.3,.59,.11])
A=mb(p('gr',11),M); G=T*(hed/A)**p('esit',1.)
# yüz: göz, dudak ve kaş altı dokunulmaz; saçlı deri dışarıda tutularak ortalama
cx,cy=1690,1060; W=M*np.exp(-(((xx-cx)/210)**4+((yy-cy)/330)**4)); W=W*(lum>.25)+M*.004; B=mb(p('yr',90),W); tint=(hed/B); Y=T*np.clip(tint,.4,2.2)**p('yesit',.9)
# dudak ve yanak rengi
import colorsys
dx,dy=(xx-p('dx',1860))/p('dgx',52),(yy-1060)/p('dgy',78); dud=np.clip(1.4-(dx**4+dy**4),0,1); kz=np.clip((Y[...,0]/np.maximum(Y[...,1],1e-4)-1.75)/.5,0,1)*dud; kz=bl(kz,2.5)[...,None]; Y=Y*(1-kz)+(Y@np.array([.3,.59,.11]))[...,None]*np.array([1.80,.62,.56])*p('dudak',.92)*kz
for s_ in(1,-1):
    e=np.exp(-(((xx-1795)/60)**2+((yy-1060-s_*150)/62)**2))[...,None]; Y=Y*(1-p('allik',.5)*e*np.array([-.03,.13,.10]))
ys=bl(yuz,6)[...,None]
o=G*(1-ys)+Y*ys; Image.fromarray((np.clip(srg(np.clip(o,0,1)),0,1)*255).round().astype(np.uint8)).save('cilt_k.png')
