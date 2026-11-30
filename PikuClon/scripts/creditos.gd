extends Node2D
## Pantalla de créditos de "¡PIKU CHISPAZO!".
## Dedicatoria principal a Jesús Berrozpe y sus hijos Elia y Álvar,
## acompañada de luces suaves, estrellas parpadeantes y retorno rápido al inicio.

const ANCHO := 1152.0
const ALTO := 648.0
const COLOR_TINTA := Color("1d1e26")

var _tiempo: float = 0.0
var _textura_luz: GradientTexture2D
var _estrellas: Array[Dictionary] = []
var _luces: Array[Dictionary] = []
var _corazon: Polygon2D
var _boton_volver: Button
var _camara: Camera2D


func _ready() -> void:
	_camara = Camera2D.new()
	_camara.position = Vector2(ANCHO * 0.5, ALTO * 0.5)
	_camara.enabled = true
	add_child(_camara)
	get_viewport().size_changed.connect(_ajustar_camara)
	_ajustar_camara()

	_textura_luz = _crear_textura_luz()
	_construir_escenario()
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
	for e in _estrellas:
		var nodo: Polygon2D = e["nodo"]
		nodo.modulate.a = clampf(0.35 + 0.65 * absf(sin(_tiempo * e["vel"] + e["fase"])), 0.25, 1.0)
	for l in _luces:
		var luz: PointLight2D = l["nodo"]
		luz.energy = l["base"] + sin(_tiempo * 1.8 + l["fase"]) * 0.28
	if _corazon != null:
		_corazon.scale = Vector2.ONE * (1.0 + sin(_tiempo * 3.4) * 0.12)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_volver_al_inicio()
			get_viewport().set_input_as_handled()


func _volver_al_inicio() -> void:
	GameState.ir_a_menu("res://escenas/pantalla_inicio.tscn")


func _crear_textura_luz() -> GradientTexture2D:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.4, 1.0])
	grad.colors = PackedColorArray([
		Color(1.0, 1.0, 1.0, 1.0),
		Color(1.0, 1.0, 1.0, 0.45),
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


func _construir_escenario() -> void:
	var modulador := CanvasModulate.new()
	modulador.color = Color(0.58, 0.56, 0.78, 1.0)
	add_child(modulador)

	var cielo := ColorRect.new()
	cielo.position = Vector2(-120.0, -40.0)
	cielo.size = Vector2(ANCHO + 240.0, ALTO + 80.0)
	cielo.color = Color("23213d")
	cielo.z_index = -20
	add_child(cielo)

	for i in range(46):
		var est := Polygon2D.new()
		est.polygon = _poligono_circulo(randf_range(2.0, 4.0), 6)
		est.color = Color("fff8e9") if i % 3 != 0 else Color("ffd166")
		est.position = Vector2(randf_range(24.0, ANCHO - 24.0), randf_range(24.0, ALTO - 24.0))
		est.z_index = -15
		add_child(est)
		_estrellas.append({
			"nodo": est,
			"fase": randf_range(0.0, TAU),
			"vel": randf_range(1.4, 3.2),
		})

	var configuracion_luces := [
		{"pos": Vector2(210.0, 170.0), "color": Color("ffd13f"), "escala": 2.8, "base": 0.95, "fase": 0.0},
		{"pos": Vector2(945.0, 180.0), "color": Color("f15bb5"), "escala": 2.8, "base": 0.90, "fase": 1.6},
		{"pos": Vector2(230.0, 495.0), "color": Color("2ec4b6"), "escala": 2.6, "base": 0.85, "fase": 3.1},
		{"pos": Vector2(935.0, 490.0), "color": Color("ff9f1c"), "escala": 2.6, "base": 0.90, "fase": 4.4},
	]
	for cfg in configuracion_luces:
		var luz := PointLight2D.new()
		luz.texture = _textura_luz
		luz.position = cfg["pos"]
		luz.color = cfg["color"]
		luz.texture_scale = cfg["escala"]
		luz.energy = cfg["base"]
		luz.blend_mode = Light2D.BLEND_MODE_ADD
		luz.range_layer_min = -1
		luz.range_layer_max = 5
		add_child(luz)
		_luces.append({"nodo": luz, "base": cfg["base"], "fase": cfg["fase"]})


func _construir_ui() -> void:
	var capa := CanvasLayer.new()
	capa.name = "UICreditos"
	capa.layer = 10
	add_child(capa)

	var raiz := Control.new()
	raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	TemaUI.aplicar(raiz)
	capa.add_child(raiz)

	var panel := Control.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left = -360.0
	panel.offset_right = 360.0
	panel.offset_top = -255.0
	panel.offset_bottom = 255.0
	raiz.add_child(panel)

	var titulo := Label.new()
	titulo.name = "Titulo"
	titulo.text = "CRÉDITOS"
	titulo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	titulo.offset_top = 8.0
	titulo.offset_bottom = 44.0
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	panel.add_child(titulo)

	TemaUI.vistir_panel(panel, TemaUI.ROSA)

	var cuerpo := VBoxContainer.new()
	cuerpo.set_anchors_preset(Control.PRESET_FULL_RECT)
	cuerpo.offset_left = 38.0
	cuerpo.offset_right = -38.0
	cuerpo.offset_top = 68.0
	cuerpo.offset_bottom = -24.0
	cuerpo.add_theme_constant_override("separation", 14)
	cuerpo.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(cuerpo)

	# Icono decorativo de corazón cálido sobre la dedicatoria.
	var contenedor_corazon := Control.new()
	contenedor_corazon.custom_minimum_size = Vector2(0, 34)
	cuerpo.add_child(contenedor_corazon)

	_corazon = Polygon2D.new()
	_corazon.color = TemaUI.ROJO
	_corazon.position = Vector2(322.0, 18.0)
	_corazon.polygon = PackedVector2Array([
		Vector2(0, 14), Vector2(-16, -2), Vector2(-12, -14), Vector2(0, -6),
		Vector2(12, -14), Vector2(16, -2)
	])
	contenedor_corazon.add_child(_corazon)

	# Tarjeta destacada de dedicatoria familiar.
	var dedicatoria := PanelContainer.new()
	dedicatoria.add_theme_stylebox_override("panel", TemaUI.caja(Color("fff0c2"), TemaUI.NARANJA, 18, 4, 24, 18))
	cuerpo.add_child(dedicatoria)

	var box_ded := VBoxContainer.new()
	box_ded.add_theme_constant_override("separation", 6)
	dedicatoria.add_child(box_ded)

	var nombre_juego := Label.new()
	nombre_juego.text = "¡PIKU CHISPAZO!"
	nombre_juego.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nombre_juego.add_theme_font_size_override("font_size", 28)
	nombre_juego.add_theme_color_override("font_color", TemaUI.ROJO)
	nombre_juego.add_theme_color_override("font_outline_color", COLOR_TINTA)
	nombre_juego.add_theme_constant_override("outline_size", 5)
	box_ded.add_child(nombre_juego)

	var autor := Label.new()
	autor.text = "Juego creado por Jesús Berrozpe"
	autor.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	autor.add_theme_font_size_override("font_size", 24)
	autor.add_theme_color_override("font_color", COLOR_TINTA)
	box_ded.add_child(autor)

	var hijos := Label.new()
	hijos.text = "para sus hijos Elia y Álvar"
	hijos.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hijos.add_theme_font_size_override("font_size", 25)
	hijos.add_theme_color_override("font_color", TemaUI.TEAL)
	hijos.add_theme_color_override("font_outline_color", COLOR_TINTA)
	hijos.add_theme_constant_override("outline_size", 4)
	box_ded.add_child(hijos)

	var frase := Label.new()
	frase.text = "Con todo el cariño, risas, patadas voladoras y aventuras compartidas."
	frase.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	frase.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	frase.add_theme_font_size_override("font_size", 15)
	frase.add_theme_color_override("font_color", Color("6b5f54"))
	box_ded.add_child(frase)

	# Bloques de créditos.
	var rejilla := GridContainer.new()
	rejilla.columns = 2
	rejilla.add_theme_constant_override("h_separation", 18)
	rejilla.add_theme_constant_override("v_separation", 8)
	rejilla.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	cuerpo.add_child(rejilla)

	var filas := [
		["Dirección, Historia y Programación", "Jesús Berrozpe"],
		["Diseño de Personajes y Pruebas", "Elia y Álvar"],
		["Motor del Juego", "Godot Engine 4.7"],
	]
	for fila in filas:
		var rol := Label.new()
		rol.text = fila[0] + ":"
		rol.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		rol.add_theme_font_size_override("font_size", 16)
		rol.add_theme_color_override("font_color", Color("6b5f54"))
		rejilla.add_child(rol)

		var valor := Label.new()
		valor.text = fila[1]
		valor.add_theme_font_size_override("font_size", 16)
		valor.add_theme_color_override("font_color", COLOR_TINTA)
		rejilla.add_child(valor)

	_boton_volver = Button.new()
	_boton_volver.text = "Volver al inicio  [Esc / Enter]"
	_boton_volver.custom_minimum_size = Vector2(310, 48)
	_boton_volver.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_boton_volver.focus_mode = Control.FOCUS_ALL
	_boton_volver.add_theme_stylebox_override("normal", TemaUI.caja(TemaUI.AZUL, Color("296ab8"), 14, 3, 18, 8))
	_boton_volver.add_theme_stylebox_override("hover", TemaUI.caja(Color("5aa3f2"), Color("296ab8"), 14, 3, 18, 8))
	_boton_volver.add_theme_stylebox_override("pressed", TemaUI.caja(Color("296ab8"), Color("1e518f"), 14, 3, 18, 8))
	_boton_volver.pressed.connect(_volver_al_inicio)
	cuerpo.add_child(_boton_volver)
	_boton_volver.call_deferred("grab_focus")


func _poligono_circulo(radio: float, lados: int) -> PackedVector2Array:
	var pts := PackedVector2Array()
	for i in range(lados):
		var ang := TAU * float(i) / float(lados)
		pts.append(Vector2(cos(ang), sin(ang)) * radio)
	return pts
