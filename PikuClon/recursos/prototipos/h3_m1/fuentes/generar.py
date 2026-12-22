"""Blender 5.3. Ejecutar en un archivo nuevo con --python generar.py.
Coordenadas de diseño en píxeles, eje vertical Y, frente +Z en Godot."""
import bpy, bmesh, math, os
from math import sin, cos, pi, tau
from mathutils import Matrix, Vector
if 'bb_output_path' in globals():
    blend = bb_output_path('scene')
    glb = bb_output_path('export')
else:
    folder = os.path.dirname(os.path.abspath(__file__))
    blend = os.path.join(folder, 'Pradera.blend')
    glb = os.path.join(folder, '..', 'Pradera.glb')
scene = bpy.data.scenes.new('Huerto de las aspas')
palette = {}
navy,white,cream,gold,leaf,wood,honey,red,blue = '29263e','fffef6','ffe9b7','ffbd32','39885c','8e4936','f3a452','e95340','338999'
def paint(hex):
    if hex not in palette:
        m=bpy.data.materials.new('Esmalte_'+hex)
        m.diffuse_color=tuple(((v/255+.055)/1.055)**2.4 for v in bytes.fromhex(hex))+(1,)
        m.roughness=.32 if hex in (gold,navy,'ef3946') else .58
        shader=m.node_tree.nodes.get('Principled BSDF')
        shader.inputs['Base Color'].default_value=m.diffuse_color
        shader.inputs['Roughness'].default_value=m.roughness
        m.use_backface_culling=True
        palette[hex]=m
    return palette[hex]
parts=[]
def add(bm,c,x,y,z,a=0,smooth=True):
    bm.normal_update()
    for f in bm.faces: f.smooth=smooth
    bm.transform(Matrix.Translation((x,-z,y)) @ Matrix.Rotation(-a,4,'Y'))
    parts.append((bm,c))
def ball(c,x,y,z,w,h=None,d=None,a=0,n=16):
    bm=bmesh.new()
    bmesh.ops.create_uvsphere(bm,u_segments=n,v_segments=n//2,radius=.5)
    bm.transform(Matrix.Diagonal((w,d or w,h or w,1)))
    add(bm,c,x,y,z,a)
def box(c,x,y,z,w,h,d,r=1.5,a=0):
    bm=bmesh.new()
    bmesh.ops.create_cube(bm,size=1)
    bm.transform(Matrix.Diagonal((w,d,h,1)))
    bmesh.ops.bevel(bm,geom=list(bm.edges),offset=min(r,min(w,h,d)*.48),segments=3,affect='EDGES')
    add(bm,c,x,y,z,a,False)
def turn(c,profile,depth=1,n=32):
    bm=bmesh.new()
    rows=[[bm.verts.new((r*cos(t*tau/n),depth*r*sin(t*tau/n),y)) for t in range(n)] for y,r in profile]
    for l,u in zip(rows,rows[1:]):
        for i in range(n): bm.faces.new([l[i-1],l[i],u[i],u[i-1]])
    bm.faces.new(rows[0][::-1])
    bm.faces.new(rows[-1])
    add(bm,c,0,0,0)
def finish(name,x,y=0,z=0):
    verts=[]; faces=[]; meta=[]; colors=[]
    for bm,c in parts:
        if c not in colors: colors.append(c)
        k=len(verts)
        bm.verts.index_update()
        verts.extend(tuple(v.co) for v in bm.verts)
        for f in bm.faces:
            faces.append([k+v.index for v in f.verts])
            meta.append((colors.index(c),f.smooth))
        bm.free()
    parts.clear()
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    for c in colors: mesh.materials.append(paint(c))
    for f,(i,s) in zip(mesh.polygons,meta):
        f.material_index=i
        f.use_smooth=s
    obj=bpy.data.objects.new(name,mesh)
    scene.collection.objects.link(obj)
    obj.location=(x,-z,y)
    return obj
def eyes(x,y,z):
    for s in (-1,1):
        ball(navy,s*x,y,z,7,11,6)
        ball(white,s*x-1,y+2,z+2.7,2.4)
turn('ef3946',[(-29,2),(-28,9),(-26,14),(-23,18),(-19,21),(-12,23.5),(-4,24),(5,23.6),(14,21.6),(20,18.5),(25,13),(28,7),(29,1)],.925,40)
ball('ff9d87',-10,19,14,10,4,4,.58)
ball('ffbd9d',-15,14,14,3)
finish('Piku',0,37)
eyes(7,0,21)
finish('Mirada',0,39)
ball(navy,0,0,0,1,n=12)
finish('Junta',0,4)
turn(navy,[(-.5,.5),(.5,.5)],1,12)
finish('Tramo',0,7)
for s in (-1,1):
    box(navy,s*13,14,0,6,24,7,3)
    ball(navy,s*14,4,2,14,8,16)
    ball(leaf,s*33,42,0,15,27,17,s*.36)
ball('50d5ac',0,59,0,74,80,65,n=28)
ball(cream,0,32,1,71,35,63,n=24)
for s in (-1,1):
    ball(white,s*14,66,29,25,27,20)
    ball('ff9673',s*24,53,24,10,5,5)
eyes(14,66,39)
ball('c77739',43,29,11,30,36,23)
box(wood,43,56,10,7,49,7)
box(honey,43,80,10,11,15,8,3)
ball(navy,43,32,22,12,12,3)
box(cream,43,21,22,13,3,3)
for i in [-2,0,2]: box(cream,43+i,52,15,.8,53,.8)
finish('Vecino',120)
for s in (-1,1):
    for z in (-10,2,13): ball(navy,s*14,-14,z,19,9,10)
    box(navy,s*12,18,4,3,20,3,1,-s*.44)
    ball(gold,s*16,27,4,8)
ball(navy,0,-3,0,56,27,36)
for s in (-1,1):
    ball('9151c2',s*12,3,-2,34,30,38,-s*.34,n=20)
    for h in (3,10): ball('f196bc',s*(26-h*.45),h,6,6)
ball('48346d',0,0,14,37,27,18)
eyes(8,2,22)
finish('Escarabajo',222,18)
for variant,c,x in [('Manzano','49b478',400),('Peral','94ca46',610)]:
    turn(wood,[(0,20),(6,16),(22,12),(69,10),(109,7)],1,16)
    for s in (-1,1):
        box(wood,s*21,80,0,13,67,13,6,-s*.69)
        ball(c,s*37,118,0,98,109,91,-s*.35,n=20)
    ball(c,0,155,-5,115,137,108,n=24)
    ball(c,0,121,22,99,94,83,n=20)
    for i,(u,v,w) in enumerate([(-51,126,42),(32,164,37),(-12,184,43),(12,110,60),(60,110,36),(-29,147,50)]):
        ball('ff7341' if x==610 else gold,u,v,w,17,18,17,n=12)
        ball(leaf,u+4,v+9,w,12,5,6,.6,n=10)
    finish(variant,x)
for i in range(5):
    ball('81c852',(i-2)*28,11,8*sin(i*3),65,87-abs(i-2)*19,64,(2-i)*.3)
finish('Seto',800)
for s in (-1,1): ball(leaf,5*s,5,0,5,16,6,-s*.9,n=10)
for i in range(5): ball(white,6*sin(i*tau/5),16+6*cos(i*tau/5),1,8,9,6,n=10)
ball(gold,0,16,4,9,n=10)
finish('Flor',930)
turn(cream,[(0,67),(12,68),(165,51),(184,51)])
turn(wood,[(0,71),(12,71),(16,68),(17,65)])
turn(wood,[(169,53),(175,79),(184,80),(186,76)])
turn(red,[(184,80),(190,81),(206,75),(224,61),(240,40),(254,17),(264,5)])
ball(gold,0,264,0,16)
for a in [0,pi/2,-pi/2,pi]:
    start=len(parts)
    box(wood,0,102,57,38,53,13,6)
    box(blue,0,102,63,29,44,5)
    box(cream,0,102,67,4,43,4)
    box(cream,0,102,67,30,4,4)
    box(red,0,76,63,46,7,17,3)
    for bm,c in parts[start:]: bm.transform(Matrix.Rotation(a,4,'Z'))
box(wood,0,32,65,41,64,14,6)
box(blue,0,29,72,31,58,8,4)
ball(gold,9,27,77,6)
finish('Molino',1150)
for i in range(4):
    start=len(parts)
    box(wood,0,71,0,9,142,10,3)
    box(cream,18,95,0,34,90,6,3)
    for h in [54,81,108,136]: box(honey,18,h,4,36,5,4)
    for bm,c in parts[start:]: bm.transform(Matrix.Rotation(i*pi/2,4,'Y'))
ball(wood,0,0,0,44)
ball(gold,0,0,12,32)
finish('Aspas',1150,182,98)
box(wood,0,92,-55,500,18,91,5)
for u in range(-225,250,50):
    box(honey if u%100==25 else 'ffc36c',u,101,-56,49,12,112,3)
    ball(wood,u,100,0,5)
for s in [-1,1]:
    box(wood,s*210,44,-68,24,88,26,4)
    box('bb6635',s*180,61,-68,15,84,17,4,-s*.85)
    for y in [12,69]: box(honey,s*210,y,-68,28,8,31,3)
finish('Pasarela',1670)
box(wood,0,30,0,98,58,70,6)
for i in range(5): box('ce7037',18*(i-2),30,0,17,60,74,3)
for s in [-1,1]:
    box(honey,s*44,30,0,12,60,86,3)
    box(honey,0,30+s*24,0,87,12,86,3)
    box('ffc675',0,30,42+s*2,88,9,6,2,s*.47)
    for h in [7,53]: ball(wood,s*43,h,43,6)
finish('Caja',2060)
box(wood,0,51,0,89,102,31,6)
ball(wood,0,101,0,89,83,31)
box(blue,0,50,14,67,100,13,6)
ball(blue,0,98,14,67,65,13)
for i in [-2,-1,0,1,2]: box('276175',i*12,36,21,2,70,2)
ball(gold,0,98,21,41,41,8)
ball(navy,0,98,25,32,32,7)
for a in [-.76,.76]: box(cream,-2,98+5*sin(a),30,14,4,4,2,a)
ball(gold,21,49,25,13)
for s in [-1,1]:
    box(red,s*27,138,0,77,17,58,6,-s*.51)
    box(honey,s*40,8,0,18,16,41,4)
finish('Salida',2210)
scene.world=bpy.data.worlds.new('Cielo')
scene.world.color=(.55,.72,.92)
scene.view_layers[0].update()
with bpy.context.temp_override(scene=scene,view_layer=scene.view_layers[0]):
    bpy.ops.export_scene.gltf(filepath=glb,export_format='GLB',use_active_scene=True,export_yup=True,export_animations=False,export_cameras=False,export_lights=False)
if 'bb_output_path' in globals():
    bpy.data.libraries.write(blend,{scene},fake_user=True,compress=True)
else:
    # Sesión de producción independiente, sin incluir la escena inicial.
    assert bpy.app.background and not bpy.data.filepath
    old=bpy.data.scenes['Scene']
    bpy.context.window.scene=scene
    bpy.data.scenes.remove(old)
    bpy.context.preferences.filepaths.save_version=0
    for area in bpy.context.screen.areas:
        if area.type=='VIEW_3D':
            view=area.spaces.active
            view.shading.color_type='MATERIAL'
            view.clip_end=10000
            view.region_3d.view_distance=540
            view.region_3d.view_location=(190,0,85)
            view.region_3d.view_rotation=(.79335,.60876,0,0)
    bpy.ops.wm.save_as_mainfile(filepath=blend,compress=True)
print('M1',len(scene.objects),len(palette),blend,glb)

