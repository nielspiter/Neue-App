"""Eigene Raumbilder fuer Etapio (Blender/Cycles). Alles selbst modelliert, keine fremden Modelle, Fotos oder Texturen.
Aufruf: python raum.py <szene> <ziel.png> [breite] [samples]"""
import bpy, bmesh, math, random, sys
from mathutils import Vector, noise
C=bpy.context; D=bpy.data
bpy.ops.wm.read_factory_settings(use_empty=True)
def srgb(h):
    h=h.lstrip('#'); v=[int(h[i:i+2],16)/255 for i in (0,2,4)]
    return tuple((x/12.92 if x<=.04045 else ((x+.055)/1.055)**2.4) for x in v)+(1,)
# ---------- Material ----------
def mat(name,col,rough=.6,metal=0,bump=None,sheen=0,trans=0,emit=None,mix=None,ior=1.45,sss=0):
    m=D.materials.new(name); m.use_nodes=True; n=m.node_tree.nodes; l=m.node_tree.links; b=n['Principled BSDF']
    b.inputs['Base Color'].default_value=srgb(col); b.inputs['Roughness'].default_value=rough; b.inputs['Metallic'].default_value=metal
    b.inputs['IOR'].default_value=ior; b.inputs['Transmission Weight'].default_value=trans; b.inputs['Sheen Weight'].default_value=sheen
    if emit: b.inputs['Emission Color'].default_value=srgb(emit[0]); b.inputs['Emission Strength'].default_value=emit[1]
    tc=n.new('ShaderNodeTexCoord')
    if mix: # (farbe2, massstab, staerke)
        t=n.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value=mix[1]; t.inputs['Detail'].default_value=6; l.new(tc.outputs['Object'],t.inputs['Vector'])
        r=n.new('ShaderNodeMapRange'); r.inputs[1].default_value=.35; r.inputs[2].default_value=.65; r.inputs[4].default_value=mix[2]; l.new(t.outputs['Fac'],r.inputs[0])
        x=n.new('ShaderNodeMix'); x.data_type='RGBA'; x.inputs[6].default_value=srgb(col); x.inputs[7].default_value=srgb(mix[0]); l.new(r.outputs[0],x.inputs[0]); l.new(x.outputs[2],b.inputs['Base Color'])
    if bump: # (massstab, staerke, dehnung)
        t=n.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value=bump[0]; t.inputs['Detail'].default_value=4
        mp=n.new('ShaderNodeMapping'); mp.inputs['Scale'].default_value=bump[2] if len(bump)>2 else (1,1,1)
        l.new(tc.outputs['Object'],mp.inputs[0]); l.new(mp.outputs[0],t.inputs['Vector'])
        k=n.new('ShaderNodeBump'); k.inputs['Strength'].default_value=bump[1]; k.inputs['Distance'].default_value=.004; l.new(t.outputs['Fac'],k.inputs['Height']); l.new(k.outputs[0],b.inputs['Normal'])
    return m
def weave(name,col,col2=None,scale=420,strength=.5,sheen=.25):
    """Gewebe: feine Kette und Schuss als Relief, leichte Melange."""
    m=mat(name,col,.92,sheen=sheen,mix=(col2 or col,38,.85)); n=m.node_tree.nodes; l=m.node_tree.links; b=n['Principled BSDF']
    tc=n.new('ShaderNodeTexCoord'); out=[]
    for ax in ('X','Y','Z'):
        w=n.new('ShaderNodeTexWave'); w.bands_direction=ax; w.inputs['Scale'].default_value=scale/6.28*2; w.inputs['Distortion'].default_value=1.2; w.inputs['Detail Scale'].default_value=30; l.new(tc.outputs['Object'],w.inputs['Vector']); out.append(w)
    a=n.new('ShaderNodeMath'); a.operation='ADD'; l.new(out[0].outputs['Fac'],a.inputs[0]); l.new(out[1].outputs['Fac'],a.inputs[1])
    c=n.new('ShaderNodeMath'); c.operation='ADD'; l.new(a.outputs[0],c.inputs[0]); l.new(out[2].outputs['Fac'],c.inputs[1])
    t=n.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value=140; l.new(tc.outputs['Object'],t.inputs['Vector'])
    d=n.new('ShaderNodeMath'); d.operation='MULTIPLY_ADD'; d.inputs[1].default_value=2.0; l.new(t.outputs['Fac'],d.inputs[0]); l.new(c.outputs[0],d.inputs[2])
    k=n.new('ShaderNodeBump'); k.inputs['Strength'].default_value=strength; k.inputs['Distance'].default_value=.0032; l.new(d.outputs[0],k.inputs['Height']); l.new(k.outputs[0],b.inputs['Normal'])
    return m
def wood(name,c1,c2,rough=.45,along='X',planks=None,tone=.25):
    """Holz: gestreckte Maserung; planks=(breite,laenge) fuer Dielen."""
    m=D.materials.new(name); m.use_nodes=True; n=m.node_tree.nodes; l=m.node_tree.links; b=n['Principled BSDF']
    tc=n.new('ShaderNodeTexCoord'); vec=tc.outputs['Object']; mp=n.new('ShaderNodeMapping')
    s={'X':(1.3,16,16),'Y':(16,1.3,16),'Z':(16,16,1.3)}[along]; mp.inputs['Scale'].default_value=s
    if planks:
        br=n.new('ShaderNodeTexBrick'); br.offset=.37; br.offset_frequency=2; br.inputs['Color1'].default_value=(0,0,0,1); br.inputs['Color2'].default_value=(1,1,1,1); br.inputs['Mortar'].default_value=(.5,.5,.5,1)
        br.inputs['Scale'].default_value=1; br.inputs['Brick Width'].default_value=planks[1]; br.inputs['Row Height'].default_value=planks[0]; br.inputs['Mortar Size'].default_value=.0016; br.inputs['Mortar Smooth'].default_value=.3; br.inputs['Bias'].default_value=0
        rot=n.new('ShaderNodeMapping'); rot.inputs['Rotation'].default_value=(0,0,math.pi/2 if along=='Y' else 0); l.new(vec,rot.inputs[0]); l.new(rot.outputs[0],br.inputs['Vector'])
        off=n.new('ShaderNodeVectorMath'); off.operation='MULTIPLY_ADD'; off.inputs[1].default_value=(37,19,11); l.new(br.outputs['Color'],off.inputs[0]); l.new(vec,off.inputs[2]); vec=off.outputs[0]
    l.new(vec,mp.inputs[0])
    t=n.new('ShaderNodeTexNoise'); t.inputs['Scale'].default_value=1.6; t.inputs['Detail'].default_value=9; t.inputs['Roughness'].default_value=.62; t.inputs['Distortion'].default_value=.9; l.new(mp.outputs[0],t.inputs['Vector'])
    f=n.new('ShaderNodeTexNoise'); f.inputs['Scale'].default_value=9; f.inputs['Detail'].default_value=4; l.new(mp.outputs[0],f.inputs['Vector'])
    r=n.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].position=.3; r.color_ramp.elements[0].color=srgb(c2); r.color_ramp.elements[1].position=.68; r.color_ramp.elements[1].color=srgb(c1); l.new(t.outputs['Fac'],r.inputs[0])
    x=n.new('ShaderNodeMix'); x.data_type='RGBA'; x.blend_type='MULTIPLY'; x.inputs[0].default_value=.35; l.new(r.outputs[0],x.inputs[6])
    g=n.new('ShaderNodeMapRange'); g.inputs[1].default_value=.3; g.inputs[2].default_value=.6; g.inputs[3].default_value=.45; l.new(f.outputs['Fac'],g.inputs[0]); l.new(g.outputs[0],x.inputs[7]); col=x.outputs[2]
    if planks:
        h=n.new('ShaderNodeHueSaturation'); mr=n.new('ShaderNodeMapRange'); mr.inputs[3].default_value=1-tone; mr.inputs[4].default_value=1+tone*.6; l.new(br.outputs['Color'],mr.inputs[0]); l.new(mr.outputs[0],h.inputs['Value']); l.new(col,h.inputs['Color'])
        q=n.new('ShaderNodeMix'); q.data_type='RGBA'; l.new(br.outputs['Fac'],q.inputs[0]); l.new(h.outputs[0],q.inputs[6]); q.inputs[7].default_value=(.05,.035,.025,1); col=q.outputs[2]
    l.new(col,b.inputs['Base Color'])
    rr=n.new('ShaderNodeMapRange'); rr.inputs[3].default_value=rough-.08; rr.inputs[4].default_value=rough+.14; l.new(t.outputs['Fac'],rr.inputs[0]); l.new(rr.outputs[0],b.inputs['Roughness'])
    k=n.new('ShaderNodeBump'); k.inputs['Strength'].default_value=.12; k.inputs['Distance'].default_value=.002; l.new(f.outputs['Fac'],k.inputs['Height']); l.new(k.outputs[0],b.inputs['Normal'])
    return m
# ---------- Formen ----------
def obj(name,bm,m,smooth=True,loc=(0,0,0),rot=(0,0,0)):
    me=D.meshes.new(name); bm.to_mesh(me); bm.free(); o=D.objects.new(name,me); C.collection.objects.link(o); o.data.materials.append(m); o.location=loc; o.rotation_euler=rot
    if smooth:
        for p in me.polygons: p.use_smooth=True
    return o
def box(name,size,loc,m,bev=.004,rot=(0,0,0),seg=3):
    bm=bmesh.new(); bmesh.ops.create_cube(bm,size=1); bmesh.ops.scale(bm,vec=size,verts=bm.verts)
    o=obj(name,bm,m,False,loc,rot)
    if bev:
        b=o.modifiers.new('b','BEVEL'); b.width=min(bev,min(size)*.45); b.segments=seg; b.limit_method='ANGLE'
        for p in o.data.polygons: p.use_smooth=True
        w=o.modifiers.new('w','WEIGHTED_NORMAL')
    return o
def lathe(name,prof,m,loc,n=64,rot=(0,0,0)):
    bm=bmesh.new(); rings=[]
    for r,z in prof: rings.append([bm.verts.new((r*math.cos(2*math.pi*i/n),r*math.sin(2*math.pi*i/n),z)) for i in range(n)] if r>1e-5 else [bm.verts.new((0,0,z))])
    for a,b in zip(rings,rings[1:]):
        for i in range(n):
            j=(i+1)%n
            if len(a)==1 and len(b)==1: continue
            if len(a)==1: bm.faces.new((a[0],b[j],b[i]))
            elif len(b)==1: bm.faces.new((a[i],a[j],b[0]))
            else: bm.faces.new((a[i],a[j],b[j],b[i]))
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces)
    return obj(name,bm,m,True,loc,rot)
def tube(name,a,b,r,m,r2=None):
    a=Vector(a); b=Vector(b); d=b-a; o=lathe(name,[(0,0),(r,0),(r2 or r,d.length),(0,d.length)],m,a,20); o.rotation_mode='QUATERNION'; o.rotation_quaternion=Vector((0,0,1)).rotation_difference(d); return o
def curve(name,pts,r,m):
    c=D.curves.new(name,'CURVE'); c.dimensions='3D'; c.bevel_depth=r; c.bevel_resolution=4; s=c.splines.new('NURBS'); s.points.add(len(pts)-1); s.use_endpoint_u=True; s.order_u=3
    for p,q in zip(s.points,pts): p.co=(*q,1)
    o=D.objects.new(name,c); C.collection.objects.link(o); c.materials.append(m); return o
def cushion(name,size,m,loc,rot=(0,0,0),seed=0,crown=.25,pinch=0,wr=.006,n=70,sq=4.5):
    """Polster: gerundeter Quader mit Woelbung, Naht und Falten."""
    X,Y,Z=size; bm=bmesh.new(); bmesh.ops.create_cube(bm,size=2); bmesh.ops.subdivide_edges(bm,edges=bm.edges,cuts=n//2,use_grid_fill=True)
    for v in bm.verts:
        x,y,z=v.co
        e=sq; k=(abs(x)**e+abs(y)**e+abs(z)**e)**(1/e); q=Vector((x/k,y/k,z/k))
        fx,fy=1-abs(q.x)**2.6,1-abs(q.y)**2.6
        zz=q.z*(1-crown+crown*2*(max(fx,0)*max(fy,0))**.5)
        px=q.x*(1-pinch*(1-abs(q.y)**2)*.5); py=q.y*(1-pinch*(1-abs(q.x)**2)*.5)
        p=Vector((px*X/2,py*Y/2,zz*Z/2))
        s=Vector((seed*7.3,seed*3.1,0))
        d=noise.noise(p*4+s)*wr*2.2+(1-abs(noise.noise(p*7+s)))**3*wr*.9
        edge=max(abs(q.x),abs(q.y))
        d+=wr*.8*math.sin((q.x*31 if abs(q.y)>abs(q.x) else q.y*31)+noise.noise(p*6+s)*5)*max(0,(edge-.8)*5)*(1-abs(q.z))
        v.co=p+q.normalized()*d
    o=obj(name,bm,m,True,loc,rot); return o
def cloth_panel(name,w,h,m,loc,rot=(0,0,0),folds=9,depth=.045,seed=0,flare=.1):
    bm=bmesh.new(); nx,nz=220,30; g=[]
    for j in range(nz+1):
        t=j/nz; row=[]
        for i in range(nx+1):
            u=i/nx; ph=u*folds*2*math.pi+noise.noise(Vector((u*4,t*.7,seed)))*2.4
            a=depth*(.55+.45*(1-t))*(1+.5*noise.noise(Vector((u*9,seed,t))))
            y=a*(math.sin(ph)+.22*math.sin(2*ph+1)); x=(u-.5)*w*(1+flare*(1-t)*.6)+a*.35*math.cos(ph)
            row.append(bm.verts.new((x,y,t*h)))
        g.append(row)
    for j in range(nz):
        for i in range(nx): bm.faces.new((g[j][i],g[j][i+1],g[j+1][i+1],g[j+1][i]))
    return obj(name,bm,m,True,loc,rot)
def light(kind,loc,power,col,size=1,rot=(0,0,0),sy=None,cam=False):
    L=D.lights.new('L',kind); L.energy=power; L.color=srgb(col)[:3]
    if kind=='AREA': L.shape='RECTANGLE'; L.size=size; L.size_y=sy or size
    elif kind=='SUN': L.angle=size
    else: L.shadow_soft_size=size
    o=D.objects.new('L',L); o.location=loc; o.rotation_euler=rot; C.collection.objects.link(o); o.visible_camera=cam; return o
# ---------- Haus ----------
W,T,H=4.7,4.3,2.62   # Breite x, Tiefe y (Rueckwand bei y=T), Hoehe
WHITE=lambda: mat('weiss','#F2F1EE',.55)
def wallmat(col,rough=.9): return mat('wand',col,rough,bump=(170,.22))
def shell(s):
    f=s.get('floor',('#B98F63','#8E6641')); kind=s.get('floorkind','planks')
    if kind=='planks': fm=wood('boden',f[0],f[1],s.get('floorrough',.42),'Y',(.145,1.55),.2)
    else: fm=mat('boden',f[0],.38,mix=(f[1],3.5,.8),bump=(40,.15))
    box('boden',(W+.4,T+4,.1),(W/2,T/2-1.8,-.05),fm,0)
    side=wallmat(s.get('side','#EFEEEB')); back=wallmat(s.get('wall','#EFEEEB')); w=WHITE()
    # Rueckwand, rechts, Decke
    if s.get('brick'): brickwall(s['brick'])
    b=box('RUECKWAND',(W+.4,.2,H),(W/2,T+.1,H/2),back,0)
    box('rechts',(.2,T+4,H),(W+.1,T/2-1.8,H/2),side,0); box('decke',(W+.4,T+4,.1),(W/2,T/2-1.8,H+.05),mat('decke','#F6F5F3',.95),0)
    # linke Wand mit Fenster y 1.75..3.35, z .86..2.28
    y0,y1,z0,z1=s.get('win',(1.62,3.34,.86,2.3)); t=.3
    for sz,lo in (((t,y0+3.6,H),(-t/2,(y0-3.6)/2,H/2)),((t,T-y1+.2,H),(-t/2,(y1+T+.2)/2,H/2)),((t,y1-y0,z0),(-t/2,(y0+y1)/2,z0/2)),((t,y1-y0,H-z1),(-t/2,(y0+y1)/2,(z1+H)/2))): box('links',sz,lo,side,0)
    fr=mat('rahmen',s.get('frame','#F4F4F2'),.32)
    ym=(y0+y1)/2; zc=(z0+z1)/2; fx=-.17
    for yy in (y0+.03,ym,y1-.03): box('r',(.07,.075 if yy!=ym else .11,z1-z0),(fx,yy,zc),fr,.008)
    for zz in (z0+.035,z1-.035): box('r',(.0697,y1-y0,.075),(fx,ym,zz),fr,.008)
    if s.get('grid'):
        for k in (1,2): box('r',(.05,y1-y0,.028),(fx,ym,z0+(z1-z0)*k/3),fr,.004)
        for q in ((y0+ym)/2,(ym+y1)/2): box('r',(.05,.028,z1-z0),(fx,q,zc),fr,.004)
    box('griff',(.05,.022,.12),(fx+.06,ym+.02,zc),mat('griff','#C9CBCD',.3,1),.008)
    box('bank',(.29,y1-y0+.1,.035),(-.02,ym,z0-.01),w,.008)
    # Heizkoerper mit Rippen
    if s.get('radiator',True):
        rm=mat('heiz','#F1F1EF',.35); box('hk',(.07,1.25,.52),(.09,ym,.42),rm,.012)
        for i in range(26): box('rippe',(.014,.026,.46),(.128,ym-.6+i*.048,.42),rm,.008)
        tube('rohr',(.1,ym+.56,0),(.1,ym+.56,.2),.009,rm); lathe('ventil',[(0,0),(.022,0),(.024,.06),(0,.065)],rm,(.13,ym+.66,.62),24,(0,math.pi/2,0))
    # Sockelleisten
    sk=mat('sockel',s.get('skirt','#F4F3F0'),.45); box('s',(W,.018,.085),(W/2,T-.009,.042),sk,.004); box('s',(.018,T+3,.085),(W-.009,T/2-1.5,.042),sk,.004); box('s',(.018,T+3,.085),(.009,T/2-1.5,.042),sk,.004)
    # Steckdose
    box('dose',(.081,.012,.081),(3.86 if not s.get('dose') else s['dose'],T-.006,.31),mat('dose','#F7F7F5',.3),.008); lathe('d2',[(0,0),(.019,0),(.021,.004),(0,.004)],mat('d2','#DADAD6',.4),(3.86,T-.013,.31),32,(math.pi/2,0,0))
    # Himmel, Sonne
    wd=D.worlds.new('w'); C.scene.world=wd; wd.use_nodes=True; wd.node_tree.nodes['Background'].inputs[0].default_value=(.72,.85,1,1); wd.node_tree.nodes['Background'].inputs[1].default_value=2.6
    light('AREA',(-.42,ym,zc),s.get('sky',125),'#E4EEFF',y1-y0,(0,-math.pi/2,0),z1-z0).rotation_euler=(0,math.pi/2+math.pi,0)
    a=s.get('sun',(5.5,math.radians(-52),math.radians(-14)))
    if a: light('SUN',(0,0,5),a[0],'#FFE6C4',.011,(0,a[1],a[2]))
    # zweites Fenster hinter der Kamera
    light('AREA',(W*.62,-2.0,1.6),s.get('fill',17),'#F1F4FF',2.4,(math.radians(82),0,0),1.6)
    # Fassade gegenueber, unscharf hell
    gg=mat('haus','#D9CDBD',.9,emit=('#D8CFC4',1.2)); box('gegenueber',(.2,14,5),(-11,3,-1.6),gg,0)
    dg=mat('fenster_g','#6D7680',.3,emit=('#8794A2',.5))
    for i in range(6):
        for j in range(2): box('f',(.05,1,1.3),(-10.88,-3+i*2,-1.6+j*2.2),dg,0)
    gr=mat('baum','#7FA05F',.9,emit=('#8FB06C',.6)); random.seed(4)
    for i in range(24): cushion('b',(1.3,1.3,1.2),gr,(-8+random.random(),.5+random.random()*5.5,.2+random.random()*1.5),(0,0,0),i,.1,0,.12,16,2.2)
def brickwall(cols):
    random.seed(2); ms=[mat('ziegel%d'%i,c,.9,bump=(90,.8),mix=(cols[-1],14,.5)) for i,c in enumerate(cols)]
    box('fuge',(W,.01,H),(W/2,T-.004,H/2),mat('fuge','#B9B0A6',.95),0)
    for r in range(int(H/.076)+1):
        for i in range(int(W/.25)+2):
            x=i*.25-(.125 if r%2 else 0)+.12
            a,e=max(x-.119,.002),min(x+.119,W-.002)
            if e-a<.02 or r*.076+.036>H: continue
            box('z',(e-a,.02,.064),((a+e)/2,T-.012+random.uniform(-.002,.002),r*.076+.036),random.choice(ms),.005,seg=1)
# ---------- Moebel ----------
def sofa(m,x=2.55,y=3.72,w=2.12,leg=None,kind='box',back2=None,n=2):
    leg=leg or wood('bein','#C79F70','#9C7447',.4,'Z')
    d=.9; ah=.6
    if kind=='box':
        box('sb',(w-.06,d-.06,.2),(x,y,.25),m,.035,seg=5)
        cushion('rl',(w-.04,.17,.5),m,(x,y+d/2-.1,.52),(math.radians(-6),0,0),3,.06,0,.003,60,9)
        for s in (-1,1): cushion('arm',(.19,d,.44),m,(x+s*(w/2-.095),y,.41),(0,0,0),5+s,.06,0,.003,60,9)
        iw=(w-.38)/n
        for i in range(n):
            cx=x-w/2+.19+iw*(i+.5)
            cushion('sitz',(iw-.004,.7,.18),m,(cx,y-.08,.415),(0,0,0),11+i,.16,0,.006,80,7)
            cushion('lehne',(iw-.02,.44,.2),m,(cx,y+.2,.66),(math.radians(74),0,0),21+i,.34,.03,.009,80,5)
    else: # schlankes Gestell mit Holzrahmen
        for s in (-1,1):
            tube('p',(x+s*(w/2-.03),y-d/2+.05,0),(x+s*(w/2-.03),y-d/2+.05,.6),.019,leg); tube('p',(x+s*(w/2-.03),y+d/2-.08,0),(x+s*(w/2-.03),y+d/2-.02,.72),.019,leg); box('al',(.06,d-.04,.025),(x+s*(w/2-.03),y,.61),leg,.01)
        box('rah',(w-.05,.03,.07),(x,y-d/2+.07,.29),leg,.008); box('rah',(w-.05,d-.12,.03),(x,y,.27),leg,.008); box('rah2',(w-.05,.025,.07),(x,y+d/2-.03,.68),leg,.008)
        iw=(w-.12)/n
        for i in range(n):
            cx=x-w/2+.06+iw*(i+.5); cushion('sitz',(iw-.006,.74,.17),m,(cx,y-.06,.37),(0,0,0),11+i,.18,0,.006,80,6); cushion('lehne',(iw-.02,.46,.17),m,(cx,y+.26,.63),(math.radians(75),0,0),21+i,.3,.02,.008,80,5)
        return
    for s in (-1,1):
        for q in (-1,1): tube('bein',(x+s*(w/2-.13),y+q*(d/2-.1),.16),(x+s*(w/2-.1),y+q*(d/2-.08),0),.021,leg,.014)
def pillow(m,x,y,z=.66,rz=0,tilt=66,size=.46,seed=1): cushion('kissen',(size,size,.19),m,(x,y,z),(math.radians(tilt),0,rz),seed,.62,.12,.008,80,5)
def rug(m,x=2.5,y=2.45,w=2.6,d=1.75,round_=False,stripes=None):
    bm=bmesh.new(); nx,ny=130,90
    if round_:
        o=lathe('teppich',[(0,.013),(w/2*.5,.013),(w/2-.01,.013),(w/2,.006),(w/2,0)],m,(x,y,0),120); return o
    g=[[bm.verts.new(((i/nx-.5)*w,(j/ny-.5)*d,.011+.0035*noise.noise(Vector((i*.11,j*.11,1)))+(.01*max(0,noise.noise(Vector((i*.03,j*.03,5))))))) for i in range(nx+1)] for j in range(ny+1)]
    for j in range(ny):
        for i in range(nx): bm.faces.new((g[j][i],g[j][i+1],g[j+1][i+1],g[j+1][i]))
    o=obj('teppich',bm,m,True,(x,y,0),(0,0,math.radians(1.2))); s=o.modifiers.new('s','SOLIDIFY'); s.thickness=.012; s.offset=-1
    if stripes:
        o.data.materials.append(stripes)
        for p in o.data.polygons:
            i=p.index%nx
            if (i//9)%2: p.material_index=1
    fr=mat('franse','#DAD4C8',.9); random.seed(8)
    for i in range(110):
        yy=y-d/2+d*(i+.5)/110
        for s in (-1,1):
            xx=x+s*w/2; tube('fr',(xx-.004*s,yy,.008),(xx+s*(.045+random.random()*.015),yy+random.uniform(-.008,.008),.004),.0022,fr)
    return o
def glasstable(x=2.5,y=2.5):
    g=mat('glas','#DDEBE8',.02,trans=1,ior=1.45); bl=mat('stahl','#2A2C30',.35,.8)
    lathe('platte',[(0,.0),(.40,0),(.41,.005),(.40,.01),(0,.01)],g,(x,y,.43),96)
    for i in range(3):
        a=i*2*math.pi/3+.5; tube('b',(x+.10*math.cos(a+2.2),y+.1*math.sin(a+2.2),.427),(x+.37*math.cos(a),y+.37*math.sin(a),0),.008,bl)
def oaktable(x=2.5,y=2.5,m=None,r=.43,h=.36,drum=False,legs=4):
    m=m or wood('eiche','#D9B688','#B88F5E',.42,'X')
    if drum: return lathe('trommel',[(0,0),(r-.04,0),(r,.05),(r,h-.03),(r-.02,h),(0,h)],m,(x,y,0),96)
    lathe('platte',[(0,0),(r-.04,0),(r,.016),(r,.026),(r-.006,.032),(0,.032)],m,(x,y,h-.032),96)
    for i in range(legs):
        a=i*2*math.pi/legs+.6; tube('b',(x+(r-.13)*math.cos(a),y+(r-.13)*math.sin(a),h-.03),(x+(r-.06)*math.cos(a),y+(r-.06)*math.sin(a),0),.02,m,.013)
def recttable(m,x=2.5,y=2.5,w=1.05,d=.56,h=.4,legm=None,shelf=True):
    box('platte',(w,d,.04),(x,y,h-.02),m,.006)
    for s in (-1,1):
        for q in (-1,1): box('b',(.045,.045,h-.04),(x+s*(w/2-.05),y+q*(d/2-.05),(h-.04)/2),legm or m,.004)
    if shelf: box('ab',(w-.1,d-.1,.02),(x,y,.12),m,.004)
def tablestuff(x,y,z,c1='#E9E4DA',c2='#3E5563',cup='#F1EEE8'):
    box('buch',(.27,.2,.022),(x-.12,y-.06,z+.012),mat('bu1',c1,.6),.003,(0,0,.25)); box('sei',(.262,.194,.016),(x-.12,y-.062,z+.012),mat('sei','#F7F3EA',.8),0,(0,0,.25))
    box('buch2',(.22,.155,.018),(x-.115,y-.05,z+.033),mat('bu2',c2,.55),.003,(0,0,-.05))
    lathe('tasse',[(0,0),(.031,0),(.036,.01),(.037,.082),(.0345,.084),(.033,.08),(.031,.012),(0,.01)],mat('tasse',cup,.3),(x+.17,y+.05,z),48)
def pendant_small(x=3.3,y=3.0):
    m=mat('pl','#ECECE8',.4); tube('kabel',(x,y,H),(x,y,2.12),.003,mat('kabel','#E5E5E0',.5)); lathe('bald',[(0,0),(.05,0),(.05,-.02),(0,-.025)],m,(x,y,H),32)
    o=lathe('schirm',[(.03,.14),(.045,.14),(.13,0),(.127,0),(.042,.137)],m,(x,y,1.98),64); lathe('birne',[(0,-.05),(.026,-.03),(.03,0),(.015,.05),(0,.05)],mat('birne','#FFF1D8',.3,emit=('#FFE3B8',2)),(x,y,2.03),24)
def paperlamp(x=3.3,y=3.1,z=1.86,r=.3,power=9,col='#FFF4E2'):
    pts=[]; k=96
    for i in range(k+1):
        a=math.pi*i/k; rr=math.sin(a)*r; zz=math.cos(a)*r*.86; b=.0035*abs(math.sin(a*k/2/ math.pi*math.pi/ (1)))  # Rippen
        pts.append((max(rr-(.006 if i%4==0 else 0),.055) ,zz))
    m=mat('papier',col,.85,emit=('#FFE0B0',.55)); m.node_tree.nodes['Principled BSDF'].inputs['Subsurface Weight'].default_value=0
    lathe('papier',pts,m,(x,y,z),96); tube('kabel',(x,y,H),(x,y,z+r*.86),.003,mat('kabel','#2A2A2A',.5)); lathe('bald',[(0,0),(.05,0),(.05,-.02),(0,-.025)],mat('bd','#F3F2EF',.4),(x,y,H),32); light('POINT',(x,y,z-r*1.1),power,'#FFD9A6',.2)
def dome(m,x=3.05,y=2.9,z=1.86,r=.24,inner='#F6E7CF',power=10):
    pts=[(.03,.23)]+[(r*math.sin(a),.03+.2*math.cos(a)) for a in [i*math.pi/2/14 for i in range(1,15)]]+[(r,0),(r-.006,0)]+[((r-.006)*math.sin(a),.03+.193*math.cos(a)) for a in [i*math.pi/2/14 for i in range(14,0,-1)]]
    lathe('dom',pts,m,(x,y,z),80); tube('kabel',(x,y,H),(x,y,z+.22),.003,mat('kabel','#222',.5) if 0 else mat('kabel','#222222',.5)); lathe('bald',[(0,0),(.05,0),(.05,-.02),(0,-.025)],m,(x,y,H),32)
    lathe('birne',[(0,-.05),(.03,-.02),(.03,.01),(.014,.05),(0,.05)],mat('birne','#FFF1D8',.3,emit=('#FFD9A0',9)),(x,y,z+.06),24); light('POINT',(x,y,z-.04),power,'#FFD9A6',.06)
def dresser(x=4.22,y=3.95,m=None,w=.82):
    m=m or wood('kom','#6E5240','#4C372A',.5,'X'); h=.86; d=.44; box('korpus',(w,d,h-.06),(x,y,h/2+.03),m,.004)
    kn=mat('knopf','#B9BBBD',.3,1)
    for i in range(4):
        box('lade',(w-.03,.02,.185),(x,y-d/2-.008,.15+i*.195),m,.004)
        for s in (-1,1): lathe('kn',[(0,0),(.008,0),(.008,.016),(.015,.02),(.014,.028),(0,.03)],kn,(x+s*.2,y-d/2-.018,.15+i*.195),24,(math.pi/2,0,0))
    for s in (-1,1): box('fu',(.05,d-.04,.06),(x+s*(w/2-.05),y,.03),m,.004)
    # Alltag obendrauf
    random.seed(3); xx=x-w/2+.05
    for c in ('#8B3A33','#D8CBB2','#2F4C66','#C2A24B','#5D6B56','#E6E0D4'):
        t=random.uniform(.018,.034); hh=random.uniform(.18,.24); box('bu',(t,.15,hh),(xx,y+.05,h+hh/2),mat('b'+c,c,.6),.002); xx+=t+.002
    lathe('topf',[(0,0),(.05,0),(.062,.09),(.056,.09),(.05,.075),(0,.075)],mat('to','#C9CDD0',.4),(x+.24,y,h),40)
    kr=mat('kr','#6E8F55',.6)
    for i in range(16):
        a=i*2.4; curve('k',[(x+.24,y,h+.07),(x+.24+.05*math.cos(a),y+.05*math.sin(a),h+.17),(x+.24+.13*math.cos(a),y+.11*math.sin(a),h+.13+.05*(i%3))],.004,kr)
    box('karton',(.24,.2,.075),(x+.02,y-.03,h+.038),mat('karton','#B98F62',.9),.003,(0,0,.2))
def leaf(bm,base,yaw,pitch,L,Wd,seed):
    n,k=10,4; g=[]
    for i in range(n+1):
        t=i/n; w=Wd*(math.sin(math.pi*min(1,t*1.02)**.72)**.8 if 0<t<1 else 0)*(0.8+.35*t); row=[]
        for j in range(-k,k+1):
            u=j/k; x=t*L; y=u*w/2; z=.16*L*t-.42*L*t*t+abs(u)*w*.16+.012*math.sin(t*22+seed)*abs(u)
            v=Vector((x,y,z)); v.rotate(__import__('mathutils').Euler((0,-pitch,yaw))); row.append(bm.verts.new(Vector(base)+v))
        g.append(row)
    for i in range(n):
        for j in range(2*k): bm.faces.new((g[i][j],g[i][j+1],g[i+1][j+1],g[i+1][j]))
def plant(x=4.15,y=3.75,h=1.65,pot='#E9E7E2',basket=False,seed=1,leafcol='#3E6B3A',n=38,size=(.36,.23)):
    random.seed(seed); pm=mat('topf',pot,.55,bump=(60,.3)) if not basket else weave('korb','#C9A36E','#A98250',160,1,.1)
    lathe('topf',[(0,0),(.13,0),(.155,.03),(.18,.3),(.172,.32),(.16,.31),(.155,.27),(0,.27)],pm,(x,y,0),72); lathe('erde',[(0,.0),(.155,0)],mat('erde','#3B2A20',1,bump=(80,1)),(x,y,.275),40)
    st=mat('stamm','#7A6148',.85); bm=bmesh.new(); trunks=[(0,0,h),(.05,.03,h*.78),(-.05,-.02,h*.62)]; c=0
    for tx,ty,th in trunks:
        dx,dy=random.uniform(-.1,.1),random.uniform(-.1,.05); P=[Vector((x+tx+dx*t*t+.02*math.sin(t*6+tx*50),y+ty+dy*t*t,.26+t*(th-.26))) for t in [i/8 for i in range(9)]]
        curve('st',P,.011,st)
        k=int(n*th/h/2)
        for i in range(k):
            t=.34+.66*i/(k-1); q=P[min(8,int(t*8))].lerp(P[min(8,int(t*8)+1)],t*8%1); a=i*2.4+tx*30+random.uniform(-.3,.3); s=random.uniform(.75,1.1)*(1.05-.35*abs(t-.6))
            leaf(bm,q,a,random.uniform(.15,.75)+(.5 if t>.93 else 0),size[0]*s,size[1]*s,i)
    m=mat('blatt',leafcol,.38,mix=('#5D8A4A',5,.7)); b=m.node_tree.nodes['Principled BSDF']; b.inputs['Coat Weight'].default_value=.25
    o=obj('blaetter',bm,m); s=o.modifiers.new('s','SUBSURF'); s.levels=1; s.render_levels=1
def tree_round(x=4.15,y=3.75,pot='#C46B45'):
    plant(x,y,1.75,pot,False,5,'#66805C',150,(.19,.075))
def frame(x,z,w,h,fm,art=0,cols=('#E8E4DB','#39505E','#C9825F'),y=None):
    y=y or T-.018; box('ra',(w,.028,h),(x,y,z),fm,.003); box('pp',(w-.035,.006,h-.035),(x,y-.013,z),mat('passe','#F6F4EF',.8),0); iw,ih=w-.15,h-.17
    box('bild',(iw,.004,ih),(x,y-.017,z),mat('ar0',cols[0],.8),0)
    if art==1: # Huegel
        for k,c in enumerate(cols[1:]):
            bm=bmesh.new(); up=[bm.verts.new((-iw/2+iw*i/40,0,ih*(-.12-.18*k+.16*math.sin(i*.12+k*2.1)))) for i in range(41)]; lo=[bm.verts.new((-iw/2+iw*i/40,0,-ih/2)) for i in range(41)]
            for i in range(40): bm.faces.new((up[i],lo[i],lo[i+1],up[i+1]))
            obj('h',bm,mat('ar%d'%k,c,.85),False,(x,y-.0195-.0006*k,z))
    elif art==2: # Linienzeichnung Zweig
        im=mat('tinte',cols[1],.8); curve('z',[(x-.02,y-.02,z-ih*.42),(x+.01,y-.02,z-ih*.1),(x-.01,y-.02,z+ih*.38)],.0016,im)
        for i in range(9):
            zz=z-ih*.25+i*ih*.075; s=1 if i%2 else -1; lathe('bl',[(0,0),(.012,.02),(.014,.035),(0,.075)],im,(x,y-.02,zz),12,(0,s*1.0,0)).scale=(1,.08,1)
    elif art==3: # zwei Formen
        o=lathe('k',[(0,0),(iw*.27,0)],mat('k1',cols[2],.85),(x+iw*.08,y-.0195,z+ih*.14),64,(math.pi/2,0,0)); box('k2',(iw*.42,.001,ih*.42),(x-iw*.12,y-.0205,z-ih*.2),mat('k2',cols[1],.85),0)
def curtains(m,rod='#2B2B2D',y0=1.62,y1=3.34,z=2.47,panel=.62,sheer=None):
    r=mat('stange',rod,.35,.6); tube('stange',(.11,y0-.32,z),(.11,y1+.34,z),.011,r)
    for yy in (y0-.32,y1+.34): lathe('end',[(0,-.022),(.02,-.01),(.02,.01),(0,.022)],r,(.11,yy,z),24)
    for i,yy in enumerate((y0-.06,y1+.1)): cloth_panel('vorhang',panel,z-.01,m,(.115,yy,.012),(0,0,math.pi/2),8,.045,i*3+1)
def shelf(m,x=2.55,z=1.55,w=1.3): 
    box('brett',(w,.2,.028),(x,T-.1,z),m,.003); random.seed(5); xx=x-w/2+.08
    for c in ('#7E8C74','#E3DCCF','#B7603F','#D9C08A','#495B66','#EFEAE0'): t=random.uniform(.02,.036); hh=random.uniform(.17,.25); box('bu',(t,.14,hh),(xx,T-.1,z+.014+hh/2),mat('b'+c,c,.65),.002); xx+=t+.002
    lathe('v',[(0,0),(.05,0),(.075,.06),(.06,.14),(.025,.19),(.03,.22),(.024,.22),(.02,.19),(0,.18)],mat('v','#EAE4D8',.6),(x+.12,T-.1,z+.014),48); lathe('v2',[(0,0),(.04,0),(.085,.05),(.085,.08),(.04,.11),(.035,.11),(0,.1)],mat('v2','#A9583B',.7),(x+.42,T-.1,z+.014),48)
def bookcase(x=4.2,m=None,fm=None):
    fm=fm or mat('stahl','#1D1F22',.45,.8); m=m or wood('altholz','#8E6848','#5C412C',.6,'X')
    for s in (-1,1):
        for q in (-.14,.14): box('p',(.028,.028,1.95),(x+s*.38,4.08+q,.975),fm,.002)
    random.seed(9)
    for i in range(5):
        z=.14+i*.44; box('b',(.78,.31,.03),(x,4.08,z),m,.003); xx=x-.34
        while xx<x+(.3 if i%2 else .05) and i<4: t=random.uniform(.018,.04); h=random.uniform(.18,.27); box('bu',(t,.17,h),(xx,4.06,z+.015+h/2),mat('bx',random.choice(['#8C3B32','#2E4457','#D9CDB6','#48584B','#C29A4C','#1F2226','#B7B1A5']),.65),.002); xx+=t+.003
def floorlamp(x=.62,y=3.86,shade='#F1E8D8',m=None):
    m=m or wood('st','#B98B5C','#8A6440',.45,'Z')
    for i in range(3): a=i*2*math.pi/3+.4; tube('b',(x,y,1.32),(x+.27*math.cos(a),y+.27*math.sin(a),0),.013,m)
    lathe('sch',[(.17,0),(.14,.28),(.137,.28),(.167,0)],mat('sch',shade,.9,emit=('#FFD79A',1.4)),(x,y,1.33),64); light('POINT',(x,y,1.45),14,'#FFCF94',.08)
def armchair(m,x=.98,y=3.4,rz=.75,wm=None):
    import mathutils
    wm=wm or wood('sess','#A9764A','#7D5333',.42,'Y'); old=set(D.objects)
    for s in (-1,1): tube('p',(s*.33,-.32,0),(s*.33,-.28,.56),.018,wm); tube('p',(s*.33,.34,0),(s*.33,.28,.56),.018,wm); box('al',(.06,.68,.024),(s*.33,0,.57),wm,.01)
    box('r',(.62,.66,.04),(0,0,.27),wm,.008); cushion('s',(.6,.64,.15),m,(0,-.02,.36),(0,0,0),3,.2,0,.006,70,6); cushion('l',(.58,.6,.15),m,(0,.27,.68),(math.radians(72),0,0),4,.24,0,.007,70,6)
    M=mathutils.Matrix.Translation((x,y,0))@mathutils.Matrix.Rotation(rz,4,'Z'); C.view_layer.update()
    for o in set(D.objects)-old: o.matrix_world=M@o.matrix_world
def mirror(x=2.55,z=1.6,r=.36,col='#C6A15A'):
    lathe('sp',[(0,0),(r,0)],mat('spiegel','#EEF1F2',.02,1),(x,T-.03,z),96,(math.pi/2,0,0)); lathe('ring',[(r-.01,0),(r+.02,0),(r+.02,.03),(r-.01,.03),(r-.01,0)],mat('gold',col,.28,1),(x,T-.005,z),96,(math.pi/2,0,0))
def throw(m,x,y,z=.655):
    cloth_panel('decke',.42,.62,m,(x,y-.33,z-.62),(0,0,0),3,.012,7,.02); box('d2',(.42,.62,.016),(x,y,z),m,.008)
# ---------- Kamera, Ausgabe ----------
def masks():
    '''Alles schwarz, Rueckwand weiss: Maske fuer die Farbprobe.'''
    k=mat('mk','#000000',1,emit=('#000000',0)); w=mat('mw','#FFFFFF',1,emit=('#FFFFFF',1))
    for o in D.objects:
        if o.type in('MESH','CURVE'): o.data.materials.clear(); o.data.materials.append(w if o.name.startswith('RUECKWAND') else k)
        elif o.type=='LIGHT': o.hide_render=True
    C.scene.world.node_tree.nodes['Background'].inputs[1].default_value=0
def camera(loc=(3.12,-.42,1.32),look=(2.28,4.2,.95),lens=25,ratio=.75,width=900):
    c=D.cameras.new('c'); c.lens=lens; c.sensor_width=36; o=D.objects.new('c',c); C.collection.objects.link(o); o.location=loc; o.rotation_euler=(Vector(look)-Vector(loc)).to_track_quat('-Z','Y').to_euler(); C.scene.camera=o
    # Senkrechte bleiben senkrecht
    o.rotation_euler.x=math.pi/2; c.shift_y=-(loc[2]-look[2])/ (Vector(look)-Vector(loc)).length*lens/36
    r=C.scene.render; r.resolution_x=width; r.resolution_y=int(width*ratio); r.resolution_percentage=100
def render(path,samples=96,exposure=0.0):
    s=C.scene; s.render.engine='CYCLES'; s.cycles.samples=samples; s.cycles.use_adaptive_sampling=True; s.cycles.adaptive_threshold=.02; s.cycles.use_denoising=True; s.cycles.denoiser='OPENIMAGEDENOISE'; s.cycles.max_bounces=9; s.cycles.diffuse_bounces=6; s.cycles.transmission_bounces=8; s.cycles.sample_clamp_indirect=6; s.cycles.caustics_reflective=False; s.cycles.caustics_refractive=False
    s.view_settings.view_transform='AgX'; s.view_settings.look='AgX - Medium High Contrast'; s.view_settings.exposure=exposure
    s.render.image_settings.file_format='PNG'; s.render.filepath=path; bpy.ops.render.render(write_still=True)
