extends Node2D

const DIALOGO_INICIAL: Array[String] = [
	"¡Caramba! ¡Buenas tardes! Soy Sir Reginald, guardián de la Hora del Té.",
	"Me niego rotundamente a dejarle avanzar hasta que sean las 5 en punto... ¡pero el Reloj de la Torre se ha parado!",
	"Por si fuera poco, la Tetera Real cayó por el pozo abierto hacia el Metro Subterráneo.",
	"Recupere la Tetera Real del Metro, patee el mecanismo de la Torre del Reloj hasta las 5:00 y vuelva conmigo."
]

const DIALOGO_FALTA_TODO: Array[String] = [
	"Necesito dos cosas para la Hora del Té: la Tetera Real del Metro Subterráneo (al oeste) y el Reloj de la Torre marcando las 5:00."
]

const DIALOGO_FALTA_RELOJ: Array[String] = [
	"¡Maravilloso! ¡Ha recuperado la Tetera Real!",
	"Solo falta subir a la Torre del Reloj y patear el mecanismo superior para ponerlo a las 5:00."
]

const DIALOGO_FALTA_TETERA: Array[String] = [
	"¡Espléndido! ¡El Reloj ya marca las 5 en punto!",
	"Ahora baje por el pozo abierto al oeste hacia el Metro Subterráneo y tráigame la Tetera Real."
]

const DIALOGO_FINAL: Array[String] = [
	"¡Las 5 en punto y con la Tetera Real humeante! ¡Qué puntualidad tan británica!",
	"Aquí tiene su Bombín y sus Guantes Blancos para el Armario (pulse C o Tab). ¡El viaje a Japón queda desbloqueado!"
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
	GameState.dialogo_abierto = false
	zona.body_entered.connect(_on_body_entered)
	zona.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_tiempo += delta
	visual.scale.y = 1.0 + sin(_tiempo * 3.0) * 0.03


func _unhandled_input(event: InputEvent) -> void:
	if not _jugador_cerca:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_avanzar_dialogo()


func _avanzar_dialogo() -> void:
	if not bocadillo.visible:
		var tiene_tetera := GameState.oveja_en_redil
		var reloj_listo := GameState.reloj_inglaterra_listo

		if GameState.ingles_completado:
			_frases_actuales = ["¡Cheerio! El Bombín y los Guantes Blancos le sientan como a un auténtico lord."]
			_tipo_dialogo = "completado"
		elif tiene_tetera and reloj_listo:
			_frases_actuales = DIALOGO_FINAL
			_tipo_dialogo = "final"
		elif tiene_tetera:
			_frases_actuales = DIALOGO_FALTA_RELOJ
			_tipo_dialogo = "esperando"
		elif reloj_listo:
			_frases_actuales = DIALOGO_FALTA_TETERA
			_tipo_dialogo = "esperando"
		elif GameState.hablo_con_ingles:
			_frases_actuales = DIALOGO_FALTA_TODO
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
			GameState.registrar_charla_ingles()
		elif _tipo_dialogo == "final":
			GameState.completar_ingles()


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
