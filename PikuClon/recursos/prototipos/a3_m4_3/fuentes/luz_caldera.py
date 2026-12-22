import bpy
from mathutils import Vector
def iluminar(sc,fuente,salida):
    sc.render.engine='CYCLES'
    sc.cycles.samples=10
    sc.cycles.max_bounces=2
    sc.render.bake.target='VERTEX_COLORS'
    sc.world=bpy.data.worlds.new("Cielo de la caldera")
    sc.world.use_nodes=True
    bg=next(n for n in sc.world.node_tree.nodes if n.type=='BACKGROUND')
    bg.inputs[0].default_value=(.68,.78,1,1)
    bg.inputs[1].default_value=.66
    luz=bpy.data.lights.new("Sol de tarde",'SUN')
    luz.energy=2.7
    luz.angle=.19
    luz.color=(1,.84,.64)
    sol=bpy.data.objects.new("Luz de la caldera",luz)
    sc.collection.objects.link(sol)
    sol.rotation_euler=Vector((.54,.44,-.76)).to_track_quat('-Z','Y').to_euler()
    layer=sc.view_layers[0]
    layer.update()
    objetivos=[]
    previo={}
    for o in sc.objects:
        o.select_set(False,view_layer=layer)
        if o.type!='MESH':continue
        me=o.data
        if not me.color_attributes:continue
        me.color_attributes.active_color_index=0
        if o.name.split('43')[0] in ('Torre','Oro','Bronce','Jamba','Azul','Caliza','Turquesa','Puerta'):
            objetivos.append(o)
            previo[o.name]=[p.color[0] for p in me.color_attributes[0].data]
            o.select_set(True,view_layer=layer)
    layer.objects.active=objetivos[0]
    with bpy.context.temp_override(scene=sc,view_layer=layer,active_object=objetivos[0],object=objetivos[0],selected_objects=objetivos,selected_editable_objects=objetivos):
        result=bpy.ops.object.bake(type='DIFFUSE',pass_filter={'DIRECT','INDIRECT'},use_clear=True,target='VERTEX_COLORS')
        print('Cycles',result,len(objetivos))
        assert 'FINISHED' in result
    for o in objetivos:
        vals=o.data.color_attributes[0].data
        print(o.name,len(vals),round(sum(p.color[0] for p in vals)/len(vals),3))
        for i,p in enumerate(vals):
            c=p.color
            p.color=(previo[o.name][i],min(1,(c[0]+c[1]+c[2])/4.5),min(1,c[0]*.65),1.)
    sc.collection.objects.unlink(sol)
    bpy.data.libraries.write(str(fuente),{sc},fake_user=True)
    with bpy.context.temp_override(scene=sc,view_layer=layer):
        options={'export_vertex_color':'ACTIVE'} if 'export_vertex_color' in bpy.ops.export_scene.gltf.get_rna_type().properties else {}
        bpy.ops.export_scene.gltf(filepath=str(salida),use_active_scene=True,export_format='GLB',export_apply=False,**options)

if __name__=="__main__":
    from pathlib import Path
    base=Path(__file__).resolve().parent
    sc=next(s for s in bpy.data.scenes if s.name.startswith("A3-M4.3 · Caldera R1"))
    iluminar(sc,base/'CalderaSol.blend',base.parent/'CalderaSol.glb')
