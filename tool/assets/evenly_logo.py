"""Evenly işareti: adaçayı yeşili "e" (denge çubuğu) ve amber nefes noktası.

İkon, adaptive ön plan, splash ve uygulama içi işaret PNGlerini assets/icons/ içine üretir.
Çalıştırma (proje kökünden): python -X utf8 tool/assets/evenly_logo.py <önizleme klasörü>
"""
import sys, math
from PIL import Image, ImageDraw
BG=(23,21,19,255); SAGE=(143,193,161,255); AMBER=(217,166,108,255)
def mark(size, scale, bg=None, radius_frac=0.0):
    SS=4; N=size*SS
    im=Image.new('RGBA',(N,N),(0,0,0,0))
    if bg:
        if radius_frac: ImageDraw.Draw(im).rounded_rectangle([0,0,N-1,N-1],radius=int(N*radius_frac),fill=bg)
        else: im=Image.new('RGBA',(N,N),bg)
    d=ImageDraw.Draw(im)
    c=N/2; R=N*scale/2; w=R*0.26; rr=R-w/2
    start=48
    d.arc([c-rr-w/2, c-rr-w/2, c+rr+w/2, c+rr+w/2], start=start, end=360, fill=SAGE, width=int(w))
    a=math.radians(start); x,y=c+rr*math.cos(a), c+rr*math.sin(a)
    d.ellipse([x-w/2,y-w/2,x+w/2,y+w/2],fill=SAGE)
    a=math.radians(start*0.42); x,y=c+rr*math.cos(a), c+rr*math.sin(a); r2=w*0.42
    d.ellipse([x-r2,y-r2,x+r2,y+r2],fill=AMBER)
    d.rectangle([c-rr, c-w/2, c+rr+w/2, c+w/2], fill=SAGE)
    return im.resize((size,size),Image.LANCZOS)
if __name__=='__main__':
    out='assets/icons/'
    mark(1024,0.56,BG).save(out+'evenly_icon.png')
    mark(1024,0.44).save(out+'evenly_icon_fg.png')
    mark(1152,0.40).save(out+'evenly_splash.png')
    mark(512,0.9).save('assets/evenly/brand/mark.png')
    prev=Image.new('RGBA',(900,320),BG)
    m=mark(280,0.56,BG,0.22); prev.paste(m,(20,20),m)
    m=mark(280,0.9); prev.paste(m,(330,20),m)
    ci=Image.new('L',(280,280),0); ImageDraw.Draw(ci).ellipse([0,0,279,279],fill=255)
    prev.paste(mark(280,0.56,(36,32,28,255)),(620,20),ci)
    prev.save(sys.argv[1]+'/logo_prev.png')
