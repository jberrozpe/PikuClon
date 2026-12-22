extends "res://scripts/prototipos/a3_m3_2/terreno.gd"

const CORNISA = preload("res://recursos/prototipos/a3_m3_3/Cornisa.glb")
const CAUCE = preload("res://recursos/prototipos/a3_m3_3/Cauce.glb")
const ESTRATO = preload("res://recursos/prototipos/a3_m3_3/Estrato.glb")
var material_rocas_m33 := ShaderMaterial.new()

func _extraer(escena: PackedScene) -> Mesh:
	var raiz := escena.instantiate()
	var malla: Mesh = raiz.find_children("*","MeshInstance3D",true,false)[0].mesh
	raiz.free()
	return malla

func _paisaje():
	get_window().title = "Piku Chispazo · A3-M3.3 · Rocas de la ribera"
	super()
	material_rocas_m33.shader = preload("res://recursos/prototipos/a3_m3_2/suelo.gdshader")
	material_rocas_m33.set_shader_parameter("sol",preload("res://recursos/prototipos/a3_m3_3/Sol.png"))
	material_rocas_m33.set_shader_parameter("luna",preload("res://recursos/prototipos/a3_m3_3/Luna.png"))
	material_rocas_m33.set_shader_parameter("rugosidad_visual",0.17)
	var cornisa := _extraer(CORNISA)
	var cauce := _extraer(CAUCE)
	var estrato := _extraer(ESTRATO)
	# Conservar el anclaje, la escala y la orientación de cada grupo.
	for pieza in mundo.get_children():
		if not pieza is MeshInstance3D or pieza.mesh != mallas["Piedra"]:
			continue
		var pos: Vector3 = pieza.position
		if pos.z > 100:
			pieza.mesh = cauce
			# La línea del agua corta el tercio inferior del canto.
			pieza.position.y += 10.0
		elif pieza.scale.y > 1.55 or pos.z < -350:
			pieza.mesh = estrato
		elif pos.z < -180:
			pieza.mesh = cornisa if sin(pos.x*.05) > .25 else estrato
		else:
			pieza.mesh = cornisa if pos.z < 0 else cauce
		pieza.material_override = material_rocas_m33

	# Derrubios entre los peldaños y los dos pies del puente.
	for p in [[480,619,-48,.24],[587,657,-53,.32],[702,697,-61,.29],
			[795,748,-80,.55],[839,754,-77,.22],[1218,770,-81,.28],
			[1252,773,-86,.63],[1323,770,-80,.39],[1401,771,-93,.21]]:
		var canto := MeshInstance3D.new()
		canto.mesh = cauce
		canto.material_override = material_rocas_m33
		canto.position = lugar(p[0],p[1],p[2])
		canto.scale *= p[3]
		canto.rotation.y = sin(p[0])*.48
		mundo.add_child(canto)

func _process(dt):
	super(dt)
	material_rocas_m33.set_shader_parameter("mezcla",efectos.noche)

