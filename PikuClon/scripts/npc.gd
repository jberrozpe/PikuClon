extends Node2D

@export_multiline var dialogo_inicial: String = "¡Hola! ¿Puedes cruzar esa puerta y traerme la estrella?"
@export_multiline var dialogo_esperando: String = "Empuja o patea la caja sobre el botón rojo para abrir la puerta."
@export_multiline var dialogo_estrella_recogida: String = "¡Muchas gracias por traerme la estrella! ¡Eres un héroe!"
@export_multiline var dialogo_completado: String = "¡Gracias otra vez por tu ayuda, amigo!"

@export_group("Sistema Modular (Fase 2)")
@export var mision_modular: MisionData
@export var secuencia_dialogo: SecuenciaDialogoData

var _jugador_cerca: bool = false
var _tiempo: float = 0.0

@onready var cuerpo_visual: Node2D = $CuerpoVisual
@onready var zona_interaccion: Area2D = $ZonaInteraccion
@onready var indicador: Control = $Indicador
@onready var bocadillo: Control = $Bocadillo
@onready var texto_bocadillo: Label = $Bocadillo/Texto
@onready var sonido_hablar: AudioStreamPlayer2D = $SonidoHablar


func _ready() -> void:
	indicador.visible = false
	TemaUI.vistir_indicador(indicador, TemaUI.AZUL)
	bocadillo.visible = false
	TemaUI.vistir_bocadillo(bocadillo, TemaUI.AZUL)
	GameState.dialogo_abierto = false
	zona_interaccion.body_entered.connect(_on_body_entered)
	zona_interaccion.body_exited.connect(_on_body_exited)
	if mision_modular != null:
		var gestor := GestorMisiones.obtener(get_tree())
		if gestor != null:
			gestor.registrar_mision(mision_modular)


func _process(delta: float) -> void:
	_tiempo += delta
	cuerpo_visual.scale.y = 1.0 + sin(_tiempo * 3.2) * 0.03


func _unhandled_input(event: InputEvent) -> void:
	if not _jugador_cerca:
		return
	if GameState.dialogo_abierto and (mision_modular != null or secuencia_dialogo != null):
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		if mision_modular != null or secuencia_dialogo != null:
			get_viewport().set_input_as_handled()
		_alternar_dialogo()


func _alternar_dialogo() -> void:
	if mision_modular != null or secuencia_dialogo != null:
		_reproducir_dialogo_modular()
		return

	if bocadillo.visible:
		bocadillo.visible = false
		GameState.dialogo_abierto = false
		indicador.visible = true
		return

	if GameState.mision_completada:
		texto_bocadillo.text = dialogo_completado
	elif GameState.estrella_recogida:
		texto_bocadillo.text = dialogo_estrella_recogida
		GameState.completar_mision()
	elif GameState.hablo_con_npc:
		texto_bocadillo.text = dialogo_esperando
	else:
		texto_bocadillo.text = dialogo_inicial
		GameState.registrar_charla_npc()

	bocadillo.visible = true

	GameState.dialogo_abierto = true
	indicador.visible = false
	Efectos.reproducir_sfx_nodo(sonido_hablar, true)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D:
		_jugador_cerca = true
		if not bocadillo.visible:
			indicador.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D:
		_jugador_cerca = false
		indicador.visible = false
		bocadillo.visible = false
		GameState.dialogo_abierto = false


func _reproducir_dialogo_modular() -> void:
	var director := DirectorCinematica.obtener_o_crear(get_tree())
	if director == null or director.esta_activa():
		return
	var seq := secuencia_dialogo
	if mision_modular != null:
		var gestor := GestorMisiones.obtener(get_tree())
		gestor.registrar_mision(mision_modular)
		match gestor.obtener_estado(mision_modular.id):
			GestorMisiones.EstadoMision.NO_INICIADA:
				seq = mision_modular.dialogo_inicio
				gestor.iniciar_mision(mision_modular)
			GestorMisiones.EstadoMision.ACTIVA:
				seq = mision_modular.dialogo_en_progreso
			GestorMisiones.EstadoMision.LISTA_ENTREGAR:
				seq = mision_modular.dialogo_completar
				gestor.entregar_mision(mision_modular.id)
			GestorMisiones.EstadoMision.COMPLETADA:
				seq = mision_modular.dialogo_completada if mision_modular.dialogo_completada != null else mision_modular.dialogo_completar
	if seq == null:
		seq = secuencia_dialogo
	if seq != null:
		indicador.visible = false
		Efectos.reproducir_sfx_nodo(sonido_hablar, true)
		director.reproducir(seq, self)
