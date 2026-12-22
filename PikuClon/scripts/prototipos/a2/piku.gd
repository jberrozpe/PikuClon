extends Node3D
## Enlazar tras el _ready del jugador. Coordenadas de mundo en píxeles lógicos.
const ESMALTE = preload("res://recursos/prototipos/a2/esmalte.gdshader")
const ANGULO := PI/18
@onready var rig: Skeleton3D = $PikuRig/Skeleton3D
@onready var piel: MeshInstance3D = $PikuRig/Skeleton3D/PikuPiel
var actor
var suelo := 570.0
var giro := 0.65
var anclajes := {}
var burbuja: MeshInstance3D
var boca: MeshInstance3D
var lampara: Node3D
var antorcha: Node3D
var tonos: Array[Vector3] = []
var luz := OmniLight3D.new()
var fuego := OmniLight3D.new()
var mecha := Node3D.new()
var llamas: Array[MeshInstance3D] = []
var choque := 0.0
var intensidad := 0.0
var destellos: Array[Node3D] = []
var expresion := 1.0
var emocion := 0.0
var alarma := 0.0
var voz := 0.0
var ultimo_pulso := 0.0
var anterior := Vector3.ZERO
var indices := {}

func _ready() -> void:
	for i in rig.get_bone_count():
		indices[rig.get_bone_name(i)] = i
	piel.mesh = piel.mesh.duplicate()
	for i in piel.mesh.get_surface_count():
		var base: StandardMaterial3D = piel.mesh.surface_get_material(i)
		var mat := ShaderMaterial.new()
		mat.shader = ESMALTE
		var c := base.albedo_color
		mat.set_shader_parameter("color_base", Vector3(c.r,c.g,c.b))
		tonos.append(Vector3(c.r,c.g,c.b))
		mat.set_shader_parameter("brillo",0.22 if base.roughness < 0.45 else 0.08)
		piel.mesh.surface_set_material(i,mat)
	for id in ["Cabeza","Cara","Pecho","Mano","PieI","PieD"]:
		var punto := Node3D.new()
		punto.name = id
		add_child(punto)
		anclajes[id] = punto
	burbuja = _bola(self,Vector3.UP*46,Vector3(96,108,96),"64ddff")
	burbuja.material_override = ShaderMaterial.new()
	burbuja.material_override.shader = preload("res://recursos/prototipos/a2/burbuja.gdshader")
	burbuja.hide()
	boca = _bola(anclajes.Cara,Vector3(0,-14,22),Vector3(8,11,4),"40203b")
	boca.hide()
	lampara = Node3D.new()
	anclajes.Mano.add_child(lampara)
	lampara.hide()
	_bola(lampara,Vector3.ZERO,Vector3(22,12,12),"f99c23")
	_bola(lampara,Vector3(12,3,0),Vector3(15,5,5),"ffbf30").rotation.z = 0.48
	_bola(lampara,Vector3.UP*6,Vector3(13,4,10),"ffda53")
	_bola(lampara,Vector3.UP*9,Vector3.ONE*5,"54e5de")
	_bola(lampara,Vector3.DOWN*6,Vector3(13,4,10),"ed7725")
	for i in 3:
		var chispa := Node3D.new()
		add_child(chispa)
		_bola(chispa,Vector3.ZERO,Vector3(5,18,5),"ffb81b")
		_bola(chispa,Vector3.ZERO,Vector3(15,5,5),"fff292")
		chispa.hide()
		destellos.append(chispa)
	var asa := MeshInstance3D.new()
	asa.mesh = TorusMesh.new()
	asa.mesh.material = lampara.get_child(1).mesh.material
	asa.rotation.x = PI/2
	asa.position = Vector3(-11,2,0)
	asa.scale *= 6
	lampara.add_child(asa)
	luz.light_color = Color("ffce68")
	luz.omni_range = 2.45
	luz.omni_attenuation = 0.45
	luz.position = Vector3(15,10,15)
	luz.light_energy = 0.42
	lampara.add_child(luz)
	antorcha = Node3D.new()
	anclajes.Mano.add_child(antorcha)
	antorcha.hide()
	_bola(antorcha,Vector3.ZERO,Vector3(7,33,7),"944c30")
	_bola(antorcha,Vector3.UP*11,Vector3(14,12,14),"553845")
	antorcha.add_child(mecha)
	mecha.position = Vector3.UP*24
	for i in 3:
		var llama := _bola(mecha,Vector3((i-1)*5,-abs(i-1)*3,0),Vector3(10,21,10),"ff9327")
		if i == 1:
			llama.scale = Vector3(15,31,15)
		llama.rotation.z = (1-i)*0.32
		var shader := ShaderMaterial.new()
		shader.shader = preload("res://recursos/prototipos/a2/llama.gdshader")
		shader.set_shader_parameter("fase",i*2.7)
		llama.mesh.material = shader
		llamas.append(llama)
	fuego.light_color = Color("ff8b38")
	fuego.omni_attenuation = 0.55
	fuego.omni_range = 2.05
	fuego.position = Vector3(0,0,13)
	mecha.add_child(fuego)

func _bola(padre: Node3D, pos: Vector3, tam: Vector3, color: String) -> MeshInstance3D:
	var pieza := MeshInstance3D.new()
	pieza.mesh = SphereMesh.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(color)
	pieza.mesh.material = mat
	padre.add_child(pieza)
	pieza.position = pos
	pieza.scale = tam
	return pieza

func enlazar(jugador: CharacterBody2D, piso := 570.0) -> void:
	actor = jugador
	suelo = piso
	rotation.x = -ANGULO
	giro = actor.direccion_mirada*0.65
	actor._sistema_patada.patada_impactada.connect(_impacto)
	_process(0)

func _impacto(_obj, _pos, _tipo, _intensidad) -> void:
	alarma = 0.14

func celebrar() -> void:
	emocion = 0.55

func _pose(id: String, pos: Vector3, rot := Vector3.ZERO, tam := Vector3.ONE) -> void:
	rig.set_bone_pose(indices[id],Transform3D(Basis.from_euler(rot).scaled_local(tam),pos))

func _xyz(v: Vector2) -> Vector3:
	return Vector3(v.x,-v.y,0)

func _pierna(linea: Line2D, lado: String, z: float) -> void:
	if not linea.visible:
		_pose("Cadera"+lado,Vector3.ZERO,Vector3.ZERO,Vector3.ONE*0.001)
		return
	var puntos: Array[Vector3] = []
	for i in 3:
		puntos.append(_xyz(linea.transform*linea.get_point_position(i)))
	_pose("Cadera"+lado,puntos[0]+Vector3.BACK*z)
	for i in 2:
		var tramo := puntos[i+1]-puntos[i]
		var largo := 12.0 if i == 0 else 11.0
		_pose(("Rodilla" if i == 0 else "Pie")+lado,tramo)
		_pose(("Muslo" if i == 0 else "Tibia")+lado,tramo/2,
			Vector3(0,0,atan2(-tramo.x,tramo.y)),Vector3(1,maxf(0.001,tramo.length()/largo),1))

func _process(dt: float) -> void:
	if not is_instance_valid(actor):
		return
	var p: Vector2 = actor.global_position
	position = Vector3(p.x,(suelo-p.y)/cos(ANGULO),0)-basis.y*38
	giro = lerpf(giro,actor.direccion_mirada*0.65,1.0-exp(-14.0*dt))
	var cuerpo: Node2D = actor.cuerpo_visual
	var torso: Node2D = actor.torso
	var ojos: Node2D = actor.ojos
	var actual := Vector3(actor._cd_grito,actor._cd_hielo,actor._invulnerable)
	if actual.x > anterior.x:
		voz = 0.32
	if actual.y > anterior.y or actual.z > anterior.z:
		alarma = 0.24
	anterior = actual
	voz = maxf(0,voz-dt)
	alarma = maxf(0,alarma-dt)
	emocion = maxf(0,emocion-dt)
	var gesto := sin(PI*emocion/0.55)
	for i in destellos.size():
		var chispa := destellos[i]
		chispa.visible = emocion > 0
		chispa.position = Vector3((i-1)*26,88+26*(1-emocion/0.55)-abs(i-1)*10,20)
		chispa.rotation.y = emocion*9+i
		chispa.scale = Vector3.ONE*maxf(0.001,gesto)
	var objetivo := 0.28 if alarma > 0 else (0.54 if voz > 0 else 1.0+gesto*0.26)
	expresion = lerpf(expresion,objetivo,1-exp(-28*dt))
	_pose("Centro",Vector3.UP*38+_xyz(cuerpo.position),Vector3(0,0,-cuerpo.rotation),Vector3(cuerpo.scale.x,cuerpo.scale.y,1))
	_pose("Torso",_xyz(torso.position),Vector3(0,giro,-torso.rotation),Vector3(torso.scale.x,torso.scale.y,1))
	_pose("Mirada",Vector3(ojos.position.x*0.22,-ojos.position.y+gesto*3,0),Vector3(0,giro,-ojos.rotation),
		Vector3(ojos.scale.x,ojos.scale.y*expresion,1))
	_pierna(actor.pierna_izq,"I",sin(giro)*7)
	_pierna(actor.pierna_der,"D",-sin(giro)*7)
	_accesorios(dt)

func _accesorios(dt: float) -> void:
	var centro := rig.get_bone_global_pose(indices.Centro)
	var pecho := rig.get_bone_global_pose(indices.Torso)
	anclajes.Cabeza.transform = pecho.translated_local(Vector3.UP*29)
	anclajes.Pecho.transform = pecho
	anclajes.Cara.transform = rig.get_bone_global_pose(indices.Mirada).orthonormalized()
	for id in ["PieI","PieD"]:
		anclajes[id].transform = rig.get_bone_global_pose(indices[id])
	boca.visible = voz > 0
	boca.scale.y = maxf(0.1,12*sin(PI*voz/0.32))
	# El renderizador Compatibility ignora GeometryInstance3D.transparency.
	var pulso := 1.0-float(actor.cuerpo_visual.modulate.a)
	if pulso != ultimo_pulso:
		ultimo_pulso = pulso
		for i in tonos.size():
			piel.mesh.surface_get_material(i).set_shader_parameter("color_base",tonos[i].lerp(Vector3.ONE,pulso))
	burbuja.visible = actor.escudo_activo
	burbuja.material_override.set_shader_parameter("intensidad",clampf(actor._escudo_restante/1.2,0,1))
	antorcha.visible = actor._objeto_mano.visible and GameState.obtener_equipado("lampara") == "antorcha"
	antorcha.rotation.z = -actor.direccion_mirada*0.25
	lampara.visible = actor._objeto_mano.visible and GameState.obtener_equipado("lampara") == "lampara"
	anclajes.Mano.transform = centro.translated_local(_xyz(actor._objeto_mano.position)+Vector3(9*actor.direccion_mirada,-12,29))
	lampara.rotation.y = PI if actor.direccion_mirada < 0 else 0
	choque = maxf(0,choque-dt*2.7)
	burbuja.material_override.set_shader_parameter("choque",choque)
	var t := Time.get_ticks_msec()*0.001
	intensidad = 0.0
	if antorcha.visible:
		intensidad = 1.0+0.12*sin(t*12)+0.06*sin(t*23)+0.04*sin(t*37)
		fuego.light_energy = 0.56*intensidad
		for llama in llamas:
			llama.mesh.material.set_shader_parameter("viento",actor.velocity.x/630.0)
	elif lampara.visible:
		intensidad = 1.0+0.045*sin(t*3)
		luz.light_energy = 0.42*intensidad

func repeler(lado: float) -> void:
	choque = 1.0
	burbuja.material_override.set_shader_parameter("lado",lado)
