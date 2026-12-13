extends CanvasLayer
## Mapa del mundo. Se abre con M, se cierra con M, Esc o el botón "Cerrar".

@onready var contenedor: Control = $Contenedor
@onready var panel: Control = $Contenedor/Panel
@onready var marcador_jugador: Polygon2D = $Contenedor/Panel/MapaZona/MarcadorJugador
@onready var etiqueta_zona: Label = $Contenedor/Panel/Pie/EtiquetaZona
@onready var etiqueta_misiones: Label = $Contenedor/Panel/Pie/EtiquetaMisiones
@onready var zonas_contenedor: Node2D = $Contenedor/Panel/MapaZona/Zonas

var _boton_cerrar: Button
var _pulso: float = 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	contenedor.visible = false
	TemaUI.aplicar(contenedor)
	TemaUI.vistir_panel(panel, TemaUI.AZUL)
	_crear_boton_cerrar()
	_decorar_zonas()
	GameState.mision_actualizada.connect(_actualizar_mapa)
	_actualizar_mapa()


func _process(delta: float) -> void:
	if not contenedor.visible:
		return
	# Latido del marcador del jugador.
	_pulso += delta * 4.0
	marcador_jugador.scale = Vector2.ONE * (1.0 + sin(_pulso) * 0.12)


func esta_abierto() -> bool:
	return contenedor.visible


func cerrar() -> void:
	if not contenedor.visible:
		return
	contenedor.visible = false
	get_tree().paused = false


func _unhandled_input(event: InputEvent) -> void:
	if GameState.es_pantalla_menu():
		return
	if contenedor.visible:
		if event.is_action_pressed("abrir_mapa") or event.is_action_pressed("ui_cancel") or event.is_action_pressed("pausa"):
			cerrar()
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed("abrir_mapa"):
		if get_tree().paused or GameState.dialogo_abierto or PausaUI.esta_abierto() or ArmarioUI.esta_abierto():
			return
		_abrir_mapa()
		get_viewport().set_input_as_handled()


func _abrir_mapa() -> void:
	contenedor.visible = true
	get_tree().paused = true
	_actualizar_mapa()
	_boton_cerrar.call_deferred("grab_focus")


func _alternar_mapa() -> void:
	if contenedor.visible:
		cerrar()
	else:
		_abrir_mapa()


func _crear_boton_cerrar() -> void:
	_boton_cerrar = Button.new()
	_boton_cerrar.text = "Cerrar  [M / B / Esc]"
	_boton_cerrar.focus_mode = Control.FOCUS_ALL
	_boton_cerrar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	_boton_cerrar.offset_left = -216.0
	_boton_cerrar.offset_top = -58.0
	_boton_cerrar.offset_right = -18.0
	_boton_cerrar.offset_bottom = -12.0
	_boton_cerrar.add_theme_font_size_override("font_size", 15)
	_boton_cerrar.pressed.connect(cerrar)
	panel.add_child(_boton_cerrar)


## Añade un aro blanco a cada punto del mapa para que se lea mejor.
func _decorar_zonas() -> void:
	for zona in zonas_contenedor.get_children():
		var punto := zona.get_node_or_null("Punto")
		if not (punto is Polygon2D):
			continue
		var aro := Line2D.new()
		aro.name = "Aro"
		aro.width = 2.5
		aro.default_color = Color(1, 1, 1, 0.9)
		aro.closed = true
		var radio := 15.0
		for i in range(16):
			var angulo := TAU * i / 16.0
			aro.add_point(Vector2(cos(angulo), sin(angulo)) * radio)
		zona.add_child(aro)


func _actualizar_mapa() -> void:
	etiqueta_zona.text = "Ubicación actual: " + GameState.zona_actual

	var partes: Array[String] = []
	partes.append("Piezas: %d/%d" % [GameState.piezas_brillantes, GameState.TOTAL_PIEZAS])
	partes.append("Sellos: %d/3" % GameState.sellos_recogidos)
	partes.append("Deseos: %d/3" % GameState.deseos_recogidos)
	if GameState.boss_derrotado:
		partes.append("Jefe Final: ¡Derrotado!")
	elif GameState.talisman_obtenido:
		partes.append("Talismán listo (España)")
	etiqueta_misiones.text = "  |  ".join(partes)

	var nodo_zona := zonas_contenedor.get_node_or_null(GameState.zona_actual)
	if nodo_zona is Node2D:
		marcador_jugador.position = (nodo_zona as Node2D).position + Vector2(0.0, -26.0)
		marcador_jugador.visible = true
	else:
		var pueblo := zonas_contenedor.get_node_or_null("Pueblo")
		if pueblo is Node2D:
			marcador_jugador.position = (pueblo as Node2D).position + Vector2(0.0, -26.0)
