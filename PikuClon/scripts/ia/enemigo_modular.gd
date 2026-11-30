class_name EnemigoModular
extends CharacterBody2D
## Enemigo modular gobernado por PerfilEnemigo + MaquinaEstadosIA.
## Compatible con patadas, grito, hielo, escudo y misiones modulares.

signal vida_cambiada(actual: int, maxima: int)
signal derrotado(enemigo: EnemigoModular)

@export var perfil: PerfilEnemigo
@export var rango_patrulla: float = 180.0

var vida: int = 2
var direccion: float = -1.0
var origen_x: float = 0.0

var _fsm: MaquinaEstadosIA
var _visual: Node2D
var _aviso_alerta: Label
var _bloque_hielo: Node2D
var _invulnerable: float = 0.0
var _cd_contacto: float = 0.0


func _ready() -> void:
	add_to_group("enemigo")
	origen_x = global_position.x
	if perfil == null:
		perfil = PerfilEnemigo.new()
	vida = perfil.vida_maxima

	_asegurar_colision_y_visual()
	_construir_fsm()


func _physics_process(delta: float) -> void:
	if _invulnerable > 0.0:
		_invulnerable = maxf(0.0, _invulnerable - delta)
	if _cd_contacto > 0.0:
		_cd_contacto = maxf(0.0, _cd_contacto - delta)

	if _fsm != null and _fsm.nombre_actual not in ["congelado", "derrotado"]:
		if not is_on_floor():
			velocity.y += 1450.0 * delta
		else:
			velocity.y = 0.0

	if _visual != null and absf(velocity.x) > 4.0 and _fsm.nombre_actual != "derrotado":
		_visual.scale.x = direccion

	if _fsm != null and _fsm.nombre_actual in ["patrullar", "perseguir", "embestir"]:
		_comprobar_contacto_jugador()


func obtener_jugador() -> Node2D:
	return get_tree().get_first_node_in_group("jugador") as Node2D


func mostrar_alerta(activo: bool) -> void:
	if _aviso_alerta != null:
		_aviso_alerta.visible = activo


func fijar_escarcha(activo: bool) -> void:
	if _bloque_hielo != null:
		_bloque_hielo.visible = activo
	if _visual != null:
		_visual.modulate = Color(0.65, 0.9, 1.0, 1.0) if activo else Color.WHITE


func recibir_patada(tipo: String) -> void:
	if _fsm == null or _fsm.nombre_actual == "derrotado":
		return
	if not perfil.vulnerable_a_patada and _fsm.nombre_actual != "congelado":
		_fsm.cambiar_estado("aturdido", { "duracion": 0.45 })
		return
	if _invulnerable > 0.0:
		return

	_invulnerable = 0.25
	var dano := 2 if tipo == "voladora" else 1
	vida = maxi(0, vida - dano)
	vida_cambiada.emit(vida, perfil.vida_maxima)

	var jugador := obtener_jugador()
	var dir_golpe := signf(global_position.x - jugador.global_position.x) if jugador != null else -direccion
	if dir_golpe == 0.0:
		dir_golpe = 1.0
	velocity = Vector2(dir_golpe * 280.0, -220.0)

	if _visual is CanvasItem:
		Efectos.flash_impacto(_visual as CanvasItem, Color.WHITE, 0.16)
	Efectos.chispas(global_position, Color(1.0, 0.9, 0.5), 8, 55.0, 0.35)

	if vida <= 0:
		_fsm.cambiar_estado("derrotado")
	else:
		_fsm.cambiar_estado("aturdido", { "duracion": perfil.duracion_aturdido * 0.75 })


func recibir_grito(dir_grito: float) -> void:
	if _fsm == null or _fsm.nombre_actual in ["congelado", "derrotado"]:
		return
	velocity = Vector2(dir_grito * 320.0, -220.0)
	if _visual is CanvasItem:
		Efectos.flash_impacto(_visual as CanvasItem, Color(1.0, 0.85, 0.4), 0.22)
	_fsm.cambiar_estado("aturdido", { "duracion": perfil.duracion_aturdido })


func congelar(segundos: float) -> void:
	if not perfil.vulnerable_a_hielo or _fsm == null or _fsm.nombre_actual == "derrotado":
		return
	Efectos.destello(global_position, Color(0.8, 0.96, 1.0), 32.0)
	Efectos.chispas(global_position, Color(0.85, 0.97, 1.0), 8, 40.0, 0.4)
	_fsm.cambiar_estado("congelado", { "duracion": segundos })


func notificar_derrota() -> void:
	Efectos.trozos(global_position, perfil.color_cuerpo, 10, 110.0)
	Efectos.chispas(global_position, Color(1.0, 0.85, 0.35), 10, 80.0, 0.45)
	if not perfil.clave_mision_derrota.is_empty():
		var gestor := GestorMisiones.obtener(get_tree())
		if gestor != null:
			gestor.notificar_evento("derrotar", perfil.clave_mision_derrota, 1)
	derrotado.emit(self)


func _comprobar_contacto_jugador() -> void:
	if _cd_contacto > 0.0:
		return
	var jugador := obtener_jugador()
	if jugador == null:
		return
	var d := jugador.global_position - global_position
	if absf(d.x) > 42.0 or absf(d.y) > 52.0:
		return

	_cd_contacto = 0.45
	if jugador is CharacterBody2D and (jugador as CharacterBody2D).velocity.y > 0.0 and d.y < -22.0:
		(jugador as CharacterBody2D).velocity.y = -460.0
		vida = 0
		vida_cambiada.emit(0, perfil.vida_maxima)
		Efectos.anillo(global_position, Color(1.0, 0.72, 0.42), 68.0, 5.0, 0.35)
		Efectos.chispas(global_position, Color(1.0, 0.92, 0.72), 12, 95.0, 0.35)
		_fsm.cambiar_estado("derrotado")
		return

	var dir_empuje := signf(d.x)
	if dir_empuje == 0.0:
		dir_empuje = direccion

	if bool(jugador.get("escudo_activo")):
		velocity = Vector2(-dir_empuje * 300.0, -240.0)
		_fsm.cambiar_estado("aturdido", { "duracion": 0.7 })
		return

	if jugador is CharacterBody2D:
		(jugador as CharacterBody2D).velocity = Vector2(dir_empuje * perfil.fuerza_empuje_jugador, -240.0)
	if perfil.quita_vida and jugador.has_method("recibir_dano"):
		jugador.recibir_dano(global_position)


func _asegurar_colision_y_visual() -> void:
	if get_node_or_null("CollisionShape2D") == null:
		var col := CollisionShape2D.new()
		col.name = "CollisionShape2D"
		var rect := RectangleShape2D.new()
		rect.size = Vector2(52.0, 56.0)
		col.shape = rect
		add_child(col)

	_visual = get_node_or_null("Visual") as Node2D
	_bloque_hielo = get_node_or_null("BloqueHielo") as Node2D
	if _visual != null:
		return

	_visual = Node2D.new()
	_visual.name = "Visual"
	add_child(_visual)

	var cuerpo := Polygon2D.new()
	cuerpo.color = perfil.color_cuerpo
	cuerpo.polygon = PackedVector2Array([
		Vector2(-24, -26), Vector2(24, -26),
		Vector2(28, 0), Vector2(22, 26),
		Vector2(-22, 26), Vector2(-28, 0),
	])
	_visual.add_child(cuerpo)

	var contorno := Line2D.new()
	contorno.closed = true
	contorno.width = 3.0
	contorno.default_color = Color("1D1E26")
	contorno.joint_mode = Line2D.LINE_JOINT_ROUND
	contorno.points = cuerpo.polygon
	_visual.add_child(contorno)

	var ojo_izq := Polygon2D.new()
	ojo_izq.color = Color("1D1E26")
	ojo_izq.position = Vector2(4, -6)
	ojo_izq.polygon = PackedVector2Array([Vector2(-3, -3), Vector2(3, -3), Vector2(3, 3), Vector2(-3, 3)])
	_visual.add_child(ojo_izq)

	var ojo_der := ojo_izq.duplicate() as Polygon2D
	ojo_der.position = Vector2(15, -6)
	_visual.add_child(ojo_der)

	_aviso_alerta = Label.new()
	_aviso_alerta.name = "AvisoAlerta"
	_aviso_alerta.text = "!"
	_aviso_alerta.position = Vector2(-8, -62)
	_aviso_alerta.add_theme_font_size_override("font_size", 24)
	_aviso_alerta.add_theme_color_override("font_color", Color("ffd13f"))
	_aviso_alerta.add_theme_color_override("font_outline_color", Color("1D1E26"))
	_aviso_alerta.add_theme_constant_override("outline_size", 5)
	_aviso_alerta.visible = false
	add_child(_aviso_alerta)


func _construir_fsm() -> void:
	_fsm = MaquinaEstadosIA.new()
	_fsm.name = "MaquinaEstadosIA"
	add_child(_fsm)

	var estados: Array[EstadoIA] = [
		_EstadoPatrullar.new(),
		_EstadoAlerta.new(),
		_EstadoPerseguir.new(),
		_EstadoEmbestir.new(),
		_EstadoAturdido.new(),
		_EstadoCongelado.new(),
		_EstadoDerrotado.new(),
	]
	for est in estados:
		_fsm.add_child(est)
	_fsm.iniciar(self, "patrullar")


class _EstadoPatrullar extends EstadoIA:
	func _init() -> void:
		name = "Patrullar"

	func actualizar_fisica(_delta: float) -> void:
		var e := enemigo as EnemigoModular
		e.velocity.x = e.direccion * e.perfil.velocidad_patrulla
		e.move_and_slide()
		if e.is_on_wall():
			e.direccion *= -1.0
		elif e.global_position.x > e.origen_x + e.rango_patrulla:
			e.direccion = -1.0
		elif e.global_position.x < e.origen_x - e.rango_patrulla:
			e.direccion = 1.0

		var jugador := e.obtener_jugador()
		if jugador != null and e.global_position.distance_to(jugador.global_position) <= e.perfil.rango_deteccion:
			transicion_solicitada.emit("alerta", { "siguiente": "perseguir" })


class _EstadoAlerta extends EstadoIA:
	var _t: float = 0.0
	var _siguiente: String = "perseguir"

	func _init() -> void:
		name = "Alerta"

	func entrar(datos: Dictionary = {}) -> void:
		var e := enemigo as EnemigoModular
		_siguiente = str(datos.get("siguiente", "perseguir"))
		_t = e.perfil.tiempo_aviso_embestida
		e.velocity.x = 0.0
		e.mostrar_alerta(true)
		var jugador := e.obtener_jugador()
		if jugador != null:
			var dx := jugador.global_position.x - e.global_position.x
			if absf(dx) > 4.0:
				e.direccion = signf(dx)

	func salir() -> void:
		(enemigo as EnemigoModular).mostrar_alerta(false)

	func actualizar_fisica(delta: float) -> void:
		var e := enemigo as EnemigoModular
		e.velocity.x = 0.0
		e.move_and_slide()
		_t -= delta
		if _t <= 0.0:
			transicion_solicitada.emit(_siguiente, {})


class _EstadoPerseguir extends EstadoIA:
	func _init() -> void:
		name = "Perseguir"

	func actualizar_fisica(_delta: float) -> void:
		var e := enemigo as EnemigoModular
		var jugador := e.obtener_jugador()
		if jugador == null:
			transicion_solicitada.emit("patrullar", {})
			return
		var dist := jugador.global_position - e.global_position
		if dist.length() > e.perfil.rango_deteccion * 1.35:
			transicion_solicitada.emit("patrullar", {})
			return
		if absf(dist.x) > 8.0:
			e.direccion = signf(dist.x)
		if e.perfil.velocidad_embestida > 0.0 and dist.length() <= e.perfil.rango_embestida:
			transicion_solicitada.emit("alerta", { "siguiente": "embestir" })
			return
		e.velocity.x = e.direccion * e.perfil.velocidad_persecucion
		e.move_and_slide()


class _EstadoEmbestir extends EstadoIA:
	var _t: float = 0.0

	func _init() -> void:
		name = "Embestir"

	func entrar(_datos: Dictionary = {}) -> void:
		var e := enemigo as EnemigoModular
		_t = e.perfil.duracion_embestida

	func actualizar_fisica(delta: float) -> void:
		var e := enemigo as EnemigoModular
		e.velocity.x = e.direccion * e.perfil.velocidad_embestida
		e.move_and_slide()
		if e.is_on_wall():
			e.velocity.x = -e.direccion * 120.0
			transicion_solicitada.emit("aturdido", { "duracion": e.perfil.duracion_aturdido })
			return
		_t -= delta
		if _t <= 0.0:
			transicion_solicitada.emit("perseguir", {})


class _EstadoAturdido extends EstadoIA:
	var _t: float = 1.0

	func _init() -> void:
		name = "Aturdido"

	func entrar(datos: Dictionary = {}) -> void:
		var e := enemigo as EnemigoModular
		_t = float(datos.get("duracion", e.perfil.duracion_aturdido))

	func actualizar_fisica(delta: float) -> void:
		var e := enemigo as EnemigoModular
		e.velocity.x = move_toward(e.velocity.x, 0.0, 750.0 * delta)
		e.move_and_slide()
		_t -= delta
		if _t <= 0.0:
			transicion_solicitada.emit("patrullar", {})


class _EstadoCongelado extends EstadoIA:
	var _t: float = 4.0

	func _init() -> void:
		name = "Congelado"

	func entrar(datos: Dictionary = {}) -> void:
		var e := enemigo as EnemigoModular
		_t = float(datos.get("duracion", 4.0))
		e.velocity = Vector2.ZERO
		e.fijar_escarcha(true)

	func salir() -> void:
		var e := enemigo as EnemigoModular
		e.fijar_escarcha(false)
		Efectos.trozos(e.global_position, Color(0.8, 0.95, 1.0), 6, 60.0)

	func actualizar_fisica(delta: float) -> void:
		enemigo.velocity = Vector2.ZERO
		_t -= delta
		if _t <= 0.0:
			transicion_solicitada.emit("patrullar", {})


class _EstadoDerrotado extends EstadoIA:
	var _t: float = 0.35

	func _init() -> void:
		name = "Derrotado"

	func entrar(_datos: Dictionary = {}) -> void:
		var e := enemigo as EnemigoModular
		e.notificar_derrota()
		var col := e.get_node_or_null("CollisionShape2D") as CollisionShape2D
		if col != null:
			col.set_deferred("disabled", true)

	func actualizar_fisica(delta: float) -> void:
		var e := enemigo as EnemigoModular
		e.rotation += 14.0 * delta
		e.scale = e.scale.lerp(Vector2(0.08, 0.08), 10.0 * delta)
		_t -= delta
		if _t <= 0.0:
			e.queue_free()
