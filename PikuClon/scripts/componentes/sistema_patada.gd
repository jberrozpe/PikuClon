class_name SistemaPatada
extends Node
## Componente de combate/interacción física para patadas estilo Pikuniku:
## hitstop breve, screen shake direccional, arcos parabólicos con giro y señal de impacto.

signal patada_impactada(objetivo: Node, posicion: Vector2, tipo: String, intensidad: float)

var _jugador: CharacterBody2D
var _zona_patada: Area2D
var _camara: Camera2D
var _perfil: PerfilFisicaPiku

var _sacudida: float = 0.0
var _empuje_camara: Vector2 = Vector2.ZERO
var _offset_base: Vector2 = Vector2.ZERO
var _hitstop_token: int = 0


func configurar(
		jugador_ref: CharacterBody2D,
		zona_ref: Area2D,
		camara_ref: Camera2D,
		perfil_ref: PerfilFisicaPiku
) -> void:
	_jugador = jugador_ref
	_zona_patada = zona_ref
	_camara = camara_ref
	_perfil = perfil_ref
	_offset_base = _camara.offset if _camara != null else Vector2.ZERO


func _exit_tree() -> void:
	if Engine.time_scale != 1.0:
		Engine.time_scale = 1.0


func actualizar_camara(delta: float) -> void:
	if _camara == null:
		return
	if _sacudida > 0.0 or _empuje_camara.length() > 0.3:
		_sacudida = maxf(0.0, _sacudida - delta * 2.8)
		_empuje_camara = _empuje_camara.lerp(Vector2.ZERO, 14.0 * delta)
		var ruido := Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) * _sacudida * 10.0
		_camara.offset = _offset_base + _empuje_camara + ruido
	elif _camara.offset.distance_to(_offset_base) > 0.2:
		_camara.offset = _camara.offset.lerp(_offset_base, 12.0 * delta)


func sacudir_camara(intensidad: float, direccion: Vector2 = Vector2.ZERO) -> void:
	_sacudida = clampf(maxf(_sacudida, intensidad), 0.0, 1.4)
	if direccion.length() > 0.01:
		_empuje_camara = direccion.normalized() * clampf(intensidad * 9.0, 2.0, 12.0)


## Ejecuta la detección de patada y devuelve { "golpeo": bool, "retroceso": Vector2 }.
func golpear_zona(
		tipo: String,
		direccion_mirada: float,
		fuerza_x: float,
		fuerza_y: float
) -> Dictionary:
	if _zona_patada == null or _perfil == null:
		return { "golpeo": false, "retroceso": Vector2.ZERO }

	var es_voladora := tipo == "voladora"
	var escala := 1.7 if es_voladora else (
		_perfil.multiplicador_patada_aerea if tipo == "aereo" else 1.0
	)
	var golpeo_algo := false
	var pos_impacto := _zona_patada.global_position
	var objetivos_notificados: Array[Node] = []

	for cuerpo in _zona_patada.get_overlapping_bodies():
		if cuerpo == _jugador:
			continue
		if _procesar_objetivo(cuerpo, tipo, direccion_mirada, fuerza_x, fuerza_y, escala):
			golpeo_algo = true
			if cuerpo is Node2D:
				pos_impacto = (cuerpo as Node2D).global_position
			objetivos_notificados.append(cuerpo)

	for area in _zona_patada.get_overlapping_areas():
		if area.has_method("recibir_patada"):
			area.recibir_patada(tipo)
			golpeo_algo = true
			pos_impacto = area.global_position
			objetivos_notificados.append(area)

	if not golpeo_algo:
		return { "golpeo": false, "retroceso": Vector2.ZERO }

	var intensidad := _perfil.sacudida_patada_voladora if es_voladora else _perfil.sacudida_patada_normal
	var dur_hitstop := _perfil.hitstop_voladora if es_voladora else _perfil.hitstop_normal
	sacudir_camara(intensidad, Vector2(direccion_mirada, -0.35))
	_aplicar_hitstop(dur_hitstop)
	Efectos.destello(pos_impacto, Color(1.0, 0.96, 0.72), 26.0 if es_voladora else 18.0)

	for obj in objetivos_notificados:
		patada_impactada.emit(obj, pos_impacto, tipo, intensidad)

	var retroceso := Vector2(
		-direccion_mirada * _perfil.retroceso_voladora,
		_perfil.impulso_vertical_voladora
	) if es_voladora else Vector2(-direccion_mirada * _perfil.retroceso_normal, 0.0)

	return { "golpeo": true, "retroceso": retroceso }


func _procesar_objetivo(
		cuerpo: Node,
		tipo: String,
		direccion_mirada: float,
		fuerza_x: float,
		fuerza_y: float,
		escala: float
) -> bool:
	if cuerpo.has_method("recibir_patada"):
		cuerpo.recibir_patada(tipo)
		return true
	if cuerpo is RigidBody2D:
		var rigido := cuerpo as RigidBody2D
		var vel_y := minf(fuerza_y, _perfil.impulso_patada_y_arco)
		var impulso := Vector2(direccion_mirada * fuerza_x, vel_y) * escala
		rigido.apply_central_impulse(impulso)
		rigido.apply_torque_impulse(direccion_mirada * _perfil.torque_patada_rigido * escala)
		return true
	return false


func _aplicar_hitstop(duracion: float) -> void:
	if duracion <= 0.0 or not is_inside_tree():
		return
	_hitstop_token += 1
	var token_local := _hitstop_token
	Engine.time_scale = _perfil.hitstop_escala_tiempo
	await get_tree().create_timer(duracion, true, false, true).timeout
	if is_inside_tree() and token_local == _hitstop_token:
		Engine.time_scale = 1.0
