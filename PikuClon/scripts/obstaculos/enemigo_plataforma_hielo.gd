extends CharacterBody2D
## Enemigo que patrulla de lado a lado, puede derrotarse a patadas y al recibir
## congelar(duracion) se convierte en un bloque de hielo sólido (one_way_collision).

@export var distancia_patrulla: float = 120.0
@export var velocidad: float = 85.0
@export var gravedad: float = 1200.0
@export var vida_maxima: int = 2

var _origen_x: float = 0.0
var _direccion: float = 1.0
var _congelado: bool = false
var _tiempo_congelado: float = 0.0
var _tiempo: float = 0.0
var _vida_actual: int = 2
var _retroceso_restante: float = 0.0

@onready var _cuerpo_visual: Node2D = $CuerpoVisual
@onready var _bloque_hielo: Node2D = $BloqueHielo
@onready var _colision_plataforma: CollisionShape2D = $PlataformaHielo/CollisionShape2D
@onready var _zona_dano: Area2D = $ZonaDano


func _ready() -> void:
	add_to_group("enemigo")
	_origen_x = global_position.x
	_vida_actual = vida_maxima
	_establecer_estado_hielo(false)
	_zona_dano.body_entered.connect(_on_zona_dano_body_entered)


func _physics_process(delta: float) -> void:
	_tiempo += delta

	if not is_on_floor():
		velocity.y += gravedad * delta
	elif _retroceso_restante <= 0.0:
		velocity.y = 0.0

	if _retroceso_restante > 0.0:
		_retroceso_restante = maxf(0.0, _retroceso_restante - delta)
		velocity.x = move_toward(velocity.x, 0.0, 750.0 * delta)
		move_and_slide()
		return

	if _congelado:
		velocity.x = 0.0
		_tiempo_congelado -= delta
		if _tiempo_congelado <= 0.5 and _bloque_hielo != null:
			_bloque_hielo.modulate.a = 0.45 + 0.35 * sin(_tiempo * 24.0)
		if _tiempo_congelado <= 0.0:
			_establecer_estado_hielo(false)
		move_and_slide()
		return

	if is_on_wall():
		_direccion *= -1.0
	elif global_position.x >= _origen_x + distancia_patrulla:
		_direccion = -1.0
	elif global_position.x <= _origen_x - distancia_patrulla:
		_direccion = 1.0

	velocity.x = _direccion * velocidad
	move_and_slide()

	if _cuerpo_visual != null:
		_cuerpo_visual.scale.x = _direccion
		_cuerpo_visual.position.y = sin(_tiempo * 8.0) * 2.0


func congelar(duracion: float = 4.5) -> void:
	_tiempo_congelado = maxf(_tiempo_congelado, duracion)
	if not _congelado:
		_establecer_estado_hielo(true)


func recibir_patada(tipo: String = "normal") -> void:
	var dano := vida_maxima if tipo == "voladora" else 1
	_vida_actual -= dano

	var dir := 1.0
	var jugador := get_tree().get_first_node_in_group("jugador") as Node2D
	if jugador != null:
		var dx := global_position.x - jugador.global_position.x
		if absf(dx) > 1.0:
			dir = signf(dx)

	if _vida_actual <= 0:
		Efectos.anillo(global_position, Color(1.0, 0.6, 0.4), 68.0, 5.0, 0.35)
		Efectos.chispas(global_position, Color(1.0, 0.9, 0.7), 12, 95.0, 0.35)
		queue_free()
		return

	if _congelado:
		_establecer_estado_hielo(false)
	_retroceso_restante = 0.28
	velocity = Vector2(dir * 340.0, -240.0)
	if _cuerpo_visual != null:
		_cuerpo_visual.modulate = Color(1.0, 0.45, 0.45, 1.0)
		await get_tree().create_timer(0.18).timeout
		if is_inside_tree() and is_instance_valid(self) and is_instance_valid(_cuerpo_visual) and not _congelado:
			_cuerpo_visual.modulate = Color.WHITE


func _establecer_estado_hielo(activo: bool) -> void:
	_congelado = activo
	if _bloque_hielo != null:
		_bloque_hielo.visible = activo
		_bloque_hielo.modulate.a = 1.0
	if _cuerpo_visual != null:
		_cuerpo_visual.modulate = Color(0.7, 0.92, 1.0, 0.85) if activo else Color.WHITE
	if _colision_plataforma != null:
		_colision_plataforma.set_deferred("disabled", not activo)
	if _zona_dano != null:
		_zona_dano.set_deferred("monitoring", not activo)


func _on_zona_dano_body_entered(body: Node2D) -> void:
	if _congelado or not body.is_in_group("jugador"):
		return
	var jugador := body as CharacterBody2D
	if jugador != null and jugador.velocity.y > 0.0 and jugador.global_position.y < global_position.y - 22.0:
		jugador.velocity.y = -460.0
		Efectos.anillo(global_position, Color(1.0, 0.72, 0.42), 68.0, 5.0, 0.35)
		Efectos.chispas(global_position, Color(1.0, 0.92, 0.72), 12, 95.0, 0.35)
		queue_free()
		return
	if body.has_method("recibir_dano"):
		body.recibir_dano(global_position)
