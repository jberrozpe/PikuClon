extends Area2D
## Cabina telefónica roja interactiva que conecta con otra cabina pareja.

@export var cabina_destino_path: NodePath
@export var texto_indicador: String = "[E] Usar Cabina"

var _jugador_dentro: Node2D = null
var _enfriamiento: float = 0.0

@onready var _indicador: Control = $Indicador
@onready var _texto: Label = $Indicador/Texto
@onready var _sonido: AudioStreamPlayer2D = $SonidoCabina


func _ready() -> void:
	if _indicador != null:
		_indicador.visible = false
		TemaUI.vistir_indicador(_indicador, TemaUI.NARANJA)
	if _texto != null:
		_texto.text = texto_indicador
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	if _enfriamiento > 0.0:
		_enfriamiento = maxf(0.0, _enfriamiento - delta)


func _unhandled_input(event: InputEvent) -> void:
	if _jugador_dentro == null or _enfriamiento > 0.0:
		return
	if not is_instance_valid(_jugador_dentro):
		_jugador_dentro = null
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_usar_cabina()
		get_viewport().set_input_as_handled()


func bloquear_temporalmente(segundos: float = 0.35) -> void:
	_enfriamiento = segundos


func _usar_cabina() -> void:
	if cabina_destino_path.is_empty():
		return
	var destino := get_node_or_null(cabina_destino_path) as Node2D
	if destino == null or not is_instance_valid(_jugador_dentro):
		return

	if destino.has_method("bloquear_temporalmente"):
		destino.bloquear_temporalmente(0.45)
	_enfriamiento = 0.45

	Efectos.anillo(global_position + Vector2(0, -64), Color("E63946"), 72.0, 4.0, 0.35)
	Efectos.chispas(global_position + Vector2(0, -64), Color.WHITE, 10, 70.0, 0.3)
	if _sonido != null and _sonido.stream != null:
		_sonido.play()

	_jugador_dentro.global_position = destino.global_position + Vector2(0.0, -42.0)
	if _jugador_dentro is CharacterBody2D:
		(_jugador_dentro as CharacterBody2D).velocity = Vector2.ZERO
	Efectos.anillo(destino.global_position + Vector2(0, -64), Color("FFD166"), 76.0, 4.0, 0.4)


func _on_body_entered(body: Node2D) -> void:
	if not body.is_in_group("jugador"):
		return
	_jugador_dentro = body
	if _indicador != null:
		_indicador.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body == _jugador_dentro:
		_jugador_dentro = null
		if _indicador != null:
			_indicador.visible = false
