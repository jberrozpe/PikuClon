import bpy, math, random
from math import sin,cos,pi,tan
def construir(fichero,glb):
    scene=bpy.data.scenes.new("A3-M3.6 · Gruta del Colmenar")
    scene.render.engine='CYCLES'
    rng=random.Random(360)
    R=rng.uniform
    pal={'Fondo36':'504064','Boveda36':'97614f','Cobre36':'c88256','Raiz36':'82442f','Violeta36':'76516a','Pizarra36':'574766','Musgo36':'84ad43','Caliza36':'cc996d','Cristal36':'55ddee','Puntas36':'bbfff2','Ambar36':'ffb339','Tallo36':'e5ba94','Seta36':'6afcff','Polen36':'fff9c9'}
    data={name:([],[],[]) for name in pal}
    def pt(x,y,z):
        return (x,-z,(570-y)/cos(pi/18)+z*tan(pi/18))
    def skin(name,rows,loop=True,caps=True):
        verts,faces,uv=data[name]
        start=len(verts);w=len(rows[0]);h=len(rows)
        for j,row in enumerate(rows):
            verts.extend(row)
            uv.extend([(i/w,1-j/(h-1)) for i in range(w)])
        for j in range(h-1):
            for i in range(w if loop else w-1):
                a=start+j*w+i;b=start+j*w+(i+1)%w
                faces.append((a,b,b+w,a+w))
        if caps:
            faces.extend([tuple(start+i for i in reversed(range(w))),tuple(start+(h-1)*w+i for i in range(w))])
    def ring(name,profile,n=14,rough=0):
        phase=R(0,6)
        rows=[]
        for x,y,z,a,b in profile:
            row=[]
            for i in range(n):
                u=2*pi*i/n
                k=1+rough*(.6*cos(3*u+phase)+.4*sin(5*u))
                row.append(pt(x+a*cos(u)*k,y+a*.28*rough*cos(2*u+phase),z+b*sin(u)*k))
            rows.append(row)
        skin(name,rows)
    def stone(name,x,y,z,w,h,d,lean=0):
        ring(name,[(x+lean*t,y+h*t,z,w*s,d*s) for t,s in [(-1,.38),(-.92,.74),(-.62,.94),(-.2,1),(.48,.97),(.85,.76),(1,.39)]],16,.14)
    def floor(x):return 765-44*max(0,min(1,(x-1460)/290))
    def roof(x):return 638-130*sin(pi*max(0,min(1,(x-1250)/852)))+16*sin(x*.016)
    # Concha continua y tres arcos de profundidad escalonada.
    rows=[]
    for i in range(99):
        x=1230+i*11
        y=roof(x)
        rows.append([pt(x,yy+sin(.024*x)*7,z+15*sin(.031*x+.012*yy)) for yy,z in [(y-84,-19),(y-9,-67),(y+5,-149),(y-17,-244),(y-38,-366),(y-23,-472),(y+18,-579),(y+93,-642),(y+166,-637),(825,-523)]])
    skin('Fondo36',rows,False,False)
    for layer,z in enumerate([-492,-319,-122]):
        x=1253
        while x<2290:
            w=R(49,92)
            name=['Pizarra36','Violeta36','Boveda36'][layer]
            stone(name,x,roof(x)-47+R(-15,8),z,w,68+R(0,16),104,R(-16,16))
            if layer!=2:
                stone(name,x,floor(x)-12,z,w,R(64,156),84,R(-23,23))
            x+=w*1.35
    for x in [1287,1418,1555,1782,1865,1995,2187,2250]:
        y=roof(x)
        stone('Cobre36',x,y-38,-63,68,57,51,13)
        for j in range(3):
            px=x+R(-39,39)
            h=min(R(31,93),floor(px)-roof(px)-84)
            z=R(-230,-124)
            ring('Caliza36' if j==0 else 'Boveda36',[(px+9*t,y-14+t*h,z,r,r*.86) for t,r in [(0,24),(.22,16),(.54,10),(.91,4),(1,1)]],10,.17)
    for x in [1305,1506,1812,1990,2224]:
        y=roof(x)-68
        for sign in [-1,1]:
            ring('Raiz36',[(x+sign*(t*t*72+12*sin(t*7)),y+t*R0,-37-12*sin(t*5),17*(1-t)+1,13*(1-t)+1) for R0 in [R(108,158)] for t in [i/16 for i in range(17)]])
    # Repisa con cubierta vegetal, superficie a la cota 642 del juego.
    ring('Boveda36',[(1718,y,-84,a,b) for y,a,b in [(638,100,54),(651,115,68),(668,112,65),(695,84,66),(751,102,77)]],36,.046)
    ring('Musgo36',[(1718,y,-80,a,b) for y,a,b in [(639,103,63),(642,114,74),(650,116,75),(658,101,67)]],36,.035)
    for i in range(16):
        x=1619+13*i
        stone('Musgo36',x,650,-19,10,R(6,16),9)
    for x in [1324,1430,1570,1824,1966,2220]:
        y=floor(x)-13
        for j in range(5):
            dx=R(-29,29);h=R(33,96);w=R(6,15);z=R(-183,-124)
            ring('Cristal36',[(x+dx+t*dx*.76,y-h*t,z+6*t,w*r,w*r) for t,r in [(0,.68),(.18,1),(.73,.88),(.86,.61),(1,.04)]],6)
    for x in [1340,1385,1530,1840,1880,1950]:
        for j in range(3):
            px=x+[-15,0,17][j];z=R(-103,-60);y=floor(px)-5
            h=R(44,61) if j==1 else R(18,34)
            r=h*.41
            ring('Tallo36',[(px+5*sin(t*pi),y-t*h,z,h*w,h*w) for t,w in [(0,.17),(.35,.11),(.81,.08),(1,.14)]],10)
            ring('Seta36',[(px,y-h+r*t,z,r*k,r*k) for t,k in [(-.64,.18),(-.51,.59),(-.22,.92),(0,1),(.1,.94),(.17,.5)]],22)
            for s in [-.48,0,.49]:stone('Puntas36',px+s*r,y-h-r*.27,z+r*.86,1.9,1.5,1.7)
    for x in [1480,1930]:
        for y,r in [(577,15),(620,12)]:
            ring('Ambar36',[(x,y+t,-65,r*k,r*k) for t,k in [(-5,.61),(-2,1),(3,.99),(5,.65)]],12)
        for sign in [-1,1]:
            ring('Raiz36',[(x+sign*dx,y,-60,2,2) for dx,y in [(9,578),(15,590),(15,606),(9,620)]],8)
    for name,(verts,faces,uv) in data.items():
        if not verts:continue
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(verts,[],faces)
        layer=mesh.uv_layers.new(name='Relieve')
        for loop in mesh.loops:layer.data[loop.index].uv=uv[loop.vertex_index]
        for face in mesh.polygons:face.use_smooth=name!='Cristal36'
        color=pal[name]
        mat=bpy.data.materials.new(name)
        mat.use_nodes=True
        bs=next(n for n in mat.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=[(int(color[k:k+2],16)/255)**2.2 for k in (0,2,4)]+[1]
        mesh.materials.append(mat)
        mesh.update()
        obj=bpy.data.objects.new(name,mesh)
        scene.collection.objects.link(obj)
    bpy.data.libraries.write(str(fichero),{scene},fake_user=True)
    with bpy.context.temp_override(scene=scene,view_layer=scene.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_format='GLB',export_apply=False)

from pathlib import Path
base=Path(__file__).resolve().parent
construir(base/'Gruta.blend',base.parent/'Gruta.glb')
