from pathlib import Path
import bpy,sys,math
from mathutils import Vector
base=Path(__file__).resolve().parent
out=base.parent
def bake(name,source,keys,size,terrain=False):
    bpy.ops.wm.read_factory_settings(use_empty=True)
    with bpy.data.libraries.load(str(source),link=False) as (src,dst):
        dst.scenes=[src.scenes[0]]
    sc=dst.scenes[0]
    bpy.context.window.scene=sc
    sc.render.engine='CYCLES'
    sc.render.bake.target='IMAGE_TEXTURES'
    sc.cycles.samples=8
    sc.cycles.max_bounces=2
    sc.render.bake.margin=4
    sc.render.bake.margin_type='EXTEND'
    sc.render.image_settings.color_mode='RGB'
    sc.view_settings.view_transform='Standard'
    sc.world=bpy.data.worlds.new("Cielo")
    sc.world.use_nodes=True
    bg=next(n for n in sc.world.node_tree.nodes if n.type=='BACKGROUND')
    def sun(direction,angle):
        l=bpy.data.lights.new('Luz','SUN')
        l.angle=math.radians(angle)
        o=bpy.data.objects.new('Luz',l)
        sc.collection.objects.link(o)
        o.rotation_euler=Vector(direction).to_track_quat('Z','Y').to_euler()
        return l
    key=sun((-.4,-.61,.695),9)
    rim=sun((.55,.63,.4),24)
    objs=[]
    for o in sc.objects:
        o.select_set(False)
        if o.type!='MESH':continue
        if o.name.startswith(keys):
            objs.append(o)
            o.select_set(True)
        elif o.name.startswith(('Rio','Lago','Puerta','Cabina','Fondo','Lava','Agua','Sello','BovedaR2')):o.hide_render=True
    print(name,[o.name for o in objs],flush=True)
    bpy.context.view_layer.objects.active=objs[0]
    if not terrain:
        for o in objs:
            me=o.data
            for uv in list(me.uv_layers):me.uv_layers.remove(uv)
            me.uv_layers.new(name='Atlas')
        bpy.ops.object.mode_set(mode='EDIT')
        bpy.ops.mesh.select_all(action='SELECT')
        bpy.ops.uv.smart_project(angle_limit=1.23,island_margin=.002,area_weight=.25,correct_aspect=False)
        bpy.ops.object.mode_set(mode='OBJECT')
        bpy.ops.export_scene.gltf(filepath=str(out/(name+'.glb')),use_selection=True,export_format='GLB',export_apply=False)
    targets=[]
    for m in set(m for o in objs for m in o.data.materials if m):
        m.use_nodes=True
        nodes=m.node_tree.nodes
        tex=nodes.new('ShaderNodeTexImage')
        nodes.active=tex
        targets.append(tex)
    for night in [False,True]:
        key.energy=.9 if night else 2.65
        key.color=(.24,.46,1) if night else (1,.88,.68)
        rim.energy=1.45 if night else 1.25
        rim.color=(.18,.71,1) if night else (1,.96,.8)
        bg.inputs[0].default_value=(.084,.18,.45,1) if night else (.59,.74,1,1)
        bg.inputs[1].default_value=.65 if night else .85
        title=name+('Luna' if night else 'Sol')
        img=bpy.data.images.new(title,width=size[0],height=size[1],alpha=False,float_buffer=True)
        for t in targets:t.image=img
        passes={'DIRECT','INDIRECT'} if terrain else {'DIRECT','INDIRECT','COLOR'}
        bpy.ops.object.bake(type='DIFFUSE',pass_filter=passes,use_clear=True)
        img.save_render(filepath=str(out/(title+'.png')),scene=sc)
        print('MAPA',title,flush=True)
    print('LISTO',name,flush=True)

p=out.parent
cumbres=p/'a3_m4_2/fuentes/CumbresR2.blend'
volcan=p/'a3_m4_3/fuentes/CalderaSol.blend'
if 'atalaya' in sys.argv:
    bake('Cristales',base/'Interior.blend',('Amatista44','Turquesa44','Roca44','Pizarra44','Bronce44','Oro44','Nogal44','Musgo44'),(2048,2048))
    bake('Cimientos',base/'Atalaya.blend',('Zocalo46','Basalto46','Esquisto46','Cantera46','Ocre46','Violeta46','Granate46'),(2048,2048))
    bake('Guardiana',base/'Atalaya.blend',('Carbon46','MielRoja46','Esclera46','Alerta46','AlaFria46','AlaLejos46'),(1024,1024))
elif 'oficios' in sys.argv:
    bake('Oficios',base/'Oficios.blend',('Teja45','Cobre45','Nogal45','Salvia45','Trigo45','Bronce45','PizarraAzul45','Oro45','Mora45','Lino45'),(2048,2048))
    bake('Fauna',base/'Oficios.blend',('Jade45','Peca45','Azul45','Cuerno45','Ojo45','Pupila45','PieA45','PieB45','Marco45','Liston45','Nudo45','Clavo45'),(1536,1536))
elif 'actores' in sys.argv:
    bake('Miel',p/'a3_m4_1/fuentes/Miel.blend',('Miel41','AlaIzq41','AlaDer41','Rueda41'),(1536,1536))
    bake('Escarabajo',base/'Interior.blend',('Ala44','Ojo44','Cuerno44','Pupila44','Pata44','Caparazon44'),(1024,1024))
elif 'caldera' in sys.argv:
    bake('Ladera',volcan,('BovedaR2',),(3072,1024),True)
    bake('Torre',volcan,('Bronce43','Oro43','Azul43','Caliza43','Turquesa43','Torre43','Jamba43'),(2048,2048))
elif 'salas' in sys.argv:
    bake('Salas',base/'Interior.blend',('Sala',),(3072,2048))
else:
    bake('Ribera',cumbres,('BovedaR2',),(3072,1024),True)
    bake('Ladera',volcan,('BovedaR2',),(3072,1024),True)
    bake('Taller',cumbres,('Madera42','Marfil42','Teja42','Tablon42','Trigo42','Cobre42'),(2048,2048))
    bake('Torre',volcan,('Bronce43','Oro43','Azul43','Caliza43','Turquesa43','Torre43','Jamba43'),(2048,2048))
