from pathlib import Path
base=Path(__file__).resolve().parents[1]
blend=str(base/'fuentes'/'Vista.blend')
glb=str(base/'Vista.glb')
import bpy, math, random
from math import sin,cos,pi,sqrt
from mathutils import Vector
old=bpy.context.window.scene
scene=bpy.data.scenes.new("RiberaPerspectiva")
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
    name='Vista_'+name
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
    return 570+39*sum(x>=a for a in [440,550,660,770,880])-44*max(0,min(1,(x-1460)/290))
def left(x):return 497-72*(.5-.5*cos(pi*(x-445)/325))
def right(x):return 425-198*(.5-.5*cos(pi*min(1,(x-1250)/650)))
def deck(x):return 425-35*sin(pi*(x-770)/480)
def bank(a,b,top,bot,depth):
    rows=[]
    for x in sorted(set(list(range(a,b+1,9))+[b]+([v+j for v in [440,550,660,770,880] for j in [-5,-1,0,4]] if a<0 else []))):
        y=top(x);h=bot(x)-y;z=depth+7*sin(x*.057)+8*cos(x*.021)
        rows.append([pt(x,y+dy,w) for dy,w in [(-43,-309),(-32,-198),(-19,-110),(1,z-42),(7,z-16),(15,z),(23,z+2),(32+5*sin(x*.047),z-6),(31,z-21),(h*.42+8*sin(x*.029),z-19+7*cos(x*.019)),(h*.71+12*sin(x*.024),z-27),(h-20,z-36),(h,z-54),(h+7,-249)]])
    strip(rows,['6db840','99ce3f','fbd277','b4de44','99d33e','68b637','508638','844630','c4884e','b47045','96503b','85412d','552c31','91553a'])
    for i in range(a+10,b,19):
        h=bot(i)-top(i)
        ball(i,top(i)+21,depth-7,R(14,32),R(9,22),9,'7DC639',R(-.27,.27))
        if h>83:
            ball(i,top(i)+R(49,h-15),depth-17,R(5,16),R(4,10),7,rng.choice(['894731','dc9554','edab63']),R(-.5,.5))
    for i in range(a+25,b-10,15):
        if a<0 and i>370 and i<920 and (i-440)%110<16: continue
        if R(0,1)<.47:continue
        for j in range(4):
            x=i+R(-7,7);y=top(x)
            h=R(5,19)
            rope([(x,y+12,depth-10,3.8),(x+R(-4,4),y+5,depth-8,3),(x+R(-10,10),y-h,depth-8,.4)],rng.choice(['6ca933','a8d83a','97ce35']))
    for x in []:
        h=bot(x)-top(x)
        if h>127:
            ball(x,top(x)+h*.65,depth-22,R(34,68),min(h*.28,73),25,rng.choice(['ae7052','947068','bc8061']),R(-.55,.55))
bank(-250,2480,low,lambda x:1120,66)
bank(445,770,left,lambda x:565+108*sin((x-445)*pi/325),-38)
bank(1250,2480,right,lambda x:600-135*sin(pi*min(1,(x-1250)/825))+17*sin(x*.019),-40)
finish('Ribera')
# supporting timbers, honey-coloured deck and railing
for i in range(12):
    x=790+40*i
    rows=[]
    for dx,sh in [(-19.9,8),(-18,3),(-13,0),(13,0),(18,3),(19.9,8)]:
        rows.append([pt(x+dx,deck(x+dx)+y,z) for y,z in [(sh-26,-224),(sh+2,-39),(9,-32),(25,-32),(33-sh,-42),(9-sh,-224)]])
    strip(rows,[['e99643','f9ba61','efa452'][i%3],'d47831','bd6029','804222','7c3821','a85522'])
    for j in [-11,9]:
        rope([(x+j+sin(k*1.6+i)*1.4,deck(x+j)-21+3*k,-198+18*k,1.05) for k in range(8)],'bf702d')
for z in [-190,-61]:
    rope([(x,deck(x)+34+67*((x-1010)/240)**4,z,15) for x in range(760,1261,10)],'873f29')
    for x in range(770,1251,60):
        rope([(x,deck(x)+17,z,8),(x,deck(x)+36+67*((x-1010)/240)**4,z,8)],'ad592a')
for x in range(770,1251,120):
    y=deck(x)
    rope([(x,y+18,-163,14),(x,y-76,-163,12)],'b5632a')
    ball(x,y-78,-163,15,15,15,'ffba31')
    ball(x,y+16,-24,8,8,5,'ffdd84')
    for j in range(3):
        rope([(x+14*cos(k*pi/10),y-44-5*j,-163+14*sin(k*pi/10),3.2) for k in range(21)],'ffdf91')
    if x in (770,1010,1250):
        rope([(x,y-8,-31,17),(x,y+39,-31,17)],'e78b23')
        ball(x,y+17,-11,8,8,6,'ffe170')
    if x<1250:
        rope([(x+j,deck(x+j)-59+17*sin(pi*j/120),-159,4) for j in range(0,121,10)],'ffdb92')
for x in range(770,1250,120):
    for j in range(2):
        rope([(x+k,deck(x+k)-57+22*sin(k*pi/120)+2.5*sin(k*.53+j*pi),-146+2*cos(k*.53+j*pi),3) for k in range(0,121,3)],['ba742d','fff0b0'][j])
finish('Puente')
for x in [1337,1567,1840,2120]:
    for s in [-1,1]:
        pts=[]
        for i in range(18):
            t=i/17
            xx=x+s*(83*t*t+18*sin(t*7))
            yy=right(x)+19+t*(124+48*sin(x))
            pts.append((xx,yy,-37+9*sin(t*6),19*(1-t)+1))
        rope(pts,'96522f')
        rope([(a+4,b,c+9,d*.35) for a,b,c,d in pts],'b56839')
        a,b,c,d=pts[9]
        rope([(a,b,c,8),(a+24*s,b+15,c,6),(a+33*s,b+36,c,4),(a+69*s,b+51,c,1)],'804328')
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
for i in range(106):
    u=R(0,2*pi);r=R(.42,1.04)
    x=158*cos(u)*r;y=336+97*sin(u)*r
    ball(x,y,89+R(-19,12),R(9,18),R(5,12),8,rng.choice(['548e26','79b634','97ca31','aecf36','4e9a29']),u+R(-1,1),8)
for i in range(4):
    rope([(0,522,-3,19),(-14+i*10,554,2,14),(-68+45*i,569,18,3)],'844128')
finish('Frutal')
# Irregular softened rock, local origin at ground
for j in range(3):
    x,y,a,b,d=[(0,551,55,44,41),(-38,560,26,27,28),(39,563,27,25,30)][j]
    rows=[]
    for t,sz in [(-1.,.18),(-.88,.62),(-.53,.91),(-.35,1.),(.35,.91),(.61,.73),(.73,.43)]:
        row=[]
        for i in range(12):
            u=i*pi/6
            r=sz*(1+.1*sin(u*3+j)+.08*cos(u*5))
            row.append(pt(x+a*(r*cos(u)+.22*t),y+b*(t+.13*sin(2*u+j)*sz+.05*cos(3*u)),d*r*sin(u)))
        rows.append(row)
    strip(rows,[['9f7a68','836257','b08971'][j]])
for i in range(9):
    u=R(0,2*pi)
    ball(-14+cos(u)*19,511+sin(u)*3,8+sin(u)*12,R(7,15),R(3,8),9,rng.choice(['92ad33','709332','839834']),-.12)
finish('Piedra')
for k in range(8):
    u=k*.87
    x=R(-18,18);h=R(37,76)
    rows=[]
    for j in range(8):
        t=j/7; r=sin(pi*t)*11+.3
        xx=x+t*cos(u)*70; yy=570-h*sin(t*2.15)
        rows.append([pt(xx+r*cos(i*pi/4),yy+cos(u)*r*cos(i*pi/4),sin(u)*t*54+r*.4*sin(i*pi/4)) for i in range(8)])
    strip(rows,[['448833','6caa38','84bc37'][k%3]])
    rope([(x+t*cos(u)*70,570-h*sin(t*2.15),sin(u)*t*54+2,1.1) for t in [i/7 for i in range(8)]],'aac749')
finish('Helecho')
for k in range(13):
    theta=2*pi*k/13
    x=R(-18,18);h=R(18,54);w=R(6,14)
    rows=[]
    for t,r in [(0,.12),(.25,.68),(.52,1),(.78,.69),(1,.05)]:
        xx=x+t*h*cos(theta)*.95; yy=570-h*(t*1.4-t*t*.47)
        rows.append([pt(xx+w*r*cos(i*pi/4),yy+w*r*cos(i*pi/4)*cos(theta)*.5,10*sin(theta)+w*r*.38*sin(i*pi/4)+t*t*18) for i in range(8)])
    strip(rows,[['498d2f','66ad38','9cca32','397737'][k%4]])
for j in range(3):
    x=-18+j*19;y=R(513,546)
    rope([(x,570,3,2),(x,y,4,1.4)],'4c8b34')
    for i in range(6):
        u=i*pi/3
        ball(x+8*cos(u),y+8*sin(u),4,7,5,4,'fff9da' if j!=1 else 'ffb12b',u)
    ball(x,y,10,6,6,4,'ff862b')
finish('Mata')
# Blender recalculate outward winding of all islands
import bmesh
for o in scene.objects:
    bm=bmesh.new();bm.from_mesh(o.data)
    bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
    bm.to_mesh(o.data);bm.free()
bpy.ops.export_scene.gltf(filepath=glb,export_format='GLB',use_active_scene=True,export_yup=True,export_animations=False,export_cameras=False,export_lights=False)
bpy.data.libraries.write(blend,{scene})
bpy.context.window.scene=old