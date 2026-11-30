extends RigidBody2D
## Obstáculo pesado que resiste patadas normales/aéreas y solo cede ante
## patada "voladora" (o recibir_grito si rompible_con_grito es true).

signal activado

@export var rompible_con_grito: bool = true
@export var impulso_lanzamiento: Vector2 = Vector2(720.0, -340.0)
@export var destruir_al_lanzar: bool = false

var _lanzado: bool = false
var _vibrando: float = 0.0
var _aviso_restante: float = 0.0

@onready var _visual: Node2D = $Visual
@onready var _aviso: Label = $Aviso


func _ready() -> void:
	add_to_group("destruible")
	freeze_mode = RigidBody2D.FREEZE_MODE_STATIC
	freeze = true
	if _aviso != null:
		_aviso.visible = false


func _process(delta: float) -> void:
	if _vibrando > 0.0 and _visual != null:
		_vibrando = maxf(0.0, _vibrando - delta)
		_visual.position.x = sin(_vibrando * 90.0) * 5.0
		if _vibrando <= 0.0:
			_visual.position.x = 0.0

	if _aviso != null and _aviso_restante > 0.0:
		_aviso_restante = maxf(0.0, _aviso_restante - delta)
		_aviso.modulate.a = clampf(_aviso_restante / 0.3, 0.0, 1.0)
		if _aviso_restante <= 0.0:
			_aviso.visible = false


func recibir_patada(tipo: String) -> void:
	if _lanzado:
		return
	if tipo == "voladora":
		var dir := 1.0
		var jugador := get_tree().get_first_node_in_group("jugador") as Node2D
		if jugador != null:
			var dx := global_position.x - jugador.global_position.x
			if absf(dx) > 1.0:
				dir = signf(dx)
		_lanzar(dir)
	else:
		_vibrar_y_avisar()


func recibir_grito(direccion: float = 1.0) -> void:
	if _lanzado:
		return
	if rompible_con_grito:
		var dir := signf(direccion) if absf(direccion) > 0.01 else 1.0
		_lanzar(dir)
	else:
		_vibrar_y_avisar()


func _vibrar_y_avisar() -> void:
	_vibrando = 0.25
	if _aviso != null:
		_aviso.text = "¡Muy pesado!"
		_aviso.visible = true
		_aviso.modulate.a = 1.0
		_aviso_restante = 1.0


func _lanzar(direccion: float) -> void:
	_lanzado = true
	if _aviso != null:
		_aviso.visible = false
	freeze = false
	apply_central_impulse(Vector2(direccion * impulso_lanzamiento.x, impulso_lanzamiento.y))
	apply_torque_impulse(direccion * 280.0)
	activado.emit()
	if destruir_al_lanzar:
		await get_tree().create_timer(1.2).timeout
		if is_inside_tree():
			queue_free()
