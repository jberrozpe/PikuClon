extends Sprite2D
## Anima suavemente el péndulo y el pajarito cuco de la Torre del Reloj Cuco.

var _tiempo: float = 0.0

@onready var pendulo: Node2D = get_node_or_null("PenduloCuco")
@onready var pajarito: Node2D = get_node_or_null("PajaritoCuco")


func _process(delta: float) -> void:
	_tiempo += delta
	if pendulo != null:
		pendulo.rotation = sin(_tiempo * 2.8) * 0.24
	if pajarito != null:
		var ciclo := fmod(_tiempo, 4.5)
		var saliendo := clampf(sin(clampf(ciclo, 0.0, 1.5) * PI / 1.5), 0.0, 1.0)
		pajarito.position.y = -132.0 - saliendo * 10.0
		pajarito.scale.x = 0.6 + saliendo * 0.45
		pajarito.visible = saliendo > 0.05
