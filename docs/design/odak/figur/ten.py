# ten.py: kas kabartmasında boyun damarlarını yumuşatır (nrm2.png), yüzün rengini gövdeye uydurur (yuz.png)
from PIL import Image,ImageFilter
import numpy as np
V='paket/veri/skins/'
n=np.asarray(Image.open(V+'mindfront_aksel_skin/Aksel_Skin_NRM.png').convert('RGB')).astype(np.float32)
k=np.zeros((2048,2048),np.uint8); k[60:235,690:880]=255; k=np.asarray(Image.fromarray(k).filter(ImageFilter.GaussianBlur(22))).astype(np.float32)[...,None]/255*.85
bl=np.stack([np.asarray(Image.fromarray(n[...,i].astype(np.uint8)).filter(ImageFilter.GaussianBlur(16))) for i in range(3)],-1).astype(np.float32)
Image.fromarray(np.clip(n*(1-k)+bl*k,0,255).astype(np.uint8)).save('nrm2.png')
y=np.asarray(Image.open(V+'young_caucasian_male/young_lightskinned_male_diffuse.png').convert('RGB').resize((2048,2048))).astype(np.float32)
m=np.median(y[450:1700,1400:1800].reshape(-1,3),0); g=np.array([203,160,134.])/m*np.array([1.,.985,.97])*np.array([.94,.875,.83])
Image.fromarray(np.clip(y*g,0,255).astype(np.uint8)).save('yuz.png')
