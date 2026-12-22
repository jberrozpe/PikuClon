extends "res://scripts/prototipos/a4_m3/region.gd"

const JUGADOR_M4 = preload("res://scripts/prototipos/a4_m4/jugador.gd")
@onready var piku_m4: JUGADOR_M4 = $Jugador

var caja_en_movimiento := false
var ultimo_pisoton := -1


func _ready() -> void:
	super()
	get_window().title = "Piku Chispazo · A4-M4 · Valle del Colmenar"


func _pisoton_m4(blanco: Rect2, cima_previa: float) -> bool:
	var pie := piku_m4.pie_m4()
	var previo := piku_m4.pie_previo_m4
	return pie.y > previo.y and pie.y - previo.y < 65.0 \
			and previo.y <= cima_previa + 2.0 and pie.y >= blanco.position.y \
			and pie.x > blanco.position.x - 12.0 and pie.x < blanco.end.x + 12.0


func _contacto_m4(blanco: Rect2, cima_previa: float) -> String:
	if not piku_m4.control_m4():
		return ""
	if _pisoton_m4(blanco, cima_previa) and ultimo_pisoton != Engine.get_physics_frames():
		ultimo_pisoton = Engine.get_physics_frames()
		piku_m4.cancelar_patada_m4()
		piku_m4.lanzar_en_arco(Vector2(jugador.velocity.x, -445.0), 0.08)
		rebote44 = 0.22
		return "pisotón"
	if piku_m4.alcance_patada_m4(blanco):
		piku_m4.confirmar_patada_m4(self, blanco.get_center())
		return "patada"
	return ""


func _contacto_lateral_m4(centro: Vector2, impulso: Vector2, bloqueo: float) -> void:
	if rebote44 > 0.0 or not piku_m4.control_m4():
		return
	var contacto: String
	if piku_m4.escudo_activo:
		$Pradera.piku.repeler(1.0 if centro.x >= jugador.position.x else -1.0)
		contacto = "¡Bloqueado con el escudo!"
	else:
		piku_m4.choque_m4(centro, impulso, bloqueo)
		contacto = "¡Choque! Recupera el control"
	rebote44 = 0.85
	_aviso_m41(contacto, 0.85)


func _escarabajos(dt: float) -> String:
	rebote44 = maxf(0.0, rebote44 - dt)
	var pista := ""
	for i in bichos.size():
		var b := bichos[i]
		if not b.vivo:
			continue
		var cima_previa: float = b.y - 38.0
		var ruta: Vector3 = PATRULLAS[i]
		b.frio = maxf(0.0, b.frio - dt)
		if b.frio <= 0.0:
			b.x = clampf(b.x + b.sentido * ruta.z * dt, ruta.x, ruta.y)
			if b.x <= ruta.x or b.x >= ruta.y:
				b.sentido = -b.sentido
			b.fase += dt * ruta.z * 0.155
		b.y = $Pradera.cota42("baja", b.x)
		var blanco := Rect2(Vector2(b.x - 30.0, b.y - 38.0), Vector2(60.0, 38.0))
		if piku_m4.hielo_alcanza_m4(blanco.get_center()):
			b.frio = 6.0
		if jugador.position.distance_to(blanco.get_center()) > 245.0:
			b.contacto = false
			continue
		var golpe := _contacto_m4(blanco, cima_previa)
		if not golpe.is_empty():
			b.vivo = false
			$Pradera.derrotar(i)
			_aviso_m41("¡Pisotón!" if golpe == "pisotón" else "¡Patada!", 0.85)
			continue
		var cerca := piku_m4.cuerpo_m4().intersects(blanco)
		if b.frio > 0.0:
			pista = "Congelado   ·   %d s" % ceili(b.frio)
		else:
			pista = "Salta encima   ·   Espacio para patear   ·   F para congelar"
			if cerca and not b.get("contacto", false):
				var lado := -1.0 if b.x >= jugador.position.x else 1.0
				_contacto_lateral_m4(blanco.get_center(), Vector2(lado * 337.0, -318.0), 0.24)
		b.contacto = cerca and b.frio <= 0.0
	ultimo_pie = piku_m4.pie_m4()
	return pista


func _golpe_caja42(_p: Vector2) -> bool:
	if freno42 or caja_en_movimiento:
		return false
	var blanco := Rect2(caja_fisica.position - Vector2(40, 25), Vector2(80, 50))
	return jugador.position.x < blanco.position.x and piku_m4.direccion_patada_m4 > 0.0 \
			and piku_m4.alcance_patada_m4(blanco)


func _desplazar_caja42():
	caja_en_movimiento = true
	piku_m4.confirmar_patada_m4(caja_fisica, Vector2(caja_fisica.position.x - 40.0, caja_fisica.position.y))
	var empuje := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	empuje.tween_property(caja_fisica, "position:x", 5985.0, 0.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	empuje.tween_callback(func():
		freno42 = true
		caja_en_movimiento = false
		_aviso_m41("¡Noria detenida! Acércate al engranaje.", 1.8)
	)


func _physics_process(dt):
	_aviso_poder_m4()
	# El acceso oeste conserva la misión y el ascensor originales. El resto
	# del valle resuelve las interacciones E en un único punto.
	if sala44 < 0 and cable44 <= 0.0 and vuelo43 <= 0.0 and viaje42 <= 0.0 \
			and (jugador.position.x < 2210.0 or traslado > 0.0):
		super(dt)
		return
	if cable44 > 0.0 or vuelo43 > 0.0 or viaje42 > 0.0:
		_avanzar_transporte_m4(dt)
		return
	_avanzar_llamada_m4(dt)
	reloj_m41 = maxf(0.0, reloj_m41 - dt)
	var p := jugador.position
	var aceptar := Input.is_action_just_pressed("interactuar") and jugador.is_on_floor() and piku_m4.control_m4()
	if sala44 >= 0:
		_sala_m4(p, aceptar)
		return

	var pista := _escarabajos(dt)
	_guardiana(dt, piku_m4.pie_previo_m4)
	if vuelo_abeja == Vuelo.AVISO and frio_abeja <= 0.0:
		pista = "¡Picado!   ·   Salta o usa el escudo"
	elif p.x > 10920.0 and p.x < 11350.0 and vuelo_abeja != Vuelo.DERROTADA:
		pista = "Abeja guardiana   ·   W + Espacio para patear en el aire"
	if p.x > 5680.0 and p.x < 6240.0 and p.y < 475.0 and not freno42:
		pista = "La caja se desplaza hacia el freno" if caja_en_movimiento else "Espacio   ·   Patea la caja desde la izquierda"
		if _golpe_caja42(p):
			_desplazar_caja42()
	_descubrir_m4(p)
	_recoger_m4(p)

	var eleccion := _interaccion_m4(p)
	if not eleccion.is_empty():
		# La placa y la decisión usan exactamente la misma selección.
		estado.text = eleccion.texto if jugador.is_on_floor() or eleccion.tipo == "esperar" else "Aterriza para interactuar"
		if aceptar and piku_m4._tiempo_bloqueo_lanzamiento <= 0.0:
			_ejecutar_interaccion_m4(eleccion, p)
	elif reloj_m41 > 0.0:
		estado.text = mensaje_m41
	elif not pista.is_empty():
		estado.text = pista
	else:
		estado.text = _orientacion_m4(p)
	estado.reset_size()


func _aviso_poder_m4() -> void:
	if not piku_m4.control_m4():
		return
	var frame := Engine.get_physics_frames()
	if piku_m4.escudo_m4 == frame:
		_aviso_m41("Escudo activo   ·   %d s" % ceili(piku_m4.duracion_escudo), 1.3)
	elif piku_m4.hielo_m4 == frame:
		_aviso_m41("¡Hielo!", 0.8)
	elif piku_m4.grito_m4 == frame:
		_aviso_m41("¡Grito!", 0.8)
	elif Input.is_action_just_pressed("hielo") and piku_m4._cd_hielo > 0.0:
		_aviso_m41("Hielo recargando…", 0.7)
	elif Input.is_action_just_pressed("grito") and piku_m4._cd_grito > 0.0:
		_aviso_m41("Grito recargando…", 0.7)
	elif Input.is_action_just_pressed("talisman") and piku_m4._cd_talisman > 0.0:
		_aviso_m41("Escudo activo" if piku_m4.escudo_activo else "Escudo recargando…", 0.8)


func _avanzar_llamada_m4(dt: float) -> void:
	if llamada_r2 > 0.0:
		llamada_r2 = maxf(0.0, llamada_r2 - dt)
		cota_cabina_r2 = lerpf(1416.0 - estacion_r2, estacion_r2, smoothstep(0.0, 1.0, 1.0 - llamada_r2 / 2.5))


func _avanzar_transporte_m4(dt: float) -> void:
	_avanzar_llamada_m4(dt)
	if cable44 > 0.0:
		cable44 = maxf(0.0, cable44 - dt)
		var t := smoothstep(0.0, 1.0, 1.0 - cable44 / 7.6)
		var cima44 := Vector2(3990, -889)
		jugador.position = origen44.lerp(cima44, t / 0.8) if t < 0.8 else cima44.lerp(Vector2(2280, 186), (t - 0.8) / 0.2)
		if cable44 == 0.0:
			jugador.set_physics_process(true)
			_aviso_m41("←   Regresa al obrador de Miel", 2.0)
	elif viaje42 > 0.0:
		viaje42 = maxf(0.0, viaje42 - dt)
		var t := smoothstep(0.0, 1.0, 1.0 - viaje42 / 2.5)
		jugador.position = origen42.lerp(destino42, t)
		cota_cabina_r2 = lerpf(1416.0 - estacion_r2, estacion_r2, t)
		if viaje42 == 0.0:
			jugador.set_physics_process(true)
			_aviso_m41("Montacargas   ·   Llegada al lago" if estacion_r2 == 306.0 else "Montacargas   ·   Llegada al taller", 1.25)
			estado.text = mensaje_m41
	elif vuelo43 > 0.0:
		vuelo43 = maxf(0.0, vuelo43 - dt)
		var t := 1.0 - vuelo43 / duracion43
		jugador.position = inicio43.lerp(fin43, t) + Vector2.UP * 4.0 * arco43 * t * (1.0 - t)
		estado.text = "¡Impulso de vapor!" if surtidor43 >= 0 else ("Rumbo al observatorio" if fin43.x > inicio43.x else "Regreso al lago")
		if vuelo43 == 0.0:
			jugador.set_physics_process(true)
			surtidor43 = -1
	estado.reset_size()


func _sala_m4(p: Vector2, aceptar: bool) -> void:
	var cx: int = SALAS44[sala44]
	var salir := p.distance_to(Vector2(cx - 510, 562)) < 126.0
	if salir and aceptar:
		_paso44(sala44)
		return
	if not rescates44[sala44] and p.distance_to(Vector2(cx + 367, 90) if sala44 == 0 else Vector2(cx - 284, 110)) < 82.0:
		rescates44[sala44] = true
		$Pradera.piku.celebrar()
		_aviso_m41("¡Abeja rescatada!   ·   %d de 4" % total44(), 2.0)
	estado.text = "E   ·   Volver al valle" if salir else ("←   Vuelve al arco de salida" if rescates44[sala44] else "W   ·   Sube por las repisas hasta la abeja")
	if not salir and reloj_m41 > 0.0:
		estado.text = mensaje_m41
	estado.reset_size()


func _descubrir_m4(p: Vector2) -> void:
	for i in 2:
		if accesos44[i] or p.distance_to(ENTRADAS44[i] + Vector2.UP * 38.0) > 65.0:
			continue
		var punto: Vector2 = ENTRADAS44[i] + Vector2.UP * 38.0
		if (piku_m4.hielo_alcanza_m4(punto) if i == 0 else piku_m4.grito_alcanza_m4(punto)):
			accesos44[i] = true
			_aviso_m41("¡Paso abierto!   ·   E para entrar", 1.5)


func _recoger_m4(p: Vector2) -> void:
	var v = $Pradera
	for i in 3:
		if hallazgos42[i] or (i == 0 and not freno42):
			continue
		var meta: Vector2 = [v.NORIA42, v.TALLER42, v.NIDO42][i]
		if p.distance_to(meta) >= 72.0:
			continue
		hallazgos42[i] = true
		v.piku.celebrar()
		if i == 2:
			_aviso_m41("¡Has encontrado la abeja de las cumbres!", 2.7)
		else:
			var siguiente := objetivo_valle()
			if piezas43() == 3:
				siguiente = "Cable al molino disponible" + ("   ·   Habla con Miel" if not hablado_m41 else "")
			_aviso_m41("¡Engranaje %s!   ·   %d/3   ·   %s" % ["de la noria" if i == 0 else "del taller", piezas43(), siguiente], 3.0)
	if abierto43 and not estrella43 and v.apertura43 >= 0.8 and p.distance_to(Vector2(11710, -909)) < 88.0:
		estrella43 = true
		v.piku.celebrar()
		gestor.notificar_evento("recoger", "estrella")
		_aviso_m41("¡Has recuperado la estrella del observatorio!", 3.0)


func _interaccion_m4(p: Vector2) -> Dictionary:
	# Los accesos descubiertos tienen prioridad dentro de su arco.
	for i in 2:
		if accesos44[i] and p.distance_to(ENTRADAS44[i] + Vector2.UP * 38.0) <= 65.0:
			return {"tipo": "secreto", "indice": i, "texto": "E   ·   Visitar la campana" if i == 0 else "E   ·   Entrar en la gruta del eco"}
	var parada := 306.0 if p.y < 650.0 else 1110.0
	if absf(p.x - $Pradera.eje_lago42) < 101.0 and absf(p.y + 38.0 - parada) < 72.0:
		if llamada_r2 > 0.0:
			return {"tipo": "esperar", "texto": "Montacargas en camino…   ·   Espera"}
		if absf(cota_cabina_r2 - parada) > 1.0:
			return {"tipo": "llamar", "parada": parada, "texto": "E   ·   Llamar al montacargas"}
		return {"tipo": "montacargas", "parada": parada, "texto": "E   ·   Montacargas al taller" if parada == 306.0 else "E   ·   Montacargas al lago"}
	if p.distance_to(Vector2(11450, -867)) < 100.0:
		if piezas43() == 3:
			return {"tipo": "cable", "texto": "E   ·   Cable de vuelta al molino"}
		return {"tipo": "esperar", "texto": "Cable al molino   ·   Requiere tres engranajes"}
	if absf(p.x - 7240.0) < 142.0 and absf(p.y - 268.0) < 100.0:
		return {"tipo": "cañon_ida", "texto": "E   ·   Disparar el cañón al cráter"}
	if absf(p.x - 10810.0) < 102.0 and absf(p.y + 584.0) < 120.0:
		return {"tipo": "cañon_vuelta", "texto": "E   ·   Cañón de regreso al lago"}
	if not abierto43 and hablado_m41 and piezas43() >= 2 and absf(p.x - 11710.0) < 139.0 and absf(p.y + 867.0) < 100.0:
		return {"tipo": "observatorio", "texto": "E   ·   Encajar dos engranajes y abrir el observatorio"}
	for i in 4:
		var fuente: Vector2 = $Pradera.FUENTES43[i]
		if absf(p.x - fuente.x) < 97.0 and absf(p.y + 38.0 - fuente.y) < 90.0:
			return {"tipo": "geiser", "indice": i, "texto": "E   ·   Impulso de vapor hasta el siguiente nivel"}
	return {}


func _ejecutar_interaccion_m4(eleccion: Dictionary, p: Vector2) -> void:
	match eleccion.tipo:
		"secreto":
			_paso44(eleccion.indice)
		"llamar":
			estacion_r2 = eleccion.parada
			llamada_r2 = 2.5
			estado.text = "Montacargas en camino…   ·   Espera"
		"montacargas":
			estacion_r2 = 1416.0 - eleccion.parada
			origen42 = p
			destino42 = Vector2($Pradera.eje_lago42, 1068 if estacion_r2 == 1110.0 else 264)
			jugador.velocity = Vector2.ZERO
			jugador.set_physics_process(false)
			viaje42 = 2.5
			estado.text = "Montacargas   ·   Viajando al taller" if estacion_r2 == 1110.0 else "Montacargas   ·   Viajando al lago"
		"cable":
			cable44 = 7.6
			origen44 = p
			jugador.velocity = Vector2.ZERO
			jugador.set_physics_process(false)
			estado.text = "Cable del Colmenar   ·   Regreso al molino"
		"cañon_ida":
			_impulso43(Vector2(10970, -670), 2.85, 833.0)
		"cañon_vuelta":
			_impulso43(Vector2(7240, 260), 2.85, 833.0)
		"observatorio":
			abierto43 = true
		"geiser":
			var i: int = eleccion.indice
			var destino: Vector2 = $Pradera.FUENTES43[i + 1] if i < 3 else Vector2(11440, -829)
			_impulso43(destino + Vector2.UP * 46.0, 1.42, 335.0, i)


func _orientacion_m4(p: Vector2) -> String:
	if p.x > 11335.0:
		if estrella43:
			return "←   Cañón al lago   ·   Vuelve con Miel" if piezas43() < 3 else "←   Cable al molino o cañón al lago"
		if abierto43:
			return "Acércate a la estrella de Miel"
		if not hablado_m41:
			return "Habla con Miel en el obrador   ·   ← Cañón de regreso"
		return "Observatorio cerrado   ·   Engranajes %d / 2" % piezas43() if piezas43() < 2 else "Acércate a la puerta del observatorio"
	if p.x > $Pradera.eje_lago42 + 110.0:
		return "←   Lago   ·   Cañón, géiseres y observatorio   →"
	if p.y > 655.0:
		return "←   Gruta   ·   Taller bajo la montaña   ·   Montacargas   →"
	if p.x < 4640.0:
		return "W   ·   Salta hasta tres veces para explorar las cumbres   →"
	return "←   Cumbres   ·   Lago de la noria   ·   Montacargas   →"


func _guardiana(dt:float,_pie_anterior:Vector2):
	if vuelo_abeja==Vuelo.DERROTADA:
		return
	var p:=jugador.position
	var distancia:=p.distance_to(centro_abeja)
	if piku_m4.hielo_alcanza_m4(centro_abeja):
		frio_abeja=4.
		_aviso_m41("¡Abeja congelada!   ·   Salta y patea",1.25)
	frio_abeja=maxf(0.,frio_abeja-dt)
	var anterior:=centro_abeja
	if frio_abeja<=0.:
		tiempo_abeja+=dt
		tregua_abeja=maxf(0.,tregua_abeja-dt)
		match vuelo_abeja:
			Vuelo.RONDA:
				var x:=11214.+128.*sin(tiempo_abeja*1.52)
				centro_abeja=Vector2(x,$Pradera._altura43(x)-153.+22.*cos(tiempo_abeja*3.04))
				rumbo_abeja=signf(cos(tiempo_abeja*1.52))
				if tregua_abeja<=0. and distancia<325. and p.x>10900. and p.x<11400.:
					vuelo_abeja=Vuelo.AVISO
					rumbo_abeja=1. if p.x>=x else -1.
					salida_abeja=centro_abeja
					blanco_abeja=Vector2(p.x,minf(p.y,$Pradera._altura43(p.x)-38.))
					tiempo_abeja=0.
			Vuelo.AVISO:
				centro_abeja=salida_abeja+Vector2(-rumbo_abeja*44.,-33.)*smoothstep(0.,.66,tiempo_abeja)
				if tiempo_abeja>=.72:
					salida_abeja=centro_abeja
					tiempo_abeja=0.
					vuelo_abeja=Vuelo.PICADO
			Vuelo.PICADO:
				var t:=clampf(tiempo_abeja/.54,0.,1.)
				centro_abeja=salida_abeja.lerp(blanco_abeja,t*t)+Vector2.UP*29.*sin(t*PI)
			Vuelo.RETORNO:
				var destino:=Vector2(11214.,$Pradera._altura43(11214.)-131.)
				var t:=clampf(tiempo_abeja/1.16,0.,1.)
				centro_abeja=salida_abeja.lerp(destino,smoothstep(0.,1.,t))+Vector2.UP*71.*sin(PI*t)
				if t>=1.:
					tiempo_abeja=0.
					vuelo_abeja=Vuelo.RONDA

	# La parte sólida del cuerpo, sin extender el impacto a las alas.
	var blanco := Rect2(centro_abeja - Vector2(38, 21), Vector2(76, 43))
	var golpe := _contacto_m4(blanco, anterior.y - 21.0)
	if not golpe.is_empty():
		vuelo_abeja = Vuelo.DERROTADA
		$Pradera.disipar($Pradera.guardiana)
		_aviso_m41("¡Guardiana vencida de un pisotón!" if golpe == "pisotón" else "¡Guardiana vencida de una patada!", 1.6)
		return
	if frio_abeja > 0.0 or vuelo_abeja == Vuelo.RETORNO or vuelo_abeja == Vuelo.AVISO:
		return
	if piku_m4.cuerpo_m4().intersects(blanco) and rebote44 <= 0.0:
		var lado := -1.0 if centro_abeja.x >= p.x else 1.0
		_contacto_lateral_m4(centro_abeja, Vector2(285.0 * lado, -280.0), 0.21)
		_regresar_abeja()
	elif vuelo_abeja == Vuelo.PICADO and tiempo_abeja >= 0.54:
		_regresar_abeja()
