# kendi spor üstümüz ve şortumuz: gövde kabuğundan (CC0) kesilir, gergin kumaş gibi gövdeye oturtulur
import numpy as np
UST_ALT,SORT_UST,SORT_ALT=1.096,.952,.69
def ss(x,a,c): t=np.clip((x-a)/(c-a),0,1); return t*t*(3-2*t)
def eg(z,n): zs,xs=zip(*n); return np.interp(z,zs,xs)
def f_ust(p):
    x,y,z=np.abs(p[:,0]),p[:,1],p[:,2]; t=ss(y,-.055,.02)
    ic=eg(z,[(1.18,-.06),(1.212,0),(1.2135,.014),(1.218,.027),(1.227,.039),(1.243,.050),(1.27,.059),(1.33,.066),(1.4,.068)])*(1-t)+eg(z,[(1.22,-.06),(1.252,0),(1.262,.022),(1.28,.040),(1.30,.053),(1.33,.066),(1.4,.068)])*t
    di=eg(z,[(1.14,.30),(1.172,.20),(1.19,.150),(1.21,.131),(1.235,.119),(1.27,.105),(1.32,.099),(1.4,.098)])*(1-t)+eg(z,[(1.10,.30),(1.128,.20),(1.15,.135),(1.175,.105),(1.21,.086),(1.245,.082),(1.28,.088),(1.32,.098),(1.4,.098)])*t
    return np.minimum.reduce([z-UST_ALT,x-ic,di-x,np.where(z>1.0,.2,-1)])
def f_sort(p):
    z=p[:,2]; return np.minimum(SORT_UST-z,z-SORT_ALT)
def yumusak(f):  # köşeleri yuvarlat
    return f
if __name__=='__main__':
    import bpy,bmesh,os,sys
    from mathutils import Vector
    from mathutils.bvhtree import BVHTree
    P=dict(a.split('=') for a in sys.argv[1:]); p=lambda k,d: float(P.get(k,d)); G=P.get('giren','kadin2')
    bpy.ops.wm.open_mainfile(filepath=os.path.abspath(G+'.blend')); O=bpy.data.objects; b=O['govde']; S=bpy.context.scene; me=b.data; poz=np.load(G+'.npz')['poz']
    def g(n,w=.3):
        i=b.vertex_groups[n].index; return {v.index for v in me.vertices if any(q.group==i and q.weight>w for q in v.groups)}
    gov=g('body'); kol=set().union(*[g(x+s,.55) for x in('upperarm01.','upperarm02.') for s in 'LR'],*[g(x+s) for x in('lowerarm01.','lowerarm02.','wrist.') for s in 'LR'],*[g(f'{x}.{s}') for x in [f'finger{i}-{j}' for i in range(1,6) for j in (1,2,3)]+[f'metacarpal{i}' for i in range(1,5)] for s in 'LR'])
    def yap(ad,f,z0,z1,d,tur,ger=()):
        bel={}
        ps=[q.vertices[:] for q in me.polygons if all(v in gov and v not in kol and z0<poz[v][2]<z1 for v in q.vertices)]
        ids=sorted({v for q in ps for v in q}); M={v:i for i,v in enumerate(ids)}
        m=bpy.data.meshes.new(ad); m.from_pydata([poz[i] for i in ids],[],[[M[v] for v in q] for q in ps]); o=bpy.data.objects.new(ad,m); S.collection.objects.link(o)
        sb=o.modifiers.new('s','SUBSURF'); sb.levels=2; sb.subdivision_type='CATMULL_CLARK'; bpy.context.view_layer.update()
        e=o.evaluated_get(bpy.context.evaluated_depsgraph_get()); m2=bpy.data.meshes.new_from_object(e); o.modifiers.clear(); o.data=m2; m=m2
        bm=bmesh.new(); bm.from_mesh(m); bmesh.ops.recalc_face_normals(bm,faces=bm.faces); bm.normal_update()
        if sum((c-Vector((0,0,c.z))).dot(q.normal) for q in bm.faces for c in [q.calc_center_median()])<0: bmesh.ops.reverse_faces(bm,faces=bm.faces); bm.normal_update()
        if ad=='ust':  # sıkı spor üstü: göğsün ucu düzleşir
            uc=[v for v in bm.verts if v.co.y<-.085 and 1.12<v.co.z<1.225 and not v.is_boundary]
            for _ in range(int(p('duzle',45))): bmesh.ops.smooth_vert(bm,verts=uc,factor=.5,use_axis_x=True,use_axis_y=True,use_axis_z=True)
            bm.normal_update()
        T=BVHTree.FromBMesh(bm); bm.verts.ensure_lookup_table(); X=np.array([v.co for v in bm.verts]); Nn=np.array([v.normal for v in bm.verts]); ed=np.array([[v.index for v in e.verts] for e in bm.edges]); kn=np.zeros(len(X),bool)
        for e in bm.edges:
            if e.is_boundary: kn[[v.index for v in e.verts]]=True
        dg=np.bincount(ed.ravel(),minlength=len(X)).astype(float)[:,None]; dz=(d-(d-.0024)*ss(X[:,2],1.24,1.31))[:,None] if ad=='ust' else np.full((len(X),1),d); Y=X+Nn*dz
        yfac=(.6*(1-ss(X[:,2],1.225,1.275)) if ad=='ust' else np.full(len(X),.6))[:,None]
        # gergin kumaş: her yükseklikte öndeki (ve az da arkadaki) çukurların üstünden geçer
        def kabuk(z,yon):
            q=X[np.abs(X[:,2]-z)<.007]; q=q[q[:,1]*yon>(-.02 if yon>0 else 0)]; q=q[np.argsort(q[:,0])]; h=[]
            for a in q[:,:2]*np.array([1,yon]):
                while len(h)>1 and (h[-1][0]-h[-2][0])*(a[1]-h[-2][1])-(h[-1][1]-h[-2][1])*(a[0]-h[-2][0])>=0: h.pop()
                h.append(a)
            h=np.array(h); return h if len(h)>2 else None
        if ger:
            for v in range(len(Y)):
                x,y,z=X[v]
                for yon,agr,a0,a1 in ger:
                    if y*yon<(.0 if yon<0 else .03) or z<a0: continue
                    kz=round(z/.004)*.004
                    if (kz,yon) not in bel: bel[(kz,yon)]=kabuk(kz,yon)
                    h=bel[(kz,yon)]
                    if h is None: continue
                    hy=np.interp(x,h[:,0],h[:,1])*yon; w=agr*float(ss(z,a0,a1))
                    if (hy-y)*yon>0: Y[v,1]+=(hy-y)*w
        for it in range(tur):
            t=np.zeros_like(Y); np.add.at(t,ed[:,0],Y[ed[:,1]]); np.add.at(t,ed[:,1],Y[ed[:,0]]); Z=Y+yfac*(t/dg-Y); Z[kn]=Y[kn]
            for i in (range(len(Z)) if it%4==3 or it>tur-5 else ()):
                h,n,_,_=T.find_nearest(Vector(Z[i]),.06)
                if h is not None:
                    s=(Vector(Z[i])-h).dot(n)
                    if s<dz[i,0]: Z[i]+=np.array(n)*(dz[i,0]-s)
            Y=Z
        for v,c in zip(bm.verts,Y): v.co=c
        bmesh.ops.triangulate(bm,faces=bm.faces); bm.verts.ensure_lookup_table(); F=f(np.array([v.co for v in bm.verts])); fv={v:float(x) for v,x in zip(bm.verts,F)}
        fv={v:(1e-5 if abs(x)<1e-5 else x) for v,x in fv.items()}; yeni=[]
        for e in [e for e in bm.edges if fv[e.verts[0]]*fv[e.verts[1]]<0]:
            v0=e.verts[0]; t=fv[v0]/(fv[v0]-fv[e.verts[1]]); _,v=bmesh.utils.edge_split(e,v0,t); yeni.append(v)
        for v in yeni: fv[v]=0.
        bmesh.ops.connect_verts(bm,verts=yeni); bmesh.ops.delete(bm,geom=[v for v in bm.verts if fv.get(v,0)<0],context='VERTS')
        # kenarı yumuşat
        kv=[v for v in bm.verts if v.is_boundary]
        for _ in range(60):
            y={}
            for v in kv:
                n=[e.other_vert(v).co for e in v.link_edges if e.is_boundary]
                if len(n)==2: y[v]=(n[0]+n[1])/2
            for v,c in y.items(): v.co=v.co.lerp(c,.5)
        # kenarın yanındaki örgü de yumuşar, sonra hepsi tenden d kadar uzağa oturur (tırtık kalmaz)
        hl=set(kv); hal=set(kv)
        for _ in range(4): hal={e.other_vert(v) for v in hal for e in v.link_edges}|hal
        ic_=[v for v in hal if v not in hl]
        def otur(vs):
            for v in vs:
                h,n,_,_=T.find_nearest(v.co,.05)
                if h is None: continue
                dv=d-(d-.0024)*float(ss(np.array(v.co.z),1.24,1.31)) if ad=='ust' else d; k_=(v.co-h).dot(n)
                if k_<dv: v.co=v.co+n*(dv-k_)
        for _ in range(12):
            y={v:sum((e.other_vert(v).co for e in v.link_edges),Vector())/len(v.link_edges) for v in ic_}
            for v,c in y.items(): v.co=v.co.lerp(c,.6)
            otur(hal)
        otur(bm.verts)
        bmesh.ops.dissolve_degenerate(bm,dist=.0004,edges=bm.edges); bm.normal_update(); bm.to_mesh(m); bm.free()
        for q in m.polygons: q.use_smooth=True
        so=o.modifiers.new('kalin','SOLIDIFY'); so.thickness=.0020; so.offset=-.2; so.use_rim=True
        z=np.array([v.co for v in m.vertices]); print(ad,len(z),z.min(0).round(3),z.max(0).round(3)); return o
    for n in('ust','sort'):
        if n in O: O.remove(O[n])
    yap('ust',f_ust,1.02,1.40,p('d',.0035),int(p('tur',40)),[(-1,p('gerg',.75),1.09,1.12)]); yap('sort',f_sort,.60,1.04,p('d2',.003),int(p('tur2',30)),[(-1,p('gero',1.),.755,.80),(1,p('gera',.45),.76,.82)])
    bpy.ops.wm.save_as_mainfile(filepath=os.path.abspath(P.get('cik','kadin3')+'.blend'))
