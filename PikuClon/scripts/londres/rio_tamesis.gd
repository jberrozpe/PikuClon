@tool
extends Area2D
## Río Támesis interactivo con superficie ondulada animada, barcas flotantes
## (AnimatableBody2D) y retorno suave a la orilla más cercana si el jugador cae.

@export var ancho: float = 960.0:
	set(valor):
		ancho = maxf(256.0, valor)
		if is_inside_tree():
			_reconstruir_agua()

@export var alto: float = 192.0:
	set(valor):
		alto = maxf(64.0, valor)
		if is_inside_tree():
			_reconstruir_agua()

var _tiempo: float = 0.0
var _en_retorno: bool = false
var _barcas: Array[Dictionary] = []

@onready var _colision: CollisionShape2D = $CollisionShape2D
@onready var _fondo_agua: Polygon2D = $FondoAgua
@onready var _superficie_agua: Polygon2D = $SuperficieAgua
@onready var _brillos_agua: Line2D = $BrillosAgua
@onready var _orilla_izq: Marker2D = $OrillaIzq
@onready var _orilla_der: Marker2D = $OrillaDer


func _ready() -> void:
	_reconstruir_agua()
	_registrar_barcas()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_tiempo += delta
	_animar_olas()


func _physics_process(_delta: float) -> void:
	if Engine.is_editor_hint():
		return
	for info in _barcas:
		var barca: AnimatableBody2D = info["nodo"]
		if barca == null or not is_instance_valid(barca):
			continue
		var base_pos: Vector2 = info["base_pos"]
		var fase: float = info["fase"]
		barca.position = base_pos + Vector2(sin(_tiempo * 0.9 + fase) * 6.0, sin(_tiempo * 2.2 + fase) * 4.5)
		barca.rotation = sin(_tiempo * 1.6 + fase) * 0.035


func _on_body_entered(body: Node2D) -> void:
	if _en_retorno or not body.is_in_group("jugador"):
		return
	_en_retorno = true
	Efectos.anillo(body.global_position, Color(0.62, 0.9, 1.0, 0.95), 84.0, 5.0, 0.45)
	Efectos.chispas(body.global_position, Color.WHITE, 16, 95.0, 0.45)

	var destino := _orilla_izq.global_position
	if _orilla_der.global_position.distance_to(body.global_position) < destino.distance_to(body.global_position):
		destino = _orilla_der.global_position

	GameState.perder_vida()

	var jugador := body as CharacterBody2D
	if jugador != null:
		jugador.velocity = Vector2.ZERO
		jugador.set_physics_process(false)

	var tw := create_tween()
	tw.tween_property(body, "global_position:y", body.global_position.y + 42.0, 0.32) \
		.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	tw.parallel().tween_property(body, "modulate:a", 0.0, 0.32)
	await tw.finished
	if not is_inside_tree():
		_en_retorno = false
		return

	if GameState.vidas <= 0:
		GameState.reiniciar_vidas()
		get_tree().reload_current_scene()
		_en_retorno = false
		return

	if is_instance_valid(body):
		body.global_position = destino
		body.modulate.a = 1.0
		if jugador != null:
			jugador.velocity = Vector2.ZERO
			jugador.set_physics_process(true)
	_en_retorno = false


func _registrar_barcas() -> void:
	_barcas.clear()
	var idx := 0
	for hijo in get_children():
		if hijo is AnimatableBody2D:
			_barcas.append({
				"nodo": hijo,
				"base_pos": hijo.position,
				"fase": float(idx) * 1.7,
			})
			idx += 1


func _reconstruir_agua() -> void:
	if _colision != null:
		var rect := _colision.shape as RectangleShape2D
		if rect == null:
			rect = RectangleShape2D.new()
			_colision.shape = rect
		rect.size = Vector2(ancho, alto)

	var hw := ancho * 0.5
	var hh := alto * 0.5
	if _fondo_agua != null:
		_fondo_agua.polygon = PackedVector2Array([
			Vector2(-hw, -hh + 14.0), Vector2(hw, -hh + 14.0),
			Vector2(hw, hh), Vector2(-hw, hh),
		])
	if _orilla_izq != null:
		_orilla_izq.position = Vector2(-hw - 48.0, -hh - 48.0)
	if _orilla_der != null:
		_orilla_der.position = Vector2(hw + 48.0, -hh - 48.0)
	_animar_olas()


func _animar_olas() -> void:
	if _superficie_agua == null:
		return
	var hw := ancho * 0.5
	var hh := alto * 0.5
	var top_y := -hh + 6.0
	var pasos := int(ancho / 28.0)
	var pts := PackedVector2Array()
	var linea := PackedVector2Array()
	for i in range(pasos + 1):
		var x := -hw + ancho * (float(i) / float(pasos))
		var ola := sin(_tiempo * 3.2 + x * 0.03) * 5.0
		var p := Vector2(x, top_y + ola)
		pts.append(p)
		linea.append(p)
	pts.append(Vector2(hw, hh))
	pts.append(Vector2(-hw, hh))
	_superficie_agua.polygon = pts
	if _brillos_agua != null:
		_brillos_agua.points = linea
