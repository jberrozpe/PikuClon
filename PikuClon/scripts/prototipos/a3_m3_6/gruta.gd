extends "res://scripts/prototipos/a3_m3_5/agua.gd"

const GRUTA_M36 := preload("res://recursos/prototipos/a3_m3_6/GrutaR1.glb")
const RELIEVE_M36 := preload("res://recursos/prototipos/a3_m3_6/piedra.gdshader")
const AIRE_M36 := preload("res://recursos/prototipos/a3_m3_6/aire.gdshader")
var paredes_m36: Array[ShaderMaterial] = []
var faroles_m36: Array[OmniLight3D] = []
var luz_mano_m36 := OmniLight3D.new()

func forma(x,y,w,h,c,z=-160.0,rect=true,prof=60.0) -> Node3D:
	var pieza := super(x,y,w,h,c,z,rect,prof)
	# Retirar los marcadores antiguos sin variar la semilla del paisaje.
	if x>1230 and c in ["83617c","526d29","56832d","8eb831","468535","985636","ad7141","8eb937","ffddbf","6af5ff"]:
		pieza.queue_free()
	return pieza

func lamina(x,y,z,w,h,modo,tono="ffb734"):
	var plano_luz = super(x,y,z,w,h,modo,tono)
	if tono=="23eaff" and w==139:
		capas.erase(plano_luz.material_override)
		plano_luz.queue_free()
	return plano_luz

func _paisaje():
	super()
	get_window().title = "Piku Chispazo · A3-M3.6 · Gruta y luz nocturna · R1"
	for nodo in mundo.get_children():
		if nodo is MeshInstance3D:
			if nodo.mesh == mallas["Gruta"] or (nodo.material_override == material_rocas_m33 and nodo.position.z == -212.):
				nodo.free()
	var galeria := GRUTA_M36.instantiate()
	mundo.add_child(galeria)
	for pieza in galeria.find_children("*","MeshInstance3D",true,false):
		var id_gruta := str(pieza.name).get_slice(".",0)
		var original := pieza.mesh.surface_get_material(0) as StandardMaterial3D
		var acabado := ShaderMaterial.new()
		acabado.shader = RELIEVE_M36
		acabado.set_shader_parameter("pigmento",original.albedo_color if original else Color("946653"))
		var geoda := id_gruta.begins_with("Cristal36") or id_gruta.begins_with("Jade36") or id_gruta.begins_with("Lila36")
		acabado.set_shader_parameter("mineral",geoda)
		acabado.set_shader_parameter("sombrero",id_gruta.begins_with("Seta36") or id_gruta.begins_with("Malva36"))
		acabado.set_shader_parameter("boveda",id_gruta.begins_with("Fondo36"))
		var brillo_local := 0.0
		if id_gruta.begins_with("Polen36") or id_gruta.begins_with("Puntas36"):
			brillo_local = .88
		elif id_gruta.begins_with("Laminas36"):
			brillo_local = .26
		elif id_gruta.begins_with("Ambar36"):
			brillo_local = .66
		acabado.set_shader_parameter("luminiscencia",brillo_local)
		pieza.material_override = acabado
		paredes_m36.append(acabado)
		capas.append(acabado)
	for par in luces:
		var foco := par[0] as OmniLight3D
		if foco.position.x>14. and absf(foco.position.z-.04)<.001:
			faroles_m36.append(foco)
	for centro in [1355,1519,1850,1926,2129]:
		lamina(centro,baja(centro)-65,-37,104,86,3,"6ce5fc" if centro in [1355,1850,2129] else "c499ff")
	for x in [1360,1550,1890,2190]:
		luz(x,baja(x)-49,-53,"5fdfff",142,.78)
	add_child(luz_mano_m36)
	luz_mano_m36.omni_range = 2.45
	luz_mano_m36.omni_attenuation = .92
	luz_mano_m36.light_color = Color("ffcb71")
	luz_mano_m36.light_energy = 0.
	_atmosfera_m36()

func _atmosfera_m36():
	var haz := _material_m35(AIRE_M36,2)
	for zona in [[1302,607,227,320],[1698,558,147,207],[2185,636,172,212]]:
		var rayo := MeshInstance3D.new()
		var lienzo := QuadMesh.new()
		lienzo.size = Vector2(zona[2],zona[3])
		rayo.mesh = lienzo
		rayo.position = lugar(zona[0],zona[1],-29)
		rayo.rotation.x = -ANGULO
		rayo.material_override = haz
		rayo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mundo.add_child(rayo)
	var motas := MultiMesh.new()
	var punto := QuadMesh.new()
	punto.size = Vector2(23,23)
	motas.mesh = punto
	motas.transform_format = MultiMesh.TRANSFORM_3D
	motas.instance_count = 82
	var azar := RandomNumberGenerator.new()
	azar.seed = 360
	for i in motas.instance_count:
		var x := azar.randf_range(1215.,2220.)
		var y := azar.randf_range(536.,baja(x)-18.)
		motas.set_instance_transform(i,Transform3D(Basis.IDENTITY,lugar(x,y,azar.randf_range(-120.,-12.))))
	var polen := MultiMeshInstance3D.new()
	polen.multimesh = motas
	polen.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var destello := _material_m35(AIRE_M36,3)
	destello.set_shader_parameter("particulas",true)
	polen.material_override = destello
	mundo.add_child(polen)

func _process(dt):
	super(dt)
	var origen: Vector3 = piku.mecha.global_position if piku.antorcha.visible else piku.lampara.to_global(Vector3(18,6,0))
	var fuerza: float = piku.intensidad
	luz_mano_m36.global_position = origen
	luz_mano_m36.light_energy = fuerza*(.65+.74*efectos.noche)
	for superficie in paredes_m36:
		superficie.set_shader_parameter("mecha",mundo.to_local(origen))
		superficie.set_shader_parameter("potencia",fuerza)
	for foco in faroles_m36:
		var fase := tiempo*3.1+foco.position.x
		foco.light_energy = (.35+1.32*efectos.noche)*(1.+.035*sin(fase)+.018*sin(fase*2.4))

