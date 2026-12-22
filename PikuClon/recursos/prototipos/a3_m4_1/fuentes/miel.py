import bpy,bmesh,math
from math import pi,sin,cos
from mathutils import Matrix,Vector
def construir(fichero,glb):
    sc=bpy.data.scenes.new('A3-M4.1 · Miel y la rueda solar')
    sc.render.engine='CYCLES'
    colors={}; parts=[]
    def mat(c):
        if c not in colors:
            m=bpy.data.materials.new('Esmalte_'+c)
            m.use_nodes=True
            bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
            bs.inputs[0].default_value=[((int(c[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4)]+[1]
            bs.inputs[2].default_value=.31 if c in ['ffc136','ffdd72'] else .61
            colors[c]=m
        return colors[c]
    def ball(x,y,z,a,b,d,c,rot=0,n=16):
        bm=bmesh.new()
        bmesh.ops.create_uvsphere(bm,u_segments=n,v_segments=12,radius=1)
        bm.transform(Matrix.Translation((x,y,z))@Matrix.Rotation(rot,4,'Y')@Matrix.Diagonal((a,b,d,1)))
        parts.append((bm,c,True))
    def lathe(profile,c,n=32,teeth=False):
        bm=bmesh.new()
        rows=[]
        for r,y in profile:
            ring=[]
            for i in range(n):
                u=i*2*pi/n
                radius=r+([0,0,1,6,6,6,1,0][i%8] if teeth and r>20 else 0)
                ring.append(bm.verts.new((radius*cos(u),y,radius*sin(u))))
            rows.append(ring)
        for a,b in zip(rows,rows[1:]+rows[:1]):
            for i in range(n):bm.faces.new([a[i-1],a[i],b[i],b[i-1]])
        bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces))
        parts.append((bm,c,True))
    def finish(name,offset=0):
        vertices=[];faces=[];pigments=[]
        mesh=bpy.data.meshes.new(name)
        for bm,c,smooth in parts:
            k=len(vertices);bm.verts.index_update()
            vertices.extend(tuple(v.co) for v in bm.verts)
            for f in bm.faces:
                faces.append(tuple(k+v.index for v in f.verts));pigments.append(c)
            bm.free()
        parts.clear()
        mesh.from_pydata(vertices,[],faces)
        palette=list(dict.fromkeys(pigments))
        for c in palette:mesh.materials.append(mat(c))
        for p,c in zip(mesh.polygons,pigments):p.material_index=palette.index(c);p.use_smooth=True
        mesh.update()
        obj=bpy.data.objects.new(name,mesh)
        sc.collection.objects.link(obj)
        obj.location.x=offset
        return obj
    dark='392535';cream='fff2c9';gold='ffc136';teal='209d93';bronze='b75820'
    for s in [-1,1]:
        ball(s*12,-2,6,10,12,6,dark)
        ball(s*25,1,32,8,9,16,gold,-s*.38)
        ball(s*30,-3,25,7,8,7,dark)
    ball(0,0,33,26,22,27,teal,n=26)
    ball(0,-17,30,17,7,19,cream)
    ball(0,-23,27,11,3,7,'ee773a')
    for s in [-1,1]:
        ball(s*14,-19,39,2.4,2,2.4,gold)
    ball(0,0,58,32,26,28,gold,n=32)
    ball(0,-15,56,28,13,22,'ffda66',n=24)
    for s in [-1,1]:
        ball(s*11,-26,60,3.8,2.5,6.6,dark)
        ball(s*11-1,-28.3,62,1.3,1,1.5,'fffefa')
        ball(s*19,-24,52,5,1.6,2.6,'ff8550')
        ball(s*25,-14,73,3,3,12,dark,s*.46)
        ball(s*30,-14,84,4.2,4,4.2,dark)
    for i in range(11):
        u=(i-5)*.19
        ball(6*sin(u),-27.5,49+5*(1-cos(u)),.94,1,.97,dark,n=8)
    ball(0,0,79,25,24,8,'d57736')
    ball(0,-1,83,26,24,6,cream)
    for x,z,r in [(-15,91,12),(0,96,15),(15,91,12)]:
        ball(x,1,z,r,18,r,cream)
    for i in range(5):
        a=i*pi*.4
        ball(15+5*cos(a),-21,85+5*sin(a),3.7,2,3.7,'fffcf2')
    ball(15,-24,85,3,2,3,'f48223')
    finish('Miel41')
    for s in [-1,1]:
        ball(s*14,0,11,11,5,22,'c6f7ee',s*.91)
        ball(s*12,0,-6,8,4,14,'82d6df',-s*1.14)
        wing=finish('AlaIzq41' if s<0 else 'AlaDer41')
        wing.location=(s*16,13,42)
    lathe([(13,-4),(14,-6),(23,-6),(25,-4),(25,4),(23,6),(14,6),(13,4)],gold,96,True)
    lathe([(15,-6),(16,-7),(19,-7),(20,-6),(19,-5),(15,-5)],bronze)
    lathe([(4,-7),(5,-9),(10,-9),(12,-6),(12,5),(10,7),(4,7)],'ffdd72',6)
    for i in range(6):
        a=i*pi/3
        ball(12*cos(a),0,12*sin(a),6,4,2.8,bronze,-a)
        ball(17.5*cos(a),-7,17.5*sin(a),1.7,1.3,1.7,cream,n=10)
    ball(0,-7,0,5.6,3,5.6,teal)
    finish('Rueda41',130)
    bpy.data.libraries.write(str(fichero),{sc},fake_user=True)
    with bpy.context.temp_override(scene=sc,view_layer=sc.view_layers[0]):
        bpy.ops.export_scene.gltf(filepath=str(glb),use_active_scene=True,export_format='GLB',export_apply=False)

from pathlib import Path
base=Path(__file__).resolve().parent
construir(base/'Miel.blend',base.parent/'Miel.glb')
