extends Node3D
## Física, cámara lateral, señales y HUD de H0. Modelos en píxeles locales,
## 100 px por unidad de mundo. Compensamos el picado en el eje vertical.
const CEL = preload("res://recursos/prototipos/h3/pradera.gdshader")
const ANGULO := PI / 18
const TINTA := "2b2d42"
const MADERA := "905339"
const CREMA := "fff3cf"
const ORO := "ffbf39"

@onready var nivel = get_parent()
@onready var jugador = $"../Jugador"
@onready var camara: Camera3D = $Camara
@onready var mundo: Node3D = $Modelos
var materiales := {}
var esfera := SphereMesh.new()
var cubo := BoxMesh.new()
var heroe: Node3D
var cuerpo: Node3D
var bicho: Node3D
var estrella: Node3D
var sombra: Node3D
var torso: Node3D
var mirada: Node3D
var piernas: Array[Node3D] = []
var cilindro := CylinderMesh.new()
var nubes: Node3D
var lejanas: Node3D
var medias: Node3D
var valle: Node3D
var aspas: Array[Node3D] = []
var tiempo := 0.0

func _ready() -> void:
	for nodo in nivel.get_children():
		if nodo is Label:
			# Por encima del ápice del salto, también sobre la ruta elevada.
			nodo.position.y = 191 if nodo.name == "CartelElevada" else 287
			nodo.add_theme_color_override("font_outline_color", Color("fff9e6"))
			nodo.add_theme_constant_override("outline_size", 6)
		elif nodo is Node2D:
			nodo.hide()
	# El CanvasLayer del HUD y las etiquetas permanecen visibles.
	esfera.radial_segments = 24
	esfera.rings = 12
	camara.rotation.x = -ANGULO
	_paisaje()
	_recorrido()
	_personajes()
	_process(0.0)

func _grupo(padre: Node3D, pos: Vector3) -> Node3D:
	var grupo := Node3D.new()
	padre.add_child(grupo)
	grupo.position = pos
	return grupo

func _pieza(padre: Node3D, pos: Vector3, medidas: Vector3, color: String, caja := false) -> MeshInstance3D:
	if not materiales.has(color):
		var material := ShaderMaterial.new()
		material.shader = CEL
		var rgb := Color(color)
		material.set_shader_parameter("tono", Vector4(rgb.r, rgb.g, rgb.b, 1))
		materiales[color] = material
	var pieza := MeshInstance3D.new()
	pieza.mesh = cubo if caja else esfera
	pieza.material_override = materiales[color]
	padre.add_child(pieza)
	pieza.position = pos
	pieza.scale = medidas
	return pieza

func _tabla(padre: Node3D, pos: Vector3, medidas: Vector3, color: String, giro := 0.0) -> void:
	_pieza(padre, pos, medidas, color, true).rotation.z = giro

func _paisaje() -> void:
	nubes = _grupo(mundo, Vector3.ZERO)
	lejanas = _grupo(mundo, Vector3.ZERO)
	medias = _grupo(mundo, Vector3.ZERO)
	valle = _grupo(mundo, Vector3.ZERO)
	var azar := RandomNumberGenerator.new()
	azar.seed = 303
	for i in range(19):
		var x := i * 451
		_pieza(lejanas, Vector3(x,-94,-1150), Vector3(895,azar.randf_range(340,550),450), "a1d6cc")
		_pieza(medias, Vector3(x+167,-65,-680), Vector3(790,azar.randf_range(260,410),350), "8dcca0")
		if i % 2 == 0:
			var nube := _grupo(nubes, Vector3(x+230,azar.randf_range(183,257),-1020))
			for j in [-1,0,1]:
				_pieza(nube, Vector3(j*46,15 if j==0 else 0,0), Vector3(98,81 if j==0 else 47,60), "ffffff")
	_tabla(mundo, Vector3(3900,-42,-239), Vector3(7800,84,750), "73b87a")
	_tabla(mundo, Vector3(3900,-49,137), Vector3(7800,70,6), "50956c")
	for i in range(35):
		var x := i * 232 + azar.randi_range(-45,45)
		if i == 5:
			x += 133
		if i % 6 == 3:
			_molino(x)
		else:
			_pieza(valle,Vector3(x+23,1,-344),Vector3(143,2,63),"559967")
			var arbol := _grupo(valle, Vector3(x,0,-344))
			arbol.scale *= azar.randf_range(0.62,1.18)
			_tabla(arbol, Vector3(0,55,0), Vector3(22,110,22), MADERA)
			for j in [-1,0,1]:
				_pieza(arbol, Vector3(j*37,152 if j==0 else 113,j*8), Vector3(97,136,94), "65b56e" if i%2 else "48aa88")
			for j in range(5):
				_pieza(arbol, Vector3(azar.randf_range(-45,45),azar.randf_range(100,166),46), Vector3.ONE*12, ORO)
		_pieza(valle, Vector3(x+87,5,-156), Vector3(157,93,95), "96cc62")
		for j in range(3):
			var flor := _grupo(mundo,Vector3(x+28*j,0,azar.randf_range(121,132)))
			_tabla(flor, Vector3(0,9,0), Vector3(3,13,3), "387e57")
			_pieza(flor,Vector3(0,13,0),Vector3(16,12,10), CREMA if j else "ff9477")
			_pieza(flor,Vector3(0,14,5),Vector3.ONE*6,ORO)

func _molino(x: float) -> void:
	var torre := _grupo(valle, Vector3(x,0,-445))
	_tabla(torre,Vector3(0,91,0),Vector3(115,182,96),CREMA)
	_pieza(torre,Vector3(0,187,0),Vector3(155,122,139),"e36a50")
	_tabla(torre,Vector3(0,183,0),Vector3(153,12,135),MADERA)
	for y in [38,116]:
		_tabla(torre,Vector3(0,y,50),Vector3(34,54,8),"526584")
		_tabla(torre,Vector3(0,y,56),Vector3(5,54,4),CREMA)
		_tabla(torre,Vector3(0,y,56),Vector3(34,5,4),CREMA)
	var rotor := _grupo(torre,Vector3(0,184,81))
	aspas.append(rotor)
	for i in range(4):
		var pala := _grupo(rotor,Vector3.ZERO)
		pala.rotation.z = i * PI/2
		_tabla(pala,Vector3(0,65,0),Vector3(8,130,9),MADERA)
		_tabla(pala,Vector3(17,89,0),Vector3(26,81,6),CREMA)
	_pieza(rotor,Vector3.ZERO,Vector3.ONE*30,ORO)

func _recorrido() -> void:
	# La pasarela termina justo detrás del plano de salto para atravesarla desde abajo.
	_tabla(mundo,Vector3(1250,95,-56),Vector3(500,24,112),MADERA)
	for i in range(10):
		_tabla(mundo,Vector3(1025+i*50,103,-55),Vector3(47,7,112),"ffbc62")
		_pieza(mundo,Vector3(1025+i*50,94,0),Vector3.ONE*6,ORO)
	for x in [1040,1460]:
		_tabla(mundo,Vector3(x,44,-75),Vector3(19,88,22),MADERA)
	for x in [2250,3500,4900]:
		_pieza(mundo,Vector3(x+16,1,0),Vector3(157,2,114),"498c65")
		var caja := _grupo(mundo,Vector3(x,30,0))
		_tabla(caja,Vector3.ZERO,Vector3(100,60,78),MADERA)
		_tabla(caja,Vector3(0,0,40),Vector3(88,48,4),"dc8448")
		for lado in [-1,1]:
			_tabla(caja,Vector3(0,0,43),Vector3(98,9,4),"ffbf70",lado*0.49)
			for y in [-22,22]:
				_pieza(caja,Vector3(lado*42,y,46),Vector3.ONE*6,MADERA)
	var puerta := _grupo(mundo,Vector3(50,0,-73))
	_tabla(puerta,Vector3(0,60,0),Vector3(86,120,26),MADERA)
	_tabla(puerta,Vector3(0,54,14),Vector3(64,108,7),"447496")
	_pieza(puerta,Vector3(20,49,21),Vector3.ONE*12,ORO)
	for lado in [-1,1]:
		_tabla(puerta,Vector3(lado*24,130,0),Vector3(62,15,50),"e55a49",-lado*0.48)

func _ojos(padre: Node3D, separacion: float, y: float, z: float) -> void:
	for lado in [-1,1]:
		_pieza(padre,Vector3(lado*separacion,y,z),Vector3(7,11,6),TINTA)
		_pieza(padre,Vector3(lado*separacion-1,y+2,z+3),Vector3.ONE*2.6,"ffffff")

func _personajes() -> void:
	heroe = _grupo(mundo,Vector3.ZERO)
	# El plano local mira a la cámara. Así el grosor de las mallas no
	# desplaza ojos ni articulaciones al proyectarlos con el picado.
	heroe.rotation.x = -ANGULO
	cuerpo = _grupo(heroe, Vector3.ZERO)
	torso = _grupo(cuerpo, Vector3.ZERO)
	_pieza(torso, Vector3.ZERO, Vector3(48,58,45), "e8434a")
	_pieza(torso, Vector3(-10,18,14), Vector3(11,5,4), "ffafa1").rotation.z = 0.56
	mirada = _grupo(cuerpo, Vector3.ZERO)
	_ojos(mirada, 7, 0, 23)
	cilindro.height = 1.0
	cilindro.radial_segments = 12
	for linea: Line2D in [jugador.pierna_izq, jugador.pierna_der]:
		var pierna := _grupo(cuerpo, Vector3.ZERO)
		piernas.append(pierna)
		for i in range(3):
			_pieza(pierna, Vector3.ZERO, Vector3.ONE * linea.width, TINTA)
		for i in range(2):
			_pieza(pierna, Vector3.ZERO, Vector3.ONE, TINTA).mesh = cilindro
	sombra = _pieza(mundo,Vector3.ZERO,Vector3(62,2,34),"448557")
	bicho = _grupo(mundo,Vector3.ZERO)
	_pieza(bicho,Vector3.ZERO,Vector3(57,33,36),"69488f")
	_ojos(bicho,8,2,17)
	for lado in [-1,1]:
		_tabla(bicho,Vector3(lado*11,18,0),Vector3(3,19,3),TINTA,-lado*0.49)
		_pieza(bicho,Vector3(lado*16,26,0),Vector3.ONE*8,ORO)
		_pieza(bicho,Vector3(lado*16,-14,0),Vector3(18,9,16),TINTA)
	# El vecino queda un paso detrás, en la misma X de entrega.
	var vecino := _grupo(mundo,Vector3(180,0,-134))
	_pieza(vecino,Vector3(0,59,0),Vector3(74,79,64),"4fd1a5")
	_pieza(vecino,Vector3(0,31,0),Vector3(71,32,63),CREMA)
	for lado in [-1,1]:
		_pieza(vecino,Vector3(lado*15,66,29),Vector3.ONE*24,"ffffff")
		_pieza(vecino,Vector3(lado*12,10,0),Vector3(6,23,6),TINTA)
	_ojos(vecino,15,67,40)
	_tabla(vecino,Vector3(43,45,0),Vector3(5,57,6),MADERA)
	_pieza(vecino,Vector3(43,28,2),Vector3(28,32,21),"b36c39")
	_pieza(vecino,Vector3(43,29,13),Vector3.ONE*10,TINTA)
	estrella = _grupo(mundo,Vector3.ZERO)
	_pieza(estrella,Vector3.ZERO,Vector3.ONE*35,ORO)
	for i in range(5):
		var punta := _grupo(estrella,Vector3.ZERO)
		punta.rotation.z = TAU*i/5
		_pieza(punta,Vector3(0,15,0),Vector3(18,35,16),"ffda48")
	_ojos(estrella,6,1,16)

func _plano(pos: Vector2) -> Vector3:
	return Vector3(pos.x,(570.0-pos.y)/cos(ANGULO),0)

func _process(delta: float) -> void:
	tiempo += delta
	var centro: Vector2 = jugador.get_node("Camera2D").get_screen_center_position()
	camara.size = get_viewport().get_visible_rect().size.y / 100.0
	camara.position = _plano(centro)*0.01 + camara.basis.z*14
	# Coordenada absoluta del borde izquierdo. Sin acumular error al volver
	# ni desplazar el paisaje cuando la cámara se detiene en los límites.
	var avance := centro.x - get_viewport().get_visible_rect().size.x * 0.5
	nubes.position.x = avance * (1.0 - 0.15)
	lejanas.position.x = avance * (1.0 - 0.30)
	medias.position.x = avance * (1.0 - 0.55)
	valle.position.x = avance * (1.0 - 0.78)
	for rotor in aspas:
		rotor.rotation.z = 0.51 - tiempo*0.36
	heroe.position = _plano(jugador.position)
	bicho.position = _plano(nivel.get_node("Enemigo").position)
	bicho.rotation.y = signf(nivel.get_node("Enemigo").velocity.x)*0.36
	estrella.position = _plano(nivel.get_node("Objeto").position)
	estrella.position.y += sin(tiempo*3)*5
	estrella.rotation.y = sin(tiempo*2)*0.55
	estrella.visible = nivel.get_node("Objeto").visual.visible
	_copiar_pose(cuerpo, jugador.cuerpo_visual)
	_copiar_pose(torso, jugador.torso)
	_copiar_pose(mirada, jugador.ojos)
	_articular(piernas[0], jugador.pierna_izq)
	_articular(piernas[1], jugador.pierna_der)
	sombra.position = Vector3(heroe.position.x,1,0)
	if heroe.position.x >= 1000 and heroe.position.x <= 1500 and heroe.position.y > 140:
		sombra.position.y = 107
		sombra.position.z = -9



# Los nodos 2D conservan la jerarquía original incluso con el dibujo oculto.
# La inversión de Y cambia también el signo del ángulo.
func _copiar_pose(destino: Node3D, origen: Node2D) -> void:
	destino.position = Vector3(origen.position.x, -origen.position.y, 0)
	destino.rotation.z = -origen.rotation
	destino.scale = Vector3(origen.scale.x, origen.scale.y, 1)

func _articular(pierna: Node3D, linea: Line2D) -> void:
	pierna.visible = linea.visible
	if not linea.visible:
		return
	# Tres remates redondos en cadera, rodilla y pie, unidos por dos cilindros.
	for i in range(3):
		var punto := linea.transform * linea.get_point_position(i)
		pierna.get_child(i).position = Vector3(punto.x, -punto.y, 0)
	for i in range(2):
		var a: Vector3 = pierna.get_child(i).position
		var b: Vector3 = pierna.get_child(i + 1).position
		var tramo: Node3D = pierna.get_child(i + 3)
		tramo.position = (a + b) * 0.5
		tramo.rotation.z = atan2(a.x - b.x, b.y - a.y)
		tramo.scale = Vector3(linea.width, maxf(a.distance_to(b), 0.001), linea.width)
