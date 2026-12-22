extends "res://scripts/jugador.gd"


func _ready() -> void:
	super()
	# M2 ya ha duplicado el perfil antes de inicializar el jugador y sus componentes.
	perfil_fisica.jump_buffer_time = 0.15


func _physics_process(delta: float) -> void:
	# Reservar los ajustes para la locomoción normal. Bolita, lanzamientos y
	# patada voladora conservan sus coeficientes originales de M2.
	var marcha_normal := not en_bolita and not Input.is_action_pressed("agacharse") \
			and _tiempo_bloqueo_lanzamiento <= 0.0 and _estela_restante <= 0.0
	aceleracion_suelo = 2150.0 if marcha_normal else 1900.0
	friccion_suelo = 2550.0 if marcha_normal else 1700.0
	aceleracion_aire = 1500.0 if marcha_normal else 1200.0

	# Godot solo adhiere al suelo mientras no haya velocidad ascendente.
	# Mantener la velocidad a lo largo de las pendientes al caminar.
	floor_snap_length = 18.0 if marcha_normal else 13.0
	floor_constant_speed = marcha_normal

	# Conservar el paso físico, el cómputo de saltos, los efectos y las animaciones.
	super(delta)
