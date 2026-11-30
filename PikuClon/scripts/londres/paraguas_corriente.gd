@tool
extends Area2D
## Corriente ascendente de viento británico con partículas que eleva al jugador
## suavemente al saltar dentro.

@export var tamano: Vector2 = Vector2(110.0, 280.0):
	set(valor):
		tamano = Vector2(maxf(48.0, valor.x), maxf(96.0, valor.y))
		if is_inside_tree():
			_actualizar_forma()

@export var velocidad_subida: float = -440.0
@export var aceleracion_viento: float = 2400.0

var _jugador_dentro: CharacterBody2D = null

@onready var _colision: CollisionShape2D = $CollisionShape2D
@onready var _particulas: GPUParticles2D = $ParticulasViento
@onready var _base_paraguas: Node2D = $BaseParaguas


func _ready() -> void:
	_actualizar_forma()
	if not Engine.is_editor_hint():
		body_entered.connect(_on_body_entered)
		body_exited.connect(_on_body_exited)


func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() or _jugador_dentro == null:
		return
	if not is_instance_valid(_jugador_dentro):
		_jugador_dentro = null
		return
	if not _jugador_dentro.is_on_floor() or Input.is_action_pressed("saltar"):
		_jugador_dentro.velocity.y = move_toward(
			_jugador_dentro.velocity.y,
			velocidad_subida,
			aceleracion_viento * delta
		)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.is_in_group("jugador"):
		_jugador_dentro = body as CharacterBody2D


func _on_body_exited(body: Node2D) -> void:
	if body == _jugador_dentro:
		_jugador_dentro = null


func _actualizar_forma() -> void:
	if _colision != null:
		var rect := _colision.shape as RectangleShape2D
		if rect == null:
			rect = RectangleShape2D.new()
			_colision.shape = rect
		rect.size = tamano
		_colision.position = Vector2(0.0, -tamano.y * 0.5)

	if _particulas != null:
		_particulas.position = Vector2(0.0, -16.0)
	if _base_paraguas != null:
		_base_paraguas.position = Vector2.ZERO
