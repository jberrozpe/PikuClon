extends Node2D
## Relojero Distraído junto a la Torre del Reloj Cuco.
## Grito Gutural o patada junto a su taller despiertan todos los relojes de cuco a la vez (una vez).

const DIALOGO_NORMAL: Array[String] = [
	"Zzz... ¿eh? Soy el Relojero de la Selva Negra. Tengo 47 relojes de cuco en el taller y ninguno va en hora.",
	"¡Como suenen todos a la vez me da algo! Ni se te ocurra gritar o dar una patada fuerte aquí al lado."
]

const DIALOGO_DESPERTADO: Array[String] = [
	"¡MENUDEZ DE ESCÁNDALO! ¡Salieron 47 pajaritos diciendo cu-cú a coro!",
	"Al menos el susto me ha servido para encontrar esas Piezas Brillantes entre los engranajes."
]

var _jugador_cerca: bool = false
var _despertando: bool = false
var _tiempo: float = 0.0
var _ultimo_e: float = -10.0
var _frases_actuales: Array[String] = []
var _indice_frase: int = 0

@onready var visual: Sprite2D = $Visual
@onready var zona: Area2D = $ZonaInteraccion
@onready var indicador: Control = $Indicador
@onready var bocadillo: Control = $Bocadillo
@onready var texto_bocadillo: Label = $Bocadillo/Texto
@onready var texto_cuco: Label = $TextoCuco
@onready var sonido_hablar: AudioStreamPlayer2D = $SonidoHablar
@onready var sonido_cuco: AudioStreamPlayer2D = $SonidoCuco


func _ready() -> void:
	add_to_group("destruible")
	indicador.visible = false
	TemaUI.vistir_indicador(indicador, TemaUI.TEAL)
	bocadillo.visible = false
	TemaUI.vistir_bocadillo(bocadillo, TemaUI.TEAL)
	texto_cuco.visible = false
	zona.body_entered.connect(_on_body_entered)
	zona.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_tiempo += delta
	if _despertando:
		visual.position.x = sin(_tiempo * 42.0) * 4.0
		visual.scale.y = 1.0 + sin(_tiempo * 30.0) * 0.09
	else:
		visual.position.x = 0.0
		visual.scale.y = 1.0 + sin(_tiempo * 2.2) * 0.025


func _unhandled_input(event: InputEvent) -> void:
	if not _jugador_cerca:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_ultimo_e = _tiempo
		_avanzar_dialogo()


func recibir_patada(_tipo: String = "normal") -> void:
	if GameState.dialogo_abierto or (_tiempo - _ultimo_e) < 0.08:
		return
	_despertar_relojes()


func recibir_grito(_direccion: float = 1.0) -> void:
	_despertar_relojes()


func _despertar_relojes() -> void:
	if GameState.relojero_despertado or _despertando:
		return
	_despertando = true
	bocadillo.visible = false
	GameState.dialogo_abierto = false
	GameState.registrar_relojero_despertado()

	texto_cuco.visible = true
	if sonido_cuco != null:
		sonido_cuco.play()
	Efectos.anillo(global_position + Vector2(0, -64), Color(1.0, 0.88, 0.35), 96.0, 5.0, 0.55)
	for i in range(4):
		var ox := float(i - 1.5) * 32.0
		Efectos.chispas(global_position + Vector2(ox, -88.0), Color(1.0, 0.86, 0.3), 8, 95.0, 0.65)

	await get_tree().create_timer(1.8).timeout
	if not is_inside_tree():
		return
	_despertando = false
	visual.position.x = 0.0
	visual.scale.y = 1.0
	texto_cuco.visible = false


func _avanzar_dialogo() -> void:
	if not bocadillo.visible:
		_frases_actuales = DIALOGO_DESPERTADO.duplicate() if GameState.relojero_despertado else DIALOGO_NORMAL.duplicate()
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
