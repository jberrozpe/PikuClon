extends Area2D
## Corgi real escapado: mueve la colita, dice "¡Guau!" al tocarlo o interactuar y corre hacia Buckingham.

@export var indice_corgi: int = 0
@export var nodo_seguir: NodePath = NodePath("")
@export var offset_seguir: Vector2 = Vector2(0.0, -11.0)

var _tiempo: float = 0.0
var _rescatado: bool = false
var _jugador_cerca: bool = false
var _objetivo_seguir: Node2D

@onready var visual: Sprite2D = $Visual
@onready var texto_guau: Label = $TextoFlotante
@onready var indicador: Control = get_node_or_null("Indicador")
@onready var sonido_guau: AudioStreamPlayer2D = get_node_or_null("SonidoGuau")


func _ready() -> void:
	if GameState.mision_reina_completada or GameState.corgis_rescatados > indice_corgi:
		_rescatado = true
		visible = false
		monitoring = false
		return

	if not nodo_seguir.is_empty():
		_objetivo_seguir = get_node_or_null(nodo_seguir) as Node2D

	texto_guau.visible = false
	if indicador != null:
		indicador.visible = false
		TemaUI.vistir_indicador(indicador, TemaUI.TEAL)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	if _rescatado:
		return
	_tiempo += delta
	if _objetivo_seguir != null and is_instance_valid(_objetivo_seguir):
		global_position = _objetivo_seguir.global_position + offset_seguir
	# Animación alegre de mover la colita y respirar.
	visual.rotation = sin(_tiempo * 9.0 + float(indice_corgi)) * 0.07
	visual.scale.y = 1.0 + sin(_tiempo * 5.0) * 0.05


func _unhandled_input(event: InputEvent) -> void:
	if _rescatado or not _jugador_cerca:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_rescatar()


func _on_body_entered(body: Node2D) -> void:
	if _rescatado or not (body is CharacterBody2D) or not body.is_in_group("jugador"):
		return
	_jugador_cerca = true
	_rescatar()


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and body.is_in_group("jugador"):
		_jugador_cerca = false
		if indicador != null:
			indicador.visible = false


func _rescatar() -> void:
	if _rescatado:
		return
	_rescatado = true
	set_deferred("monitoring", false)
	if indicador != null:
		indicador.visible = false
	GameState.registrar_corgi_rescatado()

	texto_guau.text = "¡Guau! (%d/3)" % GameState.corgis_rescatados
	texto_guau.visible = true
	if sonido_guau != null:
		sonido_guau.play()
	Efectos.chispas(global_position + Vector2(0, -24), Color(1.0, 0.85, 0.35), 10, 75.0, 0.45)

	var tw := create_tween()
	tw.tween_property(visual, "position:x", visual.position.x + 150.0, 0.65).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(visual, "position:y", visual.position.y - 26.0, 0.25)
	tw.parallel().tween_property(self, "modulate:a", 0.0, 0.72)
	await tw.finished
	if not is_inside_tree():
		return
	visible = false
