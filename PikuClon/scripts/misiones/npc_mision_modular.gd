class_name NpcMisionModular
extends Node2D
## Componente NPC autónomo compatible con MisionData, GestorMisiones y DirectorCinematica.
## Se puede añadir a cualquier escena nueva o como nodo hijo sin editar escenas existentes.

@export var mision: MisionData
@export var secuencia_alternativa: SecuenciaDialogoData
@export var radio_interaccion: float = 95.0
@export var color_indicador: Color = Color("3e8de3")

var _jugador_cerca: bool = false
var _indicador: Control


func _ready() -> void:
	var gestor := GestorMisiones.obtener(get_tree())
	if gestor != null and mision != null:
		gestor.registrar_mision(mision)
	_preparar_indicador()
	var zona := get_node_or_null("ZonaInteraccion") as Area2D
	if zona != null:
		zona.body_entered.connect(_on_body_entered)
		zona.body_exited.connect(_on_body_exited)


func _process(_delta: float) -> void:
	if get_node_or_null("ZonaInteraccion") != null:
		return
	var jugador := get_tree().get_first_node_in_group("jugador") as Node2D
	var cerca := jugador != null and jugador.global_position.distance_to(global_position) <= radio_interaccion
	if cerca != _jugador_cerca:
		_jugador_cerca = cerca
		_actualizar_indicador()


func _unhandled_input(event: InputEvent) -> void:
	if not _jugador_cerca or GameState.dialogo_abierto:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		get_viewport().set_input_as_handled()
		interactuar()


func interactuar() -> void:
	var director := DirectorCinematica.obtener_o_crear(get_tree())
	if director == null or director.esta_activa():
		return

	if mision == null:
		if secuencia_alternativa != null:
			director.reproducir(secuencia_alternativa, self)
		return

	var gestor := GestorMisiones.obtener(get_tree())
	gestor.registrar_mision(mision)
	var estado := gestor.obtener_estado(mision.id)
	var secuencia: SecuenciaDialogoData

	match estado:
		GestorMisiones.EstadoMision.NO_INICIADA:
			secuencia = mision.dialogo_inicio
			gestor.iniciar_mision(mision)
		GestorMisiones.EstadoMision.ACTIVA:
			secuencia = mision.dialogo_en_progreso
		GestorMisiones.EstadoMision.LISTA_ENTREGAR:
			secuencia = mision.dialogo_completar
			gestor.entregar_mision(mision.id)
		GestorMisiones.EstadoMision.COMPLETADA:
			secuencia = mision.dialogo_completada if mision.dialogo_completada != null else mision.dialogo_completar

	if secuencia == null:
		secuencia = secuencia_alternativa
	if secuencia != null:
		_actualizar_indicador(false)
		director.reproducir(secuencia, self)


func _preparar_indicador() -> void:
	_indicador = get_node_or_null("Indicador") as Control
	if _indicador != null:
		_indicador.visible = false
		return

	_indicador = Control.new()
	_indicador.name = "IndicadorModular"
	_indicador.position = Vector2(-56.0, -82.0)
	_indicador.size = Vector2(112.0, 28.0)
	_indicador.visible = false
	add_child(_indicador)

	var texto := Label.new()
	texto.name = "Texto"
	texto.text = "[E] Hablar"
	texto.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	texto.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	texto.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_indicador.add_child(texto)
	TemaUI.vistir_indicador(_indicador, color_indicador)


func _actualizar_indicador(forzar_visible: bool = true) -> void:
	if _indicador != null:
		_indicador.visible = forzar_visible and _jugador_cerca and not GameState.dialogo_abierto


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		_jugador_cerca = true
		_actualizar_indicador()


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		_jugador_cerca = false
		_actualizar_indicador(false)
