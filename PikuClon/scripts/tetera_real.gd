extends Area2D
## Tetera Real perdida en el Metro Subterráneo de Londres.
## Registra su recogida en GameState (oveja_en_redil) para mantener compatibilidad.

var _recogida: bool = false
var _tiempo: float = 0.0

@onready var _visual: Node2D = $Visual
@onready var _sonido: AudioStreamPlayer = $SonidoRecoger


func _ready() -> void:
	if GameState.oveja_en_redil or GameState.ingles_completado:
		queue_free()
		return
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	_tiempo += delta
	if _visual != null:
		_visual.position.y = sin(_tiempo * 3.0) * 5.0
		_visual.rotation = sin(_tiempo * 2.0) * 0.06


func _on_body_entered(body: Node2D) -> void:
	if _recogida or not body.is_in_group("jugador"):
		return
	_recogida = true
	GameState.marcar_oveja_en_redil()
	Efectos.anillo(global_position, Color("FFD166"), 85.0, 5.0, 0.5)
	Efectos.chispas(global_position, Color.WHITE, 14, 70.0, 0.45)
	if _visual != null:
		_visual.visible = false
	if _sonido != null and _sonido.stream != null:
		Efectos.reproducir_sfx_nodo(_sonido, false)
		await _sonido.finished
	if is_inside_tree():
		queue_free()
