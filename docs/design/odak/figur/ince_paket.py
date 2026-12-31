# ince_paket.py <eski.fig> <kaba harita öneki> <ince harita öneki> <yeni.fig>: kareler aynen kalır, yalnız haritalar ince bölgelilerle değişir.
import sys,json,struct,zlib
from concurrent.futures import ProcessPoolExecutor
from ince_ids import harita_ids
eski,har,ince,yeni=sys.argv[1:5]
def bir(a): return zlib.compress(harita_ids(har,ince,a).tobytes(),9)
if __name__=='__main__':
    d=open(eski,'rb').read(); n=struct.unpack('<I',d[:4])[0]; b=json.loads(d[4:4+n]); at=4+n; k=sum(b['frames'])+sum(b['sharp']); kare=d[at:at+k]
    with ProcessPoolExecutor(2) as ex: m=list(ex.map(bir,range(0,360,5)))
    print('harita',sum(b['maps'])//1024,'->',sum(map(len,m))//1024,'KB'); b['maps']=[len(x) for x in m]; h=json.dumps(b,separators=(',',':')).encode(); open(yeni,'wb').write(struct.pack('<I',len(h))+h+kare+b''.join(m))
