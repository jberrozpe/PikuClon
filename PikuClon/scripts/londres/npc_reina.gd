extends Node2D
## Reina tomando el té en Buckingham. Misión secundaria: "Los 3 Corgis Escapados".

const DIALOGO_INICIAL: Array[String] = [
	"¡Qué atrevimiento el del Big Ben! Tocó tan fuerte que mis 3 Corgis reales salieron disparados por todo Londres.",
	"¡No puedo disfrutar de mi té sin mis perritos haciendo 'guau' a mis pies!",
	"Búscalos por la Campiña, por el Támesis y por los tejados de Westminster. ¡Te premiaré como mereces!"
]

const DIALOGO_RECOMPENSA: Array[String] = [
	"¡Mis 3 preciosos Corgis han vuelto sanos, salvos y moviendo la colita!",
	"Ahora sí que sabe a gloria este Earl Grey. Toma la Corona Real para tu Armario y estas Piezas Brillantes."
]

const DIALOGO_COMPLETADA: Array[String] = [
	"¡Sorbo va, sorbo viene! Con mis 3 Corgis aquí, Buckingham vuelve a ser el lugar más elegante del reino."
]

var _jugador_cerca: bool = false
var _tiempo: float = 0.0
var _base_y_visual: float = -56.0
var _frases_actuales: Array[String] = []
var _indice_frase: int = 0
var _tipo_dialogo: String = ""

@onready var visual: Sprite2D = $Visual
@onready var corgi_1: Sprite2D = $CorgiReina1
@onready var corgi_2: Sprite2D = $CorgiReina2
@onready var corgi_3: Sprite2D = $CorgiReina3
@onready var zona: Area2D = $ZonaInteraccion
@onready var indicador: Control = $Indicador
@onready var bocadillo: Control = $Bocadillo
@onready var texto_bocadillo: Label = $Bocadillo/Texto
@onready var sonido_hablar: AudioStreamPlayer2D = $SonidoHablar


func _ready() -> void:
	_base_y_visual = visual.position.y
	indicador.visible = false
	TemaUI.vistir_indicador(indicador, TemaUI.TEAL)
	bocadillo.visible = false
	TemaUI.vistir_bocadillo(bocadillo, TemaUI.TEAL)
	zona.body_entered.connect(_on_body_entered)
	zona.body_exited.connect(_on_body_exited)
	_actualizar_corgis_visibles()


func _process(delta: float) -> void:
	_tiempo += delta
	# Animación suave de subir y bajar tomando la taza de té.
	visual.position.y = _base_y_visual + sin(_tiempo * 2.6) * 2.4
	visual.scale.y = 1.0 + sin(_tiempo * 2.6) * 0.025
	_actualizar_corgis_visibles()
	for i in range(3):
		var c: Sprite2D = [corgi_1, corgi_2, corgi_3][i]
		if c != null and c.visible:
			c.rotation = sin(_tiempo * 6.0 + float(i)) * 0.06


func _actualizar_corgis_visibles() -> void:
	var n := GameState.corgis_rescatados
	if corgi_1 != null:
		corgi_1.visible = n >= 1
	if corgi_2 != null:
		corgi_2.visible = n >= 2
	if corgi_3 != null:
		corgi_3.visible = n >= 3


func _unhandled_input(event: InputEvent) -> void:
	if not _jugador_cerca:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_avanzar_dialogo()


func _avanzar_dialogo() -> void:
	if not bocadillo.visible:
		if GameState.mision_reina_completada:
			_frases_actuales = DIALOGO_COMPLETADA.duplicate()
			_tipo_dialogo = "completado"
		elif GameState.corgis_rescatados >= 3:
			_frases_actuales = DIALOGO_RECOMPENSA.duplicate()
			_tipo_dialogo = "final"
		elif GameState.corgis_rescatados > 0:
			var faltan := 3 - GameState.corgis_rescatados
			_frases_actuales = [
				"¡Qué alegría ver de vuelta a %d de mis Corgis! Todavía me faltan %d..." % [GameState.corgis_rescatados, faltan],
				"Revisa bien la Campiña, el Támesis y los tejados de Westminster junto al Big Ben."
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
			GameState.completar_mision_reina()
			Efectos.destello(global_position + Vector2(0, -64), Color(1.0, 0.88, 0.3), 40.0)
			Efectos.chispas(global_position + Vector2(0, -64), Color(1.0, 0.9, 0.35), 14, 90.0, 0.5)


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
