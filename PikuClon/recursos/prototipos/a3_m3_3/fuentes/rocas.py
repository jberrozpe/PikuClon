import bpy, math, random
from pathlib import Path
from mathutils import Vector
from math import sin,cos,pi
out=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
rng=random.Random(310)
mats={}
def material(h):
    if h not in mats:
        m=bpy.data.materials.new(h)
        m.use_nodes=True
        bs=m.node_tree.nodes.get('Principled BSDF')
        bs.inputs['Base Color'].default_value=[((int(h[i:i+2],16)/255+.055)/1.055)**2.4 for i in (0,2,4)]+[1]
        bs.inputs['Roughness'].default_value=.78
        mats[h]=m
    return mats[h]
groups=[]
def stone(x,y,z,a,b,c,h,lean=0,tilt=0,roundness=1):
    v=[]; f=[]; phase=rng.random()*6
    n=10
    for t,s in [(-1,.52),(-.86,.86),(-.55,1),(.29,.98),(.73,.85),(.91,.67),(1,.39)]:
        for i in range(n):
            u=i*2*pi/n
            r=s*(1+.085*sin(3*u+phase)+.05*cos(5*u+phase+t))
            dx=a*r*cos(u)
            v.append((x+dx+lean*t,y+b*r*sin(u),z+c*(t+.07*sin(u*2+phase)*s)+tilt*dx))
    for j in range(6):
        for i in range(n):
            k=j*n+i;l=j*n+(i+1)%n
            f.append((k,l,l+n,k+n))
    f.extend([tuple(reversed(range(n))),tuple(range(6*n,7*n))])
    mesh=bpy.data.meshes.new('Canto')
    mesh.from_pydata(v,[],f)
    mesh.materials.append(material(h))
    for p in mesh.polygons:p.use_smooth=True
    o=bpy.data.objects.new('Canto',mesh)
    sc.collection.objects.link(o)
    bpy.context.view_layer.objects.active=o
    sub=o.modifiers.new('Bordes','SUBSURF')
    sub.levels=roundness
    bpy.ops.object.modifier_apply(modifier=sub.name)
    o.select_set(True)
def group(name):
    bpy.ops.object.join()
    o=bpy.context.object
    o.name=name
    o.data.uv_layers.new(name='Luz')
    o.location.x=len(groups)*265
    groups.append(o)
    bpy.ops.object.select_all(action='DESELECT')
stone(-6,3,17,51,38,33,'906857',-5,.12)
stone(-10,2,49,46,35,17,'b78a69',-4,.12)
stone(36,-12,7,30,27,24,'926d60',5,-.2)
stone(-43,-14,5,21,24,17,'c19d7a')
for x,y,a in [(-25,-8,17),(-5,1,20),(11,5,14),(-12,-19,11),(4,-18,8)]:
    stone(x,y,65+x*.12,a,a*.83,6,'85b437' if y>-9 else '699732',0,.12)
group('Cornisa')
stone(1,5,12,56,41,37,'746675',8,-.12,2)
stone(-39,-17,4,26,23,19,'978488',-2,.1,2)
stone(34,-24,0,23,18,14,'b4a09a',3,0,2)
stone(-15,-33,1,12,9,8,'d6b79c')
group('Cauce')
stone(-12,5,15,50,37,33,'805b50',6,-.08)
stone(-8,3,43,47,37,13,'a8795d',3,-.08)
stone(-4,3,60,44,34,11,'c19470',-3,-.08)
stone(39,-7,14,24,26,33,'956c55',-7,-.16)
stone(-39,-18,3,28,21,19,'a87e68',2,.18)
stone(7,-29,3,17,12,12,'c89d76')
group('Estrato')
for o in groups:o.select_set(True)
bpy.ops.object.mode_set(mode='EDIT')
bpy.ops.mesh.select_all(action='SELECT')
bpy.ops.uv.smart_project(angle_limit=math.radians(65),island_margin=.003,margin_method='FRACTION')
bpy.ops.object.mode_set(mode='OBJECT')
bpy.ops.object.select_all(action='DESELECT')
for o in groups:
    x=o.location.x
    o.location.x=0
    o.select_set(True)
    bpy.ops.export_scene.gltf(filepath=str(out/(o.name+'.glb')),use_selection=True,export_materials='NONE')
    o.location.x=x
    o.select_set(False)
for o in groups:o.select_set(True)
sc.render.engine='CYCLES'
sc.cycles.samples=16
sc.cycles.max_bounces=3
sc.render.bake.margin=3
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
key=sun('Sol',(-.4,-.61,.695),12)
rim=sun('Borde',(.55,.63,.4),24)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'fuentes'/'Rocas.blend'))
targets=[]
for m in mats.values():
    nodes=m.node_tree.nodes
    tex=nodes.new('ShaderNodeTexImage')
    nodes.active=tex
    targets.append(tex)
for night in [False,True]:
    key.energy=.85 if night else 2.65
    key.color=(.2,.43,.98) if night else (1,.88,.68)
    rim.energy=1.45 if night else 1.25
    rim.color=(.18,.71,1) if night else (1,.96,.8)
    bg.inputs[0].default_value=(.052,.137,.41,1) if night else (.53,.71,1,1)
    bg.inputs[1].default_value=.53 if night else .79
    name='Luna' if night else 'Sol'
    img=bpy.data.images.new(name,width=1536,height=1536,alpha=False,float_buffer=True)
    for tex in targets:tex.image=img
    bpy.ops.object.bake(type='COMBINED',use_clear=True)
    img.save_render(filepath=str(out/(name+'.png')),scene=sc)
