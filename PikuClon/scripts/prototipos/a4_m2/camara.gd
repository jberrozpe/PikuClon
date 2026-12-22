extends "res://scripts/prototipos/a4_m1/camara.gd"

const VELOCIDAD_MARCHA_MINIMA := 90.0
const TIEMPO_CONFIRMAR_MARCHA := 0.18
const TIEMPO_MARCHA_PLENA := 0.48
const ADELANTO_MARCHA := 145.0
const ADELANTO_X_MAXIMO := 180.0
const FRACCION_ANCHO_MARCHA := 0.12
const VELOCIDAD_CAMBIO_X := 260.0
const NORMAL_PENDIENTE := 0.96
const TIEMPO_PREVISION_PENDIENTE := 0.18
const ADELANTO_PENDIENTE_MAXIMO := 35.0
const DESCENSO_INICIO := 145.0
const DESCENSO_PLENO := 300.0
const TIEMPO_PREVISION_CAIDA := 0.18
const FRACCION_ALTO_CAIDA := 0.16
const FRACCION_ALTO_OBJETIVO := 0.40
const VELOCIDAD_CAMBIO_Y := 240.0
const PROPORCION_CAMBIO_CAIDA := 0.75

var _sentido_marcha := 0.0
var _tiempo_marcha := 0.0
var _distancia_descenso := 0.0
var _traslado_guiado := false
var _desfase_x := 0.0
var _desfase_y := 0.0


func _ready() -> void:
	super()
	# Camera2D entra en ready antes que Jugador. SistemaPatada recibirá esta
	# copia del perfil y conservará sus sacudidas sin dirigir position.x.
	var perfil := _jugador.get("perfil_fisica") as PerfilFisicaPiku
	if perfil == null:
		perfil = preload("res://recursos/datos/fisica_piku_default.tres") as PerfilFisicaPiku
	var perfil_local := perfil.duplicate() as PerfilFisicaPiku
	perfil_local.camara_look_ahead_suavizado = 0.0
	_jugador.set("perfil_fisica", perfil_local)


func _physics_process(delta: float) -> void:
	var y := _jugador.global_position.y
	var guiado := not _jugador.is_physics_processing()
	var objetivo := _centro_y
	var adelanto_x := 0.0
	var adelanto_y := 0.0
	var peso_caida := 0.0
	if guiado or _traslado_guiado:
		# Mantener el seguimiento M1 durante el viaje y al devolver el control.
		_reiniciar_anticipacion()
		objetivo = y
	else:
		adelanto_x = _adelanto_marcha(delta)
		peso_caida = _actualizar_descenso(delta, y)
		adelanto_y = _adelanto_pendiente(adelanto_x)
		# La misma holgura vertical y respuesta de la variante aprobada.
		objetivo = _centro_y
		if y < _centro_y - HOLGURA_VERTICAL:
			objetivo = y + HOLGURA_VERTICAL
		elif y > _centro_y + HOLGURA_VERTICAL:
			objetivo = y - HOLGURA_VERTICAL
	_traslado_guiado = guiado
	_centro_y = lerpf(_centro_y, objetivo, 1.0 - exp(-RESPUESTA_VERTICAL * delta))
	var velocidad_cambio_y := VELOCIDAD_CAMBIO_Y
	if peso_caida > 0.0:
		# Convertir el objetivo predictivo de la caída en un desfase respecto
		# al centro M1. Su cambio queda limitado también al empezar a caer.
		var alto_visible := get_viewport_rect().size.y / zoom.y
		var velocidad_y := _jugador.velocity.y
		var prevision := minf(velocidad_y * TIEMPO_PREVISION_CAIDA, alto_visible * FRACCION_ALTO_CAIDA)
		var compensacion := velocidad_y / maxf(position_smoothing_speed, 1.0)
		var margen := minf(prevision + compensacion, alto_visible * FRACCION_ALTO_OBJETIVO)
		adelanto_y = lerpf(adelanto_y, y + margen - _centro_y, peso_caida)
		velocidad_cambio_y = maxf(VELOCIDAD_CAMBIO_Y, velocidad_y * PROPORCION_CAMBIO_CAIDA)
	# Limitar el cambio del objetivo de anticipación. Camera2D conserva el
	# suavizado de seguimiento M1, incluso al invertir o soltar los mandos.
	_desfase_x = move_toward(_desfase_x, adelanto_x, VELOCIDAD_CAMBIO_X * delta)
	_desfase_y = move_toward(_desfase_y, adelanto_y, velocidad_cambio_y * delta)
	position = Vector2(_desfase_x, _centro_y + _desfase_y - y)


func _adelanto_marcha(delta: float) -> float:
	var velocidad := _jugador.velocity.x
	if absf(velocidad) < VELOCIDAD_MARCHA_MINIMA:
		_sentido_marcha = 0.0
		_tiempo_marcha = 0.0
		return 0.0
	var sentido := signf(velocidad)
	if sentido != _sentido_marcha:
		_sentido_marcha = sentido
		_tiempo_marcha = 0.0
	_tiempo_marcha = minf(_tiempo_marcha + delta, TIEMPO_MARCHA_PLENA)
	var confirmacion := smoothstep(TIEMPO_CONFIRMAR_MARCHA, TIEMPO_MARCHA_PLENA, _tiempo_marcha)
	var velocidad_marcha: float = _jugador.get("velocidad_maxima")
	var adelanto := ADELANTO_MARCHA * absf(velocidad) / maxf(velocidad_marcha, 1.0)
	var ancho_visible := get_viewport_rect().size.x / zoom.x
	var limite := minf(ADELANTO_X_MAXIMO, ancho_visible * FRACCION_ANCHO_MARCHA)
	return sentido * minf(adelanto, limite) * confirmacion


func _adelanto_pendiente(adelanto_x: float) -> float:
	if not _jugador.is_on_floor() or _jugador.get_floor_normal().dot(Vector2.UP) >= NORMAL_PENDIENTE:
		return 0.0
	var ascenso := maxf(-_jugador.get_real_velocity().y, 0.0)
	var peso_marcha := clampf(absf(adelanto_x) / ADELANTO_MARCHA, 0.0, 1.0)
	return -minf(ascenso * TIEMPO_PREVISION_PENDIENTE, ADELANTO_PENDIENTE_MAXIMO) * peso_marcha


func _actualizar_descenso(delta: float, y: float) -> float:
	if _jugador.is_on_floor() or _jugador.velocity.y <= 0.0:
		if _distancia_descenso > DESCENSO_INICIO:
			# Recentrar la holgura sin cambiar de golpe el objetivo visible.
			# El desfase restante vuelve a cero con la velocidad de recuperación.
			_desfase_y += _centro_y - y
			_centro_y = y
		_distancia_descenso = 0.0
		return 0.0
	_distancia_descenso += maxf(_jugador.get_real_velocity().y, 0.0) * delta
	return smoothstep(DESCENSO_INICIO, DESCENSO_PLENO, _distancia_descenso)


func cambiar_espacio(en_sala: bool) -> void:
	_reiniciar_anticipacion()
	_traslado_guiado = false
	_desfase_x = 0.0
	_desfase_y = 0.0
	super(en_sala)


func _reiniciar_anticipacion() -> void:
	_sentido_marcha = 0.0
	_tiempo_marcha = 0.0
	_distancia_descenso = 0.0
