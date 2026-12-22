extends "res://scripts/objeto_mision.gd"
## Conserva el aspecto, flotación y área del objeto original.

signal recogida

func _ready() -> void:
	_y_inicial = visual.position.y
	body_entered.connect(_on_body_entered)

func _on_body_entered(body: Node2D) -> void:
	if _recogida or not body.is_in_group("jugador"):
		return
	_recogida = true
	visual.hide()
	$CollisionShape2D.set_deferred("disabled", true)
	recogida.emit()
	sonido_recoger.play()
