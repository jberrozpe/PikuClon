extends "res://scripts/enemigo.gd"
## Actor de ensayo. El daño y la defensa los decide el jugador real.
func _comprobar_contacto(jugador: Node2D) -> void:
	if not jugador is CharacterBody2D:
		return
	for i in jugador.get_slide_collision_count():
		if jugador.get_slide_collision(i).get_collider() == self:
			jugador.recibir_dano(global_position)
			if jugador.escudo_activo:
				get_parent().get_node("Pradera").piku.repeler(signf(position.x-jugador.position.x))
				_aturdido = 0.6
				velocity = Vector2(signf(position.x-jugador.position.x)*320,-260)
			return

func recibir_patada(_tipo: String) -> void:
	_aturdido = 0.5
	velocity = Vector2(signf(position.x-get_parent().jugador.position.x)*240,-100)



