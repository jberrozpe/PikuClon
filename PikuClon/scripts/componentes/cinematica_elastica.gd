class_name CinematicaElastica
extends Node
## Componente de animación procedural elástica estilo Pikuniku:
## resorte amortiguado para squash & stretch, parpadeo/mirada de ojos y
## piernas con cinemática inversa (IK) de 2 segmentos adaptadas al terreno.

var _jugador: CharacterBody2D
var _cuerpo: Node2D
var _torso: Node2D
var _ojos: Node2D
var _pierna_izq: Line2D
var _pierna_der: Line2D
var _perfil: PerfilFisicaPiku

var _rayo_izq: RayCast2D
var _rayo_der: RayCast2D

var _torso_base_y: float = 0.0
var _ojos_base_pos: Vector2 = Vector2(4.0, -12.0)

var _escala_actual: Vector2 = Vector2.ONE
var _vel_escala: Vector2 = Vector2.ZERO
var _tiempo_caminar: float = 0.0
var _tiempo_parpadeo: float = 2.4
var _duracion_parpadeo: float = 0.0


func configurar(
		jugador_ref: CharacterBody2D,
		cuerpo_ref: Node2D,
		torso_ref: Node2D,
		ojos_ref: Node2D,
		pierna_izq_ref: Line2D,
		pierna_der_ref: Line2D,
		perfil_ref: PerfilFisicaPiku
) -> void:
	_jugador = jugador_ref
	_cuerpo = cuerpo_ref
	_torso = torso_ref
	_ojos = ojos_ref
	_pierna_izq = pierna_izq_ref
	_pierna_der = pierna_der_ref
	_perfil = perfil_ref
	for pierna in [_pierna_izq, _pierna_der]:
		if pierna != null:
			pierna.antialiased = true

	if _torso != null:
		_torso_base_y = _torso.position.y
		_escala_actual = _torso.scale
	if _ojos != null:
		_ojos_base_pos = _ojos.position
		_ilustrar_ojos()

	_crear_rayos_pie()


func _ilustrar_ojos() -> void:
	# Pupilas y reflejos comparten la mirada y el parpadeo del nodo Ojos.
	var ovalo := PackedVector2Array()
	for i in range(24):
		ovalo.append(Vector2.from_angle(TAU * i / 24.0) * Vector2(3.2, 4.4))
	for nombre in ["OjoIzq", "OjoDer"]:
		var ojo := _ojos.get_node_or_null(nombre) as Polygon2D
		if ojo == null or ojo.has_node("Reflejo"):
			continue
		ojo.antialiased = true
		ojo.polygon = ovalo
		ojo.color = Color("2B2D42")
		var reflejo := Polygon2D.new()
		reflejo.antialiased = true
		reflejo.name = "Reflejo"
		reflejo.polygon = ovalo
		reflejo.scale = Vector2(0.32, 0.24)
		reflejo.position = Vector2(-0.9, -1.65)
		ojo.add_child(reflejo)


func _crear_rayos_pie() -> void:
	if _jugador == null:
		return
	if _rayo_izq == null:
		var pos_izq := _pierna_izq.position if _pierna_izq != null else Vector2(-10.0, 12.0)
		_rayo_izq = _asegurar_rayo("RayoPieIzq", pos_izq)
	if _rayo_der == null:
		var pos_der := _pierna_der.position if _pierna_der != null else Vector2(10.0, 12.0)
		_rayo_der = _asegurar_rayo("RayoPieDer", pos_der)


func _asegurar_rayo(nombre: String, origen: Vector2) -> RayCast2D:
	var existente := _jugador.get_node_or_null(nombre) as RayCast2D
	if existente != null:
		return existente
	var rayo := RayCast2D.new()
	rayo.name = nombre
	rayo.position = origen
	rayo.target_position = Vector2(0.0, 38.0)
	rayo.collision_mask = (1 << 0) | (1 << 3)
	rayo.enabled = true
	_jugador.add_child(rayo)
	return rayo


## Aplica un squash/stretch instantáneo que luego oscila elásticamente de vuelta a (1, 1).
func impulsar_deformacion(escala_objetivo: Vector2, velocidad_extra: Vector2 = Vector2.ZERO) -> void:
	_escala_actual = escala_objetivo
	_vel_escala += velocidad_extra
	if _torso != null:
		_torso.scale = _escala_actual


## Aplica squash de aterrizaje proporcional a la velocidad de caída.
func impulsar_aterrizaje(velocidad_caida: float) -> void:
	if _perfil == null:
		return
	var factor := clampf(velocidad_caida / 620.0, 0.22, 1.0)
	var squash_min := Vector2(1.08, 0.92)
	var squash_max := _perfil.squash_aterrizaje
	var escala_obj := squash_min.lerp(squash_max, factor)
	var vel_extra := Vector2(-1.8, 1.8) * factor
	impulsar_deformacion(escala_obj, vel_extra)


## Aplica squash al entrar en bolita o stretch al ponerse de pie.
func impulsar_cambio_bolita(entrando: bool) -> void:
	if _perfil == null:
		return
	if entrando:
		impulsar_deformacion(_perfil.squash_entrar_bolita, Vector2(-1.2, 1.2))
	else:
		impulsar_deformacion(_perfil.stretch_salir_bolita, Vector2(1.0, -1.0))


func actualizar(
		delta: float,
		entrada_x: float,
		direccion_mirada: float,
		en_bolita: bool,
		tiempo_aterrizaje: float,
		tiempo_anim_patada: float,
		giro_pendiente: float,
		velocidad_maxima: float
) -> float:
	if _jugador == null or _cuerpo == null or _torso == null or _perfil == null:
		return giro_pendiente

	_actualizar_resorte_torso(delta)
	_actualizar_ojos(delta, direccion_mirada)

	# Modo bolita: esconder piernas, agachar cuerpo y rodar con la velocidad horizontal.
	if en_bolita:
		if _pierna_izq != null:
			_pierna_izq.visible = false
		if _pierna_der != null:
			_pierna_der.visible = false
		_cuerpo.position.y = lerpf(_cuerpo.position.y, 12.0, 14.0 * delta)
		_cuerpo.rotation += _jugador.velocity.x * 0.022 * delta
		return giro_pendiente

	if _pierna_izq != null:
		_pierna_izq.visible = true
	if _pierna_der != null:
		_pierna_der.visible = true
	_cuerpo.position.y = lerpf(_cuerpo.position.y, 0.0, 14.0 * delta)

	# Inclinación al correr + voltereta durante el doble salto.
	var inclinacion_objetivo := clampf(_jugador.velocity.x / maxf(velocidad_maxima, 1.0), -1.0, 1.0) * 0.16
	_cuerpo.rotation = lerp_angle(_cuerpo.rotation, inclinacion_objetivo, 12.0 * delta)

	if giro_pendiente > 0.0:
		giro_pendiente -= 12.0 * delta
		var avance := 1.0 - maxf(giro_pendiente, 0.0) / TAU
		_cuerpo.rotation = direccion_mirada * TAU * avance
		if giro_pendiente <= 0.0:
			giro_pendiente = 0.0
			_cuerpo.rotation = 0.0

	_actualizar_piernas(
		delta,
		entrada_x,
		direccion_mirada,
		tiempo_aterrizaje,
		tiempo_anim_patada
	)
	return giro_pendiente


func _actualizar_resorte_torso(delta: float) -> void:
	var dt := minf(delta, 0.05)
	var fuerza := (Vector2.ONE - _escala_actual) * _perfil.rigidez_escala \
			- _vel_escala * _perfil.amortiguacion_escala
	_vel_escala += fuerza * dt
	_escala_actual += _vel_escala * dt
	_escala_actual.x = clampf(_escala_actual.x, 0.55, 1.55)
	_escala_actual.y = clampf(_escala_actual.y, 0.55, 1.55)
	_torso.scale = _escala_actual


func _actualizar_ojos(delta: float, direccion_mirada: float) -> void:
	if _ojos == null:
		return
	var objetivo_x := direccion_mirada * _perfil.amplitud_ojos_x
	var objetivo_y := _ojos_base_pos.y + clampf(_jugador.velocity.y / 600.0, -1.0, 1.0) * _perfil.amplitud_ojos_y
	_ojos.position.x = lerpf(_ojos.position.x, objetivo_x, 15.0 * delta)
	_ojos.position.y = lerpf(_ojos.position.y, objetivo_y, 12.0 * delta)

	if _duracion_parpadeo > 0.0:
		_duracion_parpadeo -= delta
		_ojos.scale.y = lerpf(_ojos.scale.y, 0.15, 28.0 * delta)
	else:
		_ojos.scale.y = lerpf(_ojos.scale.y, 1.0, 22.0 * delta)
		_tiempo_parpadeo -= delta
		if _tiempo_parpadeo <= 0.0:
			_duracion_parpadeo = 0.09
			_tiempo_parpadeo = randf_range(2.2, 4.6)


func _actualizar_piernas(
		delta: float,
		entrada_x: float,
		direccion_mirada: float,
		tiempo_aterrizaje: float,
		tiempo_anim_patada: float
) -> void:
	if _pierna_izq == null or _pierna_der == null:
		return

	var seg := _perfil.longitud_segmento_pierna
	var suelo_y := _perfil.altura_suelo_pie

	if tiempo_anim_patada > 0.0:
		var pie_patada := Vector2(direccion_mirada * 42.0, -6.0)
		if direccion_mirada > 0.0:
			_fijar_pierna_ik(_pierna_der, pie_patada, direccion_mirada, seg)
			_fijar_pierna_ik(_pierna_izq, Vector2(-4.0, suelo_y), direccion_mirada, seg)
		else:
			_fijar_pierna_ik(_pierna_izq, pie_patada, direccion_mirada, seg)
			_fijar_pierna_ik(_pierna_der, Vector2(4.0, suelo_y), direccion_mirada, seg)
		return

	if not _jugador.is_on_floor():
		var arrastre_x := clampf(-_jugador.velocity.x * 0.028, -9.0, 9.0)
		var encoge_y := clampf(-_jugador.velocity.y * 0.012, -4.0, 4.0)
		_fijar_pierna_ik(_pierna_izq, Vector2(arrastre_x - 6.0, suelo_y - 2.0 + encoge_y), direccion_mirada, seg)
		_fijar_pierna_ik(_pierna_der, Vector2(arrastre_x + 6.0, suelo_y - 2.0 + encoge_y), direccion_mirada, seg)
		_torso.position.y = lerpf(_torso.position.y, _torso_base_y, 12.0 * delta)
		return

	if tiempo_aterrizaje > 0.0:
		_fijar_pierna_ik(_pierna_izq, Vector2(-3.0, suelo_y - 6.0), -1.0, seg)
		_fijar_pierna_ik(_pierna_der, Vector2(3.0, suelo_y - 6.0), 1.0, seg)
		_torso.position.y = _torso_base_y + 4.0
		return

	if absf(_jugador.velocity.x) > 18.0 and entrada_x != 0.0:
		var vel_factor := clampf(absf(_jugador.velocity.x) / 290.0, 0.65, 1.35)
		_tiempo_caminar += delta * 15.0 * vel_factor
		var pie_izq := _calcular_pie_paso(_tiempo_caminar, direccion_mirada, suelo_y)
		var pie_der := _calcular_pie_paso(_tiempo_caminar + PI, direccion_mirada, suelo_y)
		_fijar_pierna_ik(_pierna_izq, pie_izq, direccion_mirada, seg)
		_fijar_pierna_ik(_pierna_der, pie_der, direccion_mirada, seg)
		_torso.position.y = _torso_base_y - absf(sin(_tiempo_caminar)) * 4.5
		return

	# Reposo: adapta cada pie a la altura real del suelo debajo de su cadera.
	_tiempo_caminar = 0.0
	var pie_izq_y := _altura_pie_en_suelo(_rayo_izq, suelo_y)
	var pie_der_y := _altura_pie_en_suelo(_rayo_der, suelo_y)
	_fijar_pierna_ik(_pierna_izq, Vector2(0.0, pie_izq_y), -1.0, seg)
	_fijar_pierna_ik(_pierna_der, Vector2(0.0, pie_der_y), 1.0, seg)
	_torso.position.y = lerpf(_torso.position.y, _torso_base_y, 14.0 * delta)


func _calcular_pie_paso(fase: float, dir: float, suelo_y: float) -> Vector2:
	var paso_x := sin(fase) * 14.0 * dir + dir * 2.5
	var levante := maxf(0.0, cos(fase)) * 11.0
	return Vector2(paso_x, suelo_y - levante)


func _altura_pie_en_suelo(rayo: RayCast2D, defecto_y: float) -> float:
	if rayo == null or not rayo.is_colliding():
		return defecto_y
	var local_hit := _jugador.to_local(rayo.get_collision_point())
	return clampf(local_hit.y - rayo.position.y, 16.0, 32.0)


func _fijar_pierna_ik(pierna: Line2D, pie_objetivo: Vector2, dir_rodilla: float, largo_seg: float) -> void:
	var rodilla := _resolver_ik_pierna(Vector2.ZERO, pie_objetivo, dir_rodilla, largo_seg)
	pierna.set_point_position(0, Vector2.ZERO)
	pierna.set_point_position(1, rodilla)
	pierna.set_point_position(2, pie_objetivo)


func _resolver_ik_pierna(cadera: Vector2, pie: Vector2, dir_rodilla: float, largo_seg: float) -> Vector2:
	var delta_pie := pie - cadera
	var max_alcance := largo_seg * 2.0 - 0.05
	var dist := clampf(delta_pie.length(), 1.0, max_alcance)
	var dir := delta_pie.normalized() if delta_pie.length() > 0.001 else Vector2.DOWN
	var mitad := dist * 0.5
	var h := sqrt(maxf(0.0, largo_seg * largo_seg - mitad * mitad))
	var signo := 1.0 if dir_rodilla >= 0.0 else -1.0
	var perp := Vector2(dir.y, -dir.x) * signo
	return cadera + dir * mitad + perp * h
