import bpy,sys,math
from mathutils import Matrix,Vector
s=bpy.context.scene
objs={o.name:o for o in s.objects}
print(list(objs))
for o in objs.values(): o.hide_render=True
groups=[(['Piku','Mirada'],80),(['Vecino'],126),(['Escarabajo'],76),(['Manzano'],250),(['Peral'],250),(['Molino','Aspas'],365),(['Salida'],170),(['Caja'],120),(['Pasarela'],535),(['Seto'],180),(['Flor'],34)]
for row,(names,height) in enumerate(groups):
    origin=objs[names[0]].location.copy()
    origin.z={'Piku':31,'Vecino':50,'Escarabajo':23,'Molino':160,'Pasarela':55,'Manzano':110,'Peral':110,'Salida':77,'Seto':17,'Caja':30,'Flor':14}[names[0]]
    for col in range(3):
        base=Matrix.Translation(((col-1)*150,0,(5-row)*106)) @ Matrix.Rotation(.17,4,'X') @ Matrix.Rotation(col*math.pi/4,4,'Z') @ Matrix.Scale(98/height,4)
        def put(name,mat):
            o=objs[name].copy()
            s.collection.objects.link(o)
            o.hide_render=False
            o.matrix_world=base @ mat
        for name in names: put(name,Matrix.Translation(objs[name].location-origin))
        if row==0:
            for x in [-9,9]:
                put('Tramo',Matrix.Translation((x,0,-22)) @ Matrix.Diagonal((5,5,16,1)))
                put('Junta',Matrix.Translation((x,0,-30)) @ Matrix.Scale(5,4))
cam=bpy.data.cameras.new('Ficha')
cam.type='ORTHO'
cam.ortho_scale=1166
cam.clip_end=5000
s.camera=bpy.data.objects.new('Camara',cam)
s.collection.objects.link(s.camera)
s.camera.location=(0,-1400,0)
s.camera.rotation_euler.x=math.pi/2
sun=bpy.data.lights.new('Sol','SUN')
sun.energy=2.4
sun.angle=.25
ob=bpy.data.objects.new('Sol',sun)
s.collection.objects.link(ob)
ob.rotation_euler=Vector((.65,.65,-1)).to_track_quat('-Z','Y').to_euler()
s.render.engine='CYCLES'
s.cycles.samples=5
s.cycles.max_bounces=2
s.cycles.use_denoising=True
s.view_settings.view_transform='Standard'
s.render.resolution_percentage=100
s.render.resolution_x=900
s.render.resolution_y=2332
s.render.filepath=sys.argv[-1]
bpy.ops.render.render(write_still=True)

