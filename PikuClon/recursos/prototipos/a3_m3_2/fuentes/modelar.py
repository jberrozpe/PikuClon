from pathlib import Path
base=Path(__file__).resolve().parents[1]
blend=str(base/'fuentes'/'Terrazas.blend')
glb=str(base/'Terrazas.glb')
import bpy, math, random
from math import sin,cos,pi,sqrt,tan
old=bpy.context.window.scene
scene=bpy.data.scenes.new("RiberaM32")
bpy.context.window.scene=scene
colors=['579d35','89c538','a9d943','ffcf75','f5b961','b8e539','8cce32','77b535','539032','904827','cd8548','ba7040','985035','6f3927']
materials=[]
for i,h in enumerate(colors):
    m=bpy.data.materials.new('Colina%02d'%i)
    m.use_nodes=True
    bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
    bs.inputs[0].default_value=[((int(h[j:j+2],16)/255+.055)/1.055)**2.4 for j in (0,2,4)]+[1]
    bs.inputs[2].default_value=.82
    materials.append(m)
def ease(t):
    t=max(0,min(1,t))
    return t*t*(3-2*t)
def p(x,y,z):
    return (x,-z,(570-y)/cos(pi/18)+z*tan(pi/18))
def perfil(x,q):
    if q==0:
        y=570+39*sum(ease((x-a+7)/19) for a in range(440,881,110))-44*max(0,min(1,(x-1460)/290))
        return y,1100
    if q==1:
        return 497-72*(.5-.5*cos(pi*(x-445)/325)),588+85*sin((x-445)*pi/325)
    return 425-198*(.5-.5*cos(pi*min(1,(x-1250)/650))),638-130*sin(pi*min(1,(x-1250)/852))+16*sin(x*.016)
def bank(q,start,end,box):
    verts=[];faces=[];idx=[];uv=[]
    n=int((end-start)/3)
    for i in range(n+1):
        u=i/n;x=start+(end-start)*u
        y,bottom=perfil(x,q)
        edge=sin(x*.018)+.42*cos(x*.055)
        z=(80 if q==0 else -25)+12*edge
        sway=sin(x*.009)+.45*sin(x*.021)
        path=(-37 if q==0 else -137)+14*sway
        width=43+5*sin(x*.023)
        bulge=(.5+.5*cos(x*.102+.45*sin(x*.039)+.67*sin(.057*x)))**.34
        h=bottom-y
        r=min(1.,h/120)
        drape=(33+12*bulge+2.3*sin(x*.046))*r
        # Depth, height below the path, material to the next ring
        rings=[(-372,-35+4*edge,0),(-257,-30+3*edge,1),(path-width-10,-19+2*sway,2),
           (path-width,-13+1.6*sway,4),(path-width+9,-11+sway,3),(path+width-9,-.6+sway,4),
           (path+width,1+sway,5),(z-30,1+2*edge,5),(z-12,4,6),(z+3,10,6),
           (z+9+4*bulge,drape*.53,7),(z+10+7*bulge,drape*.74,7),(z+7+4*bulge,drape*.92,8),
           (z-3,drape,8),(z-17,drape-3,9),(z-30,drape-10,9),
           (z-33,drape+4,10),(z-32+7*edge,.21*h+29+6*edge,10),
           (z-29+12*sway,.43*h+16+6*sin(x*.046),11),(z-32+8*edge,.62*h+10*sin(x*.028),11),
           (z-41+7*sway,.81*h+5*edge,12),(z-55,h-11,12),(z-78,h,13),(-295,h+18,13)]
        v=[0,.084,.144,.161,.178,.249,.265,.294,.31,.324,.344,.362,.377,.389,.405,.42,.44,.55,.66,.76,.85,.908,.934,1.]
        w=len(rings)
        for j,(depth,dy,c) in enumerate(rings):
            # Round the exposed ends without moving the path centre.
            a=0
            if q>0:
                a=(max(0,1-i/32)**2-max(0,1-(n-i)/32)**2)*(max(0,dy-5)*.24+max(0,depth-z+44)*.14)
            if q==1 and i>n-32:
                a=(max(0,1-(n-i)/32)**2)*min(25,max(0,dy-24)*.38)
            if q==2 and i<32:
                a=-(max(0,1-i/32)**2)*min(22,max(0,dy-24)*.33)
            verts.append(p(x+a,y+dy,depth))
            uv.append((box[0]+u*box[2],box[1]+(1-v[j])*box[3]))
            if i and j<w-1:
                k=i*w+j
                faces.append((k-w,k-w+1,k+1,k))
                idx.append(c)
    mesh=bpy.data.meshes.new('Terraza'+str(q))
    mesh.from_pydata(verts,[],faces)
    layer=mesh.uv_layers.new(name='Luz')
    for m in materials:mesh.materials.append(m)
    for face,c in zip(mesh.polygons,idx):
        face.use_smooth=True
        face.material_index=c
        for k in face.loop_indices:layer.data[k].uv=uv[mesh.loops[k].vertex_index]
    mesh.update()
    obj=bpy.data.objects.new('Terraza'+str(q),mesh)
    scene.collection.objects.link(obj)
bank(0,-130,2380,(.009,.009,.982,.518))
bank(1,445,770,(.009,.55,.221,.436))
bank(2,1250,2380,(.248,.55,.743,.436))
bpy.ops.export_scene.gltf(filepath=glb,export_format='GLB',use_active_scene=True,export_yup=True,export_animations=False,export_cameras=False,export_lights=False)
bpy.data.libraries.write(blend,{scene})
bpy.context.window.scene=old