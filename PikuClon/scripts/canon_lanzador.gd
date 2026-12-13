class_name CanonLanzador
extends Area2D
## Cañón volcánico estilo Pikuniku: carga con vibración y lanza al jugador
## en arco balístico hacia zonas altas como el cráter del volcán.

@export var velocidad_lanzamiento: Vector2 = Vector2(340.0, -1180.0)
@export var tiempo_carga: float = 0.50
@export var tiempo_control_bloqueado: float = 0.55
@export var texto_indicador: String = "[E] ¡Al volcán!"
@export var auto_disparar_en_bolita: bool = true

var _jugador_dentro: CharacterBody2D
var _cargando: bool = false
var _cd: float = 0.0
var _canon_visual: Node2D
var _boca: Node2D
var _indicador: Control
var _sonido: AudioStreamPlayer2D


func _ready() -> void:
	collision_layer = 8
	collision_mask = 2
	monitoring = true
	_construir_canon()
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	if _cd > 0.0:
		_cd = maxf(0.0, _cd - delta)


func _unhandled_input(event: InputEvent) -> void:
	if _jugador_dentro == null or _cargando or _cd > 0.0 or GameState.dialogo_abierto:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		_iniciar_disparo(_jugador_dentro)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("jugador") or not (body is CharacterBody2D):
		return
	_jugador_dentro = body as CharacterBody2D
	if _cargando or _cd > 0.0:
		return
	if auto_disparar_en_bolita and bool(_jugador_dentro.get("en_bolita")):
		_iniciar_disparo(_jugador_dentro)
	else:
		_indicador.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body == _jugador_dentro:
		_jugador_dentro = null
		_indicador.visible = false


func _iniciar_disparo(jugador: CharacterBody2D) -> void:
	if jugador == null or _cargando:
		return
	_cargando = true
	_indicador.visible = false
	jugador.set_physics_process(false)
	jugador.velocity = Vector2.ZERO

	var origen_disparo := _boca.global_position
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(jugador, "global_position", global_position + Vector2(0, -28), 0.14)
	tw.tween_property(_canon_visual, "scale", Vector2(1.22, 0.78), tiempo_carga * 0.65)
	await tw.finished
	if not is_inside_tree() or not is_instance_valid(jugador):
		if is_instance_valid(jugador):
			jugador.set_physics_process(true)
		_cargando = false
		return

	Efectos.chispas(origen_disparo, Color("ffd166"), 14, 75.0, 0.45)
	Efectos.onda(origen_disparo, Color("f4a261"), 110.0, 0.45)
	if _sonido != null and _sonido.stream != null:
		Efectos.reproducir_sfx_nodo(_sonido, true)

	jugador.global_position = origen_disparo
	jugador.set_physics_process(true)
	if jugador.has_method("lanzar_en_arco"):
		jugador.lanzar_en_arco(velocidad_lanzamiento, tiempo_control_bloqueado)
	else:
		jugador.velocity = velocidad_lanzamiento

	var tw_retro := create_tween()
	tw_retro.tween_property(_canon_visual, "scale", Vector2(0.84, 1.2), 0.1)
	tw_retro.tween_property(_canon_visual, "scale", Vector2.ONE, 0.22) \
			.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_ELASTIC)

	_cd = 0.65
	_cargando = false


func _construir_canon() -> void:
	if get_node_or_null("CollisionShape2D") == null:
		var col := CollisionShape2D.new()
		var forma := CircleShape2D.new()
		forma.radius = 48.0
		col.shape = forma
		col.position = Vector2(0.0, -32.0)
		add_child(col)

	_canon_visual = Node2D.new()
	_canon_visual.position = Vector2(0.0, -24.0)
	add_child(_canon_visual)

	var tubo := Node2D.new()
	tubo.rotation = velocidad_lanzamiento.angle() + PI * 0.5
	_canon_visual.add_child(tubo)

	var barril := Polygon2D.new()
	barril.color = Color("454354")
	barril.polygon = PackedVector2Array([
		Vector2(-24, 18), Vector2(-18, -56), Vector2(18, -56), Vector2(24, 18),
	])
	tubo.add_child(barril)

	var brillo_barril := Polygon2D.new()
	brillo_barril.color = Color("5f5c73")
	brillo_barril.polygon = PackedVector2Array([
		Vector2(-19, 14), Vector2(-14, -42), Vector2(-6, -42), Vector2(-9, 14),
	])
	tubo.add_child(brillo_barril)

	var sombra_barril := Polygon2D.new()
	sombra_barril.color = Color("312f3d")
	sombra_barril.polygon = PackedVector2Array([
		Vector2(8, -42), Vector2(16, -42), Vector2(22, 16), Vector2(11, 16),
	])
	tubo.add_child(sombra_barril)

	var aro_oro := Polygon2D.new()
	aro_oro.color = Color("ffd166")
	aro_oro.polygon = PackedVector2Array([
		Vector2(-21, -56), Vector2(21, -56), Vector2(20, -44), Vector2(-20, -44),
	])
	tubo.add_child(aro_oro)

	var sombra_aro := Polygon2D.new()
	sombra_aro.color = Color("e09f1f")
	sombra_aro.polygon = PackedVector2Array([
		Vector2(6, -56), Vector2(21, -56), Vector2(20, -44), Vector2(6, -44),
	])
	tubo.add_child(sombra_aro)

	var boca_interna := Polygon2D.new()
	boca_interna.color = Color("22202b")
	boca_interna.polygon = PackedVector2Array([
		Vector2(-14, -56), Vector2(14, -56), Vector2(12, -52), Vector2(-12, -52),
	])
	tubo.add_child(boca_interna)

	var contorno := Line2D.new()
	contorno.closed = true
	contorno.width = 2.6
	contorno.default_color = Color("22202b")
	contorno.joint_mode = Line2D.LINE_JOINT_ROUND
	contorno.points = barril.polygon
	tubo.add_child(contorno)

	var borde_aro := Line2D.new()
	borde_aro.closed = true
	borde_aro.width = 2.2
	borde_aro.default_color = Color("8c5a14")
	borde_aro.joint_mode = Line2D.LINE_JOINT_ROUND
	borde_aro.points = aro_oro.polygon
	tubo.add_child(borde_aro)

	_boca = Node2D.new()
	_boca.position = Vector2(0.0, -64.0)
	tubo.add_child(_boca)

	var base := Polygon2D.new()
	base.color = Color("5c7a83")
	base.polygon = PackedVector2Array([
		Vector2(-38, 24), Vector2(-26, -4), Vector2(26, -4), Vector2(38, 24),
	])
	_canon_visual.add_child(base)

	var sombra_base := Polygon2D.new()
	sombra_base.color = Color("435b63")
	sombra_base.polygon = PackedVector2Array([
		Vector2(-35, 17), Vector2(35, 17), Vector2(38, 24), Vector2(-38, 24),
	])
	_canon_visual.add_child(sombra_base)

	var borde_base := Line2D.new()
	borde_base.closed = true
	borde_base.width = 2.6
	borde_base.default_color = Color("2e4047")
	borde_base.joint_mode = Line2D.LINE_JOINT_ROUND
	borde_base.points = base.polygon
	_canon_visual.add_child(borde_base)

	_indicador = Control.new()
	_indicador.position = Vector2(-78.0, -124.0)
	_indicador.size = Vector2(156.0, 28.0)
	_indicador.visible = false
	add_child(_indicador)

	var lbl := Label.new()
	lbl.name = "Texto"
	lbl.text = texto_indicador
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_indicador.add_child(lbl)
	TemaUI.vistir_indicador(_indicador, TemaUI.ROJO)

	_sonido = AudioStreamPlayer2D.new()
	if ResourceLoader.exists("res://recursos/sonidos/patada_voladora.wav"):
		_sonido.stream = load("res://recursos/sonidos/patada_voladora.wav")
	add_child(_sonido)
