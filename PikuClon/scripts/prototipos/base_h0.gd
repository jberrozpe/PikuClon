extends Node2D

const GESTOR = preload("res://scripts/prototipos/gestor_h0.gd")
const ID = "h0_estrella"

var gestor: GestorMisiones
var salido := false

@onready var jugador: CharacterBody2D = $Jugador
@onready var estado: Label = $Interfaz/Estado

func _ready() -> void:
	assert(GameState.es_prueba_h0(), "H0 debe arrancar directamente como escena.")
	gestor = GESTOR.new()
	add_child(gestor)
	var objetivo := ObjetivoData.new()
	objetivo.id = "estrella"
	objetivo.descripcion = "Recoge la estrella al este"
	objetivo.tipo = "recoger"
	objetivo.objetivo_clave = "estrella"
	var mision := MisionData.new()
	mision.id = ID
	mision.titulo = "La estrella perdida"
	mision.objetivos.append(objetivo)
	gestor.iniciar_mision(mision)
	$Objeto.recogida.connect(_recoger)
	$Salida.body_entered.connect(_salida)
	_actualizar_estado()

func _physics_process(_delta: float) -> void:
	if Input.is_action_just_pressed("interactuar") and absf(jugador.position.x - 180.0) < 85.0:
		if gestor.entregar_mision(ID):
			print("H0 ENTREGA")
			_actualizar_estado()

func _unhandled_key_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_R:
		get_viewport().set_input_as_handled()
		reiniciar()

func reiniciar() -> void:
	GameState.reiniciar_estado(false)
	get_tree().reload_current_scene()

func _recoger() -> void:
	gestor.notificar_evento("recoger", "estrella")
	print("H0 RECOGIDA")
	_actualizar_estado()

func _salida(body: Node2D) -> void:
	if body == jugador and gestor.obtener_estado(ID) == GestorMisiones.EstadoMision.COMPLETADA:
		salido = true
		print("H0 SALIDA")
		_actualizar_estado()

func _actualizar_estado() -> void:
	match gestor.obtener_estado(ID):
		GestorMisiones.EstadoMision.ACTIVA:
			estado.text = "Recoge la estrella al este y vuelve al vecino."
		GestorMisiones.EstadoMision.LISTA_ENTREGAR:
			estado.text = "Estrella recogida. Vuelve al vecino y pulsa E."
		GestorMisiones.EstadoMision.COMPLETADA:
			estado.text = "Prueba completada. R para repetir." if salido else "Entregada. Ve a la salida, a la izquierda."
