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
sc.cycles.samples=12
sc.cycles.use_denoising=True
sc.cycles.max_bounces=4
sc.render.film_transparent=True
sc.render.resolution_x=2560
sc.render.resolution_y=1440
sc.render.resolution_percentage=100
sc.view_settings.view_transform='Khronos PBR Neutral'
sc.render.image_settings.file_format='PNG'
sc.render.image_settings.color_mode='RGBA'
sc.render.filepath=str(root/'placa.png')
print("M31 Cycles",len(sc.objects),sc.camera.matrix_world,flush=True)
bpy.ops.render.render(write_still=True)