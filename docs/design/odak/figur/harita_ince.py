# İnce bölge haritası (ikisi de): h4 = triceps, uyluğun arkası, ön kol; h5 = diz altı, baldır. ciz2.py/cizs.py içinden harita=2 ile çalışır.
# Erkeğin şortunda uyluğun önü h5'in mavisidir (kadınınki harita_k.py'de).
# Kol ve bacak ekseni kemik ağırlıklarından; ön ya da arka, eksenden dışa bakan yönün öne/arkaya payıdır.
def eksen(ad,yan):
    w=grup([f'{a}.{yan}' for a in ad]); i=np.where(w>.5)[0]; i=i[i<13380]; q=poz[i]; m=q.mean(0); d=np.linalg.svd(q-m)[2][0]; return m,d
def onpay(ad,yan):
    m,d=eksen(ad,yan); r=poz-m; r=r-(r@d)[:,None]*d; f=np.array([0,-1.,0]); f=f-(f@d)*d; f/=np.linalg.norm(f); return (r@f)/np.maximum(np.linalg.norm(r,axis=1),1e-6)
UK,OK=('upperarm01','upperarm02'),('lowerarm01','lowerarm02','wrist'); UB,AB=('upperleg01','upperleg02'),('lowerleg01','lowerleg02')
h4=np.zeros((nv,3)); h5=np.zeros((nv,3))
for yan in 'LR':
    s=(poz[:,0]>0) if yan=='L' else (poz[:,0]<=0)
    s=(poz[:,0]*np.sign(poz[grup([f'upperarm02.{yan}'])>.5,0].mean()))>0
    uk,ok=grup([f'{a}.{yan}' for a in UK]),grup([f'{a}.{yan}' for a in OK]+[g.name for g in b.vertex_groups if g.name.startswith(('finger','metacarpal')) and g.name.endswith(yan)])
    h4[s,2]=ss(ok-uk,-.15,.15)[s]; h4[s,0]=(1-ss(onpay(UK,yan),-.22,.06))[s]
    ub,ab=grup([f'{a}.{yan}' for a in UB]),grup([f'{a}.{yan}' for a in AB]+[g.name for g in b.vertex_groups if g.name.startswith(('foot','toe')) and g.name.endswith(yan)])
    h4[s,1]=(1-ss(onpay(UB,yan),-.42,-.18))[s]; h5[s,0]=ss(ab-ub,-.15,.15)[s]; h5[s,1]=(1-ss(onpay(AB,yan),.02,.28))[s]
def duz(o,kaynak):
    m=bpy.data.materials.new('e'); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); e=t.nodes.new('ShaderNodeEmission'); u=t.nodes.new('ShaderNodeOutputMaterial'); t.links.new(e.outputs[0],u.inputs[0]); e.inputs[0].default_value=(0,0,0,1); i=None
    if kaynak: i=t.nodes.new('ShaderNodeVertexColor'); i.layer_name=kaynak; t.links.new(i.outputs[0],e.inputs[0])
    o.data.materials.clear(); o.data.materials.append(m); return i
nitelik('h4',h4); nitelik('h5',h5); sy=np.array([v.co for v in sh.data.vertices]); z0=np.zeros(len(sy)); arka=ss(sy[:,1],-.02,.01); alt_,ust_=sy[:,2].min(),sy[:,2].max(); ag=alt_+.39*(ust_-alt_); on_=(1-arka)*(1-ss(sy[:,2]-.97*np.abs(sy[:,0]),ag-.015,ag+.015))*('ust' not in O); nitelik('h4',np.stack([z0,arka,z0],1),sh); nitelik('h5',np.stack([z0,z0,on_],1),sh)
L=[duz(b,'h4'),duz(sh,'h4')]; [duz(O[n],None) for n in('goz','sac','kas','kir','ust','toka') if n in O]
for l in O:
    if l.type=='LIGHT': l.hide_render=True
bg.inputs[1].default_value=0; S.view_settings.view_transform='Raw'; S.view_settings.look='None'; C.use_denoising=False; C.samples=4; C.use_adaptive_sampling=False; C.max_bounces=0
for a in ac:
    piv.rotation_euler[2]=math.radians(a)
    for j in(4,5):
        for i in L: i.layer_name=f'h{j}'
        R.filepath=os.path.abspath(f'{on}{int(a):03d}_h{j}.png'); bpy.ops.render.render(write_still=True)
ac=[]
