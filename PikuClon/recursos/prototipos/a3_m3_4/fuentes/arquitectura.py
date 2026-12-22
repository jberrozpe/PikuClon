from pathlib import Path
import bpy,bmesh,math
from math import sin,cos,pi,tan
from mathutils import Vector,Matrix
out=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
wood='93462c';oak='ba6330';honey='ef9836';gold='ffc343';cream='fff1bd';red='dc5431';teal='209d96';dark='643322';glass='6bddd6'
mats={};parts=[];models=[]
def mat(c):
    if c not in mats:
        m=bpy.data.materials.new(c)
        m.use_nodes=True
        bs=m.node_tree.nodes.get('Principled BSDF')
        bs.inputs[0].default_value=[((int(c[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4)]+[1]
        bs.inputs['Roughness'].default_value=.36 if c in [glass,gold] else .63
        mats[c]=m
    return mats[c]
def piece(rows,c,bevel=0):
    bm=bmesh.new()
    rings=[[bm.verts.new(p) for p in row] for row in rows]
    for a,b in zip(rings,rings[1:]):
        for i in range(len(a)):
            bm.faces.new([a[i-1],a[i],b[i],b[i-1]])
    bm.faces.new(rings[0][::-1]);bm.faces.new(rings[-1])
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    if bevel:
        bmesh.ops.bevel(bm,geom=list(bm.edges),offset=bevel,segments=3,affect='EDGES',clamp_overlap=True)
    for f in bm.faces:f.smooth=True
    parts.append((bm,c))
def box(x,y,z,w,d,h,c,r=1.5):
    piece([[(x+i*w/2,y+j*d/2,z+k*h/2) for i,j in [(-1,-1),(1,-1),(1,1),(-1,1)]] for k in (-1,1)],c,r)
def lathe(x,y,profile,c,ratio=1,wave=0,n=48):
    piece([[(x+r*cos(a),y+ratio*r*sin(a),z+wave*sin(12*a)) for a in [2*pi*i/n for i in range(n)]] for z,r in profile],c)
def ball(x,y,z,r,c):
    lathe(x,y,[(z+r*sin(j*.38),r*cos(j*.38)) for j in range(-4,5)],c,n=14)
def rotate(start,angle,axis='Z',pivot=(0,0,0)):
    m=Matrix.Translation(pivot)@Matrix.Rotation(angle,4,axis)@Matrix.Translation(-Vector(pivot))
    for bm,c in parts[start:]:bm.transform(m)
def pipe(points,r,c,n=8):
    pts=list(map(Vector,points));rows=[]
    for j,p in enumerate(pts):
        d=(pts[min(j+1,len(pts)-1)]-pts[max(j-1,0)]).normalized()
        u=d.cross(Vector((0,1,0)) if abs(d.y)<.9 else Vector((1,0,0))).normalized()
        v=d.cross(u)
        rows.append([p+r*(cos(i*2*pi/n)*u+sin(i*2*pi/n)*v) for i in range(n)])
    piece(rows,c)
def finish(name,offset):
    mesh=bpy.data.meshes.new(name)
    verts=[];faces=[];colors=[]
    for bm,c in parts:
        bm.verts.index_update()
        k=len(verts)
        verts.extend([tuple(v.co) for v in bm.verts])
        for f in bm.faces:
            faces.append(tuple(k+v.index for v in f.verts));colors.append(c)
        bm.free()
    parts.clear()
    mesh.from_pydata(verts,[],faces)
    palette=list(dict.fromkeys(colors))
    for c in palette:mesh.materials.append(mat(c))
    for f,c in zip(mesh.polygons,colors):
        f.use_smooth=True;f.material_index=palette.index(c)
    mesh.uv_layers.new(name='Luz')
    obj=bpy.data.objects.new(name,mesh)
    sc.collection.objects.link(obj)
    bpy.context.view_layer.objects.active=obj
    obj.select_set(True)
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(65),island_margin=.0028,margin_method='FRACTION')
    bpy.ops.object.mode_set(mode='OBJECT')
    bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),use_selection=True,export_materials='NONE')
    obj.location.x=offset
    obj.select_set(False)
    models.append(obj)
def hexagon(x,y,z,r,d,c):
    piece([[(x+r*sin(i*pi/3),yy,z+r*cos(i*pi/3)) for i in range(6)] for yy in (y-d/2,y+d/2)],c,min(2,d*.3))
def door(y,w,h):
    for radius,depth,c in [(w,y,wood),(w*.78,y-7,teal)]:
        path=[(-radius,1),(radius,1)]+[(radius*cos(i*pi/20),h+radius*sin(i*pi/20)) for i in range(21)]
        piece([[(x,dy,z) for x,z in path] for dy in (depth+6,depth-6)],c,2)
    for i in [-2,-1,0,1,2]:
        x=i*w*.26
        top=h+math.sqrt((w*.76)**2-x*x)
        box(x,y-13,top/2,1.3,1.3,top,'167974',.38)
    hexagon(0,y-15,h,w*.42,5,gold)
    hexagon(0,y-18,h,w*.3,3,glass)
    ball(w*.44,y-17,h*.48,w*.15,gold)
    box(0,y-10,3,w*2.35,28,8,'c48757',3)
def window(x,y,z,r):
    hexagon(x,y,z,r,17,wood);hexagon(x,y-10,z,r*.79,6,glass)
    box(x,y-15,z,5,5,r*1.49,cream)
    box(x,y-15,z,r*1.32,5,5,cream)
    box(x,y-7,z-r-3,r*2,28,11,red,4)
    for i in range(-2,3):
        ball(x+i*r*.31,y-16,z-r+4+3*cos(i*3),5,'75b533')
        ball(x+i*r*.31,y-20,z-r+8+3*cos(i*3),3.7,gold if i%2 else 'fff9da')
# Obrador
box(0,0,90,292,231,190,cream,40)
box(0,0,18,302,238,42,oak,16)
box(86,18,266,48,53,133,wood,8)
for z in [297,322]:box(86,18,z,62,65,16,red,5)
box(86,18,330,42,44,4,dark,1)
for z,r,c in [(146,182,'df5932'),(195,153,'fa8827'),(240,110,'ffb52e'),(283,58,'ffcf45')]:
    lathe(0,0,[(z-6,r*.73),(z-4,r*.9),(z+3,r*.97),(z+14,r),(z+26,r*.99),(z+41,r*.9),(z+53,r*.72),(z+56,r*.48)],c,.86,2.1,96)
lathe(0,0,[(335,31),(341,24),(344,6)],gold)
door(-119,43,88)
for x in [-91,91]:window(x,-117,88,34)
for s in [-1,1]:
    start=len(parts);window(0,-146,88,29);rotate(start,s*pi/2)
for i in range(13):
    a=pi*(i+.5)/13
    ball(156*cos(a),-133*sin(a),144,6.6,gold)
finish('Taller',0)
# Molino
lathe(0,0,[(-6,84),(8,86),(25,83),(98,72),(164,65),(189,67)],cream)
for z,r in [(8,88),(72,80),(165,73),(182,88)]:
    lathe(0,0,[(z-6,r-5),(z-4,r),(z+4,r),(z+7,r-5)],oak)
for i in range(8):
    a=(i+.5)*pi/4
    pipe([(r*cos(a),r*sin(a),z) for r,z in [(82,7),(73,88),(65,166)]],4.6,wood)
door(-83,25,40)
for i in range(4):
    start=len(parts);window(0,-69,120,23);rotate(start,i*pi/2)
for z,r,c in [(185,99,'c93d31'),(213,82,red),(238,61,'f37a32'),(260,36,honey)]:
    lathe(0,0,[(z-4,r*.83),(z,r),(z+8,r),(z+23,r*.76),(z+31,r*.54)],c,1,1.3,72)
ball(0,0,291,18,gold)
pipe([(0,0,290),(0,0,329)],3,wood)
piece([[(0,y,329),(45,y,319),(0,y,309)] for y in [-2,2]],teal,1)
pipe([(0,-60,182),(0,-123,182)],13,wood)
finish('Torre',540)
# Aspas con lonas combadas
for i in range(4):
    start=len(parts)
    box(0,0,79,10,12,154,wood,3)
    for j in range(4):
        z=51+24*j
        piece([[(x,depth+dy,z+dz) for dy,dz in [(-2,0),(2,0),(2,22),(-2,22)]] for x,depth in [(3,0),(12,4),(25,5),(38,0)]],cream if j!=3 else gold,1)
    for j in range(5):box(19,-3,50+24*j,43,6,5,oak,1.6)
    box(38,-2,98,4,6,100,oak)
    rotate(start,i*pi/2,'Y')
ball(0,0,0,24,wood)
hexagon(0,-20,0,19,12,gold)
hexagon(0,-27,0,10,6,teal)
finish('Velas',-510)
# Puente en coordenadas del valle
def deck(x):return 425-35*sin(pi*(x-770)/480)
def p(x,h,z):return (x,-z,(570-deck(x)+h)/cos(pi/18)+z*tan(pi/18))
for i in range(16):
    x=785+i*30
    start=len(parts)
    box(*p(x,-10,-127),29.8,194,20,[honey,'ffbb5c','eba049','f8ac52'][i%4],4)
    rotate(start,pi/18,'X',p(x,-10,-127))
    rotate(start,-.221*cos(pi*(x-770)/480),'Y',p(x,-10,-127))
    for z in [-55,-195]:ball(*p(x,0,z),3.3,wood)
    for j in [-7,6]:
        pipe([p(x+j+sin(k*.8+i)*1.25,0,-203+k*13) for k in range(13)],.75,'ca7634',6)
def arch(x):return -42-72*((x-1010)/240)**2
for z in [-189,-53]:
    pipe([p(x,arch(x),z) for x in range(770,1251,10)],16,wood,12)
    pipe([p(x,-23,z) for x in range(770,1251,10)],9,oak)
    for x in range(770,1251,60):
        pipe([p(x,-16,z),p(x,arch(x),z)],9,oak)
        ball(*p(x,arch(x),z+14),5,gold)
for x in range(770,1251,120):
    pipe([p(x,-22,-185),p(x,79,-185)],12,oak,12)
    ball(*p(x,79,-185),15,gold)
    for h in [48,54,60]:
        pipe([p(x+13*cos(j*pi/10),h,-185+13*sin(j*pi/10)) for j in range(21)],3,cream)
    if x<1250:
        for i in [0,1]:
            pipe([p(x+j,57-22*sin(pi*j/120)+2.25*sin(j*.36+i*pi),-181+2.25*cos(j*.36+i*pi)) for j in range(0,121,3)],3.3,[honey,cream][i])
    box(*p(x,-22,-29),26,14,48,oak,4)
    hexagon(x,18,p(x,-22,-29)[2],10,7,gold)
finish('Pasarela',0)
sc.render.engine='CYCLES'
sc.cycles.samples=10
sc.cycles.max_bounces=3
sc.render.bake.margin=4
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
key=sun('Sol',(-.4,-.61,.695),10)
rim=sun('Borde',(.55,.63,.4),24)
key.energy=2.65;rim.energy=1.25
bpy.ops.wm.save_as_mainfile(filepath=str(out/'fuentes'/'Colmenar.blend'))
targets=[]
for m in mats.values():
    nodes=m.node_tree.nodes
    tex=nodes.new('ShaderNodeTexImage')
    nodes.active=tex
    targets.append(tex)
for obj,size in zip(models,[1536,1024,768,1536]):
    bpy.ops.object.select_all(action='DESELECT')
    bpy.context.view_layer.objects.active=obj
    obj.select_set(True)
    for night in [False,True]:
        key.energy=.85 if night else 2.65
        key.color=(.2,.43,.98) if night else (1,.88,.68)
        rim.energy=1.45 if night else 1.25
        rim.color=(.18,.71,1) if night else (1,.96,.8)
        bg.inputs[0].default_value=(.052,.137,.41,1) if night else (.53,.71,1,1)
        bg.inputs[1].default_value=.53 if night else .79
        bs=mats[glass].node_tree.nodes.get('Principled BSDF')
        bs.inputs['Emission Color'].default_value=(1,.39,.045,1)
        bs.inputs['Emission Strength'].default_value=2.3 if night else 0
        name=obj.name+('Luna' if night else 'Sol')
        img=bpy.data.images.new(name,width=size,height=size,alpha=False,float_buffer=True)
        for tex in targets:tex.image=img
        bpy.ops.object.bake(type='COMBINED',use_clear=True)
        img.save_render(filepath=str(out/(name+'.png')),scene=sc)
        print(name,flush=True)

