# kadın: bölge haritası. Ten: UV haritası; spor üstü: altındaki tenin bölgesi; şort: arkası kalça, uyluğun önü bacak. h3 yeşil kanalı kumaşı söyler.
from mathutils.bvhtree import BVHTree
from mathutils.geometry import barycentric_transform,intersect_point_line
HB={j:np.asarray(Image.open(f'hb_{j}.png').convert('RGB')).astype(np.float32)/255 for j in(1,2)}
me.calc_loop_triangles(); body=set(range(13380)); LT=[(t.vertices[:],t.loops[:]) for t in me.loop_triangles if t.vertices[0]<13380]
TT=BVHTree.FromPolygons([tuple(x) for x in poz],[t[0] for t in LT])
def altten(o):
    out={1:[],2:[]}
    for v in o.data.vertices:
        h,n_,i,_=TT.find_nearest(v.co); vs,ls=LT[i]; a_=[Vector(poz[k]) for k in vs]; u=[Vector((*uv[l],0)) for l in ls]; q=barycentric_transform(h,*a_,*u)
        X_,Y_=int(np.clip(q.x*2048,0,2047)),int(np.clip((1-q.y)*2048,0,2047))
        for j in(1,2): out[j].append(HB[j][Y_,X_])
    return {j:np.array(x) for j,x in out.items()}
def duz(o,kaynak):
    m=bpy.data.materials.new('e'); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); e=t.nodes.new('ShaderNodeEmission'); u=t.nodes.new('ShaderNodeOutputMaterial'); t.links.new(e.outputs[0],u.inputs[0]); e.inputs[0].default_value=(0,0,0,1); i=None
    if kaynak=='tex': i=t.nodes.new('ShaderNodeTexImage'); t.links.new(i.outputs[0],e.inputs[0])
    elif kaynak: i=t.nodes.new('ShaderNodeVertexColor'); i.layer_name=kaynak; t.links.new(i.outputs[0],e.inputs[0])
    o.data.materials.clear(); o.data.materials.append(m); return i,e
H=altten(us); H[2][:,0]=0; uy=np.array([v.co for v in us.data.vertices]); H[1][:,0]=np.maximum(H[1][:,0],ss(uy[:,2],UST_ALT+.026,UST_ALT+.032)*(1-ss(uy[:,2],1.19,1.21))*(1-ss(uy[:,1],-.055,-.03))); H[1][:,0]*=ss(uy[:,2],UST_ALT+.026,UST_ALT+.032); nu=len(us.data.vertices)
for j in(1,2): nitelik(f'h{j}',H[j],us)
nitelik('h3',np.stack([np.zeros(nu),np.ones(nu),np.zeros(nu)],1),us)
sy=np.array([v.co for v in sh.data.vertices]); arka=ss(sy[:,1],-.035,.0)*ss(sy[:,2],.735,.77)*(1-ss(sy[:,2],SORT_UST-.02,SORT_UST)); on_=(1-ss(sy[:,1],-.045,-.01))*(1-ss(sy[:,2]-.165*np.abs(sy[:,0])/.17,.735,.765))+(1-ss(sy[:,2],.735,.77))*ss(sy[:,1],-.045,-.01); z0=0*arka
nitelik('h1',np.stack([z0]*3,1),sh); nitelik('h2',np.stack([z0,on_,z0],1),sh); nitelik('h3',np.stack([arka,z0+1,z0],1),sh)
ti,_=duz(b,'tex'); [duz(O[n],None) for n in('goz','sac','kas','kir')]; ui_,_=duz(us,'h1'); si,_=duz(sh,'h1')
for l in O:
    if l.type=='LIGHT': l.hide_render=True
bg.inputs[1].default_value=0; S.view_settings.view_transform='Raw'; S.view_settings.look='None'; C.use_denoising=False; C.samples=8; C.use_adaptive_sampling=False; C.max_bounces=0
for a in ac:
    piv.rotation_euler[2]=math.radians(a)
    for j in(1,2,3):
        ti.image=img(f'hb_{j}.png','Non-Color'); ui_.layer_name=si.layer_name=f'h{j}'
        R.filepath=os.path.abspath(f'{on}{int(a):03d}_h{j}.png'); bpy.ops.render.render(write_still=True)
ac=[]
