extends Camera2D

const HOLGURA_VERTICAL := 110.0
const RESPUESTA_VERTICAL := 6.0
const ZOOM_EXTERIOR := Vector2(0.625, 0.625)
const ANCHO_EXTERIOR := 12100.0
const ALTO_EXTERIOR := 4200.0
const ANCHO_SALA := 2080.0
const ALTO_SALA := 1385.0
const MARGEN_SALA := 40.0

var _jugador: CharacterBody2D
var _centro_y := 0.0
var _en_sala := false


func _ready() -> void:
	_jugador = get_parent() as CharacterBody2D
	_centro_y = _jugador.global_position.y
	get_viewport().size_changed.connect(_al_cambiar_viewport)


func _physics_process(delta: float) -> void:
	var y := _jugador.global_position.y
	var objetivo := _centro_y
	if not _jugador.is_physics_processing():
		# Ascensores, géiseres, cañón y cable llevan al jugador por guion.
		objetivo = y
	elif y < _centro_y - HOLGURA_VERTICAL:
		objetivo = y + HOLGURA_VERTICAL
	elif y > _centro_y + HOLGURA_VERTICAL:
		objetivo = y - HOLGURA_VERTICAL
	_centro_y = lerpf(_centro_y, objetivo, 1.0 - exp(-RESPUESTA_VERTICAL * delta))
	position.y = _centro_y - y


func cambiar_espacio(en_sala: bool) -> void:
	_en_sala = en_sala
	_ajustar_zoom_sala()
	_centro_y = _jugador.global_position.y
	position = Vector2.ZERO
	reset_smoothing()
	force_update_scroll()


func _al_cambiar_viewport() -> void:
	# El jugador también ajusta el zoom al cambiar la ventana: aplicar después.
	call_deferred("_ajustar_zoom_sala")


func _ajustar_zoom_sala() -> void:
	var tamano := get_viewport_rect().size
	if not _en_sala:
		var factor_exterior: float = maxf(ZOOM_EXTERIOR.x, tamano.x / ANCHO_EXTERIOR)
		factor_exterior = maxf(factor_exterior, tamano.y / ALTO_EXTERIOR)
		zoom = Vector2(factor_exterior, factor_exterior)
		return
	var factor: float = maxf(ZOOM_EXTERIOR.x, tamano.x / (ANCHO_SALA - MARGEN_SALA))
	factor = maxf(factor, tamano.y / (ALTO_SALA - MARGEN_SALA))
	zoom = Vector2(factor, factor)
