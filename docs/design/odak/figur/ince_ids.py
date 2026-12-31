# Ortak: ince bölge numaraları. Sıra figure_pack.dart'taki FigurePart ile aynıdır.
import numpy as np
from PIL import Image
from birlestir import kes
MW,MH=286,606
KABA=[(1,0),(1,1),(1,2),(2,0),(2,2),(2,1),(3,0)]  # göğüs omuz kol karın sırt bacak kalça
G,OM,PZ,TR,KR,SR,ON,AR,BL,KL,OK,KV,BOS=range(1,14)
def harita_ids(har,ince,ac):
    ac_=lambda p,j: np.asarray(Image.open(f'{p}{ac:03d}_h{j}.png').convert('RGBA')).astype(np.float32)/255
    h=[ac_(har,1),ac_(har,2),ac_(har,3),ac_(ince,4),ac_(ince,5)]; H=h[0].shape[0]; h=[kes(x,H) for x in h]
    ku=lambda x: np.asarray(Image.fromarray((x*255).astype(np.uint8)).resize((MW,MH),Image.BOX)).astype(np.float32)/255
    k=np.stack([ku(h[j-1][...,i]) for j,i in KABA]); g=ku(h[0][...,3]); i4=[ku(h[3][...,c])>.5 for c in range(3)]; i5=[ku(h[4][...,c])>.5 for c in range(2)]
    ids=np.where(k.max(0)>.4,k.argmax(0)+1,0); o=np.where(g>.5,BOS,0)
    o=np.where(ids==1,G,o); o=np.where(ids==2,OM,o); o=np.where(ids==4,KR,o); o=np.where(ids==5,SR,o); o=np.where(ids==7,KL,o)
    o=np.where(ids==3,np.where(i4[2],OK,np.where(i4[0],TR,PZ)),o); o=np.where(ids==6,np.where(i5[0],np.where(i5[1],BL,KV),np.where(i4[1],AR,ON)),o).astype(np.uint8)
    o=np.where((o==BOS)&(ku(h[4][...,2])>.5),ON|16,o).astype(np.uint8); kumas=(ku(h[2][...,1])>.5)|(ids==7); o[(o>0)&kumas]|=16; return o
