extends "res://scripts/prototipos/visual_h3_m1.gd"

const PIKU = preload("res://escenas/prototipos/a2/piku.tscn")
var piku
var muestra: Node3D
var hielo: Node3D
var vista := 0
var efectos = preload("res://scripts/prototipos/a2/efectos.gd").new()

func _ready() -> void:
	super()
	for mat in esmaltes.values():
		var base = mat.get_shader_parameter("color_base")
		var brillo = mat.get_shader_parameter("brillo")
		mat.shader = preload("res://recursos/prototipos/a2/esmalte.gdshader")
		mat.set_shader_parameter("color_base",base)
		mat.set_shader_parameter("brillo",brillo)
	for mat in materiales.values():
		var base: Vector4 = mat.get_shader_parameter("tono")
		mat.shader = preload("res://recursos/prototipos/a2/esmalte.gdshader")
		mat.set_shader_parameter("color_base",Vector3(base.x,base.y,base.z))
	add_child(efectos)

func _personajes() -> void:
	piku = PIKU.instantiate()
	mundo.add_child(piku)
	piku.enlazar(jugador)
	muestra = PIKU.instantiate()
	mundo.add_child(muestra)
	muestra.position = Vector3(0,2000,0)
	sombra = _sombra(mundo,0,0,87,68)
	bicho = _modelo(mundo,"Escarabajo")
	sombra_bicho = _sombra(mundo,0,0,93,67)
	hielo = _grupo(mundo,Vector3.ZERO)
	_modelo(mundo,"Vecino",Vector3(180,0,-134)).rotation.y = 0.27
	_sombra(mundo,185,-134,118,92)
	sombra_estrella = _sombra(mundo,nivel.get_node("Objeto").position.x,0,65,40)
	estrella = _grupo(mundo,Vector3.ZERO)
	_pieza(estrella,Vector3.ZERO,Vector3.ONE*35,ORO)
	for i in 5:
		var punta := _grupo(estrella,Vector3.ZERO)
		punta.rotation.z = TAU*i/5
		_pieza(punta,Vector3(0,15,0),Vector3(18,35,16),"ffda48")
	_ojos(estrella,6,1,16)

func _process(delta: float) -> void:
	tiempo += delta
	var centro: Vector2 = jugador.get_node("Camera2D").get_screen_center_position()
	var tam := get_viewport().get_visible_rect().size
	camara.size = tam.y/100.0 if vista == 0 else 1.48
	camara.rotation.x = -ANGULO if vista == 0 else 0.0
	camara.position = _plano(centro)*0.01 + camara.basis.z*14
	if vista:
		muestra.rotation.y = deg_to_rad([0,0,38,90][vista])
		camara.position = muestra.global_position + Vector3(0,0.36,14)
	for nodo in nivel.get_children():
		if nodo is Label and nodo.name not in ["CartelBicho","CartelEstrella"]:
			nodo.visible = vista == 0 and jugador.position.y > 370
	var avance := centro.x-tam.x/2
	nubes.position.x = avance*0.85
	lejanas.position.x = avance*0.70
	medias.position.x = avance*0.45
	valle.position.x = avance*0.22
	for rotor in aspas:
		rotor.rotation.z = 0.51-tiempo*0.36
	var enemigo = nivel.get_node("Enemigo")
	bicho.position = _plano(enemigo.position)
	bicho.rotation.y = signf(enemigo.velocity.x)*0.36
	bicho.rotation.z = sin(tiempo*25)*0.2 if enemigo._aturdido > 0 else 0.0
	sombra_bicho.position.x = bicho.position.x
	hielo.position = bicho.position
	hielo.visible = enemigo._congelado > 0
	estrella.position = _plano(nivel.get_node("Objeto").position)
	estrella.position.y += sin(tiempo*3)*5
	estrella.rotation.y = sin(tiempo*2)*0.55
	estrella.visible = nivel.get_node("Objeto").visual.visible
	sombra_estrella.visible = estrella.visible
	var pos := _plano(jugador.position)
	sombra.position = Vector3(pos.x,1,0)
	if absf(pos.x-1250) < 250 and pos.y > 140:
		sombra.position = Vector3(pos.x,107,-9)
	for x in [2250,3500,4900]:
		if absf(pos.x-x) < 50 and pos.y > 85:
			sombra.position.y = 61




