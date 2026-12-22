extends Node2D
## Decoración y animación sin cuerpos físicos ni acciones de entrada.

const NUBE = preload("res://recursos/sprites/nube.svg")
const ARBOL = preload("res://assets/londres/arbol_ingles.svg")
const HIERBA = preload("res://recursos/sprites/hierba.svg")
const CASA = preload("res://recursos/sprites/casita_bosque.svg")
const FUENTE = preload("res://recursos/fuentes/Baloo2.ttf")

const TINTA := Color("#2b4541")
const CREMA := Color("#fff9e6")
const SOL := Color("#ffd166")

var _rng := RandomNumberGenerator.new()
var _suelo_previo := false
var _salto_t := 1.0
var _salto_pos := Vector2.ZERO
var _recogida_t := 1.0
var _recogida_pos := Vector2.ZERO
var _estrella_visible := true
var _tiempo := 0.0
var _superficies: Array[Rect2] = []
var _sombras: Node2D

@onready var nivel := get_parent()
@onready var jugador: CharacterBody2D = nivel.get_node("Jugador")
@onready var enemigo: CharacterBody2D = nivel.get_node("Enemigo")
@onready var objeto: Node2D = nivel.get_node("Objeto")


func _ready() -> void:
	_rng.seed = 246
	_fondo()
	_terreno()
	_decoracion()
	_rotulos()
	_sombras = Node2D.new()
	_sombras.z_as_relative = false
	_sombras.z_index = 1
	add_child(_sombras)
	_sombras.draw.connect(_dibujar_sombras)
	for nombre in ["Jugador", "Enemigo", "Vecino", "Salida", "Objeto"]:
		nivel.get_node(nombre).z_index = 2
	objeto.recogida.connect(_al_recoger)
	z_index = 3
	# Capas de fondo y decoración tienen índices absolutos propios.


func _capa_paralaje(factor: float, indice: int) -> Parallax2D:
	var capa := Parallax2D.new()
	capa.scroll_scale = Vector2(factor, 1.0)
	capa.z_as_relative = false
	capa.z_index = indice
	add_child(capa)
	return capa


func _fondo() -> void:
	var cielo := _capa_paralaje(0.0, -9)
	_rectangulo(cielo, Rect2(-200, -100, 1600, 900), Color("#d4edfa"))
	_elipse(cielo, Vector2(896, 160), Vector2(72, 72), Color("#fff0c4"))
	_elipse(cielo, Vector2(896, 160), Vector2(53, 53), Color("#fff8de"))

	var nubes := _capa_paralaje(0.15, -8)
	for i in range(8):
		var pos := Vector2(120.0 + i * 365.0, _rng.randf_range(105, 212))
		var nube := _sprite(nubes, NUBE, pos, _rng.randf_range(0.8, 1.5))
		nube.modulate = Color(1, 1, 1, 0.85)

	var lejanas := _capa_paralaje(0.30, -7)
	_colinas(lejanas, 476, 138, 0.0061, Color("#a5cfd0"), Color("#c1e1dc"))
	var medias := _capa_paralaje(0.55, -6)
	_colinas(medias, 535, 126, 0.0073, Color("#9fc9a1"), Color("#c0dfad"))
	var valle := _capa_paralaje(0.78, -5)
	_colinas(valle, 586, 52, 0.0092, Color("#82b68e"), Color("#a8cf9f"))
	for i in range(17):
		var x := 300.0 + i * 365.0 + _rng.randf_range(-80, 80)
		var pie := 586.0 - _altura_colina(x, 52, 0.0092)
		if i % 5 == 2:
			var casa := _sprite(valle, CASA, Vector2(x, pie - 43), 0.56)
			casa.modulate = Color(0.93, 0.96, 0.91, 0.88)
		else:
			var escala := _rng.randf_range(0.38, 0.60)
			var arbol := _sprite(valle, ARBOL, Vector2(x, pie - 110 * escala), escala)
			arbol.modulate = Color(0.88, 1.0, 0.94, 0.72)


func _altura_colina(x: float, amplitud: float, frecuencia: float) -> float:
	return amplitud * (0.50 + 0.35 * sin(x * frecuencia) + 0.15 * sin(x * frecuencia * 1.63 + 1.5))


func _colinas(capa: Node2D, base: float, amplitud: float, frecuencia: float,
		color: Color, luz: Color) -> void:
	var puntos := PackedVector2Array()
	for x in range(-400, 9001, 24):
		puntos.append(Vector2(x, base - _altura_colina(x, amplitud, frecuencia)))
	var cuerpo := puntos.duplicate()
	cuerpo.append(Vector2(puntos[-1].x, 770))
	cuerpo.append(Vector2(puntos[0].x, 770))
	_poligono(capa, cuerpo, color)
	var cresta := puntos.duplicate()
	for i in range(puntos.size() - 1, -1, -1):
		cresta.append(puntos[i] + Vector2(0, 11))
	_poligono(capa, cresta, luz)


func _terreno() -> void:
	for nombre in ["Suelo", "Elevada", "Salto", "LimiteEnemigo1", "LimiteEnemigo2"]:
		var cuerpo: StaticBody2D = nivel.get_node(nombre)
		var forma: CollisionShape2D = cuerpo.get_node("CollisionShape2D")
		var tam: Vector2 = forma.shape.size
		var borde := Rect2(-tam / 2.0, tam)
		_superficies.append(Rect2(cuerpo.position + borde.position, tam))
		var visual: Polygon2D = cuerpo.get_node("Visual")
		visual.color = Color("#73b87a") if nombre == "Suelo" else Color("#589765")
		_rectangulo(cuerpo, Rect2(borde.position + Vector2(0, tam.y - 7), Vector2(tam.x, 7)), Color("#518d60"))
		_rectangulo(cuerpo, Rect2(borde.position, Vector2(tam.x, 8)), Color("#a1d997"))
		_rectangulo(cuerpo, Rect2(borde.position, Vector2(tam.x, 2)), Color("#426b53"))
		if nombre != "Suelo":
			_rectangulo(cuerpo, Rect2(borde.position, Vector2(2, tam.y)), TINTA)
			_rectangulo(cuerpo, Rect2(borde.end.x - 2, borde.position.y, 2, tam.y), TINTA)
		if tam.y >= 60:
			var n := int(tam.x / 110) if nombre == "Suelo" else 2
			for i in range(n):
				var x := borde.position.x + (i + 0.5) * tam.x / n
				var y := 10.0 if nombre == "Suelo" else 0.0
				_elipse(cuerpo, Vector2(x, y), Vector2(8, 2.5), Color("#8bc78e"))


func _decoracion() -> void:
	var plantas := Node2D.new()
	plantas.z_as_relative = false
	plantas.z_index = -1
	add_child(plantas)
	for i in range(53):
		var x := 300.0 + i * 140.0 + _rng.randf_range(-38, 38)
		if _sobre_obstaculo(x):
			continue
		var escala := _rng.randf_range(0.5, 0.9)
		_sprite(plantas, HIERBA, Vector2(x, 570 - 10 * escala), escala)
		if i % 3 == 0:
			_flor(plantas, Vector2(x + 25, 570), 15.0, Color("#fff5d5"))
		elif i % 3 == 1:
			_flor(plantas, Vector2(x - 25, 570), 11.0, Color("#f9b9a2"))
	for x in [1040, 1455]:
		_sprite(plantas, HIERBA, Vector2(x, 459), 0.6)


func _sobre_obstaculo(x: float) -> bool:
	for superficie in _superficies:
		if superficie.size.y == 60 and x > superficie.position.x - 36 and x < superficie.end.x + 36:
			return true
	return false


func _flor(capa: Node2D, pie: Vector2, alto: float, petalo: Color) -> void:
	_rectangulo(capa, Rect2(pie.x - 1, pie.y - alto, 2, alto), Color("#487957"))
	var centro := pie - Vector2(0, alto)
	for i in range(5):
		_elipse(capa, centro + Vector2.from_angle(i * TAU / 5.0) * 3.3, Vector2(3.1, 3.1), petalo)
	_elipse(capa, centro, Vector2(2.4, 2.4), SOL)


func _rotulos() -> void:
	for nombre in ["Inicio", "CartelSalida", "CartelElevada", "CartelSalto", "CartelBicho", "CartelEstrella"]:
		var rotulo: Label = nivel.get_node(nombre)
		rotulo.add_theme_font_override("font", FUENTE)
		rotulo.add_theme_color_override("font_color", TINTA)
		rotulo.add_theme_stylebox_override("normal", _papel(Color("#f7f4df"), 8, 3))
		rotulo.z_index = 4
	var interfaz: CanvasLayer = nivel.get_node("Interfaz")
	var panel := Panel.new()
	panel.position = Vector2(12, 8)
	panel.size = Vector2(740, 78)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_theme_stylebox_override("panel", _papel(CREMA, 0, 0))
	interfaz.add_child(panel)
	interfaz.move_child(panel, 0)
	var estado: Label = interfaz.get_node("Estado")
	var controles: Label = interfaz.get_node("Controles")
	for rotulo in [estado, controles]:
		rotulo.add_theme_font_override("font", FUENTE)
		rotulo.add_theme_color_override("font_color", TINTA)
	estado.position = Vector2(27, 14)
	controles.position = Vector2(27, 49)


func _papel(color: Color, margen_x: float, margen_y: float) -> StyleBoxFlat:
	var estilo := StyleBoxFlat.new()
	estilo.bg_color = color
	estilo.border_color = Color("#adc1ac")
	estilo.set_border_width_all(2)
	estilo.set_corner_radius_all(10)
	estilo.shadow_color = Color(0.18, 0.32, 0.26, 0.14)
	estilo.shadow_size = 3
	estilo.shadow_offset = Vector2(1, 3)
	estilo.content_margin_left = margen_x
	estilo.content_margin_right = margen_x
	estilo.content_margin_top = margen_y
	estilo.content_margin_bottom = margen_y
	return estilo


func _physics_process(_delta: float) -> void:
	var en_suelo := jugador.is_on_floor()
	if _suelo_previo and not en_suelo and jugador.velocity.y < -100:
		_salto_pos = jugador.position + Vector2(0, 45)
		_salto_t = 0.0
	_suelo_previo = en_suelo


func _al_recoger() -> void:
	_estrella_visible = false
	_recogida_pos = objeto.position
	_recogida_t = 0.0


func _process(delta: float) -> void:
	_tiempo += delta
	_salto_t = minf(_salto_t + delta / 0.48, 1.0)
	_recogida_t = minf(_recogida_t + delta / 0.95, 1.0)
	_sombras.queue_redraw()
	queue_redraw()


func _dibujar_sombras() -> void:
	for actor in [jugador, enemigo, nivel.get_node("Vecino")]:
		var pie: Vector2 = actor.position
		pie.y += 38.0 if actor == jugador else (18.0 if actor == enemigo else 49.6)
		var y := 570.0
		for superficie in _superficies:
			if pie.x > superficie.position.x and pie.x < superficie.end.x and pie.y <= superficie.position.y + 4:
				y = minf(y, superficie.position.y)
		var altura := clampf((y - pie.y) / 160.0, 0.0, 1.0)
		var anchura := lerpf(28.0, 17.0, altura)
		var tono := Color(0.16, 0.31, 0.22, lerpf(0.22, 0.09, altura))
		var puntos := _puntos_elipse(Vector2(pie.x + 4, y - 2), Vector2(anchura, 5))
		_sombras.draw_colored_polygon(puntos, tono)


func _draw() -> void:
	if _estrella_visible:
		var pos: Vector2 = objeto.position + objeto.get_node("Visual").position
		for i in range(3):
			var angulo := _tiempo * 1.5 + i * TAU / 3.0
			_destello(pos + Vector2.from_angle(angulo) * 32, 3.0, Color("#f0b63b"))
	if _salto_t < 1.0:
		for i in range(6):
			var direccion := Vector2.from_angle(PI + i * PI / 5.0)
			var pos := _salto_pos + direccion * (7.0 + 43.0 * _salto_t)
			var color := Color(0.98, 0.96, 0.84, 1.0 - _salto_t)
			draw_circle(pos, 5.0 * (1.0 - _salto_t) + 1.5, color, true, -1, true)
	if _recogida_t < 1.0:
		var avance := ease(_recogida_t, 0.5)
		var color := Color(SOL, 1.0 - _recogida_t)
		draw_arc(_recogida_pos, 22.0 + avance * 65, 0, TAU, 48, color, 3, true)
		for i in range(9):
			var angulo := i * TAU / 9.0
			var pos := _recogida_pos + Vector2.from_angle(angulo) * (22.0 + avance * 90)
			pos.y -= 28.0 * avance
			_destello(pos, 9.0 * (1.0 - _recogida_t) + 2.0, color)


func _destello(pos: Vector2, radio: float, color: Color) -> void:
	draw_colored_polygon(PackedVector2Array([
		pos + Vector2(0, -radio), pos + Vector2(radio * 0.28, -radio * 0.28),
		pos + Vector2(radio, 0), pos + Vector2(radio * 0.28, radio * 0.28),
		pos + Vector2(0, radio), pos + Vector2(-radio * 0.28, radio * 0.28),
		pos + Vector2(-radio, 0), pos + Vector2(-radio * 0.28, -radio * 0.28)
	]), color)


func _sprite(padre: Node2D, textura: Texture2D, pos: Vector2, escala: float) -> Sprite2D:
	var sprite := Sprite2D.new()
	sprite.texture = textura
	sprite.position = pos
	sprite.scale = Vector2.ONE * escala
	padre.add_child(sprite)
	return sprite


func _rectangulo(padre: Node2D, caja: Rect2, color: Color) -> void:
	_poligono(padre, PackedVector2Array([
		caja.position, Vector2(caja.end.x, caja.position.y), caja.end,
		Vector2(caja.position.x, caja.end.y)
	]), color)


func _elipse(padre: Node2D, centro: Vector2, radio: Vector2, color: Color) -> void:
	_poligono(padre, _puntos_elipse(centro, radio), color)


func _puntos_elipse(centro: Vector2, radio: Vector2) -> PackedVector2Array:
	var puntos := PackedVector2Array()
	for i in range(32):
		puntos.append(centro + Vector2.from_angle(i * TAU / 32.0) * radio)
	return puntos


func _poligono(padre: Node2D, puntos: PackedVector2Array, color: Color) -> void:
	var poligono := Polygon2D.new()
	poligono.polygon = puntos
	poligono.color = color
	poligono.antialiased = true
	padre.add_child(poligono)
