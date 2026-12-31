# ciz2.py <önek> <açılar virgüllü> <yükseklik> <örnek> [k=v]
import bpy,sys,math,os
sys.path.insert(0,os.getcwd())
from kiyafet import f_ust,f_sort,UST_ALT,SORT_UST
import numpy as np
from mathutils import Matrix,Vector
on,ac,HP,SM=sys.argv[1],[float(x) for x in sys.argv[2].split(',')],int(sys.argv[3]),int(sys.argv[4]); P=dict(a.split('=') for a in sys.argv[5:]); p=lambda k,d: float(P.get(k,d))
bpy.ops.wm.open_mainfile(filepath=os.path.abspath(P.get('blend','kadin3.blend')))
O=bpy.data.objects; b,sh,ey,us=O['govde'],O['sort'],O['goz'],O['ust']; S=bpy.context.scene; me=b.data; CILT=P.get('cilt','cilt_k.png'); SC=np.load(P['sac']) if 'sac' in P else None
Z=np.load(P.get('npz','kadin2.npz')); poz,rest=Z['poz'],Z['rest']; nv=len(me.vertices)
sb=b.modifiers.new('alt','SUBSURF'); sb.levels=sb.render_levels=2
for q in me.polygons: q.use_smooth=True
def img(f,cs='sRGB'):
    i=bpy.data.images.load(os.path.abspath(f),check_existing=True); i.colorspace_settings.name=cs; return i
def grup(ads,es=.0):
    ix={b.vertex_groups[a].index for a in ads if a in b.vertex_groups}; w=np.zeros(nv)
    for v in me.vertices:
        for g in v.groups:
            if g.group in ix: w[v.index]+=g.weight
    return w
def nitelik(ad,a,ob=None):
    t=(ob or b).data.color_attributes.new(ad,'FLOAT_COLOR','POINT'); a=np.asarray(a,dtype=np.float32); a=a[:,None].repeat(3,1) if a.ndim==1 else a; t.data.foreach_set('color',np.concatenate([a,np.ones((len(a),1),np.float32)],1).ravel())
ss=lambda x,a,c:(lambda t:t*t*(3-2*t))(np.clip((x-a)/(c-a),0,1))
# şort altı gizle
kolw=grup([f'{x}.{s}' for x in('upperarm01','upperarm02','lowerarm01','lowerarm02','wrist') for s in 'LR']+[g.name for g in b.vertex_groups if g.name.startswith(('finger','metacarpal'))])
giz=((f_ust(poz)>.006)|(f_sort(poz)>.006))&(kolw<.3)&(poz[:,2]<1.36)
kom=np.zeros(nv,bool)
for q in me.polygons:
    v=list(q.vertices)
    if not giz[v].all(): kom[v]=True
giz&=~kom
vg=b.vertex_groups.new(name='gizli'); vg.add([int(i) for i in np.where(giz)[0]],1,'REPLACE'); mk=b.modifiers.new('gizle','MASK'); mk.vertex_group='gizli'; mk.invert_vertex_group=True; b.modifiers.move(len(b.modifiers)-1,1)
# ten eşitleme: her noktada bulanık renk -> hedef
from PIL import Image,ImageFilter
T0=Image.open(CILT).convert('RGB'); 
uv=np.zeros(len(me.loops)*2,np.float32); me.uv_layers['UVMap'].data.foreach_get('uv',uv); uv=uv.reshape(-1,2); lv=np.zeros(len(me.loops),np.int32); me.loops.foreach_get('vertex_index',lv)
lin=lambda c: np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
TL=lin(np.asarray(T0.filter(ImageFilter.GaussianBlur(3))).astype(np.float32)/255); H0,W0=TL.shape[:2]
col=TL[np.clip(((1-uv[:,1])*H0).astype(int),0,H0-1),np.clip((uv[:,0]*W0).astype(int),0,W0-1)]
vc=np.zeros((nv,3)); vn=np.zeros(nv); np.add.at(vc,lv,col); np.add.at(vn,lv,1); vc/=np.maximum(vn,1)[:,None]
ed=np.zeros(len(me.edges)*2,np.int32); me.edges.foreach_get('vertices',ed); ed=ed.reshape(-1,2)
def yay(a,n):
    a=a.copy()
    dg=np.bincount(ed.ravel(),minlength=nv).astype(float); dg[dg==0]=1
    for _ in range(n):
        t=np.zeros_like(a); np.add.at(t,ed[:,0],a[ed[:,1]]); np.add.at(t,ed[:,1],a[ed[:,0]]); a=.4*a+.6*t/(dg[:,None] if a.ndim==2 else dg)
    return a
vb=yay(vc,14); hed=lin(np.array([P.get('hr','203'),P.get('hg','160'),P.get('hb','134')],dtype=float)/255); kz=np.clip(hed/np.maximum(vb,.02),.55,1.9); kz=1+(kz-1)*p('esit',.5)
# diz, dirsek, el parmak ucu hafif kızarık kalsın
elw=grup([f'wrist.{x}' for x in 'LR']+[g.name for g in b.vertex_groups if g.name.startswith(('finger','metacarpal'))]).clip(0,1); em=np.abs(poz[elw>.6][:,0]).mean(); icy=yay(elw*(1-ss(np.abs(poz[:,0]),em-.012,em+.010)),3); kz=kz*(1-icy[:,None]*np.array([p('ar',.10),p('ag',.03),-.05]))
nitelik('kazanc',yay(kz,4))
kaf=ss(poz[:,2],1.335,1.40)*(kolw<.3); nitelik('kafa',kaf)
# saç dibi: saçlı deri koyulaşır, telin altından ten parlamaz
Cc=SC['C']; dd=poz-Cc; aa=np.abs(np.degrees(np.arctan2(dd[:,0],-dd[:,1]))); cg=np.interp(aa,SC['ca'],Cc[2]+((np.array(SC['cz'])/100-.040*0)-1.40)*float(SC['bz'])+1.40-Cc[2]); kq=np.zeros(nv,bool); kq[:13380]=np.load('yb/oturan.npz')['kepce']; nitelik('dip',(~kq)*ss(poz[:,2]-cg,.002,.012)*(poz[:,2]>1.40)*(np.abs(poz[:,0])<.0735*float(SC['bz'])+ (poz[:,2]>1.52)))
kqs=np.zeros(nv); kqs[:13380]=np.load('yb/oturan.npz')['kepce']; nitelik('isik',(.22+p('yuzsss',.05)*kaf)*(1-.9*yay(elw,3))*(1-.8*kqs))
nitelik('hat',(1+(p('uzuv',1.35)-1)*(1-ss(poz[:,2],.72,.80))*(kolw<.3))*(1-kolw.clip(0,1)*(1-p('kolhat',.85)))*(1-.55*yay(elw,2)))
def mat(n):
    m=bpy.data.materials.new(n); m.use_nodes=True; return m,m.node_tree,m.node_tree.nodes['Principled BSDF']
m,t,B=mat('ten'); N=t.nodes.new; K=t.links.new
def tex(f,cs='sRGB'): i=N('ShaderNodeTexImage'); i.image=img(f,cs); return i.outputs[0]
def att(a): x=N('ShaderNodeVertexColor'); x.layer_name=a; return x.outputs[0]
mul=N('ShaderNodeMix'); mul.data_type='RGBA'; mul.blend_type='MULTIPLY'; mul.clamp_result=False; mul.inputs[0].default_value=1; K(tex(CILT),mul.inputs[6]); K(att('kazanc'),mul.inputs[7])
kf=att('kafa'); mx=N('ShaderNodeMix'); mx.data_type='RGBA'; K(kf,mx.inputs[0]); K(mul.outputs[2],mx.inputs[6]); yz=N('ShaderNodeMix'); yz.data_type='RGBA'; yz.blend_type='MULTIPLY'; yz.clamp_result=False; yz.inputs[0].default_value=1; K(tex(CILT),yz.inputs[6]); yz.inputs[7].default_value=(p('yr',1.),p('yg',1.),p('yb',1.),1); K(yz.outputs[2],mx.inputs[7])
hs=N('ShaderNodeHueSaturation'); hs.inputs['Saturation'].default_value=p('doy',.98); hs.inputs['Value'].default_value=p('acik',.66); K(mx.outputs[2],hs.inputs['Color']); dp=N('ShaderNodeMix'); dp.data_type='RGBA'; K(att('dip'),dp.inputs[0]); K(hs.outputs[0],dp.inputs[6]); dp.inputs[7].default_value=(.030,.018,.011,1); K(dp.outputs[2],B.inputs['Base Color'])
nn=N('ShaderNodeNormalMap'); inv=N('ShaderNodeMapRange'); inv.inputs['To Min'].default_value=p('kas',.9); inv.inputs['To Max'].default_value=0.; K(kf,inv.inputs['Value']); hc=N('ShaderNodeMath'); hc.operation='MULTIPLY'; K(inv.outputs[0],hc.inputs[0]); K(att('hat'),hc.inputs[1]); K(hc.outputs[0],nn.inputs['Strength']); K(tex(P.get('nrm','nrm_k.png'),'Non-Color'),nn.inputs['Color'])
tc=N('ShaderNodeTexCoord'); nz=N('ShaderNodeTexNoise'); nz.inputs['Scale'].default_value=p('gozenek',520); nz.inputs['Detail'].default_value=3; K(tc.outputs['Object'],nz.inputs['Vector'])
bu=N('ShaderNodeBump'); bu.inputs['Strength'].default_value=p('gozenekg',.22); bu.inputs['Distance'].default_value=.0006; K(nz.outputs[0],bu.inputs['Height']); K(nn.outputs[0],bu.inputs['Normal']); K(bu.outputs[0],B.inputs['Normal'])
K(att('isik'),B.inputs['Subsurface Weight']); B.inputs['Subsurface Radius'].default_value=(1,.32,.16); B.inputs['Subsurface Scale'].default_value=.012
nz2=N('ShaderNodeTexNoise'); nz2.inputs['Scale'].default_value=9; K(tc.outputs['Object'],nz2.inputs['Vector']); mr=N('ShaderNodeMapRange'); mr.inputs['To Min'].default_value=p('puruz',.52)-.05; mr.inputs['To Max'].default_value=p('puruz',.52)+.08; K(nz2.outputs[0],mr.inputs['Value']); K(mr.outputs[0],B.inputs['Roughness'])
B.inputs['Coat Weight'].default_value=p('yag',.05); B.inputs['Coat Roughness'].default_value=.35
me.materials.clear(); me.materials.append(m)
# kumaş
m2,t2,B2=mat('kumas'); N2=t2.nodes.new; K2=t2.links.new
g=N2('ShaderNodeNewGeometry'); tc2=N2('ShaderNodeTexCoord'); wv=N2('ShaderNodeTexNoise'); wv.inputs['Scale'].default_value=900; K2(tc2.outputs['Object'],wv.inputs['Vector']); bb=N2('ShaderNodeBump'); bb.inputs['Strength'].default_value=.25; bb.inputs['Distance'].default_value=.0008; K2(wv.outputs[0],bb.inputs['Height'])
for q in(sh,us):
    cz=np.array([v.co for v in q.data.vertices]); nitelik('bel',ss(cz[:,2],SORT_UST-.033,SORT_UST-.030) if q is sh else 1-ss(cz[:,2],UST_ALT+.025,UST_ALT+.028),q)
at2=N2('ShaderNodeVertexColor'); at2.layer_name='bel'
sx=N2('ShaderNodeSeparateXYZ'); K2(tc2.outputs['Object'],sx.inputs[0]); wa=N2('ShaderNodeTexWave'); wa.bands_direction='X'; wa.inputs['Scale'].default_value=60; K2(tc2.outputs['Object'],wa.inputs['Vector'])
b3=N2('ShaderNodeBump'); b3.inputs['Distance'].default_value=.0015; K2(wa.outputs[0],b3.inputs['Height']); mm=N2('ShaderNodeMath'); mm.operation='MULTIPLY'; mm.inputs[1].default_value=.6; K2(at2.outputs[0],mm.inputs[0]); K2(mm.outputs[0],b3.inputs['Strength']); K2(bb.outputs[0],b3.inputs['Normal']); K2(b3.outputs[0],B2.inputs['Normal'])
mc=N2('ShaderNodeMix'); mc.data_type='RGBA'; K2(at2.outputs[0],mc.inputs[0]); mc.inputs[6].default_value=(.020,.030,.027,1); mc.inputs[7].default_value=(.034,.048,.043,1); K2(mc.outputs[2],B2.inputs['Base Color']); B2.inputs['Roughness'].default_value=.8; B2.inputs['Sheen Weight'].default_value=.2
[ (q.data.materials.clear(),q.data.materials.append(m2)) for q in(sh,us)]
# göz: kahverengi iris, bir tık koyu ak, ıslak yüzey
for mt in O['goz'].data.materials:
    tt=mt.node_tree; bs=tt.nodes['Principled BSDF']; l=bs.inputs['Base Color'].links[0]
    im=l.from_node
    while im.type!='TEX_IMAGE': im=[x for q in im.inputs for x in q.links][0].from_node
    im.image=img(P.get('iris','goz_k.png')); h=tt.nodes.new('ShaderNodeHueSaturation'); h.inputs['Saturation'].default_value=p('gozdoy',1.); h.inputs['Value'].default_value=p('gozacik',.62); tt.links.new(l.from_socket,h.inputs['Color']); tt.links.new(h.outputs[0],bs.inputs['Base Color']); bs.inputs['Roughness'].default_value=.08; bs.inputs['Specular IOR Level'].default_value=.6
def telmat(ad,mel,red,rough,dif=(.045,.025,.015),don=.6):
    m=bpy.data.materials.new(ad); m.use_nodes=True; tt=m.node_tree; tt.nodes.clear(); o=tt.nodes.new('ShaderNodeOutputMaterial'); h=tt.nodes.new('ShaderNodeBsdfHairPrincipled'); h.parametrization='MELANIN'; h.inputs['Melanin'].default_value=mel; h.inputs['Melanin Redness'].default_value=red; h.inputs['Roughness'].default_value=rough; h.inputs['Radial Roughness'].default_value=.45; h.inputs['Random Color'].default_value=.12; h.inputs['Random Roughness'].default_value=.2
    hi=tt.nodes.new('ShaderNodeHairInfo'); tt.links.new(hi.outputs['Random'],h.inputs['Random']); d=tt.nodes.new('ShaderNodeBsdfDiffuse'); cr=tt.nodes.new('ShaderNodeMix'); cr.data_type='RGBA'; tt.links.new(hi.outputs['Random'],cr.inputs[0]); cr.inputs[6].default_value=(*[x*(1-.35) for x in dif],1); cr.inputs[7].default_value=(*[x*1.35 for x in dif],1); tt.links.new(cr.outputs[2],d.inputs[0]); mx_=tt.nodes.new('ShaderNodeMixShader'); mx_.inputs[0].default_value=don; tt.links.new(h.outputs[0],mx_.inputs[1]); tt.links.new(d.outputs[0],mx_.inputs[2]); tt.links.new(mx_.outputs[0],o.inputs[0]); return m
O['sac'].data.materials.append(telmat('tel',p('mel',.80),p('kizil',.45),p('telpur',.27))); O['kas'].data.materials.append(telmat('kastel',p('kasmel',.62),.35,.5,(.075,.046,.030),.65))
mk_=bpy.data.materials.new('tokam'); mk_.use_nodes=True; mk_.node_tree.nodes['Principled BSDF'].inputs['Base Color'].default_value=(.012,.016,.015,1); mk_.node_tree.nodes['Principled BSDF'].inputs['Roughness'].default_value=.8; O['toka'].data.materials.append(mk_)
S.render.hair_type='STRAND'
piv=O.new('piv',None); S.collection.objects.link(piv)
for n in('govde','sort','ust','goz','sac','kas','kir','toka'):
    if n in O: O[n].parent=piv
zt=poz[:13380,2].min(); OL=p('olcek',1.06); piv.scale=(OL,)*3; piv.location=(0,0,-zt*OL+p('yuk',.014))
def area(n,loc,tgt,sz,e,colr):
    l=bpy.data.lights.new(n,'AREA'); l.shape='RECTANGLE'; l.size,l.size_y=sz; l.energy=e; l.color=colr; o=O.new(n,l); S.collection.objects.link(o); o.location=loc; o.rotation_euler=(Vector(tgt)-Vector(loc)).to_track_quat('-Z','Y').to_euler()
area('ana',(-1.5,-1.7,3.0),(0,0,1.05),(.8,1.0),p('ana',105),(1,.93,.84)); area('dolgu',(1.9,-2.4,1.3),(0,0,1.0),(1.6,2.2),p('dolgu',11),(.82,.95,.92))
kb=p('kb2',1.5); area('kenarL',(-1.6,1.5,1.7),(0,0,1.1),(kb,2.4),p('kenar',48),(.75,1,.9)); area('kenarR',(1.6,1.4,1.7),(0,0,1.1),(kb,2.4),p('kenar',48)*1.1,(.80,1,.92)); area('bacak',(-1.7,-2.0,.9),(0,0,.45),(.5,1.2),p('bacakisik',30),(1,.94,.86))
w=bpy.data.worlds.new('w'); w.use_nodes=True; bg=w.node_tree.nodes['Background']; bg.inputs[0].default_value=(.05,.08,.07,1); bg.inputs[1].default_value=.35; S.world=w
c=bpy.data.cameras.new('c'); co=O.new('c',c); S.collection.objects.link(co); S.camera=co; c.lens=105; c.sensor_fit='VERTICAL'; c.sensor_height=36
full=p('boy',1.94); co.location=(p('yatay',0),-1.94*105/36,p('merkez',.92)); c.lens=105*1.94/full; co.rotation_euler=(math.radians(90),0,0)
R=S.render; R.engine='CYCLES'; C=S.cycles; C.device='CPU'; C.samples=SM; C.use_denoising=True; C.denoiser='OPENIMAGEDENOISE'; C.use_adaptive_sampling=True; C.adaptive_threshold=.03; C.max_bounces=6; R.use_persistent_data=True
R.resolution_y=HP; R.resolution_x=int(HP*p('oran',.52)); R.film_transparent=True; R.image_settings.file_format='PNG'; R.image_settings.color_mode='RGBA'; S.view_settings.view_transform='AgX'; S.view_settings.look='AgX - Medium High Contrast'
if 'harita' in P: exec(open('harita_ince.py' if P['harita']=='2' else 'harita_k.py').read())
if 'sil' in P:
    for q_ in P['sil'].split(','): O[q_].hide_render=True
for a in ac:
    piv.rotation_euler[2]=math.radians(a); R.filepath=os.path.abspath(f'{on}{int(a):03d}.png')
    if P.get('atla') and os.path.exists(R.filepath): continue
    bpy.ops.render.render(write_still=True)
