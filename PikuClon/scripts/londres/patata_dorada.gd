extends Area2D
## Patata Gigante Dorada oculta en la galería del Metro de Londres.

var _tiempo: float = 0.0
var _recogida: bool = false
var _y_base: float = 0.0

@onready var visual: Sprite2D = $Visual
@onready var texto_flotante: Label = $TextoFlotante
@onready var sonido_recoger: AudioStreamPlayer = get_node_or_null("SonidoRecoger")


func _ready() -> void:
	_y_base = visual.position.y
	texto_flotante.visible = false
	if GameState.patata_dorada_recogida or GameState.mision_cocinero_completada:
		_recogida = true
		visible = false
		monitoring = false
		return
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _recogida:
		return
	_tiempo += delta
	visual.position.y = _y_base + sin(_tiempo * 3.8) * 3.0
	visual.rotation = sin(_tiempo * 2.5) * 0.08


func _on_body_entered(body: Node2D) -> void:
	if _recogida or not (body is CharacterBody2D) or not body.is_in_group("jugador"):
		return
	_recogida = true
	set_deferred("monitoring", false)
	GameState.recoger_patata_dorada()
	if sonido_recoger != null:
		sonido_recoger.play()
	texto_flotante.visible = true
	Efectos.destello(global_position, Color(1.0, 0.92, 0.35), 34.0)
	Efectos.chispas(global_position, Color(1.0, 0.88, 0.3), 12, 85.0, 0.45)

	var tw := create_tween()
	tw.tween_property(visual, "scale", Vector2(1.4, 1.4), 0.16)
	tw.parallel().tween_property(visual, "modulate:a", 0.0, 0.32)
	tw.parallel().tween_property(texto_flotante, "position:y", texto_flotante.position.y - 26.0, 0.65)
	tw.tween_property(texto_flotante, "modulate:a", 0.0, 0.35)
	await tw.finished
	if not is_inside_tree():
		return
	visible = false
