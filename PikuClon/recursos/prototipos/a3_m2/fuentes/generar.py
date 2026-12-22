from pathlib import Path
base=Path(__file__).resolve().parents[1]
blend=str(base/'fuentes'/'Garganta.blend')
glb=str(base/'Garganta.glb')
import bpy, math, random
from math import sin,cos,pi,sqrt
from mathutils import Vector
old=bpy.context.window.scene
scene=bpy.data.scenes.new("GargantaM2")
bpy.context.window.scene=scene
rng=random.Random(44)
R=rng.uniform
mats={}
def mat(c):
    if c not in mats:
        m=bpy.data.materials.new('Garganta_'+c)
        m.use_nodes=True
        bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=[((int(c[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4)]+[1]
        bs.inputs[2].default_value=.65
        mats[c]=m
    return mats[c]
verts=[]; faces=[]; colors=[]
def finish(name):
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    cs=list(dict.fromkeys(colors))
    for c in cs:mesh.materials.append(mat(c))
    for f,c in zip(mesh.polygons,colors):
        f.material_index=cs.index(c)
        f.use_smooth=True
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(obj)
    verts.clear();faces.clear();colors.clear()
# x, screen y and camera depth, compensate the 10 degree pitch
def pt(x,y,z):
    return (x,-z,(570-y)/cos(pi/18)+z*math.tan(pi/18))
def strip(rows,palette):
    k=len(verts);w=len(rows[0])
    for row in rows:verts.extend(row)
    for i in range(len(rows)-1):
        for j in range(w):
            a=k+i*w+j;b=k+i*w+(j+1)%w
            faces.append((a,a+w,b+w,b))
            colors.append(palette[j%len(palette)])
    faces.extend([tuple(k+j for j in range(w)),tuple(len(verts)-1-j for j in range(w))])
    colors.extend([palette[0],palette[0]])
def ball(x,y,z,a,b,d,c,rot=0,n=12):
    rows=[]
    for j in range(9):
        t=pi*(j/8-.5)*.995
        row=[]
        for i in range(n):
            u=i*2*pi/n
            xx=a*cos(t)*cos(u);yy=b*sin(t)
            row.append(pt(x+xx*cos(rot)-yy*sin(rot),y+yy*cos(rot)+xx*sin(rot),z+d*cos(t)*sin(u)))
        rows.append(row)
    strip(rows,[c])
def rope(points,c):
    rows=[]
    for j,(x,y,z,r) in enumerate(points):
        p=points[max(0,j-1)];q=points[min(len(points)-1,j+1)]
        angle=math.atan2(q[1]-p[1],q[0]-p[0])
        rows.append([pt(x-r*sin(angle)*cos(i*pi/6),y+r*cos(angle)*cos(i*pi/6),z+r*sin(i*pi/6)) for i in range(12)])
    strip(rows,[c])
def low(x):
    return 570+195*(.5-.5*cos(pi*max(0,min(1,(x-385)/540))))-44*max(0,min(1,(x-1460)/290))
def left(x):return 497-72*(.5-.5*cos(pi*(x-445)/325))
def right(x):return 425-198*(.5-.5*cos(pi*min(1,(x-1250)/650)))
def deck(x):return 425-35*sin(pi*(x-770)/480)
def bank(a,b,top,bot,depth):
    rows=[]
    for i in range(81):
        x=a+(b-a)*i/80
        y=top(x);h=bot(x)-y;z=depth+4*sin(x*.057)
        rows.append([pt(x,y+dy,w) for dy,w in [(12,-309),(0,-198),(0,-110),(0,z-42),(3,z-16),(11,z),(23,z+2),(32+5*sin(x*.047),z-6),(31,z-21),(h*.52,z-15),(h-20,z-27),(h,z-54),(h+7,-249)]])
    strip(rows,['6db840','99ce3f','fbd277','b4de44','99d33e','68b637','508638','844630','c98144','b8633e','85412d','552c31','91553a'])
    for i in range(a+10,b,19):
        h=bot(i)-top(i)
        ball(i,top(i)+21,depth-7,R(14,32),R(9,22),9,'7DC639',R(-.27,.27))
        if h>83:
            ball(i,top(i)+R(49,h-15),depth-17,R(5,16),R(4,10),7,rng.choice(['894731','dc9554','edab63']),R(-.5,.5))
    for x in range(a+60,b-20,122):
        h=bot(x)-top(x)
        if h>127:
            ball(x,top(x)+h*.65,depth-22,R(34,68),min(h*.28,73),25,rng.choice(['ae7052','947068','bc8061']),R(-.55,.55))
bank(-250,2480,low,lambda x:1120,66)
bank(445,770,left,lambda x:565+108*sin((x-445)*pi/325),-38)
bank(1250,2480,right,lambda x:600-135*sin(pi*min(1,(x-1250)/825))+17*sin(x*.019),-40)
finish('Ribera')
# supporting timbers, honey-coloured deck and railing
for i in range(16):
    x=785+30*i
    rows=[]
    for dx,sh in [(-15,5),(-13,1),(-9,0),(9,0),(13,1),(15,5)]:
        rows.append([pt(x+dx,deck(x+dx)+y,z) for y,z in [(sh,-207),(sh,-42),(6,-34),(21,-34),(27-sh,-42),(27-sh,-207)]])
    strip(rows,[['ed9c47','ffc360','db7832'][i%3]])
for z in [-190,-61]:
    rope([(x,deck(x)+34+67*((x-1010)/240)**4,z,15) for x in range(760,1261,10)],'873f29')
    for x in range(770,1251,60):
        rope([(x,deck(x)+17,z,8),(x,deck(x)+36+67*((x-1010)/240)**4,z,8)],'ad592a')
for x in range(770,1251,120):
    y=deck(x)
    rope([(x,y+18,-163,14),(x,y-76,-163,12)],'b5632a')
    ball(x,y-78,-163,15,15,15,'ffba31')
    ball(x,y+13,-29,6,6,5,'ffd665')
    if x<1250:
        rope([(x+j,deck(x+j)-59+17*sin(pi*j/120),-159,4) for j in range(0,121,10)],'ffdb92')
finish('Puente')
for x in [1410,1640,1945,2090]:
    for s in [-1,1]:
        rope([(x, right(x)+14,-44,17),(x+12*s,right(x)+62,-34,14),(x+s*57,right(x)+99,-36,10),(x+s*68,right(x)+146,-47,3)],'904627')
for x in [1350,1460,1580,1700,1800,1900,2010,2110,2240]:
    ball(x,612,-364,155,222,102,rng.choice(['5c3344','492c41','724050']),R(-.6,.6))
for x,y in [(1280,575),(1350,535),(1430,510),(1550,479),(1670,455),(1800,478),(1900,510),(2000,525),(2100,553),(2200,590)]:
    ball(x,y,-144,105,73,109,rng.choice(['8e5142','78433f','a26046']),R(-.5,.5))
finish('Gruta')
# fruit tree local ground origin
rope([(0,570,0,39),(-22,504,0,32),(-5,448,1,25),(39,391,0,19),(53,342,0,7)],'96502f')
rope([(-13,465,0,22),(-72,422,0,16),(-94,397,0,5)],'ab5d32')
for x,y,r in [(-96,360,87),(-13,305,105),(98,332,93),(12,367,74)]:
    for j in range(8):
        a=j*2*pi/8
        ball(x+cos(a)*r*.56,y+sin(a)*r*.52,R(-38,45),r*.62,r*.58,r*.61,rng.choice(['58ab3b','86c92c','6dbd36','a5d939']))
    for j in range(3):
        xx=x+R(-54,54);yy=y+R(-37,54)
        ball(xx,yy,103,12,14,12,'ff7527')
        ball(xx+6,yy-14,103,8,4,6,'458a32',-.51)
finish('Frutal')
# Blender recalculate outward winding of all islands
import bmesh
for o in scene.objects:
    bm=bmesh.new();bm.from_mesh(o.data)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(o.data);bm.free()
bpy.ops.export_scene.gltf(filepath=glb,export_format='GLB',use_active_scene=True,export_yup=True,export_animations=False,export_cameras=False,export_lights=False)
bpy.data.libraries.write(blend,{scene})
bpy.context.window.scene=old