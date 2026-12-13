extends Node2D
## Maestro Panadero Bávaro. Misión secundaria: recoger 3 ingredientes gigantes (sal, masa y mantequilla).

const DIALOGO_INICIAL: Array[String] = [
	"¡Mein Gott! ¡Catástrofe en el horno bávaro! ¡Mis 3 ingredientes gigantes salieron rodando cuesta abajo!",
	"Sin Sal Gigante, Masa Esponjosa ni Mantequilla Dorada no puedo hornear el Pretzel Supremo.",
	"Búscalos por las colinas curvas de la Selva Negra y junto a la Torre Cuco. ¡Te daré mi sombrero tirolés!"
]

const DIALOGO_RECOMPENSA: Array[String] = [
	"¡Wunderbar! ¡Sal, masa y mantequilla gigantes recuperados sin ni un gramo de tierra!",
	"Toma este Sombrero Tirolés Bávaro para tu Armario (pulsa C o Tab) y unas Piezas Brillantes bien horneadas."
]

const DIALOGO_COMPLETADO: Array[String] = [
	"¡Mmm, qué aroma a pan recién hecho! El sombrero tirolés te sienta de maravilla."
]

var _jugador_cerca: bool = false
var _tiempo: float = 0.0
var _frases_actuales: Array[String] = []
var _indice_frase: int = 0
var _tipo_dialogo: String = ""

@onready var visual: Sprite2D = $Visual
@onready var zona: Area2D = $ZonaInteraccion
@onready var indicador: Control = $Indicador
@onready var bocadillo: Control = $Bocadillo
@onready var texto_bocadillo: Label = $Bocadillo/Texto
@onready var sonido_hablar: AudioStreamPlayer2D = $SonidoHablar


func _ready() -> void:
	indicador.visible = false
	TemaUI.vistir_indicador(indicador, TemaUI.TEAL)
	bocadillo.visible = false
	TemaUI.vistir_bocadillo(bocadillo, TemaUI.TEAL)
	zona.body_entered.connect(_on_body_entered)
	zona.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_tiempo += delta
	visual.scale.y = 1.0 + sin(_tiempo * 3.8) * 0.035


func _unhandled_input(event: InputEvent) -> void:
	if not _jugador_cerca:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_avanzar_dialogo()


func _avanzar_dialogo() -> void:
	if not bocadillo.visible:
		if GameState.mision_panadero_completada:
			_frases_actuales = DIALOGO_COMPLETADO.duplicate()
			_tipo_dialogo = "completado"
		elif GameState.ingredientes_panadero >= 3:
			_frases_actuales = DIALOGO_RECOMPENSA.duplicate()
			_tipo_dialogo = "final"
		elif GameState.ingredientes_panadero > 0:
			var faltan := 3 - GameState.ingredientes_panadero
			_frases_actuales = [
				"¡Ja, muy bien! Ya tienes %d de 3 ingredientes gigantes, pero aún faltan %d." % [GameState.ingredientes_panadero, faltan],
				"Revisa las colinas curvas del oeste, el valle de las casas bávaras y las pasarelas de la Torre Cuco."
			]
			_tipo_dialogo = "esperando"
		else:
			_frases_actuales = DIALOGO_INICIAL.duplicate()
			_tipo_dialogo = "inicial"

		_indice_frase = 0
		texto_bocadillo.text = _frases_actuales[_indice_frase]
		bocadillo.visible = true
		GameState.dialogo_abierto = true
		indicador.visible = false
		sonido_hablar.play()
		return

	_indice_frase += 1
	if _indice_frase < _frases_actuales.size():
		texto_bocadillo.text = _frases_actuales[_indice_frase]
		sonido_hablar.play()
	else:
		bocadillo.visible = false
		GameState.dialogo_abierto = false
		indicador.visible = true
		if _tipo_dialogo == "final":
			GameState.completar_mision_panadero()
			Efectos.destello(global_position + Vector2(0, -56), Color(1.0, 0.88, 0.3), 38.0)
			Efectos.chispas(global_position + Vector2(0, -56), Color(1.0, 0.9, 0.35), 14, 85.0, 0.5)


func _on_body_entered(body: Node2D) -> void:
	if body is CharacterBody2D and body.is_in_group("jugador"):
		_jugador_cerca = true
		if not bocadillo.visible:
			indicador.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and body.is_in_group("jugador"):
		_jugador_cerca = false
		indicador.visible = false
		if bocadillo.visible:
			bocadillo.visible = false
			GameState.dialogo_abierto = false
