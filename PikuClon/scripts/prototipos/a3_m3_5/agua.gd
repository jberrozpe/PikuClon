extends "res://scripts/prototipos/a3_m3_4/arquitectura.gd"

const RIBERA_M35 := preload("res://recursos/prototipos/a3_m3_5/Agua.glb")
const RIO_M35 := preload("res://recursos/prototipos/a3_m3_5/rio.gdshader")
const SALTO_M35 := preload("res://recursos/prototipos/a3_m3_5/salto.gdshader")
const GOTAS_M35 := preload("res://recursos/prototipos/a3_m3_5/gotas.gdshader")

func _material_m35(shader_agua: Shader, orden: int) -> ShaderMaterial:
	var mat_agua := ShaderMaterial.new()
	mat_agua.shader = shader_agua
	mat_agua.render_priority = orden
	# El controlador heredado actualiza noche en todos los materiales de capas.
	capas.append(mat_agua)
	return mat_agua

func _paisaje():
	super()
	get_window().title = "Piku Chispazo · A3-M3.5 · Río y cascada"
	for burbuja in espuma:
		burbuja.free()
	espuma.clear()
	var cantos := PackedVector3Array()
	for nodo in mundo.get_children():
		if not nodo is MeshInstance3D:
			continue
		var objeto := nodo as MeshInstance3D
		if objeto.mesh is TorusMesh and objeto.position.z>150.0:
			objeto.free()
		elif objeto.mesh is QuadMesh and objeto.material_override in capas:
			var modo_agua = objeto.material_override.get_shader_parameter("modo")
			if modo_agua in [1,2]:
				capas.erase(objeto.material_override)
				objeto.free()
		elif objeto.material_override==material_rocas_m33 and objeto.position.z>100.:
			cantos.append(Vector3(objeto.position.x,objeto.position.z,50.*objeto.scale.x))
	cantos.resize(8)
	var conjunto := RIBERA_M35.instantiate()
	mundo.add_child(conjunto)
	for parte in conjunto.find_children("*","MeshInstance3D",true,false):
		var clave := str(parte.name)
		var material_agua: ShaderMaterial
		if clave.begins_with("Rio35") or clave.begins_with("Poza35"):
			var es_poza := clave.begins_with("Poza35")
			material_agua = _material_m35(RIO_M35,-3 if es_poza else 0)
			material_agua.set_shader_parameter("poza",es_poza)
			material_agua.set_shader_parameter("piedras",cantos)
		else:
			var es_base := clave.begins_with("Remanso35")
			var indice_cortina := 0 if es_base else clave.get_slice("_",1).to_int()
			material_agua = _material_m35(SALTO_M35,-1 if es_base else -9+indice_cortina)
			material_agua.set_shader_parameter("tramo",float(indice_cortina))
			material_agua.set_shader_parameter("remanso",es_base)
		parte.material_override = material_agua
		parte.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_rocio_m35()

func _rocio_m35():
	var gota := SphereMesh.new()
	gota.radius = 1.
	gota.height = 2.
	gota.radial_segments = 8
	gota.rings = 4
	var lote := MultiMesh.new()
	lote.transform_format = MultiMesh.TRANSFORM_3D
	lote.mesh = gota
	lote.instance_count = 122
	for i in lote.instance_count:
		lote.set_instance_transform(i,Transform3D.IDENTITY)
	var surtidor := MultiMeshInstance3D.new()
	surtidor.multimesh = lote
	surtidor.material_override = _material_m35(GOTAS_M35,0)
	surtidor.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surtidor.position = Vector3(996,-235,-467)
	surtidor.custom_aabb = AABB(Vector3(-215,-10,-40),Vector3(430,100,180))
	mundo.add_child(surtidor)
