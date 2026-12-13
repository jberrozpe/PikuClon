extends Area2D
## Ingrediente gigante del Maestro Panadero (sal, masa o mantequilla) con flotación suave.

@export var indice_ingrediente: int = 0
@export var nombre_ingrediente: String = "Sal Gigante"

var _tiempo: float = 0.0
var _recogido: bool = false
var _y_base: float = 0.0

@onready var visual: Sprite2D = $Visual
@onready var texto_flotante: Label = $TextoFlotante
@onready var sonido_recoger: AudioStreamPlayer = get_node_or_null("SonidoRecoger")


func _ready() -> void:
	_y_base = visual.position.y
	texto_flotante.visible = false
	if GameState.mision_panadero_completada or GameState.ingredientes_panadero > indice_ingrediente:
		_recogido = true
		visible = false
		monitoring = false
		return
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _recogido:
		return
	_tiempo += delta
	visual.position.y = _y_base + sin(_tiempo * 3.5 + float(indice_ingrediente)) * 3.0
	visual.rotation = sin(_tiempo * 2.4 + float(indice_ingrediente)) * 0.08


func _on_body_entered(body: Node2D) -> void:
	if _recogido or not (body is CharacterBody2D) or not body.is_in_group("jugador"):
		return
	_recogido = true
	set_deferred("monitoring", false)
	GameState.recoger_ingrediente_panadero()
	if sonido_recoger != null:
		sonido_recoger.play()

	texto_flotante.text = "¡%s! (%d/3)" % [nombre_ingrediente, GameState.ingredientes_panadero]
	texto_flotante.visible = true
	Efectos.destello(global_position, Color(1.0, 0.92, 0.4), 32.0)
	Efectos.chispas(global_position, Color(1.0, 0.88, 0.35), 12, 85.0, 0.45)

	var tw := create_tween()
	tw.tween_property(visual, "scale", Vector2(1.4, 1.4), 0.16)
	tw.parallel().tween_property(visual, "modulate:a", 0.0, 0.32)
	tw.parallel().tween_property(texto_flotante, "position:y", texto_flotante.position.y - 26.0, 0.65)
	tw.tween_property(texto_flotante, "modulate:a", 0.0, 0.35)
	await tw.finished
	if not is_inside_tree():
		return
	visible = false
