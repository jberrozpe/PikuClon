extends Node2D
## Guardia Real Imperturbable en la entrada de Buckingham.
## Reacciona de forma cómica (una sola vez) ante patada, Grito Gutural o pasar rodando en en_bolita.

const DIALOGO_SERIO: Array[String] = [
	"Alto ahí. Soy Guardia de Su Majestad. Mi rostro es de granito británico.",
	"Nada en este universo me hará reír ni perder la compostura. Absolutamente nada."
]

const DIALOGO_AVERGONZADO: Array[String] = [
	"Ejem... Lo ocurrido con mi sombrero hace un momento fue un estornudo táctico.",
	"Por favor, guarda esas Piezas Brillantes y no le digas a la Reina que me partí de risa."
]

var _jugador_cerca: bool = false
var _riéndose: bool = false
var _tiempo: float = 0.0
var _ultimo_e: float = -10.0
var _frases_actuales: Array[String] = []
var _indice_frase: int = 0
var _cuerpo_jugador: CharacterBody2D = null

@onready var visual: Sprite2D = $Visual
@onready var sombrero_volador: Polygon2D = $SombreroVolador
@onready var zona: Area2D = $ZonaInteraccion
@onready var indicador: Control = $Indicador
@onready var bocadillo: Control = $Bocadillo
@onready var texto_bocadillo: Label = $Bocadillo/Texto
@onready var texto_risa: Label = $TextoRisa
@onready var sonido_hablar: AudioStreamPlayer2D = $SonidoHablar


func _ready() -> void:
	add_to_group("destruible")
	indicador.visible = false
	TemaUI.vistir_indicador(indicador, TemaUI.TEAL)
	bocadillo.visible = false
	TemaUI.vistir_bocadillo(bocadillo, TemaUI.TEAL)
	sombrero_volador.visible = false
	texto_risa.visible = false
	zona.body_entered.connect(_on_body_entered)
	zona.body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	_tiempo += delta
	if _riéndose:
		visual.position.x = sin(_tiempo * 38.0) * 3.5
		visual.scale.y = 1.0 + sin(_tiempo * 28.0) * 0.08
	elif not GameState.guardia_reido:
		# Completamente inmóvil: compostura férrea.
		visual.position.x = 0.0
		visual.scale.y = 1.0

	if not GameState.guardia_reido and _cuerpo_jugador != null and is_instance_valid(_cuerpo_jugador):
		if bool(_cuerpo_jugador.get("en_bolita")) and absf(_cuerpo_jugador.velocity.x) > 40.0:
			_activar_risa()


func _unhandled_input(event: InputEvent) -> void:
	if not _jugador_cerca:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_E:
		_ultimo_e = _tiempo
		_avanzar_dialogo()


func recibir_patada(_tipo: String = "normal") -> void:
	if GameState.dialogo_abierto or (_tiempo - _ultimo_e) < 0.08:
		return
	_activar_risa()


func recibir_grito(_direccion: float = 1.0) -> void:
	_activar_risa()


func _activar_risa() -> void:
	if GameState.guardia_reido or _riéndose:
		return
	_riéndose = true
	bocadillo.visible = false
	GameState.dialogo_abierto = false
	GameState.registrar_risa_guardia()

	texto_risa.visible = true
	sombrero_volador.visible = true
	sombrero_volador.position = Vector2(0, -104)
	sombrero_volador.rotation = 0.0
	sombrero_volador.modulate.a = 1.0
	sonido_hablar.play()

	# Lluvia visual de destellos dorados al soltar las piezas brillantes.
	Efectos.destello(global_position + Vector2(0, -78), Color(1.0, 0.9, 0.35), 42.0)
	for i in range(4):
		var offset_x := float(i - 1.5) * 28.0
		Efectos.chispas(global_position + Vector2(offset_x, -90.0), Color(1.0, 0.86, 0.28), 8, 95.0, 0.65)

	var tw := create_tween()
	tw.tween_property(sombrero_volador, "position", Vector2(72.0, -260.0), 0.55).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(sombrero_volador, "rotation", 5.8, 0.85)
	tw.tween_property(sombrero_volador, "position:y", -32.0, 0.45).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.parallel().tween_property(sombrero_volador, "modulate:a", 0.0, 0.45)

	await get_tree().create_timer(2.0).timeout
	if not is_inside_tree():
		return
	_riéndose = false
	visual.position.x = 0.0
	visual.scale.y = 1.0
	texto_risa.visible = false
	sombrero_volador.visible = false


func _avanzar_dialogo() -> void:
	if not bocadillo.visible:
		_frases_actuales = DIALOGO_AVERGONZADO.duplicate() if GameState.guardia_reido else DIALOGO_SERIO.duplicate()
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
		_cuerpo_jugador = body as CharacterBody2D
		if not bocadillo.visible:
			indicador.visible = true
		if not GameState.guardia_reido and bool(_cuerpo_jugador.get("en_bolita")):
			_activar_risa()


func _on_body_exited(body: Node2D) -> void:
	if body is CharacterBody2D and body.is_in_group("jugador"):
		_jugador_cerca = false
		_cuerpo_jugador = null
		indicador.visible = false
		if bocadillo.visible:
			bocadillo.visible = false
			GameState.dialogo_abierto = false
