# goz.py: kahverengi iris (brown_eye.png, CC0) aydınlatılır, göz akının sarısı alınır -> goz_k.png
import numpy as np
from PIL import Image
from scipy.ndimage import gaussian_filter as g
s=Image.open('paket/veri/eyes/materials/brown_eye.png'); a=np.asarray(s.convert('RGB')).astype(float)/255
L=a@np.array([.4,.5,.1]); r=(a[...,0]-a[...,1])/(a[...,0]+.02); m=np.clip((r-.28)/.2,0,1)*(L<.45); m=np.clip(g((g(m,3)>.4).astype(float),2),0,1)[...,None]
ir=(L[...,None]*1.9)**1.05*np.array([1.05,.66,.40]); sc=L[...,None]*np.array([1.03,.99,.96]); o=Image.fromarray((((a*.35+sc*.65)*(1-m)+ir*m).clip(0,1)*255).astype(np.uint8))
if s.mode=='RGBA': o.putalpha(s.getchannel('A'))
o.save('goz_k.png')
