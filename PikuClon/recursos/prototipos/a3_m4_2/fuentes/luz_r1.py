from pathlib import Path
import bpy,math
from mathutils import Vector
base=Path(__file__).resolve().parent
bpy.ops.wm.read_factory_settings(use_empty=True)
with bpy.data.libraries.load(str(base/'CumbresR1.blend'),link=False) as (src,dst):
    dst.scenes=[src.scenes[0]]
sc=dst.scenes[0]
bpy.context.window.scene=sc
bpy.ops.object.select_all(action='DESELECT')
banks=[]
for o in list(sc.objects):
    if o.name.startswith(('RioR1','Lago42','Cabina42','Noria42','Palas42','Aro42')):
        o.hide_render=True
    if o.name.startswith('CornisaR1'):
        o.select_set(True)
        banks.append(o)
bpy.context.view_layer.objects.active=banks[0]
bpy.ops.object.join()
obj=bpy.context.object
sc.render.engine='CYCLES'
sc.cycles.samples=10
sc.cycles.max_bounces=3
sc.render.bake.margin=7
sc.render.bake.margin_type='EXTEND'
sc.render.image_settings.color_mode='RGB'
sc.view_settings.view_transform='Khronos PBR Neutral'
sc.world=bpy.data.worlds.new("Cielo")
sc.world.use_nodes=True
bg=next(n for n in sc.world.node_tree.nodes if n.type=='BACKGROUND')
def sun(name,direction,angle):
    l=bpy.data.lights.new(name,'SUN')
    l.angle=math.radians(angle)
    o=bpy.data.objects.new(name,l)
    sc.collection.objects.link(o)
    o.rotation_euler=Vector(direction).to_track_quat('Z','Y').to_euler()
    return l
key=sun('Sol',(-.4,-.61,.695),9)
rim=sun('Borde',(.55,.63,.4),24)
targets=[]
for m in set(obj.data.materials):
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
    name='LunaR1' if night else 'SolR1'
    img=bpy.data.images.new(name,width=3072,height=2048,alpha=False,float_buffer=True)
    for tex in targets:tex.image=img
    bpy.ops.object.bake(type='DIFFUSE',pass_filter={'DIRECT','INDIRECT','COLOR'},use_clear=True)
    img.save_render(filepath=str(base.parent/(name+'.png')),scene=sc)
    print(name,flush=True)

