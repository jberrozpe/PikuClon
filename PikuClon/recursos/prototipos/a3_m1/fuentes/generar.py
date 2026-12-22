from pathlib import Path
base=Path(__file__).resolve().parents[1]
blend=str(base/'fuentes'/'Valle.blend')
glb=str(base/'Valle.glb')
import bpy, math
from math import sin, cos, pi
from mathutils import Vector
old=bpy.context.window.scene
scene=bpy.data.scenes.new('ValleM1')
bpy.context.window.scene=scene
mats={}
def color(c):
    if c not in mats:
        m=bpy.data.materials.new('A3_'+c)
        m.use_nodes=True
        bs=next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')
        rgb=[int(c[i:i+2],16)/255 for i in (0,2,4)]
        bs.inputs[0].default_value=[((v+.055)/1.055)**2.4 if v>.04045 else v/12.92 for v in rgb]+[1]
        bs.inputs[2].default_value=.55
        mats[c]=m
    return mats[c]
parts=[]
def piece(p,s,c,r=0,kind='box',rot=(0,0,0)):
    op=bpy.ops.mesh
    if kind=='ball': op.primitive_uv_sphere_add(segments=24,ring_count=14)
    elif kind=='box': op.primitive_cube_add()
    else: op.primitive_cylinder_add(vertices=kind)
    o=bpy.context.object
    o.dimensions=s
    bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
    if r:
        mod=o.modifiers.new('Bisel','BEVEL')
        mod.width=r
        mod.segments=4
        bpy.ops.object.modifier_apply(modifier=mod.name)
        bpy.ops.object.shade_smooth()
        o.modifiers.new('Normales','WEIGHTED_NORMAL')
        bpy.ops.object.modifier_apply(modifier='Normales')
    else: bpy.ops.object.shade_smooth()
    o.location=p
    o.rotation_euler=rot
    o.data.materials.append(color(c))
    parts.append(o)
def finish(name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in parts:o.select_set(True)
    bpy.ops.object.join()
    bpy.ops.object.transform_apply(location=True,rotation=True,scale=True)
    bpy.context.object.name=name
    parts.clear()
wood='904533'
dark='443448'
gold='ffb32f'
cream='fff1bb'
teal='20968b'
def disk(x,y,z,d,t,c,n=32):
    piece((x,y,z),(d,d,t),c,2,n,(pi/2,0,0))

for i in range(10):
    a=pi*i/5
    piece((28*sin(a),0,28*cos(a)),(13,17,18),gold,3,'box',(0,a,0))
disk(0,0,0,60,20,gold)
disk(0,-11,0,44,6,'e77a24')
disk(0,-15,0,28,8,cream,6)
disk(0,-19,0,15,7,dark,6)
finish('Engranaje')
for i in range(3):
    piece((0,0,19+32*i),(167-i*15,134-i*10,38),['483952','765674','ae6b67'][i],9,10)
piece((0,0,94),(130,110,14),'75edf3',5,16)
finish('Respiradero')
piece((0,0,98),(216,155,196),teal,25)
for h in [17,171]:
    piece((0,0,h),(231,171,24),gold,7)
disk(0,-80,98,118,22,wood)
disk(0,-95,98,98,17,'73d8ea')
piece((0,-106,98),(7,8,94),cream,2)
piece((0,-106,98),(94,8,7),cream,2)
for x in [-74,74]:
    piece((x,0,232),(39,50,73),wood,7)
    piece((x,0,268),(53,60,19),gold,6)
finish('Caldera')
bpy.ops.export_scene.gltf(filepath=glb,export_format='GLB',use_active_scene=True,export_yup=True,export_animations=False,export_cameras=False,export_lights=False)
bpy.data.libraries.write(blend,{scene})
bpy.context.window.scene=old