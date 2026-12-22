from pathlib import Path
import bpy, math, json, sys
from mathutils import Matrix, Vector
root=Path(__file__).resolve().parent
data=json.loads((root/'plano.json').read_text())
bpy.ops.wm.read_factory_settings(use_empty=True)
sc=bpy.context.scene
for path in ['a3_m2/Vista.glb','a3/Colmenar.glb']:
    bpy.ops.import_scene.gltf(filepath=str(root.parents[1]/path))
meshes={o.name.removeprefix('Vista_'):o.data for o in sc.objects if o.type=='MESH'}
for o in list(sc.objects):sc.collection.objects.unlink(o) if o.name in sc.collection.objects else bpy.data.objects.remove(o,do_unlink=True)
C=Matrix.Rotation(math.pi/2,4,'X')
def world(t):
    m=Matrix(t[:3]).transposed().to_4x4()
    m.translation=Vector(t[3])
    return C@m
for name,t in data['objetos']:
    if name=='Ribera':continue
    obj=bpy.data.objects.new(name,meshes[name])
    sc.collection.objects.link(obj)
    obj.matrix_world=world(t)@C.inverted()
    if name=='Puente':obj.visible_camera=False
cam=bpy.data.cameras.new('CamaraGodot')
cam.sensor_fit='VERTICAL'
cam.lens=cam.sensor_height/(2*math.tan(math.radians(data['fov'])/2))
sc.camera=bpy.data.objects.new('CamaraGodot',cam)
sc.collection.objects.link(sc.camera)
sc.camera.matrix_world=world(data['camara'])
def luz(name,direction,energy,color,size):
    lamp=bpy.data.lights.new(name,'SUN')
    lamp.energy=energy
    lamp.angle=math.radians(size)
    lamp.color=color
    obj=bpy.data.objects.new(name,lamp)
    sc.collection.objects.link(obj)
    obj.rotation_euler=Vector(direction).to_track_quat('Z','Y').to_euler()
luz('Sol',(-.4,-.61,.695),2.65,(1,.88,.68),9)
luz('Borde',(0.55,.63,.4),1.25,(1,.96,.8),24)
sc.world=bpy.data.worlds.new('Cielo')
sc.world.use_nodes=True
bg=next(n for n in sc.world.node_tree.nodes if n.type=='BACKGROUND')
bg.inputs[0].default_value=(.53,.71,1.,1.)
bg.inputs[1].default_value=.79
sc.render.engine='CYCLES'
sc.cycles.samples=16
sc.cycles.max_bounces=4
sc.render.bake.margin=9
sc.render.bake.margin_type='EXTEND'
sc.render.bake.target='IMAGE_TEXTURES'
sc.view_settings.view_transform='Khronos PBR Neutral'
sc.render.image_settings.file_format='PNG'
sc.render.image_settings.color_mode='RGB'
bpy.ops.object.select_all(action='DESELECT')
bpy.ops.import_scene.gltf(filepath=str(root.parent/'Terrazas.glb'))
banks=[o for o in sc.objects if o.name.startswith('Terraza')]
assert len(banks)==3
bpy.ops.object.select_all(action='DESELECT')
for o in banks:
    o.scale=(.01,)*3
    o.select_set(True)
bpy.context.view_layer.objects.active=banks[0]
bpy.ops.object.join()
obj=bpy.context.object
bpy.ops.object.transform_apply(location=False,rotation=False,scale=True)
casa='casa' in sys.argv
if casa:
    bpy.ops.object.select_all(action='DESELECT')
    obj=next(o for o in sc.objects if o.data==meshes['Obrador'])
    obj.select_set(True)
    bpy.context.view_layer.objects.active=obj
    print('CASA',obj.dimensions,len(obj.data.polygons),flush=True)
    while obj.data.uv_layers:
        obj.data.uv_layers.remove(obj.data.uv_layers[0])
    obj.data.uv_layers.new(name='Luz')
    bpy.ops.object.mode_set(mode='EDIT')
    bpy.ops.mesh.select_all(action='SELECT')
    bpy.ops.uv.smart_project(angle_limit=math.radians(65),island_margin=.004,margin_method='FRACTION')
    bpy.ops.object.mode_set(mode='OBJECT')
    sc.render.bake.margin=4
    sc.cycles.samples=24
    original=obj.matrix_world.copy()
    obj.matrix_world=Matrix.Identity(4)
    bpy.ops.export_scene.gltf(filepath=str(root.parent/'Obrador.glb'),use_selection=True,export_materials='NONE')
    obj.matrix_world=original
targets=[]
for mat in set(obj.data.materials):
    nt=mat.node_tree
    tex=nt.nodes.new("ShaderNodeTexImage")
    nt.nodes.active=tex
    targets.append(tex)
def hornear(nombre):
    if casa: nombre='Casa'+nombre
    image=bpy.data.images.new(nombre,width=1536 if casa else 2048,height=1536,alpha=False,float_buffer=True)
    for tex in targets:tex.image=image
    print("CYCLES",nombre,flush=True)
    if casa: bpy.ops.object.bake(type='COMBINED',use_clear=True)
    else: bpy.ops.object.bake(type='DIFFUSE',pass_filter={'DIRECT','INDIRECT','COLOR'},use_clear=True)
    image.save_render(filepath=str(root.parent/(nombre+'.png')),scene=sc)
    print("LISTO",nombre,flush=True)
hornear("Sol")
for l in bpy.data.lights:
    l.energy=.85 if l.name=="Sol" else 1.45
    l.color=(.2,.43,.98) if l.name=="Sol" else (.18,.71,1.)
bg.inputs[0].default_value=(.052,.137,.41,1.)
bg.inputs[1].default_value=.53
for x,y,z,power,color in [(174,458,41,46,(1,.42,.07)),(830,510,-10,33,(1,.55,.12)),(1190,510,25,39,(1,.48,.06)),(1700,575,-27,46,(1,.42,.04)),(1460,670,-10,22,(.08,.67,1)),(1910,160,40,52,(1,.45,.08))]:
    lamp=bpy.data.lights.new("Farol",'POINT')
    lamp.energy=power
    lamp.shadow_soft_size=.56
    lamp.color=color
    o=bpy.data.objects.new("Farol",lamp)
    sc.collection.objects.link(o)
    o.location=(x/100,-z/100,((570-y)/math.cos(math.pi/18)+z*math.tan(math.pi/18))/100)
hornear("Luna")

