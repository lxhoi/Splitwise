import bpy,bmesh,math,sys
from mathutils import Vector as Vec,Matrix,Euler
PI=math.pi
def lin(h):
    h=h.lstrip('#');f=lambda c:c/12.92 if c<=.04045 else ((c+.055)/1.055)**2.4
    return tuple(f(int(h[i:i+2],16)/255) for i in (0,2,4))+(1,)
HEX=dict(g='#0FBF98',d='#0A7F67',e='#0E5E4F',m='#9FE0CF',w='#F4F7F5',k='#2E3236',o='#EC5600',l='#FF9E63',c='#F6DDB4',y='#FFC46B',b='#C98B55',r='#D94A00')
# colour that the grain fades into, by base colour
TINT=dict(g='#B9F2DF',d='#2BC7A2',e='#1CC29F',m='#FFFFFF',w='#8FD9C6',k='#6B7F7B',o='#FFC08A',l='#FFE7CF',c='#FF9E63',y='#FFF0CF',b='#EFC08C',r='#FF8A3D')
def reset(res=640,samples=64):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    s=bpy.context.scene;s.render.engine='CYCLES';c=s.cycles;c.device='CPU';c.samples=samples;c.use_adaptive_sampling=True;c.adaptive_threshold=.03
    c.use_denoising=True;c.denoiser='OPENIMAGEDENOISE';c.denoising_input_passes='RGB_ALBEDO_NORMAL';c.film_transparent_glass=True;c.max_bounces=8;c.transparent_max_bounces=12
    s.render.film_transparent=True;s.render.resolution_x=s.render.resolution_y=res;s.view_settings.view_transform='Standard';s.render.image_settings.color_mode='RGBA'
    w=bpy.data.worlds.new('w');s.world=w;w.use_nodes=True;w.node_tree.nodes['Background'].inputs[0].default_value=(.93,.98,.97,1);w.node_tree.nodes['Background'].inputs[1].default_value=.55
    MATS.clear();return s
MATS={}
def N(nt,t,**k):
    n=nt.nodes.new(t)
    for a,v in k.items(): setattr(n,a,v)
    return n
def grain(base,tint=None,dr=(-.55,-.1,.83),lo=.45,hi=1.05,rough=.42,px=380):
    """Base colour that breaks into speckles of a lighter tint where the surface turns to `dr`."""
    key=('g',base,tint,dr,lo,hi,rough);
    if key in MATS:return MATS[key]
    m=bpy.data.materials.new(base);m.use_nodes=True;nt=m.node_tree;bs=nt.nodes['Principled BSDF'];L=nt.links.new
    geo=N(nt,'ShaderNodeNewGeometry');dot=N(nt,'ShaderNodeVectorMath',operation='DOT_PRODUCT');v=Vec(dr).normalized();dot.inputs[1].default_value=v;L(geo.outputs['Normal'],dot.inputs[0])
    # follow the shape too, so flat faces also get a fade
    tc=N(nt,'ShaderNodeTexCoord');d2=N(nt,'ShaderNodeVectorMath',operation='DOT_PRODUCT');d2.inputs[1].default_value=(-.35,0,.65);L(tc.outputs['Generated'],d2.inputs[0])
    ad=N(nt,'ShaderNodeMath',operation='MULTIPLY_ADD');ad.inputs[1].default_value=.62;L(dot.outputs['Value'],ad.inputs[0]);L(d2.outputs['Value'],ad.inputs[2])
    mr=N(nt,'ShaderNodeMapRange',interpolation_type='SMOOTHSTEP');mr.inputs['From Min'].default_value=lo;mr.inputs['From Max'].default_value=hi;L(ad.outputs[0],mr.inputs['Value'])
    sn=N(nt,'ShaderNodeVectorMath',operation='SNAP');sn.inputs[1].default_value=(1/px,)*3;L(tc.outputs['Window'],sn.inputs[0])
    wn=N(nt,'ShaderNodeTexWhiteNoise',noise_dimensions='2D');L(sn.outputs[0],wn.inputs['Vector'])
    gt=N(nt,'ShaderNodeMath',operation='GREATER_THAN');L(mr.outputs[0],gt.inputs[0]);L(wn.outputs['Value'],gt.inputs[1])
    mx=N(nt,'ShaderNodeMix',data_type='RGBA');mx.inputs['A'].default_value=lin(HEX.get(base,base));mx.inputs['B'].default_value=lin(tint or TINT.get(base,'#FFFFFF'));L(gt.outputs[0],mx.inputs['Factor']);
    out=[o for o in mx.outputs if o.type=='RGBA'][0]
    for i in mx.inputs:
        if i.type=='RGBA' and i.name=='A': i.default_value=lin(HEX.get(base,base))
        if i.type=='RGBA' and i.name=='B': i.default_value=lin(tint or TINT.get(base,'#FFFFFF'))
    L(out,bs.inputs['Base Color']);bs.inputs['Roughness'].default_value=rough;bs.inputs['Coat Weight'].default_value=.12;bs.inputs['Coat Roughness'].default_value=.25
    MATS[key]=m;return m
def plain(c,rough=.45,metal=0,coat=.1):
    key=('p',c,rough,metal)
    if key in MATS:return MATS[key]
    m=bpy.data.materials.new(c);m.use_nodes=True;b=m.node_tree.nodes['Principled BSDF'];b.inputs['Base Color'].default_value=lin(HEX.get(c,c));b.inputs['Roughness'].default_value=rough;b.inputs['Metallic'].default_value=metal;b.inputs['Coat Weight'].default_value=coat
    MATS[key]=m;return m
def glass(c='#C9F5E8',rough=.32,tr=1):
    m=plain(c,rough);b=m.node_tree.nodes['Principled BSDF'];b.inputs['Transmission Weight'].default_value=tr;b.inputs['IOR'].default_value=1.28;return m
def paper(c,scale=60,strength=.12):
    m=plain(c,.75);nt=m.node_tree;b=nt.nodes['Principled BSDF'];n=N(nt,'ShaderNodeTexNoise');n.inputs['Scale'].default_value=scale;n.inputs['Detail'].default_value=8
    bu=N(nt,'ShaderNodeBump');bu.inputs['Strength'].default_value=strength;bu.inputs['Distance'].default_value=.02;nt.links.new(n.outputs[0],bu.inputs['Height']);nt.links.new(bu.outputs[0],b.inputs['Normal']);return m
def M(m): return grain(m) if isinstance(m,str) else m
def add(me,mat,p=(0,0,0),r=(0,0,0),s=1,smooth=True):
    o=bpy.data.objects.new('o',me);bpy.context.scene.collection.objects.link(o);me.materials.append(M(mat))
    if smooth:
        for f in me.polygons:f.use_smooth=True
    s=(s,)*3 if isinstance(s,(int,float)) else s
    o.matrix_world=Matrix.Translation(p)@Euler(r).to_matrix().to_4x4()@Matrix.Diagonal((*s,1));return o
def from_bm(bm):
    me=bpy.data.meshes.new('m');bm.to_mesh(me);bm.free();return me
def bevel(o,w,seg=8):
    b=o.modifiers.new('b','BEVEL');b.width=w;b.segments=seg;b.limit_method='ANGLE';b.angle_limit=.6;b.harden_normals=False;return o
def box(w,d,h,rad,mat,p=(0,0,0),r=(0,0,0)):
    bm=bmesh.new();bmesh.ops.create_cube(bm,size=1);bmesh.ops.scale(bm,vec=(w,d,h),verts=bm.verts);o=add(from_bm(bm),mat,p,r);return bevel(o,min(rad,w*.499,d*.499,h*.499))
def sph(rad,mat,p=(0,0,0),s=1,r=(0,0,0)):
    bm=bmesh.new();bmesh.ops.create_uvsphere(bm,u_segments=64,v_segments=40,radius=rad);return add(from_bm(bm),mat,p,r,s)
def smooth_pts(pts,n=12):
    out=[]
    P=[Vec(p) for p in pts];P=[P[0]*2-P[1]]+P+[P[-1]*2-P[-2]]
    for i in range(1,len(P)-2):
        for k in range(n):
            t=k/n;a,b,c,d=P[i-1:i+3];out.append(.5*((2*b)+(c-a)*t+(2*a-5*b+4*c-d)*t*t+(3*b-a-3*c+d)*t**3))
    return out+[P[-2]]
def lathe(pts,mat,p=(0,0,0),r=(0,0,0),s=1,curve=False,n=96):
    q=[(v[0],v[1]) for v in (smooth_pts([(a,b,0) for a,b in pts]) if curve else pts)];bm=bmesh.new();rings=[]
    for a,b in q:rings.append([bm.verts.new((max(a,1e-4)*math.cos(2*PI*i/n),max(a,1e-4)*math.sin(2*PI*i/n),b)) for i in range(n)])
    for A,B in zip(rings,rings[1:]):
        for i in range(n):bm.faces.new((A[i],A[(i+1)%n],B[(i+1)%n],B[i]))
    if q[0][0]>1e-3:bm.faces.new(rings[0][::-1])
    if q[-1][0]>1e-3:bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);return add(from_bm(bm),mat,p,r,s)
def cyl(rt,rb,h,mat,p=(0,0,0),r=(0,0,0),bv=.03):
    return bevel(lathe([(rb,-h/2),(rt,h/2)],mat,p,r),bv,5)
def front(rad,h,mat,p,bv=.03,s=1): # disc facing the viewer
    o=cyl(rad,rad,h,mat,p,(PI/2,0,0),bv);return o
def tor(R,rr,mat,p=(0,0,0),r=(0,0,0),arc=1,s=1):
    n=int(96*arc);bm=bmesh.new();rs=[]
    for i in range(n+(arc<1)):
        a=2*PI*arc*i/n;rs.append([bm.verts.new(((R+rr*math.cos(t))*math.cos(a),(R+rr*math.cos(t))*math.sin(a),rr*math.sin(t))) for t in [2*PI*k/24 for k in range(24)]])
    m=len(rs)
    for i in range(m if arc==1 else m-1):
        A,B=rs[i],rs[(i+1)%m]
        for k in range(24):bm.faces.new((A[k],B[k],B[(k+1)%24],A[(k+1)%24]))
    if arc<1:bm.faces.new(rs[0]);bm.faces.new(rs[-1][::-1])
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces);return add(from_bm(bm),mat,p,r,s)
def tube(pts,rad,mat,curve=True,p=(0,0,0),r=(0,0,0),taper=None):
    q=smooth_pts(pts) if curve else [Vec(a) for a in pts];cu=bpy.data.curves.new('c','CURVE');cu.dimensions='3D';sp=cu.splines.new('POLY');sp.points.add(len(q)-1)
    for i,v in enumerate(q):
        sp.points[i].co=(*v,1)
        if taper:sp.points[i].radius=taper[0]+(taper[1]-taper[0])*i/(len(q)-1)
    cu.bevel_depth=rad;cu.bevel_resolution=8;cu.use_fill_caps=True;o=bpy.data.objects.new('t',cu);bpy.context.scene.collection.objects.link(o);cu.materials.append(M(mat));o.matrix_world=Matrix.Translation(p)@Euler(r).to_matrix().to_4x4();return tomesh(o)
def tomesh(o):
    bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();me=bpy.data.meshes.new_from_object(o.evaluated_get(dg),depsgraph=dg);me.transform(o.matrix_world);mats=[x for x in (o.data.materials)]
    n=bpy.data.objects.new('m',me);bpy.context.scene.collection.objects.link(n)
    if not me.materials:
        for x in mats:me.materials.append(x)
    for f in me.polygons:f.use_smooth=True
    bpy.data.objects.remove(o);return n
def cap(rad,l,mat,p=(0,0,0),r=(0,0,0),s=1):
    pr=[(rad*math.sin(a),-l/2-rad*math.cos(a)) for a in [PI/2*i/16 for i in range(17)]]+[(rad*math.cos(a),l/2+rad*math.sin(a)) for a in [PI/2*i/16 for i in range(17)]];return lathe(pr,mat,p,r,s)
def ext(poly,depth,mat,p=(0,0,0),r=(0,0,0),bv=.05,holes=(),rnd=0):
    """2D outline in x,z, thick along y, facing the viewer."""
    if rnd:poly=roundpoly(poly,rnd)
    cu=bpy.data.curves.new('e','CURVE');cu.dimensions='2D';cu.fill_mode='BOTH'
    for q in [poly,*holes]:
        sp=cu.splines.new('POLY');sp.points.add(len(q)-1);sp.use_cyclic_u=True
        for i,(x,y) in enumerate(q):sp.points[i].co=(x,y,0,1)
    cu.extrude=max(depth/2-bv,.001);cu.bevel_depth=bv;cu.bevel_resolution=6;cu.offset=-bv;o=bpy.data.objects.new('e',cu);bpy.context.scene.collection.objects.link(o);cu.materials.append(M(mat))
    o.matrix_world=Matrix.Translation(p)@Euler(r).to_matrix().to_4x4()@Euler((PI/2,0,0)).to_matrix().to_4x4();o=tomesh(o)
    # flat faces stay flat
    e=o.modifiers.new('n','WEIGHTED_NORMAL');e.keep_sharp=False;return o
def roundpoly(P,r,n=8):
    out=[];k=len(P)
    for i in range(k):
        a,b,c=Vec(P[i-1]),Vec(P[i]),Vec(P[(i+1)%k]);u,v=(a-b),(c-b);t=min(r,u.length*.48,v.length*.48);p,q=b+u.normalized()*t,b+v.normalized()*t
        for j in range(n+1):
            s=j/n;out.append(tuple(p*(1-s)**2+b*2*s*(1-s)+q*s*s))
    return out
def arc(cx,cy,r,a0,a1,n=32): return [(cx+r*math.cos(a0+(a1-a0)*i/n),cy+r*math.sin(a0+(a1-a0)*i/n)) for i in range(n+1)]
def rrect(w,h,r,x=0,y=0): return arc(x+w/2-r,y-h/2+r,r,-PI/2,0,8)+arc(x+w/2-r,y+h/2-r,r,0,PI/2,8)+arc(x-w/2+r,y+h/2-r,r,PI/2,PI,8)+arc(x-w/2+r,y-h/2+r,r,PI,1.5*PI,8)
def text(t,size,mat,p,r=(0,0,0),depth=.02):
    cu=bpy.data.curves.new('x','FONT');cu.body=t;cu.font=bpy.data.fonts.load(__import__('os').path.join(__import__('os').path.dirname(__import__('os').path.abspath(__file__)),'../../ios/SplitConcept/Fonts/BricolageGrotesque-ExtraBold.ttf'),check_existing=True);cu.size=size;cu.align_x='CENTER';cu.align_y='CENTER';cu.extrude=depth;o=bpy.data.objects.new('x',cu);bpy.context.scene.collection.objects.link(o);cu.materials.append(M(mat));o.matrix_world=Matrix.Translation(p)@Euler(r).to_matrix().to_4x4()@Euler((PI/2,0,0)).to_matrix().to_4x4();return o
def objs(): return [o for o in bpy.context.scene.objects if o.type in('MESH','CURVE','FONT')]
def tilt(obs,r=(0,0,0),p=(0,0,0),s=1,about=(0,0,0)):
    A=Matrix.Translation(about);T=Matrix.Translation(p)@A@Euler(r).to_matrix().to_4x4()@Matrix.Scale(s,4)@A.inverted()
    for o in obs:o.matrix_world=T@o.matrix_world
def cut(n,gap,h,obs=None,ang=PI/6):
    """One piece per person: slice everything with planes that rise at 30 degrees, then pull the pieces apart."""
    obs=[tomesh(o) for o in (obs or objs())];nz=Vec((-math.sin(ang),0,math.cos(ang)));al=Vec((math.cos(ang),0,math.sin(ang)));st=h/n
    for o in obs:
        for i in range(n):
            bm=bmesh.new();bm.from_mesh(o.data)
            for off,inner in ([((i-n/2)*st,True)] if i else [])+([((i+1-n/2)*st,False)] if i<n-1 else []):
                g=bm.verts[:]+bm.edges[:]+bm.faces[:];res=bmesh.ops.bisect_plane(bm,geom=g,plane_co=nz*off,plane_no=nz,clear_inner=inner,clear_outer=not inner)
                ed=[e for e in res['geom_cut'] if isinstance(e,bmesh.types.BMEdge)]
                if ed:
                    f=bmesh.ops.holes_fill(bm,edges=ed,sides=0)
                    for x in f['faces']:x.smooth=False
            if not bm.verts:bm.free();continue
            k=i-(n-1)/2;v=nz*k*gap+al*(gap*.42*(1 if i%2 else -1));bmesh.ops.translate(bm,vec=v,verts=bm.verts);me=from_bm(bm)
            for x in o.data.materials:me.materials.append(x)
            q=bpy.data.objects.new('c',me);bpy.context.scene.collection.objects.link(q)
        bpy.data.objects.remove(o)
def light(p,e,size,c='#FFFFFF',to=(0,0,0)):
    l=bpy.data.lights.new('l','AREA');l.energy=e;l.size=size;l.color=lin(c)[:3];o=bpy.data.objects.new('l',l);o.location=p;o.rotation_euler=(Vec(to)-Vec(p)).to_track_quat('-Z','Y').to_euler();bpy.context.scene.collection.objects.link(o);return o
def shoot(path,pad=1.1,elev=.06,az=0,persp=False,w=None,bg=None,lift=0):
    bpy.context.view_layer.update();dg=bpy.context.evaluated_depsgraph_get();s=bpy.context.scene;f=Vec((math.sin(az)*math.cos(elev),-math.cos(az)*math.cos(elev),math.sin(elev)));R=(-f).to_track_quat('-Z','Y');Rm=R.to_matrix();ri,up=Rm.col[0],Rm.col[1];X=[];Y=[];
    for o in objs():
        e=o.evaluated_get(dg);me=e.to_mesh();
        for v in me.vertices:
            q=o.matrix_world@v.co;X.append(q.dot(ri));Y.append(q.dot(up))
        e.to_mesh_clear()
    cx,cy=(min(X)+max(X))/2,(min(Y)+max(Y))/2;asp=s.render.resolution_x/s.render.resolution_y;sz=max((max(X)-min(X)),(max(Y)-min(Y))*asp)*pad
    if bg:
        import __main__;__main__.plate(*bg,0)
    c=bpy.data.cameras.new('c');o=bpy.data.objects.new('c',c);s.collection.objects.link(o);o.rotation_mode='QUATERNION';o.rotation_quaternion=R
    if persp:c.lens=85;c.sensor_width=36;d=sz/2/math.tan(c.angle/2)
    else:c.type='ORTHO';c.ortho_scale=max(sz,sz/asp);d=30
    o.location=ri*cx+up*(cy+sz*lift)+f*d;s.camera=o;s.render.filepath=path;bpy.ops.render.render(write_still=True)
