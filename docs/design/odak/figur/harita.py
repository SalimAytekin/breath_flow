def duz(o,kaynak):
    m=bpy.data.materials.new('e'); m.use_nodes=True; t=m.node_tree; t.nodes.clear(); e=t.nodes.new('ShaderNodeEmission'); u=t.nodes.new('ShaderNodeOutputMaterial'); t.links.new(e.outputs[0],u.inputs[0]); e.inputs[0].default_value=(0,0,0,1); i=None
    if kaynak=='tex': i=t.nodes.new('ShaderNodeTexImage'); t.links.new(i.outputs[0],e.inputs[0])
    elif kaynak: i=t.nodes.new('ShaderNodeVertexColor'); i.layer_name=kaynak; t.links.new(i.outputs[0],e.inputs[0])
    o.data.materials.clear(); o.data.materials.append(m); return i,e
sy=np.array([v.co for v in sh.data.vertices]); k=ss(sy[:,1],-.035,.0)*ss(sy[:,2],.80,.835)*(1-ss(sy[:,2],1.0,1.02)); nitelik('kalca',np.stack([k,0*k,0*k],1),sh)
ti,_=duz(b,'tex'); duz(ey,None); duz(O['sac'],None); duz(O['kas'],None); si,se=duz(sh,'kalca')
for l in O:
    if l.type=='LIGHT': l.hide_render=True
bg.inputs[1].default_value=0; S.view_settings.view_transform='Raw'; S.view_settings.look='None'; C.use_denoising=False; C.samples=8; C.use_adaptive_sampling=False; C.max_bounces=0
for a in ac:
    piv.rotation_euler[2]=math.radians(a)
    for j in [int(x) for x in P.get('js','1,2,3').split(',')]:
        ti.image=img(f'hb_{j}.png','Non-Color'); se.inputs[1].default_value=1. if j==3 else 0.
        R.filepath=os.path.abspath(f'{on}{int(a):03d}_h{j}.png'); bpy.ops.render.render(write_still=True)
ac=[]
