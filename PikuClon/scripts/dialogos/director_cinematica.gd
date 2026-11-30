class_name DirectorCinematica
extends CanvasLayer
## Director de diálogos y mini-cinemáticas estilo Pikuniku.
## Orquesta cada secuencia en una cadena declarativa usando Tween.tween_await().

signal paso_confirmado
signal secuencia_iniciada(secuencia: SecuenciaDialogoData)
signal linea_mostrada(indice: int, linea: LineaDialogoData)
signal secuencia_terminada(secuencia: SecuenciaDialogoData)
signal _escritura_terminada

var _contenedor: Control
var _panel: Control
var _estilo_panel: StyleBoxFlat
var _placa_hablante: Control
var _estilo_hablante: StyleBoxFlat
var _etiqueta_hablante: Label
var _etiqueta_texto: Label
var _etiqueta_continuar: Label
var _sonido_voz: AudioStreamPlayer

var _secuencia_actual: SecuenciaDialogoData
var _tween_principal: Tween
var _tween_escritura: Tween
var _tween_camara: Tween
var _camara_activa: Camera2D
var _zoom_original: Vector2 = Vector2.ONE
var _escribiendo: bool = false
var _activa: bool = false
var _pulso_tiempo: float = 0.0
var _voz_timer: float = 0.0


static func obtener_o_crear(arbol: SceneTree) -> DirectorCinematica:
	if arbol == null or arbol.root == null:
		return null
	var existente := arbol.root.get_node_or_null("DirectorCinematicaGlobal") as DirectorCinematica
	if existente != null:
		return existente
	var nuevo := DirectorCinematica.new()
	nuevo.name = "DirectorCinematicaGlobal"
	arbol.root.add_child(nuevo)
	return nuevo


func _ready() -> void:
	layer = 20
	_construir_interfaz()
	_contenedor.visible = false


func _exit_tree() -> void:
	_detener_tweens()
	_restaurar_estado()


func _process(delta: float) -> void:
	if not _activa:
		return
	if _etiqueta_continuar.visible:
		_pulso_tiempo += delta * 6.0
		_etiqueta_continuar.modulate.a = 0.6 + sin(_pulso_tiempo) * 0.35
	if _escribiendo and _sonido_voz.stream != null:
		_voz_timer -= delta
		if _voz_timer <= 0.0:
			_voz_timer = 0.075
			_sonido_voz.pitch_scale = randf_range(0.92, 1.12)
			_sonido_voz.play()


func _unhandled_input(event: InputEvent) -> void:
	if not _activa:
		return
	if not (event is InputEventKey):
		return
	var tecla := event as InputEventKey
	if not tecla.pressed or tecla.echo:
		return
	if tecla.keycode not in [KEY_E, KEY_SPACE, KEY_ENTER]:
		return

	get_viewport().set_input_as_handled()
	if _escribiendo:
		_completar_escritura()
	else:
		paso_confirmado.emit()


func esta_activa() -> bool:
	return _activa


func reproducir(secuencia: SecuenciaDialogoData, actor_enfoque: Node2D = null) -> void:
	if secuencia == null or secuencia.lineas.is_empty():
		return
	_detener_tweens()
	_secuencia_actual = secuencia
	_activa = true
	if secuencia.bloquear_jugador:
		GameState.dialogo_abierto = true

	_camara_activa = get_viewport().get_camera_2d()
	if _camara_activa != null:
		_zoom_original = _camara_activa.zoom

	_contenedor.visible = true
	_panel.pivot_offset = _panel.size * 0.5
	_panel.scale = Vector2(0.84, 0.84)
	_panel.modulate.a = 0.0
	_etiqueta_continuar.visible = false
	secuencia_iniciada.emit(secuencia)

	var tw := create_tween()
	_tween_principal = tw
	tw.set_parallel(true)
	tw.tween_property(_panel, "scale", Vector2.ONE, 0.22) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_panel, "modulate:a", 1.0, 0.18)
	tw.set_parallel(false)

	for i in range(secuencia.lineas.size()):
		var linea := secuencia.lineas[i]
		if linea == null:
			continue
		tw.tween_callback(_iniciar_linea.bind(i, linea, actor_enfoque))
		tw.tween_await(_escritura_terminada)
		tw.tween_callback(_mostrar_indicador.bind(true))
		var espera: AwaitTweener = tw.tween_await(paso_confirmado)
		if linea.pausa_automatica > 0.0:
			espera.set_timeout(linea.pausa_automatica)
		tw.tween_callback(_mostrar_indicador.bind(false))

	tw.set_parallel(true)
	tw.tween_property(_panel, "scale", Vector2(0.86, 0.86), 0.16) \
			.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	tw.tween_property(_panel, "modulate:a", 0.0, 0.15)
	tw.set_parallel(false)
	tw.tween_callback(_finalizar_secuencia)


func _iniciar_linea(indice: int, linea: LineaDialogoData, actor_enfoque: Node2D) -> void:
	_etiqueta_continuar.visible = false
	_etiqueta_hablante.text = linea.hablante if not linea.hablante.is_empty() else "Narrador"
	_estilo_panel.border_color = linea.color_acento
	_estilo_hablante.bg_color = linea.color_acento
	_estilo_hablante.border_color = linea.color_acento.darkened(0.25)
	_sonido_voz.stream = linea.sonido_voz
	_voz_timer = 0.0

	_placa_hablante.pivot_offset = _placa_hablante.size * 0.5
	_placa_hablante.scale = Vector2(0.88, 1.16)
	var tw_badge := create_tween()
	tw_badge.tween_property(_placa_hablante, "scale", Vector2.ONE, 0.2) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)

	_enfocar_camara(linea.zoom_camara, actor_enfoque)
	linea_mostrada.emit(indice, linea)

	_etiqueta_texto.text = linea.texto
	_etiqueta_texto.visible_ratio = 0.0
	_escribiendo = true

	if _tween_escritura != null and _tween_escritura.is_running():
		_tween_escritura.kill()

	var largo := maxi(linea.texto.length(), 1)
	var duracion := maxf(float(largo) / maxf(linea.velocidad_caracteres, 10.0), 0.08)
	_tween_escritura = create_tween()
	_tween_escritura.tween_property(_etiqueta_texto, "visible_ratio", 1.0, duracion)
	_tween_escritura.finished.connect(_completar_escritura, CONNECT_ONE_SHOT)


func _completar_escritura() -> void:
	if not _escribiendo:
		return
	_escribiendo = false
	if _tween_escritura != null and _tween_escritura.is_running():
		_tween_escritura.kill()
	_etiqueta_texto.visible_ratio = 1.0
	_escritura_terminada.emit()


func _mostrar_indicador(visible_estado: bool) -> void:
	_etiqueta_continuar.visible = visible_estado
	_pulso_tiempo = 0.0


func _enfocar_camara(zoom_objetivo: float, actor_enfoque: Node2D) -> void:
	if _camara_activa == null:
		return
	if _tween_camara != null and _tween_camara.is_running():
		_tween_camara.kill()
	_tween_camara = create_tween()
	_tween_camara.set_parallel(true)
	_tween_camara.tween_property(
		_camara_activa,
		"zoom",
		_zoom_original * zoom_objetivo,
		0.32
	).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)
	if actor_enfoque != null and is_instance_valid(actor_enfoque):
		var desfase := (actor_enfoque.global_position - _camara_activa.get_screen_center_position()) * 0.2
		desfase = desfase.limit_length(70.0)
		_tween_camara.tween_property(_camara_activa, "offset", desfase, 0.32) \
				.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUAD)


func _finalizar_secuencia() -> void:
	var terminada := _secuencia_actual
	_restaurar_estado()
	if terminada != null:
		secuencia_terminada.emit(terminada)


func _restaurar_estado() -> void:
	_activa = false
	_escribiendo = false
	_secuencia_actual = null
	if _contenedor != null:
		_contenedor.visible = false
	GameState.dialogo_abierto = false
	if _camara_activa != null and is_instance_valid(_camara_activa):
		var tw_reset := create_tween()
		tw_reset.set_parallel(true)
		tw_reset.tween_property(_camara_activa, "zoom", _zoom_original, 0.25)
		tw_reset.tween_property(_camara_activa, "offset", Vector2.ZERO, 0.25)


func _detener_tweens() -> void:
	if _tween_principal != null and _tween_principal.is_running():
		_tween_principal.kill()
	if _tween_escritura != null and _tween_escritura.is_running():
		_tween_escritura.kill()
	if _tween_camara != null and _tween_camara.is_running():
		_tween_camara.kill()


func _construir_interfaz() -> void:
	_contenedor = Control.new()
	_contenedor.name = "ContenedorCinematica"
	_contenedor.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_contenedor.mouse_filter = Control.MOUSE_FILTER_IGNORE
	TemaUI.aplicar(_contenedor)
	add_child(_contenedor)

	_panel = Control.new()
	_panel.name = "CajaDialogo"
	_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	_panel.offset_left = -360.0
	_panel.offset_right = 360.0
	_panel.offset_top = -172.0
	_panel.offset_bottom = -28.0
	_panel.size = Vector2(720.0, 144.0)
	_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_contenedor.add_child(_panel)

	var fondo := Panel.new()
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_estilo_panel = TemaUI.caja(Color("fffaf0"), TemaUI.AZUL, 18, 4)
	_estilo_panel.shadow_color = Color(0.05, 0.05, 0.1, 0.42)
	_estilo_panel.shadow_size = 12
	_estilo_panel.shadow_offset = Vector2(0, 6)
	fondo.add_theme_stylebox_override("panel", _estilo_panel)
	_panel.add_child(fondo)

	_placa_hablante = Control.new()
	_placa_hablante.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	_placa_hablante.offset_left = 20.0
	_placa_hablante.offset_top = -18.0
	_placa_hablante.offset_right = 230.0
	_placa_hablante.offset_bottom = 16.0
	_placa_hablante.size = Vector2(210.0, 34.0)
	_placa_hablante.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_panel.add_child(_placa_hablante)

	var fondo_hablante := Panel.new()
	fondo_hablante.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo_hablante.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_estilo_hablante = TemaUI.caja(TemaUI.AZUL, TemaUI.TINTA, 12, 2)
	fondo_hablante.add_theme_stylebox_override("panel", _estilo_hablante)
	_placa_hablante.add_child(fondo_hablante)

	_etiqueta_hablante = Label.new()
	_etiqueta_hablante.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_etiqueta_hablante.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_etiqueta_hablante.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_etiqueta_hablante.add_theme_font_size_override("font_size", 16)
	_etiqueta_hablante.add_theme_color_override("font_color", Color.WHITE)
	_etiqueta_hablante.add_theme_color_override("font_outline_color", TemaUI.TINTA)
	_etiqueta_hablante.add_theme_constant_override("outline_size", 4)
	_placa_hablante.add_child(_etiqueta_hablante)

	_etiqueta_texto = Label.new()
	_etiqueta_texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_etiqueta_texto.offset_left = 24.0
	_etiqueta_texto.offset_top = 24.0
	_etiqueta_texto.offset_right = -24.0
	_etiqueta_texto.offset_bottom = -34.0
	_etiqueta_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_etiqueta_texto.add_theme_font_size_override("font_size", 18)
	_etiqueta_texto.add_theme_color_override("font_color", TemaUI.TINTA)
	_panel.add_child(_etiqueta_texto)

	_etiqueta_continuar = Label.new()
	_etiqueta_continuar.text = "[E / Espacio] ▼"
	_etiqueta_continuar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_etiqueta_continuar.offset_left = -165.0
	_etiqueta_continuar.offset_top = -32.0
	_etiqueta_continuar.offset_right = -18.0
	_etiqueta_continuar.offset_bottom = -8.0
	_etiqueta_continuar.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_etiqueta_continuar.add_theme_font_size_override("font_size", 14)
	_etiqueta_continuar.add_theme_color_override("font_color", TemaUI.AZUL)
	_panel.add_child(_etiqueta_continuar)

	_sonido_voz = AudioStreamPlayer.new()
	add_child(_sonido_voz)
