"""Blender 5.3. Usar -b --factory-startup --python generar.py."""
import bpy
from pathlib import Path
from mathutils import Matrix

folder = Path(__file__).resolve().parent
if bpy.app.background:
    bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.data.scenes.new("Piku A2")
bpy.context.window.scene = scene
with bpy.data.libraries.load(str(folder.parents[1]/"h3_m1/fuentes/Pradera.blend")) as (src, dst):
    dst.objects = ["Piku", "Mirada", "Junta", "Tramo"]
templates = dst.objects
arm = bpy.data.armatures.new("Piku")
rig = bpy.data.objects.new("PikuRig", arm)
scene.collection.objects.link(rig)
bpy.context.view_layer.objects.active = rig
rig.select_set(True)
bpy.ops.object.mode_set(mode="EDIT")
parts = []

def bone(name, x, h, parent=None, model=None, size=1, length=1):
    b = arm.edit_bones.new(name)
    b.head, b.tail = (x, 0, h), (x, 0, h+6)
    if parent:
        b.parent = arm.edit_bones[parent]
    if model is not None:
        mesh = templates[model].data.copy()
        mesh.transform(Matrix.Translation(b.head) @ Matrix.Diagonal((size,size,length,1)))
        parts.append((name, mesh))

bone("Centro",0,38)
bone("Torso",0,44,"Centro",0)
bone("Mirada",0,50,"Centro",1)
# Ramas de estiramiento independientes para que las juntas sigan redondas.
for side,x in [("I",-10),("D",10)]:
    bone("Cadera"+side,x,26,"Centro",2,6,6)
    bone("Muslo"+side,x,20,"Cadera"+side,3,6,12)
    bone("Rodilla"+side,x,14,"Cadera"+side,2,6,6)
    bone("Tibia"+side,x,8.5,"Rodilla"+side,3,6,11)
    bone("Pie"+side,x,3,"Rodilla"+side,2,6,6)
bpy.ops.object.mode_set(mode="OBJECT")
for name, mesh in parts:
    piece = bpy.data.objects.new("Geo"+name,mesh)
    scene.collection.objects.link(piece)
    piece.parent = rig
    piece.vertex_groups.new(name=name).add(list(range(len(mesh.vertices))),1,"REPLACE")
    piece.modifiers.new("Pose","ARMATURE").object = rig
    piece.select_set(True)
bpy.context.view_layer.objects.active = piece
bpy.ops.object.join()
piece.name = "PikuPiel"
bpy.context.view_layer.objects.active = rig
rig.show_in_front = True
arm.display_type = "STICK"
print("A2", len(arm.bones), len(scene.objects))
if bpy.app.background:
    bpy.context.preferences.filepaths.save_version = 0
    bpy.ops.wm.save_as_mainfile(filepath=str(folder/"Piku.blend"))
    bpy.ops.export_scene.gltf(filepath=str(folder.parent/"Piku.glb"), use_active_scene=True,
        export_yup=True, export_animations=False, export_skins=True, export_apply=False)
