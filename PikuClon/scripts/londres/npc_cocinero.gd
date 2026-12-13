extends Node2D
## Cocinero del puesto callejero de Fish & Chips. Misión secundaria: "La Patata Dorada".

const DIALOGO_INICIAL: Array[String] = [
	"¡Tragedia culinaria en Londres! ¡Estoy al borde del colapso freidor!",
	"Mi legendaria Patata Gigante Dorada salió rodando como una bola y cayó en el Metro subterráneo.",
	"Creo que acabó en una galería profunda junto a un túnel estrecho donde solo cabe alguien en bolita. ¡Tráemela!"
]

const DIALOGO_RECOMPENSA: Array[String] = [
	"¡OH, SÍ! ¡Mi Patata Gigante Dorada brilla más que nunca! ¡Hoy se cenan patatas reales!",
	"Acepta este Monóculo de Chef Aristócrata para tu Armario y unas Piezas Brillantes bien crujientes."
]

const DIALOGO_COMPLETADO: Array[String] = [
	"¡Marchando ración doble de Fish & Chips! El monóculo te da un aire distinguidísimo."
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
	if GameState.mision_cocinero_completada:
		visual.scale.y = 1.0 + sin(_tiempo * 3.0) * 0.03
		visual.rotation = 0.0
	else:
		# Nerviosismo cómico buscando la patata perdida.
		visual.scale.y = 1.0 + sin(_tiempo * 6.5) * 0.04
		visual.rotation = sin(_tiempo * 5.0) * 0.04


func _unhandled_input(event: InputEvent) -> void:
	if not _jugador_cerca:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_avanzar_dialogo()


func _avanzar_dialogo() -> void:
	if not bocadillo.visible:
		if GameState.mision_cocinero_completada:
			_frases_actuales = DIALOGO_COMPLETADO.duplicate()
			_tipo_dialogo = "completado"
		elif GameState.patata_dorada_recogida:
			_frases_actuales = DIALOGO_RECOMPENSA.duplicate()
			_tipo_dialogo = "final"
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
			GameState.completar_mision_cocinero()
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
