import bpy, math, random
from pathlib import Path
from mathutils import Vector
from math import sin,cos,pi
out=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
rng=random.Random(333)
R=rng.uniform
pick=rng.choice
V=Vector
mats={}
def material(h):
    if h not in mats:
        m=bpy.data.materials.new(h)
        m.use_nodes=True
        bs=m.node_tree.nodes.get('Principled BSDF')
        bs.inputs[0].default_value=[((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4)]+[1]
        bs.inputs['Roughness'].default_value=.68
        mats[h]=m
    return mats[h]
parts=[]
groups={}
def tube(rows,color,size):
    parts.append((rows,color,size))
def ball(p,r,h,n=10,k=7):
    a,b,c=r
    rows=[]
    for j in range(k+1):
        t=(j/k-.5)*(pi-.015)
        rows.append([V(p)+V((a*cos(t)*cos(i*2*pi/n),b*cos(t)*sin(i*2*pi/n),c*sin(t))) for i in range(n)])
    tube(rows,h,max(r))
def stem(points,h,n=8):
    rows=[]
    path=[V(a[:3]) for a in points]
    for j,p in enumerate(path):
        d=(path[min(len(path)-1,j+1)]-path[max(0,j-1)]).normalized()
        u=d.cross(V((0,1,0))).normalized()
        v=d.cross(u)
        rows.append([p+points[j][3]*(cos(i*2*pi/n)*u+sin(i*2*pi/n)*v) for i in range(n)])
    tube(rows,h,max(a[3] for a in points)*1.6)
def leaf(p,delta,w,h,bow=0,n=8,depth=.32):
    d=V(delta)
    u=V((d.z,0,-d.x)).normalized()
    if u.length<.1:u=V((1,0,0))
    v=d.normalized().cross(u)
    rows=[]
    for t,r in [(0,.035),(.24,.69),(.52,1),(.78,.68),(1,.025)]:
        center=V(p)+d*t+V((0,-w*.36,bow))*sin(pi*t)
        rows.append([center+w*r*(u*cos(i*2*pi/n)+v*depth*sin(i*2*pi/n)) for i in range(n)])
    tube(rows,h,w*1.6)
def finish(name,detail):
    groups[name]=(parts.copy(),detail)
    parts.clear()
greens=['58a53c','7ec737','a7d93c','92ce31','48983f']
def crown(x,y,z,r,fruit):
    ball((x,y,z),(r,.82*r,.86*r),pick(greens[:2]),18,12)
    for i in range(8):
        a=i*pi/4
        dx=r*cos(a)*.64; dz=r*sin(a)*.56
        l=R(.38,.57)*r
        ball((x+dx,y-r*.22,z+dz),(l,l*.92,l*.92),pick(greens[1:4] if dz>0 else greens[:2]),12,9)
    for i in range(11):
        a=i*2.4
        t=R(.2,.88)
        p=V((x+r*cos(a)*t,y-r*(.98-.31*t*t),z+r*.86*sin(a)*t))
        leaf(p,(.33*r*cos(a),-r*.13,r*.31*sin(a)+r*.14),r*.095,pick(greens),r*.06)
    if fruit:
        for i in range(3):
            p=V((x+r*(i-1)*.52,y-r*.88,z-r*R(.12,.52)))
            s=R(10,14)
            ball(p,(s,.95*s,s*1.07),pick(['ff8127','ffad26','fc6028']),12,9)
            stem([(*p,1.8),(*(p+V((2,0,s+6))),1)],'80442b')
            leaf(p+V((1,0,s)),(15,-3,6),5,'589f25',4)
for variant in [0,1]:
    side=1 if not variant else -1
    stem([(0,0,-12,41),(-9*side,0,26,34),(-19*side,0,79,25),(-10*side,0,115,23),(24*side,1,159,18),(43*side,0,211,8)],'9c5535',14)
    for x,z in [(-105,196),(103,185),(-54,246)]:
        stem([(-14*side,0,91,19),(x*.46,-2,134,14),(x*.84,0,153,10),(x,0,z,5)],'ab6036',10)
    for i in range(5):
        a=i*1.257
        stem([(-9,0,41,20),(35*cos(a),32*sin(a),10,14),(69*cos(a),48*sin(a),-4,2)],'915034')
    for x,y,z,r in ([(-94,4,207,82),(84,8,212,90),(-5,12,275,99),(9,-39,188,65)] if not variant else [(-71,12,208,92),(87,4,195,74),(40,16,272,81),(-22,-26,300,65)]):
        crown(x,y,z,r,True)
    finish(['Naranjo','Mandarino'][variant],1)
for x,z,r in [(-38,24,32),(36,20,36),(0,32,49)]:
    crown(x,0,z,r,False)
finish('Zarza',1.45)
for variant in [0,1]:
    for j in range(3):
        x=(j-1)*19
        z=[37,57,43][j]+R(-5,4)
        top=V((x*1.26,-5,z))
        stem([(x*.73,0,-3,1.8),(x*.77+4,0,z*.43,1.5),(x*1.22,-2,z*.8,1.25),(*top,1)],'48852c')
        for s in [-1,1]:
            leaf((x*.81,0,z*.26),(s*16,-4,10),5,pick(greens),4)
        count=7 if variant==0 else 5
        for i in range(count):
            a=2*pi*i/count+j*.4
            leaf(top,(14*cos(a),-3,14*sin(a)),4.9 if not variant else 6.8,(['fff9dd','ffb725','fffdfa'] if not variant else ['fc6881','fff0b0','ff8252'])[j],0,8,.56)
        ball(top+V((0,-4,0)),(5.3,4,5.3),'ffa724' if not variant else 'ffcd38')
    finish(['Margaritas','Amapolas'][variant],3.2)
for i in range(7):
    a=i*2.4
    dx=cos(a)*R(49,79);dy=sin(a)*44;z=R(31,72)
    def point(t):return V((dx*t,dy*t,z*(1.9*t-1.08*t*t)))
    stem([(*point(t/6),1.9-t*.24) for t in range(7)],'91bf37',6)
    for k in range(1,6):
        t=k*.15
        for s in [-1,1]:
            leaf(point(t),(dx*.16+s*(1-t)*16,dy*.16-5,z*.12-s*cos(a)*(1-t)*19),5.5-t*3,pick(['419846','65af34','84c638']),2,6)
    leaf(point(.8),(dx*.29,dy*.29,-6),4,'a2cf42')
finish('Helecho',1.85)
for i in range(22):
    a=i*2.4
    leaf((R(-20,20),R(-9,9),-3),(cos(a)*R(8,28),sin(a)*16,R(12,35)),R(2,4.7),pick(greens),R(2,11),6)
finish('Pasto',2.4)
for i in range(12):
    ball((R(-22,22),R(-8,8),R(0,4)),(R(5,11),R(5,10),R(3,7)),pick(['659832','7eb135','9cc633']),8,5)
for i in range(6):
    leaf((R(-14,14),0,3),(R(-13,13),-4,R(6,16)),3,pick(greens),3,6)
finish('Musgo',2)
# Pack one UV rectangle per curved surface, with a gutter for filtered sampling.
N=2048
boxes=[]
for name,(pieces,detail) in groups.items():
    for idx,(_,_,r) in enumerate(pieces):
        boxes.append((int(10+detail*2.35*r),name,idx))
scale=1.
while True:
    uv={}; x=y=row=0
    for side,name,idx in sorted(boxes,reverse=True):
        w=max(12,int(side*scale))+8
        if x+w>N:x=0;y+=row;row=0
        uv[name,idx]=(x+4,y+4,w-8)
        row=max(row,w);x+=w
    if y+row<=N:break
    scale*=.94
objects=[]
for index,(name,(pieces,detail)) in enumerate(groups.items()):
    verts=[];faces=[];coords=[];colors=[]
    for idx,(rows,h,_) in enumerate(pieces):
        x,y,w=uv[name,idx]
        n=len(rows[0]); k=len(rows)-1
        start=len(verts)
        for row in rows:verts.extend(row)
        for j in range(k):
            for i in range(n):
                a=start+j*n+i;b=start+j*n+(i+1)%n
                faces.append((a,b,b+n,a+n))
                coords.extend([((x+w*u/n)/N,(y+w*v/k)/N) for u,v in [(i,j),(i+1,j),(i+1,j+1),(i,j+1)]])
                colors.append(h)
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    palette=list(dict.fromkeys(colors))
    for h in palette:mesh.materials.append(material(h))
    for p,h in zip(mesh.polygons,colors):
        p.use_smooth=True;p.material_index=palette.index(h)
    layer=mesh.uv_layers.new(name='Luz')
    layer.data.foreach_set('uv',[s for pair in coords for s in pair])
    mesh.update()
    o=bpy.data.objects.new(name,mesh)
    sc.collection.objects.link(o)
    bpy.context.view_layer.objects.active=o
    o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),use_selection=True,export_materials='NONE')
    o.location.x=index*680
    objects.append(o)
    o.select_set(False)
for o in objects:o.select_set(True)
sc.render.engine='CYCLES'
sc.cycles.samples=12
sc.cycles.max_bounces=3
sc.render.bake.margin=3
sc.render.bake.margin_type='EXTEND'
sc.view_settings.view_transform='Khronos PBR Neutral'
sc.render.image_settings.color_mode='RGB'
sc.world=bpy.data.worlds.new('Cielo')
sc.world.use_nodes=True
bg=sc.world.node_tree.nodes.get('Background')
def sun(name,direction,angle):
    l=bpy.data.lights.new(name,'SUN')
    l.angle=math.radians(angle)
    o=bpy.data.objects.new(name,l)
    sc.collection.objects.link(o)
    o.rotation_euler=Vector(direction).to_track_quat('Z','Y').to_euler()
    return l
key=sun('Sol',(-.4,-.61,.695),12)
rim=sun('Borde',(.55,.63,.4),24)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'fuentes'/'Flora.blend'))
bpy.ops.object.join()
targets=[]
for m in mats.values():
    nodes=m.node_tree.nodes
    tex=nodes.new('ShaderNodeTexImage')
    nodes.active=tex
    targets.append(tex)
for night in [False,True]:
    key.energy=.85 if night else 2.65
    key.color=(.2,.43,.98) if night else (1,.88,.68)
    rim.energy=1.45 if night else 1.25
    rim.color=(.18,.71,1) if night else (1,.96,.8)
    bg.inputs[0].default_value=(.052,.137,.41,1) if night else (.53,.71,1,1)
    bg.inputs[1].default_value=.53 if night else .79
    name='FloraLuna' if night else 'FloraSol'
    img=bpy.data.images.new(name,width=N,height=N,alpha=False,float_buffer=True)
    for tex in targets:tex.image=img
    bpy.ops.object.bake(type='COMBINED',use_clear=True)
    img.save_render(filepath=str(out/(name+'.png')),scene=sc)

