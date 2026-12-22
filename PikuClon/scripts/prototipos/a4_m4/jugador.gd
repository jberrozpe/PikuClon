extends "res://scripts/prototipos/a4_m3/jugador.gd"

var pie_previo_m4 := Vector2.ZERO
var posicion_previa_m4 := Vector2.ZERO
var direccion_patada_m4 := 1.0
var hielo_m4 := -1
var grito_m4 := -1
var escudo_m4 := -1
var origen_hielo_m4 := Vector2.ZERO
var mirada_hielo_m4 := 1.0
var origen_grito_m4 := Vector2.ZERO


func _physics_process(delta: float) -> void:
	posicion_previa_m4 = global_position
	pie_previo_m4 = pie_m4()
	super(delta)


func pie_m4() -> Vector2:
	var cap := colision_cuerpo.shape as CapsuleShape2D
	return colision_cuerpo.global_position + Vector2.DOWN * cap.height * 0.5


func cuerpo_m4() -> Rect2:
	var cap := colision_cuerpo.shape as CapsuleShape2D
	var mitad := Vector2(cap.radius, cap.height * 0.5)
	return Rect2(colision_cuerpo.global_position - mitad, mitad * 2.0)


func control_m4() -> bool:
	return is_physics_processing() and not _muriendo and not _en_rizo and not GameState.dialogo_abierto


func _ejecutar_patada() -> void:
	direccion_patada_m4 = direccion_mirada
	super()


func alcance_patada_m4(objetivo: Rect2) -> bool:
	if _patada_activa_tiempo <= 0.0 or direccion_mirada != direccion_patada_m4:
		return false
	var voladora := _patada_activa_tipo == "voladora"
	var escala := Vector2(1.7, 1.4) if voladora else Vector2.ONE
	var medio := Vector2(28.0, 32.0) * escala
	var centro := global_position + Vector2(direccion_patada_m4 * 34.0, 16.0)
	var zona := Rect2(centro - medio, medio * 2.0)
	# Incluir el desplazamiento del paso físico para no atravesar un blanco.
	var desplazamiento := global_position - posicion_previa_m4
	zona = zona.merge(Rect2(zona.position - desplazamiento, zona.size))
	return (objetivo.get_center().x - global_position.x) * direccion_patada_m4 >= 0.0 and zona.intersects(objetivo)


func confirmar_patada_m4(objetivo: Node, punto: Vector2) -> void:
	var tipo := _patada_activa_tipo
	var voladora := tipo == "voladora"
	var intensidad := perfil_fisica.sacudida_patada_voladora if voladora else perfil_fisica.sacudida_patada_normal
	_sistema_patada.sacudir_camara(intensidad, Vector2(direccion_patada_m4, -0.35))
	_sistema_patada.patada_impactada.emit(objetivo, punto, tipo, intensidad)
	# El mismo golpe no vuelve a alcanzar otro blanco en el siguiente paso.
	_patada_activa_tiempo = 0.0
	_patada_activa_tipo = ""
	if voladora:
		_estela_restante = 0.0
		velocity = Vector2(-direccion_patada_m4 * perfil_fisica.retroceso_voladora,
				perfil_fisica.impulso_vertical_voladora)

func cancelar_patada_m4() -> void:
	_patada_activa_tiempo = 0.0
	_patada_activa_tipo = ""
	_estela_restante = 0.0
	temporizador_anim_patada = 0.0
	zona_patada.scale = Vector2(direccion_mirada, 1.0)
	efecto_patada.visible = false


func choque_m4(origen: Vector2, impulso: Vector2, bloqueo: float) -> void:
	# La fauna de este valle conserva el retroceso sin consumo de vidas.
	cancelar_patada_m4()
	_salto_en_ascenso = false
	lanzar_en_arco(impulso, bloqueo)
	_invulnerable = bloqueo + 0.18
	_sistema_patada.sacudir_camara(0.55, (global_position - origen).normalized())


func _ejecutar_hielo() -> void:
	super()
	hielo_m4 = Engine.get_physics_frames()
	origen_hielo_m4 = global_position
	mirada_hielo_m4 = direccion_mirada


func _ejecutar_grito() -> void:
	super()
	grito_m4 = Engine.get_physics_frames()
	origen_grito_m4 = global_position


func _activar_talisman() -> void:
	super()
	escudo_m4 = Engine.get_physics_frames()


func hielo_alcanza_m4(punto: Vector2) -> bool:
	var diferencia := punto - origen_hielo_m4
	return hielo_m4 == Engine.get_physics_frames() and diferencia.length() <= radio_hielo \
			and (diferencia.length() < 96.0 or signf(diferencia.x) == mirada_hielo_m4)


func grito_alcanza_m4(punto: Vector2) -> bool:
	return grito_m4 == Engine.get_physics_frames() and origen_grito_m4.distance_to(punto) <= radio_grito
