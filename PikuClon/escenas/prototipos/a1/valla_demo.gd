extends Node3D
## Banco de inspección aislado, con el mismo esmalte y cámara de H3-M1.

const ESMALTE = preload("res://recursos/prototipos/h3_m1/esmalte.gdshader")
@onready var camara: Camera3D = $Camara


func _ready() -> void:
	var importado := $Modelos/Valla
	var piezas := importado.find_children("*", "MeshInstance3D", true, false)
	if importado is MeshInstance3D:
		piezas.push_front(importado)
	for pieza: MeshInstance3D in piezas:
		var malla := pieza.mesh.duplicate() as ArrayMesh
		for i in malla.get_surface_count():
			var base := malla.surface_get_material(i) as StandardMaterial3D
			var mat := ShaderMaterial.new()
			mat.shader = ESMALTE
			mat.set_shader_parameter("color_base", Vector3(base.albedo_color.r, base.albedo_color.g, base.albedo_color.b))
			mat.set_shader_parameter("brillo", 0.08)
			malla.surface_set_material(i, mat)
		pieza.mesh = malla
	ver(0.0, 6.48)


func ver(giro: float, alto: float) -> void:
	camara.rotation_degrees = Vector3(-10, giro, 0)
	camara.size = alto
	var objetivo := Vector3(0, 1.0 if alto > 4.0 else 0.65, -1.2)
	camara.position = objetivo + camara.basis.z * 14.0


func _unhandled_key_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	match event.keycode:
		KEY_1:
			ver(0.0, 6.48)
		KEY_2:
			ver(38.0, 3.8)
		KEY_3:
			ver(90.0, 3.8)
