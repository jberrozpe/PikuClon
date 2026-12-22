"""Regenera VallaPradera.blend y VallaPradera.glb con Blender 5.3.

Las medidas de diseño son píxeles H3-M1 (X horizontal, Y arriba, Z hacia el jugador).
En Blender se convierten a (X, -Z, Y). La exportación glTF deshace esa conversión.
"""

from pathlib import Path
from math import radians
import bpy
import bmesh
from mathutils import Euler, Matrix


FUENTES = Path(__file__).resolve().parent
PALETA = {
    "Madera": "8e4936",
    "Tablon": "ce7037",
    "Miel": "f3a452",
}


def material(nombre, hexadecimal):
    def lineal(valor):
        srgb = valor / 255.0
        return srgb / 12.92 if srgb <= 0.04045 else ((srgb + 0.055) / 1.055) ** 2.4

    color = tuple(lineal(v) for v in bytes.fromhex(hexadecimal)) + (1.0,)
    mat = bpy.data.materials.new(f"Esmalte_{nombre}_{hexadecimal}")
    mat.diffuse_color = color
    mat.roughness = 0.58
    shader = mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value = color
    shader.inputs["Roughness"].default_value = mat.roughness
    mat.use_backface_culling = True
    return mat


def caja(nombre, centro, medidas, bisel, mat):
    x, y, z = centro
    ancho, alto, fondo = medidas
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1)
    bm.transform(Matrix.Diagonal((ancho, fondo, alto, 1)))
    bmesh.ops.bevel(bm, geom=list(bm.edges), offset=bisel, segments=3, affect="EDGES")
    bm.transform(Matrix.Translation((x, -z, y)))
    mesh = bpy.data.meshes.new(nombre)
    bm.to_mesh(mesh)
    bm.free()
    obj = bpy.data.objects.new(nombre, mesh)
    bpy.context.scene.collection.objects.link(obj)
    mesh.materials.append(mat)
    return obj


bpy.ops.wm.read_factory_settings(use_empty=True)
scene = bpy.context.scene
scene.name = "Valla de la pradera"
mats = {nombre: material(nombre, tono) for nombre, tono in PALETA.items()}
partes = []

for i, x in enumerate((-190, 0, 190), 1):
    partes.append(caja(f"Poste_{i}", (x, 50, 0), (26, 100, 34), 5, mats["Madera"]))
    partes.append(caja(f"Remate_{i}", (x, 104, 0), (32, 12, 40), 5, mats["Miel"]))

for i, y in enumerate((35, 75), 1):
    partes.append(caja(f"Travesano_{i}", (0, y, 15), (404, 17, 16), 4, mats["Tablon"]))
    for j, x in enumerate((-190, 0, 190), 1):
        partes.append(caja(f"Clavija_{i}_{j}", (x, y, 24), (7, 7, 5), 2, mats["Madera"]))

# Una malla con tres materiales, pivote en el centro del apoyo y piezas editables
# en modo edición de Blender. Todos los vértices están en coordenadas locales.
for obj in partes:
    obj.select_set(True)
bpy.context.view_layer.objects.active = partes[0]
bpy.ops.object.join()
valla = bpy.context.object
valla.name = "VallaPradera"
valla.data.name = "VallaPradera"

# Dejar la fuente encuadrada y con los colores de material al abrirla.
for screen in bpy.data.screens:
    for area in screen.areas:
        if area.type == "VIEW_3D":
            espacio = area.spaces.active
            espacio.clip_end = 2000
            espacio.shading.color_type = "MATERIAL"
            espacio.region_3d.view_location = (0, 0, 55)
            espacio.region_3d.view_distance = 480
            espacio.region_3d.view_rotation = Euler((radians(80), 0, radians(25))).to_quaternion()
            espacio.region_3d.view_perspective = "ORTHO"

bpy.context.preferences.filepaths.save_version = 0
bpy.ops.wm.save_as_mainfile(filepath=str(FUENTES / "VallaPradera.blend"), compress=True)
bpy.ops.export_scene.gltf(
    filepath=str(FUENTES.parent / "VallaPradera.glb"),
    export_format="GLB",
    use_selection=True,
    export_yup=True,
    export_animations=False,
    export_cameras=False,
    export_lights=False,
)
