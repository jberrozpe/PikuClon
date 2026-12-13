extends StaticBody2D
## Autobús rojo londinense de dos pisos con techo elástico tipo trampolín.

@export var fuerza_rebote: float = -880.0

var _tiempo_rebote: float = 0.0

@onready var _visual: Node2D = $Visual
@onready var _zona_techo: Area2D = $ZonaTecho
@onready var _sonido: AudioStreamPlayer2D = $SonidoRebote


func _ready() -> void:
	_zona_techo.body_entered.connect(_on_zona_techo_body_entered)


func _process(delta: float) -> void:
	if _tiempo_rebote > 0.0 and _visual != null:
		_tiempo_rebote = maxf(0.0, _tiempo_rebote - delta)
		var t := _tiempo_rebote / 0.28
		var sy := 1.0 - sin(t * PI) * 0.18
		var sx := 1.0 + sin(t * PI) * 0.12
		_visual.scale = Vector2(sx, sy)
		if _tiempo_rebote <= 0.0:
			_visual.scale = Vector2.ONE


func _on_zona_techo_body_entered(body: Node2D) -> void:
	if not (body is CharacterBody2D) or not body.is_in_group("jugador"):
		return
	var jugador := body as CharacterBody2D
	if jugador.velocity.y < -80.0:
		return
	jugador.velocity.y = fuerza_rebote
	_tiempo_rebote = 0.28
	if _sonido != null and _sonido.stream != null:
		_sonido.play()
	Efectos.anillo(_zona_techo.global_position, Color("FFD166"), 72.0, 4.0, 0.35)
	Efectos.chispas(_zona_techo.global_position, Color.WHITE, 10, 75.0, 0.3)
