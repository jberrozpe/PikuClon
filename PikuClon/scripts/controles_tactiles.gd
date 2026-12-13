extends CanvasLayer
## Mandos táctiles: dibuja botones, gestiona multitouch y emite acciones del InputMap.

const ACCIONES := {
	"izquierda": "mover_izquierda",
	"derecha": "mover_derecha",
	"saltar": "saltar",
	"patada": "patada",
	"bola": "agacharse",
	"grito": "grito",
	"hielo": "hielo",
	"talisman": "talisman",
	"luz": "alternar_luz",
}
const ACCIONES_EVENTO := {
	"hablar": "interactuar",
	"armario": "abrir_armario",
	"mapa": "abrir_mapa",
	"menu": "pausa",
}

var _activo: bool = false
var _botones: Array[Dictionary] = []
var _dedos: Dictionary = {}
var _pad: Control


func _ready() -> void:
	layer = 60
	_asegurar_acciones()
	_activo = DisplayServer.is_touchscreen_available() or OS.get_environment("PIKU_TOUCH") == "1"
	visible = false
	if not _activo:
		return
	_crear_pad()
	get_viewport().size_changed.connect(_recalcular_posiciones)
	GameState.mision_actualizada.connect(_actualizar_pad)
	GameState.vestuario_cambiado.connect(_actualizar_pad)
	visible = _debe_mostrarse()


func _actualizar_pad() -> void:
	if _pad != null:
		_pad.queue_redraw()


func _debe_mostrarse() -> bool:
	if not _activo:
		return false
	if GameState.es_pantalla_menu() or GameState.dialogo_abierto or get_tree().paused:
		return false
	if PausaUI.esta_abierto() or MapaUI.esta_abierto() or ArmarioUI.esta_abierto():
		return false
	return true


func _process(_delta: float) -> void:
	if not _activo:
		return
	var debe_verse := _debe_mostrarse()
	if visible != debe_verse:
		visible = debe_verse
		if not visible:
			_soltar_todos()


func _asegurar_acciones() -> void:
	for accion in ACCIONES.values():
		if not InputMap.has_action(accion):
			InputMap.add_action(accion)
	for accion in ACCIONES_EVENTO.values():
		if not InputMap.has_action(accion):
			InputMap.add_action(accion)


func _crear_pad() -> void:
	_pad = Control.new()
	_pad.name = "Pad"
	_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_pad.draw.connect(_dibujar)
	add_child(_pad)
	_recalcular_posiciones()


func _recalcular_posiciones() -> void:
	var tam := get_viewport().get_visible_rect().size
	_botones.clear()
	_registrar("izquierda", "◀", Vector2(70, tam.y - 95), 40, ACCIONES["izquierda"], "")
	_registrar("derecha", "▶", Vector2(160, tam.y - 95), 40, ACCIONES["derecha"], "")
	_registrar("saltar", "SALTO", Vector2(tam.x - 85, tam.y - 130), 48, ACCIONES["saltar"], "")
	_registrar("patada", "PATADA", Vector2(tam.x - 190, tam.y - 110), 42, ACCIONES["patada"], "")
	_registrar("bola", "BOLA", Vector2(tam.x - 85, tam.y - 55), 34, ACCIONES["bola"], "")
	_registrar("hablar", "E", Vector2(46, 142), 24, "", ACCIONES_EVENTO["hablar"])
	_registrar("armario", "C", Vector2(98, 142), 24, "", ACCIONES_EVENTO["armario"])
	_registrar("mapa", "M", Vector2(150, 142), 24, "", ACCIONES_EVENTO["mapa"])
	_registrar("menu", "☰", Vector2(202, 142), 24, "", ACCIONES_EVENTO["menu"])
	_registrar("grito", "GRITO", Vector2(tam.x - 190, tam.y - 205), 32, ACCIONES["grito"], "")
	_registrar("hielo", "HIELO", Vector2(tam.x - 85, tam.y - 220), 32, ACCIONES["hielo"], "")
	_registrar("talisman", "ESCUDO", Vector2(tam.x - 270, tam.y - 130), 32, ACCIONES["talisman"], "")
	_registrar("luz", "LUZ", Vector2(254, 142), 24, ACCIONES["luz"], "")
	if _pad != null:
		_pad.queue_redraw()


func _registrar(nombre: String, texto: String, centro: Vector2, radio: float,
		accion: String, accion_evento: String) -> void:
	_botones.append({
		"nombre": nombre, "texto": texto, "centro": centro,
		"radio": radio, "accion": accion, "accion_evento": accion_evento, "pulsado": false,
	})


func _input(event: InputEvent) -> void:
	if not _debe_mostrarse():
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_tocar(event.index, event.position)
		else:
			_soltar(event.index)
	elif event is InputEventScreenDrag:
		_soltar(event.index)
		_tocar(event.index, event.position)


func _boton_disponible(nombre: String) -> bool:
	match nombre:
		"grito":
			return GameState.grito_aprendido
		"hielo":
			return GameState.hielo_aprendido
		"talisman":
			return GameState.talisman_obtenido
		"luz":
			return not GameState.obtener_equipado("lampara").is_empty()
		_:
			return true


func _tocar(indice: int, pos: Vector2) -> void:
	for b in _botones:
		if not _boton_disponible(b["nombre"]):
			continue
		if pos.distance_to(b["centro"]) <= b["radio"]:
			_dedos[indice] = b["nombre"]
			if b["accion"] != "":
				Input.action_press(b["accion"])
				b["pulsado"] = true
			else:
				b["pulsado"] = true
				_emitir_accion(b["accion_evento"])
			_pad.queue_redraw()
			return


func _soltar(indice: int) -> void:
	if not _dedos.has(indice):
		return
	var nombre: String = _dedos[indice]
	_dedos.erase(indice)
	for b in _botones:
		if b["nombre"] == nombre:
			if b["accion"] != "":
				Input.action_release(b["accion"])
			b["pulsado"] = false
	_pad.queue_redraw()


func _soltar_todos() -> void:
	for b in _botones:
		if b["pulsado"] and b["accion"] != "":
			Input.action_release(b["accion"])
		b["pulsado"] = false
	_dedos.clear()
	if _pad != null:
		_pad.queue_redraw()


func _dibujar() -> void:
	var fuente := ThemeDB.fallback_font
	for b in _botones:
		if not _boton_disponible(b["nombre"]):
			continue
		var centro: Vector2 = b["centro"]
		var radio: float = b["radio"]
		var pulsado: bool = b["pulsado"]
		_pad.draw_circle(centro, radio, Color(0.08, 0.08, 0.1, 0.5 if pulsado else 0.2))
		_pad.draw_arc(centro, radio, 0.0, TAU, 48, Color(1, 1, 1, 0.32), 2.0, true)
		var texto: String = b["texto"]
		var tam_fuente := 15 if radio >= 45 else 12
		var ancho := fuente.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam_fuente).x
		_pad.draw_string(fuente, centro + Vector2(-ancho * 0.5, tam_fuente * 0.35), texto,
				HORIZONTAL_ALIGNMENT_LEFT, -1, tam_fuente, Color(1, 1, 1, 0.72))


func _emitir_accion(accion: String) -> void:
	if accion.is_empty():
		return
	var evento := InputEventAction.new()
	evento.action = accion
	evento.pressed = true
	Input.parse_input_event(evento)
	await get_tree().create_timer(0.05).timeout
	var soltar := InputEventAction.new()
	soltar.action = accion
	soltar.pressed = false
	Input.parse_input_event(soltar)
