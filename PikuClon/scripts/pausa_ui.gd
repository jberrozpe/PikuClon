extends CanvasLayer
## Menú de pausa: se abre con Esc y permite continuar, reiniciar la escena o
## salir del juego. Se maneja con ratón o con teclado (flechas + Enter).

const COLOR_SALIR := Color("e63946")

var abierto := false

@onready var contenedor: Control = $Contenedor
@onready var panel: Control = $Contenedor/Panel
@onready var lista: VBoxContainer = $Contenedor/Panel/ListaBotones
@onready var controles: VBoxContainer = $Contenedor/Panel/Controles


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	contenedor.visible = false
	TemaUI.aplicar(contenedor)
	TemaUI.vistir_panel(panel, TemaUI.NARANJA)
	_construir_botones()
	_construir_volumen()
	_construir_controles()
	_configurar_navegacion_foco()
	var pie := panel.get_node_or_null("Pie")
	if pie is Label:
		(pie as Label).text = "↑ ↓ / D-Pad elegir   ·   Enter / A aceptar   ·   Esc / B continuar\nPersonajes diseñados por Elia"


func esta_abierto() -> bool:
	return abierto


func _unhandled_input(evento: InputEvent) -> void:
	if GameState.es_pantalla_menu():
		return
	if abierto:
		if evento.is_action_pressed("pausa") or evento.is_action_pressed("ui_cancel"):
			cerrar()
			get_viewport().set_input_as_handled()
		return
	if not evento.is_action_pressed("pausa"):
		return
	if get_tree().paused or MapaUI.esta_abierto() or ArmarioUI.esta_abierto():
		# Hay otro menú abierto (mapa, armario, viaje): que lo cierre él.
		return
	abrir()
	get_viewport().set_input_as_handled()


var _sliders_volumen: Dictionary = {}
var _sliders_orden: Array[HSlider] = []


func abrir() -> void:
	if abierto:
		return
	abierto = true
	contenedor.visible = true
	get_tree().paused = true
	_sincronizar_sliders_volumen()
	call_deferred("_foco_primer_boton")


func cerrar() -> void:
	if not abierto:
		return
	abierto = false
	contenedor.visible = false
	get_tree().paused = false


func _construir_botones() -> void:
	lista.add_theme_constant_override("separation", 10)
	var opciones := [
		{"texto": "Continuar", "accion": cerrar},
		{"texto": "Nueva partida", "accion": _nueva_partida},
		{"texto": "Reiniciar escena", "accion": _reiniciar_escena},
		{"texto": "Menú principal", "accion": _ir_menu_principal},
		{"texto": "Salir del juego", "accion": _salir_del_juego},
	]
	for opcion in opciones:
		var boton := Button.new()
		boton.text = opcion["texto"]
		boton.custom_minimum_size = Vector2(0, 44)
		boton.focus_mode = Control.FOCUS_ALL
		boton.pressed.connect(opcion["accion"])
		lista.add_child(boton)

		if opcion["texto"] == "Menú principal":
			boton.add_theme_stylebox_override("normal", TemaUI.caja(TemaUI.AZUL, Color("296ab8"), 12, 2, 12, 6))
			boton.add_theme_stylebox_override("hover", TemaUI.caja(Color("5aa3f2"), Color("296ab8"), 12, 2, 12, 6))
			boton.add_theme_stylebox_override("pressed", TemaUI.caja(Color("296ab8"), Color("1e518f"), 12, 2, 12, 6))
		elif opcion["texto"] == "Salir del juego":
			boton.add_theme_stylebox_override("normal", TemaUI.caja(COLOR_SALIR, Color("b52b36"), 12, 2, 12, 6))
			boton.add_theme_stylebox_override("hover", TemaUI.caja(Color("f0525f"), Color("b52b36"), 12, 2, 12, 6))
			boton.add_theme_stylebox_override("pressed", TemaUI.caja(Color("b52b36"), Color("8f1f29"), 12, 2, 12, 6))


func _construir_volumen() -> void:
	var titulo := Label.new()
	titulo.text = "AUDIO"
	titulo.add_theme_font_size_override("font_size", 15)
	titulo.add_theme_color_override("font_color", TemaUI.NARANJA)
	controles.add_child(titulo)

	var estilo_pista := TemaUI.caja(TemaUI.CREMA_HONDA, Color("d8c8a8"), 6, 1, 0, 4)
	var estilo_relleno := TemaUI.caja(TemaUI.TEAL, Color("1f9a8f"), 6, 1, 0, 4)

	for item in [["General", "Master"], ["Música", "Music"], ["Efectos", "SFX"]]:
		var nombre_ui: String = item[0]
		var bus: String = item[1]
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 8)
		controles.add_child(fila)

		var etiqueta := Label.new()
		etiqueta.text = nombre_ui
		etiqueta.custom_minimum_size = Vector2(62, 0)
		etiqueta.add_theme_font_size_override("font_size", 13)
		etiqueta.add_theme_color_override("font_color", TemaUI.TINTA)
		fila.add_child(etiqueta)

		var slider := HSlider.new()
		slider.min_value = 0.0
		slider.max_value = 1.0
		slider.step = 0.05
		slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		slider.focus_mode = Control.FOCUS_ALL
		slider.add_theme_stylebox_override("slider", estilo_pista)
		slider.add_theme_stylebox_override("grabber_area", estilo_relleno)
		slider.add_theme_stylebox_override("grabber_area_highlight", estilo_relleno)
		var vol_inicial := MusicaManager.obtener_volumen(bus) if MusicaManager != null else 1.0
		slider.set_value_no_signal(vol_inicial)
		fila.add_child(slider)

		var pct := Label.new()
		pct.text = "%d%%" % roundi(vol_inicial * 100.0)
		pct.custom_minimum_size = Vector2(38, 0)
		pct.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		pct.add_theme_font_size_override("font_size", 12)
		pct.add_theme_color_override("font_color", Color("6b5f54"))
		fila.add_child(pct)

		slider.value_changed.connect(func(val: float) -> void:
			pct.text = "%d%%" % roundi(val * 100.0)
			if MusicaManager != null:
				MusicaManager.establecer_volumen(bus, val)
		)
		slider.focus_entered.connect(func() -> void:
			etiqueta.add_theme_color_override("font_color", TemaUI.NARANJA)
			pct.add_theme_color_override("font_color", TemaUI.NARANJA)
		)
		slider.focus_exited.connect(func() -> void:
			etiqueta.add_theme_color_override("font_color", TemaUI.TINTA)
			pct.add_theme_color_override("font_color", Color("6b5f54"))
		)
		_sliders_volumen[bus] = {"slider": slider, "pct": pct}
		_sliders_orden.append(slider)


func _configurar_navegacion_foco() -> void:
	var controles_foco: Array[Control] = []
	for hijo in lista.get_children():
		if hijo is Button:
			controles_foco.append(hijo)
	for slider in _sliders_orden:
		controles_foco.append(slider)
	if controles_foco.is_empty():
		return
	var total := controles_foco.size()
	for i in range(total):
		var actual := controles_foco[i]
		var anterior := controles_foco[(i - 1 + total) % total]
		var siguiente := controles_foco[(i + 1) % total]
		actual.focus_neighbor_top = actual.get_path_to(anterior)
		actual.focus_neighbor_bottom = actual.get_path_to(siguiente)
		if actual is Button and not _sliders_orden.is_empty():
			actual.focus_neighbor_right = actual.get_path_to(_sliders_orden[0])


func _sincronizar_sliders_volumen() -> void:
	if MusicaManager == null:
		return
	for bus in _sliders_volumen:
		var datos: Dictionary = _sliders_volumen[bus]
		var val := MusicaManager.obtener_volumen(bus)
		(datos["slider"] as HSlider).set_value_no_signal(val)
		(datos["pct"] as Label).text = "%d%%" % roundi(val * 100.0)


func _construir_controles() -> void:
	var titulo := Label.new()
	titulo.text = "CONTROLES"
	titulo.add_theme_font_size_override("font_size", 15)
	titulo.add_theme_color_override("font_color", TemaUI.NARANJA)
	controles.add_child(titulo)

	var rejilla := GridContainer.new()
	rejilla.columns = 2
	rejilla.add_theme_constant_override("h_separation", 10)
	rejilla.add_theme_constant_override("v_separation", 4)
	controles.add_child(rejilla)

	var filas := [
		["A/D · Stick", "Moverse"],
		["W · A", "Saltar (doble)"],
		["Espacio · X", "Patada"],
		["S · B", "Bolita / rodar"],
		["E · Y", "Hablar / usar"],
		["Q · LB", "Grito"],
		["F · RB", "Magia de hielo"],
		["T · LT", "Talismán"],
		["L · RT/▲", "Sacar / guardar luz"],
		["M · Back", "Mapa"],
		["C/Tab · R3", "Armario"],
		["Esc · Start", "Pausa"],
	]
	for fila in filas:
		var tecla := Label.new()
		tecla.text = fila[0]
		tecla.add_theme_font_size_override("font_size", 12)
		tecla.add_theme_color_override("font_color", TemaUI.TINTA)
		tecla.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		tecla.custom_minimum_size = Vector2(92, 0)
		rejilla.add_child(tecla)

		var accion := Label.new()
		accion.text = fila[1]
		accion.add_theme_font_size_override("font_size", 12)
		accion.add_theme_color_override("font_color", Color("6b5f54"))
		rejilla.add_child(accion)


func _foco_primer_boton() -> void:
	for hijo in lista.get_children():
		if hijo is Button and not hijo.disabled:
			hijo.grab_focus()
			return


func _nueva_partida() -> void:
	cerrar()
	GameState.nueva_partida()


func _reiniciar_escena() -> void:
	cerrar()
	get_tree().reload_current_scene()


func _ir_menu_principal() -> void:
	cerrar()
	GameState.guardar_partida()
	GameState.ir_a_menu("res://escenas/pantalla_inicio.tscn")


func _salir_del_juego() -> void:
	get_tree().quit()
