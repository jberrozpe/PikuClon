class_name PozaLava
extends Area2D
## Poza de lava burbujeante: rebota al jugador hacia arriba y le quita una vida.

@export var impulso_rebote: float = -640.0
@export var color_lava: Color = Color("e63946")

var _tiempo: float = 0.0


func _ready() -> void:
	collision_layer = 16
	collision_mask = 2
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_tiempo += delta
	if _tiempo > 0.35:
		_tiempo = 0.0
		Efectos.chispas(global_position + Vector2(randf_range(-90.0, 90.0), -8.0),
				Color("ffd166"), 3, 28.0, 0.4)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("jugador") or not (body is CharacterBody2D):
		return
	var jugador := body as CharacterBody2D
	if jugador.has_method("recibir_dano"):
		jugador.recibir_dano(global_position)
	var dir_x := signf(jugador.global_position.x - global_position.x)
	if dir_x == 0.0:
		dir_x = -1.0
	jugador.velocity = Vector2(dir_x * 240.0, impulso_rebote)
	Efectos.chispas(jugador.global_position, color_lava, 10, 60.0, 0.4)
