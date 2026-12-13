extends Node2D
## Pantalla de inicio principal de "¡PIKU CHISPAZO!"
## Escenario nocturno festivo con guirnalda de bombillas reales (PointLight2D),
## focos móviles, chispas flotantes, Piku animado y botones estilo Pikuniku.

const ANCHO := 1152.0
const ALTO := 648.0

const COLOR_TINTA := Color("1d1e26")
const COLORES_LUCES := [
	Color("ffd13f"),
	Color("e63946"),
	Color("2ec4b6"),
	Color("f15bb5"),
	Color("ff9f1c"),
]

var _tiempo: float = 0.0
var _textura_luz: GradientTexture2D
var _estrellas: Array[Dictionary] = []
var _bombillas: Array[Dictionary] = []
var _focos: Array[Dictionary] = []
var _luciernagas: Array[Dictionary] = []
var _cohetes_particulas: Array[Dictionary] = []
var _temporizador_cohete: float = 0.0

var _piku: Node2D
var _piku_cuerpo: Node2D
var _piku_pierna_izq: Line2D
var _piku_pierna_der: Line2D
var _piku_pupila_izq: Polygon2D
var _piku_pupila_der: Polygon2D
var _piku_base_pos := Vector2(215.0, 486.0)
var _capa_fuegos: Node2D

var _titulo_box: Control
var _titulo_base_y: float = 64.0
var _botones: Array[Button] = []
var _camara: Camera2D


func _ready() -> void:
	_camara = Camera2D.new()
	_camara.position = Vector2(ANCHO * 0.5, ALTO * 0.5)
	_camara.enabled = true
	add_child(_camara)
	get_viewport().size_changed.connect(_ajustar_camara)
	_ajustar_camara()

	_textura_luz = _crear_textura_luz()
	_construir_fondo_y_luces()
	_construir_piku()
	_construir_ui()


func _ajustar_camara() -> void:
	if _camara == null:
		return
	var tam := get_viewport_rect().size
	if tam.x <= 0.0 or tam.y <= 0.0:
		return
	var factor := maxf(tam.x / ANCHO, tam.y / ALTO)
	_camara.zoom = Vector2(factor, factor)


func _process(delta: float) -> void:
	_tiempo += delta
	_animar_estrellas()
	_animar_bombillas()
	_animar_focos()
	_animar_luciernagas(delta)
	_animar_cohetes(delta)
	_animar_piku()
	_animar_titulo()


func _crear_textura_luz() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.35, 0.72, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 1.0, 1.0, 0.65),
		Color(1.0, 1.0, 1.0, 0.18),
		Color(1.0, 1.0, 1.0, 0.0),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 256
	tex.height = 256
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	return tex


func _construir_fondo_y_luces() -> void:
	# Modulador cálido crepuscular sobre el mundo 2D (no afecta a CanvasLayer UI).
	var modulador := CanvasModulate.new()
	modulador.color = Color(0.56, 0.58, 0.80, 1.0)
	add_child(modulador)

	# Cielo degradado en bandas planas estilo Pikuniku.
	var bandas := [
		{"y": 0.0, "h": 210.0, "color": Color("1f1d38")},
		{"y": 200.0, "h": 190.0, "color": Color("2b284d")},
		{"y": 370.0, "h": 160.0, "color": Color("393463")},
		{"y": 500.0, "h": 160.0, "color": Color("463f75")},
	]
	for b in bandas:
		var rect := ColorRect.new()
		rect.position = Vector2(-120.0, b["y"])
		rect.size = Vector2(ANCHO + 240.0, b["h"])
		rect.color = b["color"]
		rect.z_index = -20
		add_child(rect)

	# Estrellas parpadeantes.
	for i in range(42):
		var estrella := Polygon2D.new()
		var r := randf_range(2.0, 4.2)
		estrella.polygon = _poligono_circulo(r, 6)
		estrella.color = Color("fff8e9") if i % 4 != 0 else Color("ffd166")
		estrella.position = Vector2(randf_range(30.0, ANCHO - 30.0), randf_range(24.0, 340.0))
		estrella.z_index = -18
		add_child(estrella)
		_estrellas.append({
			"nodo": estrella,
			"fase": randf_range(0.0, TAU),
			"vel": randf_range(1.6, 3.8),
		})

	# Luna simpática luminosa arriba a la derecha.
	var luna := Node2D.new()
	luna.position = Vector2(968.0, 118.0)
	luna.z_index = -16
	add_child(luna)

	var luna_halo := _crear_luz(Color("fff0b3"), 0.85, 2.4)
	luna.add_child(luna_halo)

	var luna_disco := Polygon2D.new()
	luna_disco.polygon = _poligono_circulo(40.0, 28)
	luna_disco.color = Color("ffe680")
	luna.add_child(luna_disco)

	var luna_borde := Line2D.new()
	luna_borde.width = 4.0
	luna_borde.default_color = COLOR_TINTA
	luna_borde.closed = true
	luna_borde.points = _poligono_circulo(40.0, 28)
	luna.add_child(luna_borde)

	# Capa de fuegos artificiales discretos al fondo.
	_capa_fuegos = Node2D.new()
	_capa_fuegos.z_index = -14
	add_child(_capa_fuegos)

	# Colinas lejanas y pradera principal.
	_crear_colina(Vector2(240.0, 565.0), 420.0, 145.0, Color("246a64"), -12)
	_crear_colina(Vector2(880.0, 560.0), 460.0, 165.0, Color("1f5c59"), -12)
	_crear_colina(Vector2(576.0, 625.0), 760.0, 175.0, Color("38b06d"), -8)

	var suelo := ColorRect.new()
	suelo.position = Vector2(-120.0, 540.0)
	suelo.size = Vector2(ANCHO + 240.0, 160.0)
	suelo.color = Color("43c59e")
	suelo.z_index = -9
	add_child(suelo)

	# Siluetas de casitas del pueblo con ventanas encendidas y luz cálida.
	_crear_casita_iluminada(Vector2(890.0, 498.0), Color("e63946"), 1.0)
	_crear_casita_iluminada(Vector2(1015.0, 508.0), Color("ff9f1c"), 0.82)
	_crear_casita_iluminada(Vector2(85.0, 514.0), Color("3e8de3"), 0.78)

	# Focos festivos que barren el cielo desde las esquinas inferiores.
	_crear_foco(Vector2(90.0, ALTO + 10.0), Color(0.25, 0.82, 0.96, 0.14), Color("45d9cb"), -0.38, 0.26, 0.0)
	_crear_foco(Vector2(ANCHO - 90.0, ALTO + 10.0), Color(1.0, 0.78, 0.25, 0.14), Color("ffd13f"), 0.38, -0.26, 1.8)

	# Guirnalda superior de bombillas de colores con PointLight2D reales.
	_crear_guirnalda()

	# Luz protagonista detrás de Piku y del título central.
	var luz_titulo := _crear_luz(Color("ffe8a3"), 0.95, 3.6)
	luz_titulo.position = Vector2(ANCHO * 0.5, 165.0)
	add_child(luz_titulo)

	var luz_piku := _crear_luz(Color("ffcf7d"), 1.15, 2.2)
	luz_piku.position = _piku_base_pos + Vector2(0.0, -24.0)
	add_child(luz_piku)

	# Luciérnagas/chispas flotando por la escena.
	for i in range(18):
		var chispa := Node2D.new()
		chispa.position = Vector2(randf_range(40.0, ANCHO - 40.0), randf_range(120.0, ALTO - 60.0))
		chispa.z_index = 2
		add_child(chispa)

		var color_c: Color = COLORES_LUCES[i % COLORES_LUCES.size()]
		var punto := Polygon2D.new()
		punto.polygon = _poligono_circulo(randf_range(2.5, 4.5), 8)
		punto.color = color_c
		chispa.add_child(punto)

		_luciernagas.append({
			"nodo": chispa,
			"base_x": chispa.position.x,
			"vel_y": randf_range(14.0, 32.0),
			"fase": randf_range(0.0, TAU),
		})


func _crear_luz(color: Color, energia: float, escala: float) -> PointLight2D:
	var luz := PointLight2D.new()
	luz.texture = _textura_luz
	luz.color = color
	luz.energy = energia
	luz.texture_scale = escala
	luz.blend_mode = Light2D.BLEND_MODE_ADD
	luz.range_layer_min = -1
	luz.range_layer_max = 5
	return luz


func _crear_colina(centro: Vector2, rx: float, ry: float, color: Color, z: int) -> void:
	var pts := PackedVector2Array()
	var pasos := 28
	for i in range(pasos + 1):
		var ang := PI + (PI * i / float(pasos))
		pts.append(Vector2(cos(ang) * rx, sin(ang) * ry))
	var colina := Polygon2D.new()
	colina.polygon = pts
	colina.color = color
	colina.position = centro
	colina.z_index = z
	add_child(colina)


func _crear_casita_iluminada(pos_base: Vector2, color_tejado: Color, escala: float) -> void:
	var casa := Node2D.new()
	casa.position = pos_base
	casa.scale = Vector2.ONE * escala
	casa.z_index = -6
	add_child(casa)

	var cuerpo := Polygon2D.new()
	cuerpo.polygon = PackedVector2Array([
		Vector2(-38, 0), Vector2(38, 0), Vector2(38, -56), Vector2(-38, -56)
	])
	cuerpo.color = Color("fff3d6")
	casa.add_child(cuerpo)

	var tejado := Polygon2D.new()
	tejado.polygon = PackedVector2Array([
		Vector2(-48, -54), Vector2(48, -54), Vector2(0, -96)
	])
	tejado.color = color_tejado
	casa.add_child(tejado)

	var ventana := Polygon2D.new()
	ventana.polygon = PackedVector2Array([
		Vector2(-14, -18), Vector2(14, -18), Vector2(14, -40), Vector2(-14, -40)
	])
	ventana.color = Color("ffd13f")
	casa.add_child(ventana)

	var luz_ventana := _crear_luz(Color("ffcf5c"), 1.05, 1.35)
	luz_ventana.position = Vector2(0.0, -29.0)
	casa.add_child(luz_ventana)


func _crear_foco(origen: Vector2, color_haz: Color, color_luz: Color,
		angulo_base: float, amplitud: float, fase: float) -> void:
	var foco := Node2D.new()
	foco.position = origen
	foco.rotation = angulo_base
	foco.z_index = -5
	add_child(foco)

	var haz := Polygon2D.new()
	haz.polygon = PackedVector2Array([
		Vector2(-12, 0), Vector2(12, 0), Vector2(150, -760), Vector2(-150, -760)
	])
	haz.color = color_haz
	foco.add_child(haz)

	var luz_haz := _crear_luz(color_luz, 0.9, 2.8)
	luz_haz.position = Vector2(0.0, -340.0)
	foco.add_child(luz_haz)

	_focos.append({
		"nodo": foco,
		"base": angulo_base,
		"amplitud": amplitud,
		"fase": fase,
	})


func _crear_guirnalda() -> void:
	var cable := Line2D.new()
	cable.width = 4.0
	cable.default_color = COLOR_TINTA
	cable.z_index = 4
	var puntos := PackedVector2Array()
	var segmentos := 32
	for i in range(segmentos + 1):
		var t := float(i) / float(segmentos)
		var x := lerpf(30.0, ANCHO - 30.0, t)
		var y := 18.0 + sin(t * PI) * 28.0
		puntos.append(Vector2(x, y))
	cable.points = puntos
	add_child(cable)

	var cantidad := 9
	for i in range(cantidad):
		var t := float(i + 1) / float(cantidad + 1)
		var pos := Vector2(lerpf(30.0, ANCHO - 30.0, t), 18.0 + sin(t * PI) * 28.0)
		var color_b: Color = COLORES_LUCES[i % COLORES_LUCES.size()]

		var bombilla := Node2D.new()
		bombilla.position = pos + Vector2(0.0, 10.0)
		bombilla.z_index = 5
		add_child(bombilla)

		var disco := Polygon2D.new()
		disco.polygon = _poligono_circulo(9.0, 12)
		disco.color = color_b
		bombilla.add_child(disco)

		var borde := Line2D.new()
		borde.width = 2.5
		borde.default_color = COLOR_TINTA
		borde.closed = true
		borde.points = _poligono_circulo(9.0, 12)
		bombilla.add_child(borde)

		var luz := _crear_luz(color_b, 1.35, 1.45)
		bombilla.add_child(luz)

		_bombillas.append({
			"disco": disco,
			"luz": luz,
			"color": color_b,
			"fase": float(i) * 0.75,
		})


func _construir_piku() -> void:
	_piku = Node2D.new()
	_piku.position = _piku_base_pos
	_piku.z_index = 3
	add_child(_piku)

	_piku_pierna_izq = Line2D.new()
	_piku_pierna_izq.width = 7.0
	_piku_pierna_izq.default_color = COLOR_TINTA
	_piku_pierna_izq.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_piku_pierna_izq.end_cap_mode = Line2D.LINE_CAP_ROUND
	_piku_pierna_izq.points = PackedVector2Array([Vector2(-16, 12), Vector2(-20, 42), Vector2(-28, 42)])
	_piku.add_child(_piku_pierna_izq)

	_piku_pierna_der = Line2D.new()
	_piku_pierna_der.width = 7.0
	_piku_pierna_der.default_color = COLOR_TINTA
	_piku_pierna_der.begin_cap_mode = Line2D.LINE_CAP_ROUND
	_piku_pierna_der.end_cap_mode = Line2D.LINE_CAP_ROUND
	_piku_pierna_der.points = PackedVector2Array([Vector2(16, 12), Vector2(20, 42), Vector2(28, 42)])
	_piku.add_child(_piku_pierna_der)

	_piku_cuerpo = Node2D.new()
	_piku.add_child(_piku_cuerpo)

	# Cuerpo elástico rojo estilo Pikuniku.
	var silueta := PackedVector2Array()
	for i in range(28):
		var a := TAU * float(i) / 28.0
		silueta.append(Vector2(cos(a) * 38.0, sin(a) * 44.0 - 18.0))
	var cuerpo := Polygon2D.new()
	cuerpo.polygon = silueta
	cuerpo.color = Color("e63946")
	_piku_cuerpo.add_child(cuerpo)

	var contorno := Line2D.new()
	contorno.width = 5.0
	contorno.default_color = COLOR_TINTA
	contorno.closed = true
	contorno.points = silueta
	_piku_cuerpo.add_child(contorno)

	# Ojos grandes expresivos.
	for x_ojo in [-13.0, 13.0]:
		var ojo := Polygon2D.new()
		ojo.polygon = _poligono_circulo(10.0, 14)
		ojo.color = Color.WHITE
		ojo.position = Vector2(x_ojo, -28.0)
		_piku_cuerpo.add_child(ojo)

	_piku_pupila_izq = Polygon2D.new()
	_piku_pupila_izq.polygon = _poligono_circulo(4.8, 12)
	_piku_pupila_izq.color = COLOR_TINTA
	_piku_pupila_izq.position = Vector2(-11.0, -28.0)
	_piku_cuerpo.add_child(_piku_pupila_izq)

	_piku_pupila_der = Polygon2D.new()
	_piku_pupila_der.polygon = _poligono_circulo(4.8, 12)
	_piku_pupila_der.color = COLOR_TINTA
	_piku_pupila_der.position = Vector2(15.0, -28.0)
	_piku_cuerpo.add_child(_piku_pupila_der)

	# Sonrisa simpática.
	var sonrisa := Line2D.new()
	sonrisa.width = 4.0
	sonrisa.default_color = COLOR_TINTA
	sonrisa.begin_cap_mode = Line2D.LINE_CAP_ROUND
	sonrisa.end_cap_mode = Line2D.LINE_CAP_ROUND
	sonrisa.points = PackedVector2Array([
		Vector2(-10, -10), Vector2(-4, -5), Vector2(4, -5), Vector2(10, -10)
	])
	_piku_cuerpo.add_child(sonrisa)


func _construir_ui() -> void:
	var capa := CanvasLayer.new()
	capa.name = "UIPantallaInicio"
	capa.layer = 10
	add_child(capa)

	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	TemaUI.aplicar(raiz)
	capa.add_child(raiz)

	# Bloque de título centrado arriba.
	_titulo_box = Control.new()
	_titulo_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_titulo_box.offset_left = -430.0
	_titulo_box.offset_right = 430.0
	_titulo_box.offset_top = _titulo_base_y
	_titulo_box.offset_bottom = _titulo_base_y + 150.0
	_titulo_box.pivot_offset = Vector2(430.0, 75.0)
	raiz.add_child(_titulo_box)

	var titulo := Label.new()
	titulo.text = "¡PIKU CHISPAZO!"
	titulo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	titulo.offset_bottom = 96.0
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	titulo.add_theme_font_size_override("font_size", 68)
	titulo.add_theme_color_override("font_color", TemaUI.AMARILLO)
	titulo.add_theme_color_override("font_outline_color", COLOR_TINTA)
	titulo.add_theme_constant_override("outline_size", 14)
	_titulo_box.add_child(titulo)

	var sub_panel := PanelContainer.new()
	sub_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	sub_panel.offset_left = -215.0
	sub_panel.offset_right = 215.0
	sub_panel.offset_top = 98.0
	sub_panel.offset_bottom = 138.0
	sub_panel.add_theme_stylebox_override("panel", TemaUI.caja(TemaUI.TEAL, COLOR_TINTA, 18, 3, 18, 6))
	_titulo_box.add_child(sub_panel)

	var subtitulo := Label.new()
	subtitulo.text = "La Gran Rebelión de las Esquinas"
	subtitulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitulo.add_theme_font_size_override("font_size", 20)
	subtitulo.add_theme_color_override("font_color", Color.WHITE)
	subtitulo.add_theme_color_override("font_outline_color", COLOR_TINTA)
	subtitulo.add_theme_constant_override("outline_size", 5)
	sub_panel.add_child(subtitulo)

	# Tarjeta central con los botones del menú principal.
	var tarjeta := PanelContainer.new()
	tarjeta.set_anchors_preset(Control.PRESET_CENTER)
	tarjeta.offset_left = -185.0
	tarjeta.offset_right = 185.0
	tarjeta.offset_top = -52.0
	tarjeta.offset_bottom = 218.0
	tarjeta.add_theme_stylebox_override("panel", TemaUI.caja(TemaUI.CREMA, COLOR_TINTA, 24, 5, 24, 22))
	raiz.add_child(tarjeta)

	var lista := VBoxContainer.new()
	lista.add_theme_constant_override("separation", 12)
	lista.alignment = BoxContainer.ALIGNMENT_CENTER
	tarjeta.add_child(lista)

	var hay_guardado := GameState.hay_partida_guardada()
	var opciones := []
	if hay_guardado:
		opciones.append({
			"texto": "Continuar partida",
			"color": TemaUI.AMARILLO,
			"hover": Color("ffe070"),
			"borde": Color("cc9a10"),
			"texto_color": COLOR_TINTA,
			"outline_color": Color.WHITE,
			"accion": func(): GameState.continuar_partida(),
		})
	opciones.append({
		"texto": "Nueva partida" if hay_guardado else "¡Jugar!",
		"color": TemaUI.VERDE,
		"hover": Color("58dab2"),
		"borde": Color("248c6f"),
		"texto_color": Color.WHITE,
		"outline_color": COLOR_TINTA,
		"accion": func(): GameState.nueva_partida(),
	})
	opciones.append({
		"texto": "Créditos",
		"color": TemaUI.ROSA,
		"hover": Color("f67cc4"),
		"borde": Color("b83584"),
		"texto_color": Color.WHITE,
		"outline_color": COLOR_TINTA,
		"accion": func(): GameState.ir_a_menu("res://escenas/creditos.tscn"),
	})
	opciones.append({
		"texto": "Salir",
		"color": TemaUI.ROJO,
		"hover": Color("f05a66"),
		"borde": Color("a6202b"),
		"texto_color": Color.WHITE,
		"outline_color": COLOR_TINTA,
		"accion": func(): get_tree().quit(),
	})

	for opt in opciones:
		var b := Button.new()
		b.text = opt["texto"]
		b.custom_minimum_size = Vector2(0, 50)
		b.focus_mode = Control.FOCUS_ALL
		b.add_theme_font_size_override("font_size", 21)
		b.add_theme_color_override("font_color", opt["texto_color"])
		b.add_theme_color_override("font_hover_color", opt["texto_color"])
		b.add_theme_color_override("font_pressed_color", opt["texto_color"])
		b.add_theme_color_override("font_focus_color", opt["texto_color"])
		b.add_theme_color_override("font_outline_color", opt["outline_color"])
		b.add_theme_constant_override("outline_size", 4)
		b.add_theme_stylebox_override("normal", TemaUI.caja(opt["color"], opt["borde"], 14, 3, 14, 8))
		b.add_theme_stylebox_override("hover", TemaUI.caja(opt["hover"], opt["borde"], 14, 3, 14, 8))
		b.add_theme_stylebox_override("pressed", TemaUI.caja(opt["borde"], COLOR_TINTA, 14, 3, 14, 8))
		b.pressed.connect(opt["accion"])
		lista.add_child(b)
		_botones.append(b)

	# Navegación circular con teclado entre los botones visibles.
	for i in range(_botones.size()):
		var prev_idx := (i - 1 + _botones.size()) % _botones.size()
		var next_idx := (i + 1) % _botones.size()
		_botones[i].focus_neighbor_top = _botones[i].get_path_to(_botones[prev_idx])
		_botones[i].focus_neighbor_bottom = _botones[i].get_path_to(_botones[next_idx])

	if not _botones.is_empty():
		_botones[0].call_deferred("grab_focus")

	# Pie de pantalla con controles y dedicatoria.
	var pie := Label.new()
	pie.text = "↑ ↓ / D-Pad elegir  ·  Enter / A aceptar  ·  Creado por Jesús Berrozpe para Elia y Álvar"
	pie.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	pie.offset_top = -38.0
	pie.offset_bottom = -10.0
	pie.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pie.add_theme_font_size_override("font_size", 15)
	pie.add_theme_color_override("font_color", TemaUI.CREMA)
	pie.add_theme_color_override("font_outline_color", COLOR_TINTA)
	pie.add_theme_constant_override("outline_size", 5)
	raiz.add_child(pie)


func _unhandled_input(event: InputEvent) -> void:
	if _botones.is_empty():
		return
	if get_viewport().gui_get_focus_owner() == null and (
		event.is_action_pressed("ui_up") or event.is_action_pressed("ui_down")
	):
		_botones[0].grab_focus()
		get_viewport().set_input_as_handled()


func _animar_estrellas() -> void:
	for e in _estrellas:
		var s := 0.72 + 0.32 * sin(_tiempo * e["vel"] + e["fase"])
		var nodo: Polygon2D = e["nodo"]
		nodo.scale = Vector2.ONE * s
		nodo.modulate.a = clampf(0.5 + 0.5 * sin(_tiempo * e["vel"] + e["fase"]), 0.25, 1.0)


func _animar_bombillas() -> void:
	for b in _bombillas:
		var pulso := 0.5 + 0.5 * sin(_tiempo * 3.2 + b["fase"])
		var luz: PointLight2D = b["luz"]
		var disco: Polygon2D = b["disco"]
		luz.energy = 0.85 + pulso * 0.85
		disco.color = (b["color"] as Color).lightened(pulso * 0.35)


func _animar_focos() -> void:
	for f in _focos:
		var nodo: Node2D = f["nodo"]
		nodo.rotation = f["base"] + sin(_tiempo * 0.85 + f["fase"]) * f["amplitud"]


func _animar_luciernagas(delta: float) -> void:
	for l in _luciernagas:
		var nodo: Node2D = l["nodo"]
		nodo.position.y -= l["vel_y"] * delta
		nodo.position.x = l["base_x"] + sin(_tiempo * 2.0 + l["fase"]) * 18.0
		nodo.modulate.a = 0.45 + 0.55 * abs(sin(_tiempo * 2.5 + l["fase"]))
		if nodo.position.y < -20.0:
			nodo.position.y = ALTO + 20.0
			l["base_x"] = randf_range(40.0, ANCHO - 40.0)


func _animar_cohetes(delta: float) -> void:
	_temporizador_cohete += delta
	if _temporizador_cohete >= 1.65:
		_temporizador_cohete = 0.0
		_lanzar_chispazo()

	var vivas: Array[Dictionary] = []
	for p in _cohetes_particulas:
		var n: Polygon2D = p["nodo"]
		p["vida"] -= delta
		if p["vida"] > 0.0:
			p["vel"].y += 170.0 * delta
			n.position += p["vel"] * delta
			n.modulate.a = clampf(p["vida"] / 1.1, 0.0, 1.0)
			vivas.append(p)
		else:
			n.queue_free()
	_cohetes_particulas = vivas


func _lanzar_chispazo() -> void:
	var centro := Vector2(randf_range(140.0, ANCHO - 140.0), randf_range(95.0, 260.0))
	var color: Color = COLORES_LUCES[randi() % COLORES_LUCES.size()]
	for i in range(12):
		var a := (TAU / 12.0) * float(i) + randf_range(-0.12, 0.12)
		var vel := Vector2(cos(a), sin(a)) * randf_range(75.0, 155.0)
		var chispa := Polygon2D.new()
		chispa.polygon = PackedVector2Array([-4, -4, 4, -4, 4, 4, -4, 4])
		chispa.color = color
		chispa.position = centro
		_capa_fuegos.add_child(chispa)
		_cohetes_particulas.append({
			"nodo": chispa,
			"vel": vel,
			"vida": randf_range(0.75, 1.2),
		})


func _animar_piku() -> void:
	if _piku == null:
		return
	var salto := absf(sin(_tiempo * 3.1))
	_piku.position.y = _piku_base_pos.y - salto * 22.0
	var estiramiento := 1.0 + (salto - 0.5) * 0.14
	_piku_cuerpo.scale = Vector2(1.0 / sqrt(estiramiento), estiramiento)
	_piku_cuerpo.rotation = sin(_tiempo * 1.55) * 0.06
	var mirada := Vector2(sin(_tiempo * 1.1) * 3.0, cos(_tiempo * 0.8) * 1.8)
	_piku_pupila_izq.position = Vector2(-13.0, -28.0) + mirada
	_piku_pupila_der.position = Vector2(13.0, -28.0) + mirada


func _animar_titulo() -> void:
	if _titulo_box == null:
		return
	_titulo_box.offset_top = _titulo_base_y + sin(_tiempo * 2.2) * 5.0
	var s := 1.0 + sin(_tiempo * 2.2) * 0.018
	_titulo_box.scale = Vector2.ONE * s


func _poligono_circulo(radio: float, lados: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(lados):
		var ang := TAU * float(i) / float(lados)
		pts.append(Vector2(cos(ang), sin(ang)) * radio)
	return pts
