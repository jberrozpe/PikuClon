class_name PuertaCasa
extends Area2D
## Puerta visitable para entrar en casas o salir de interiores estilo Pikuniku.

@export_file("*.tscn") var escena_destino: String = ""
@export var punto_aparicion_destino: String = ""
@export var texto_indicador: String = "[E] Entrar"
@export var color_marco: Color = Color("8c5a32")
@export var color_hoja: Color = Color("b56537")
@export var color_pomo: Color = Color("ffd166")
@export var es_salida: bool = false

var _jugador_dentro: bool = false
var _activando: bool = false
var _hoja: Polygon2D
var _indicador: Control
var _sonido: AudioStreamPlayer2D


func _ready() -> void:
	collision_layer = 0
	collision_mask = 1
	monitoring = true
	_construir_puerta()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if not _jugador_dentro or _activando or GameState.dialogo_abierto:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		_entrar()


func _entrar() -> void:
	if escena_destino.is_empty() or _activando:
		return
	_activando = true
	_indicador.visible = false
	if _sonido != null and _sonido.stream != null:
		Efectos.reproducir_sfx_nodo(_sonido, false)

	var tw := create_tween()
	tw.tween_property(_hoja, "scale:x", 0.14, 0.22).set_ease(Tween.EASE_OUT)
	await tw.finished
	if not is_inside_tree():
		return
	if not GameState.ir_a_escena(escena_destino, punto_aparicion_destino):
		# Cambio rechazado (destino inválido o transición en curso): la puerta vuelve a ser usable.
		_hoja.scale.x = 1.0
		_activando = false
		_indicador.visible = _jugador_dentro


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and not _activando:
		_jugador_dentro = true
		_indicador.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		_jugador_dentro = false
		_indicador.visible = false


func _construir_puerta() -> void:
	if get_node_or_null("CollisionShape2D") == null:
		var col := CollisionShape2D.new()
		var forma := RectangleShape2D.new()
		forma.size = Vector2(54.0, 80.0)
		col.shape = forma
		col.position = Vector2(0.0, -40.0)
		add_child(col)

	var hueco := Polygon2D.new()
	hueco.color = Color("22202b")
	hueco.polygon = PackedVector2Array([
		Vector2(-24, -74), Vector2(24, -74), Vector2(24, 0), Vector2(-24, 0),
	])
	add_child(hueco)

	var marco := Line2D.new()
	marco.width = 6.0
	marco.default_color = color_marco
	marco.joint_mode = Line2D.LINE_JOINT_ROUND
	marco.begin_cap_mode = Line2D.LINE_CAP_ROUND
	marco.end_cap_mode = Line2D.LINE_CAP_ROUND
	marco.points = PackedVector2Array([
		Vector2(-26, 0), Vector2(-26, -76), Vector2(26, -76), Vector2(26, 0),
	])
	add_child(marco)

	var marco_luz := Line2D.new()
	marco_luz.width = 2.0
	marco_luz.default_color = color_marco.lightened(0.22)
	marco_luz.joint_mode = Line2D.LINE_JOINT_ROUND
	marco_luz.begin_cap_mode = Line2D.LINE_CAP_ROUND
	marco_luz.end_cap_mode = Line2D.LINE_CAP_ROUND
	marco_luz.points = PackedVector2Array([
		Vector2(-28, -2), Vector2(-28, -78), Vector2(24, -78),
	])
	add_child(marco_luz)

	_hoja = Polygon2D.new()
	_hoja.position = Vector2(-22, 0)
	_hoja.color = color_hoja
	_hoja.polygon = PackedVector2Array([
		Vector2(0, -72), Vector2(44, -72), Vector2(44, 0), Vector2(0, 0),
	])
	add_child(_hoja)

	var sombra_dintel := Polygon2D.new()
	sombra_dintel.color = color_hoja.darkened(0.22)
	sombra_dintel.polygon = PackedVector2Array([
		Vector2(0, -72), Vector2(44, -72), Vector2(44, -64), Vector2(0, -64),
	])
	_hoja.add_child(sombra_dintel)

	for rect_y in [-58.0, -28.0]:
		var cuarteron := Polygon2D.new()
		cuarteron.color = color_hoja.darkened(0.14)
		cuarteron.polygon = PackedVector2Array([
			Vector2(7, rect_y), Vector2(37, rect_y), Vector2(37, rect_y + 20.0), Vector2(7, rect_y + 20.0),
		])
		_hoja.add_child(cuarteron)
		var luz_c := Line2D.new()
		luz_c.width = 2.0
		luz_c.default_color = color_hoja.lightened(0.20)
		luz_c.begin_cap_mode = Line2D.LINE_CAP_ROUND
		luz_c.end_cap_mode = Line2D.LINE_CAP_ROUND
		luz_c.points = PackedVector2Array([Vector2(8, rect_y + 18.0), Vector2(8, rect_y), Vector2(36, rect_y)])
		_hoja.add_child(luz_c)

	var borde_hoja := Line2D.new()
	borde_hoja.closed = true
	borde_hoja.width = 2.2
	borde_hoja.default_color = color_hoja.darkened(0.42)
	borde_hoja.joint_mode = Line2D.LINE_JOINT_ROUND
	borde_hoja.points = _hoja.polygon
	_hoja.add_child(borde_hoja)

	var pomo := Polygon2D.new()
	pomo.color = color_pomo
	pomo.position = Vector2(35, -34)
	var pts_p := PackedVector2Array()
	for i in range(12):
		var a := TAU * float(i) / 12.0
		pts_p.append(Vector2(cos(a) * 4.2, sin(a) * 4.2))
	pomo.polygon = pts_p
	_hoja.add_child(pomo)

	var pomo_borde := Line2D.new()
	pomo_borde.closed = true
	pomo_borde.width = 1.6
	pomo_borde.default_color = color_pomo.darkened(0.45)
	pomo_borde.joint_mode = Line2D.LINE_JOINT_ROUND
	pomo_borde.points = pts_p
	pomo.add_child(pomo_borde)

	_indicador = Control.new()
	_indicador.position = Vector2(-56.0, -118.0)
	_indicador.size = Vector2(112.0, 28.0)
	_indicador.visible = false
	add_child(_indicador)

	var lbl := Label.new()
	lbl.name = "Texto"
	lbl.text = texto_indicador
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_indicador.add_child(lbl)
	TemaUI.vistir_indicador(_indicador, TemaUI.TEAL if es_salida else TemaUI.NARANJA)

	_sonido = AudioStreamPlayer2D.new()
	if ResourceLoader.exists("res://recursos/sonidos/puerta.wav"):
		_sonido.stream = load("res://recursos/sonidos/puerta.wav")
	add_child(_sonido)
