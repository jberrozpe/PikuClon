extends Node2D

const DIALOGO_INICIAL: Array[String] = [
	"¡Alto ahí! Soy Barnabás, relojero oficial de la Selva Negra.",
	"¡Catástrofe! El Reloj Cuco gigante se ha parado porque el pájaro cuco se ha quedado dormido dentro.",
	"Solo despierta con el olor de mi Pretzel Gigante... ¡pero rodó hasta el fondo de la Cueva de la Selva Negra!",
	"Baja por el pozo al este de la Torre del Reloj, recupera el Pretzel y luego sube a patear la Campana."
]

const DIALOGO_ESPERANDO_PRETZEL: Array[String] = [
	"El Pretzel Gigante rodó hasta el fondo de la Cueva de la Selva Negra, bajando por el pozo al este.",
	"¡Ten cuidado con el foso subterráneo y vuelve cuando lo tengas!"
]

const DIALOGO_SUBIR_TORRE: Array[String] = [
	"¡Ese aroma inconfundible a sal y mantequilla! ¡Has encontrado el Pretzel Gigante!",
	"Ahora sube a lo alto de la Torre del Reloj Cuco y dale una buena patada (E) a la Campana para despertar al cuco."
]

const DIALOGO_COMPLETADO: Array[String] = [
	"¡CU-CÚ! ¡El reloj vuelve a funcionar y tú estás radiante con esa Camisa a Rayas y el Sombrero de Copa!",
	"Ya puedes usar el Globo de Viaje para volar rumbo a la Campiña Inglesa."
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
	TemaUI.vistir_indicador(indicador, TemaUI.VERDE)
	bocadillo.visible = false
	TemaUI.vistir_bocadillo(bocadillo, TemaUI.VERDE)
	GameState.dialogo_abierto = false
	zona.body_entered.connect(_on_body_entered)
	zona.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_tiempo += delta
	visual.scale.y = 1.0 + sin(_tiempo * 3.4) * 0.03


func _unhandled_input(event: InputEvent) -> void:
	if not _jugador_cerca:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_avanzar_dialogo()


func _avanzar_dialogo() -> void:
	if not bocadillo.visible:
		if GameState.enanito_completado:
			_frases_actuales = DIALOGO_COMPLETADO
			_tipo_dialogo = "completado"
		elif GameState.bellota_recogida:
			_frases_actuales = DIALOGO_SUBIR_TORRE
			_tipo_dialogo = "subir_torre"
		elif GameState.hablo_con_enanito:
			_frases_actuales = DIALOGO_ESPERANDO_PRETZEL
			_tipo_dialogo = "esperando"
		else:
			_frases_actuales = DIALOGO_INICIAL
			_tipo_dialogo = "inicial"

		_indice_frase = 0
		texto_bocadillo.text = _frases_actuales[_indice_frase]
		bocadillo.visible = true
		GameState.dialogo_abierto = true
		indicador.visible = false
		Efectos.reproducir_sfx_nodo(sonido_hablar, true)
		return

	_indice_frase += 1
	if _indice_frase < _frases_actuales.size():
		texto_bocadillo.text = _frases_actuales[_indice_frase]
		Efectos.reproducir_sfx_nodo(sonido_hablar, true)
	else:
		bocadillo.visible = false
		GameState.dialogo_abierto = false
		indicador.visible = true
		if _tipo_dialogo == "inicial":
			GameState.registrar_charla_enanito()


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
