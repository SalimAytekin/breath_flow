# ten_k.py: kadın için kas kabartması: kıl ve damar izi silinir, kas hattı kalır; göğüs ortası ve boyun yumuşar (nrm_k.png)
from PIL import Image,ImageFilter
import numpy as np
n=Image.open('nrm2.png').convert('RGB'); bl=lambda r: np.stack([np.asarray(c.filter(ImageFilter.GaussianBlur(r))).astype(np.float32) for c in n.split()],-1)
n=n.filter(ImageFilter.MedianFilter(13)); a,b=bl(2.2),bl(26); m=np.zeros((2048,2048),np.uint8); m[365:660,470:1090]=255
m=np.asarray(Image.fromarray(m).filter(ImageFilter.GaussianBlur(26))).astype(np.float32)[...,None]/255*.8
o=a*(1-m)+b*m; v=o/127.5-1; v[...,:2]*=1.12; v/=np.linalg.norm(v,axis=2,keepdims=True); Image.fromarray(((v+1)*127.5).round().clip(0,255).astype(np.uint8)).save('nrm_k.png')
