from pathlib import Path
base=Path(__file__).resolve().parents[1]
blend=str(base/'fuentes'/'Colmenar.blend')
glb=str(base/'Colmenar.glb')
import bpy, math
from math import sin, cos, pi
from mathutils import Vector
assert bpy.app.background, "Usar Blender -b --factory-startup"
scene=bpy.data.scenes.new('ColmenarA3')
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
# obrador redondo, cubierta de paja en tres hiladas
piece((0,0,95),(296,236,190),cream,38)
piece((0,0,22),(304,242,44),wood,18)
piece((86,18,262),(44,48,142),wood,9)
piece((86,18,326),(58,62,24),'e36639',7)
for i,(w,h) in enumerate([(364,183),(300,227),(215,266)]):
    piece((0,0,h),(w,w*.87,96),['d85932','f38728',gold][i],0,'ball')
piece((0,0,307),(93,88,49),'ffce4d',0,'ball')
piece((0,-121,59),(86,26,118),wood,12)
disk(0,-122,112,86,24,wood)
piece((0,-135,54),(62,10,108),teal,5)
disk(0,-135,106,62,10,teal)
disk(17,-145,56,12,10,gold)
for x in (-91,91):
    disk(x,-118,99,68,16,wood,6)
    disk(x,-127,99,52,10,'76dada',6)
    piece((x,-134,99),(6,6,47),cream,2)
    piece((x,-134,99),(47,6,6),cream,2)
    piece((x,-130,59),(74,28,12),'dc6231',5)
finish('Obrador')
# repisa de miel
piece((0,0,13),(300,92,26),wood,10)
piece((0,0,26),(300,94,12),gold,5)
for x in range(-120,121,40):
    disk(x,-46,13,18,6,'ffd45a',6)
finish('Panal')
# abeja reina
piece((0,0,23),(59,40,44),gold,0,'ball')
for x in (-11,10):piece((x,0,23),(10,41,43),dark,0,'ball')
for x in (-1,1):
    piece((x*14,2,46),(23,11,33),'c5ffff',0,'ball',(0,x*.65,0))
    piece((x*5,-20,25),(5,5,9),dark,0,'ball')
finish('Reina')
bpy.ops.object.select_all(action='SELECT')
bpy.ops.export_scene.gltf(filepath=glb,export_format='GLB',use_active_scene=True,export_yup=True,export_animations=False,export_cameras=False,export_lights=False)
scene=next(s for s in bpy.data.scenes if s.objects.get("Obrador"))
bpy.context.window.scene=scene
for s in list(bpy.data.scenes):
    if s!=scene:bpy.data.scenes.remove(s)
for area in bpy.context.screen.areas:
    if area.type=="VIEW_3D":
        view=area.spaces.active.region_3d
        view.view_distance=900
        view.view_location=(0,0,140)
        area.spaces.active.clip_end=5000
bpy.context.preferences.filepaths.save_version=0
bpy.ops.wm.save_as_mainfile(filepath=blend)

