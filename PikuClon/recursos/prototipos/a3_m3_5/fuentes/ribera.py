import bpy, math
from math import sin,cos,pi
def construir(fichero,glb):
    scene=bpy.data.scenes.new("A3-M3.5 · Salto del Colmenar")
    scene.render.engine='CYCLES'
    def grid(name,n,m,point,color):
        verts=[];faces=[];uv=[]
        for j in range(m+1):
            for i in range(n+1):
                u=i/n;v=j/m
                x,h,d=point(u,v)
                verts.append((x,-d,h))
                uv.append((u,1-v))
                if i and j:
                    k=len(verts)-1
                    faces.append((k-n-2,k-1,k,k-n-1))
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(verts,[],faces)
        layer=mesh.uv_layers.new(name='Corriente')
        for loop in mesh.loops:layer.data[loop.index].uv=uv[loop.vertex_index]
        for face in mesh.polygons:face.use_smooth=True
        mat=bpy.data.materials.new(name)
        mat.use_nodes=True
        bs=next(node for node in mat.node_tree.nodes if node.type=='BSDF_PRINCIPLED')
        bs.inputs[0].default_value=(*color,1)
        bs.inputs[2].default_value=.22
        mesh.materials.append(mat)
        mesh.update()
        obj=bpy.data.objects.new(name,mesh)
        scene.collection.objects.link(obj)
    def rio(u,v):
        x=-600+3400*u
        d=23+v*1530
        return x,-252+1.6*sin(.018*x+.052*d)+.8*cos(.043*x-.035*d),d
    grid('Rio35',204,94,rio,(.014,.39,.45))
    grid('Poza35',74,42,lambda u,v:(704+592*u,-242+2*sin(31*u+24*v),-635+v*450),(.02,.53,.58))
    def salto(u,t,center,width,depth,offset):
        x=center+width*(u-.5)*(1+.17*t*t)+4*sin(t*5+offset)+2.4*sin(u*15+t*7)
        h=225-491*t*t+3.4*cos(11*u+offset)*(1-t)
        z=depth+148*t-34*t*t+7*sin(13*u+offset)+3*sin(38*u+2*t)+13*sin(pi*u)
        return x,h,z
    for j,(center,width,depth) in enumerate([(991,297,-624),(873,53,-589),(962,102,-603),(1086,88,-590),(1140,27,-580)]):
        grid('Salto35_'+str(j),88 if not j else 24,54,lambda u,v:salto(u,v,center,width,depth,j*1.72),(.09+.065*j,.6+.07*j,.86))
    # Masa de espuma ondulada en la base de la caída.
    def boil(u,v):
        x=805+385*u
        r=(16+8*sin(33*u)+6*cos(57*u)+3*sin(131*u))*sin(pi*u)**.38
        return x,-242+r*sin(pi*v),-535+v*164+13*cos(24*u)
    grid('Remanso35',108,16,boil,(.74,.94,1.))
    bpy.data.libraries.write(str(fichero),{scene},fake_user=True)
    with bpy.context.temp_override(scene=scene,view_layer=scene.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_materials='NONE',export_format='GLB',export_apply=False)
    print("Escena de agua creada",scene.name)

from pathlib import Path
base=Path(__file__).resolve().parent
construir(base/'Ribera.blend',base.parent/'Agua.glb')
