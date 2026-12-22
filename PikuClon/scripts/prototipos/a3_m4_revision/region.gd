extends "res://scripts/prototipos/a3_m4_3/region.gd"

const ENTRADAS44:=[Vector2(6880,306),Vector2(9210,107)]
const SALAS44:=[15000,19000]
var accesos44:=[false,false]
var rescates44:=[false,false]
var sala44:=-1
var entrega44:=false
var rebote44:=0.
var cable44:=0.
var origen44:=Vector2.ZERO

func _ready():
	super()
	_crear_fauna()
	mapa42.set_script(preload("res://scripts/prototipos/a3_m4_revision/mapa.gd"))

func total44()->int:
	return int(hallada)+int(hallazgos42[2])+int(rescates44[0])+int(rescates44[1])

func objetivo_valle()->String:
	if entrega44:
		return "Encargo cumplido"
	if estrella43:
		return "Vuelve con Miel"
	if abierto43:
		return "Recoge la estrella"
	if not hablado_m41:
		return "Habla con Miel"
	if piezas43()>=2:
		return "Abre el observatorio"
	return "Busca otro engranaje" if piezas43()==1 else "Busca dos engranajes"

func _conversar_m41():
	if not estrella43:
		# M4.1 registra el molino por separado, incluso si se recogió antes.
		var parcial:=entregado_m41
		super()
		if abierto43:
			_aviso_m41("Miel   «La puerta ya está abierta. ¡Trae mi estrella del observatorio!»")
		elif piezas43()>=2:
			_aviso_m41("Miel   «¡Ya tienes las piezas! Abre el observatorio al este y tráeme mi estrella».",5.)
		elif entregado_m41 and not parcial:
			_aviso_m41("Miel   «¡Gracias por la pieza del molino! Falta otra de la noria o del taller».",5.)
		elif piezas43()==1:
			_aviso_m41("Miel   «Con una pieza más podrás abrir el observatorio y traerme mi estrella».",5.)
		else:
			_aviso_m41("Miel   «Trae mi estrella del observatorio con dos piezas entre molino, noria y taller».",6.)
		return
	$Pradera.responder_m41()
	if entrega44:
		_aviso_m41("Miel   «¡Gracias, Piku! Ya han vuelto %d de las 4 abejas»."%total44())
	elif gestor.entregar_mision(ID):
		entrega44=true
		$Pradera.piku.celebrar()
		_aviso_m41("Miel   «¡Vuelve a brillar el valle! Gracias, Piku».",4.5)

func _paso44(i:int):
	var cam:Camera2D=$Jugador/Camera2D
	jugador.velocity=Vector2.ZERO
	if sala44==-1:
		sala44=i
		var cx:int=SALAS44[i]
		cam.limit_right=cx+1040
		cam.limit_left=cx-1040
		cam.limit_top=-395
		cam.limit_bottom=990
		jugador.position=Vector2(cx-510,556)
		_aviso_m41("La campana sumergida" if i==0 else "La gruta del eco",1.6)
	else:
		sala44=-1
		cam.limit_left=0
		cam.limit_right=12100
		cam.limit_top=-2190
		cam.limit_bottom=2010
		jugador.position=ENTRADAS44[i]+Vector2.UP*47.
		reloj_m41=0.
	cam.reset_smoothing()
	cam.force_update_scroll()

const PATRULLAS:=[Vector3(3260,3660,84),Vector3(4090,4450,102),Vector3(5065,5400,93)]
var bichos:Array[Dictionary]=[]
var ultimo_pie:=Vector2.ZERO
var caja_fisica:AnimatableBody2D

func _crear_fauna():
	for i in PATRULLAS.size():
		var limites:Vector3=PATRULLAS[i]
		var x:=lerpf(limites.x,limites.y,.26+.21*i)
		bichos.append({"x":x,"y":$Pradera.cota42("baja",x),"sentido":-1. if i==1 else 1.,"fase":i*2.,"frio":0.,"vivo":true})
	ultimo_pie=jugador.position+Vector2.DOWN*38.
	caja_fisica=AnimatableBody2D.new()
	caja_fisica.name="TopeNoria"
	caja_fisica.position=Vector2(5920,281)
	caja_fisica.sync_to_physics=false
	var forma:=CollisionShape2D.new()
	var caja:=RectangleShape2D.new()
	caja.size=Vector2(80,50)
	forma.shape=caja
	caja_fisica.add_child(forma)
	add_child(caja_fisica)

func _patada_dirigida(dx:float)->bool:
	return float(jugador.get("_patada_activa_tiempo"))>0. and dx*float(jugador.get("direccion_mirada"))>=-6.

func _golpe_caja42(p:Vector2)->bool:
	var delta_caja:=caja_fisica.position-p
	return delta_caja.x>0. and delta_caja.x<112. and absf(delta_caja.y)<42. and _patada_dirigida(delta_caja.x)

func _desplazar_caja42():
	var empuje:=create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	empuje.tween_property(caja_fisica,"position:x",5985.,.28).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _escarabajos(dt:float)->String:
	rebote44=maxf(0.,rebote44-dt)
	var pie:=jugador.position+Vector2.DOWN*38.
	var pista:=""
	for i in bichos.size():
		var b:=bichos[i]
		if not b.vivo:
			continue
		var ruta:Vector3=PATRULLAS[i]
		b.frio=maxf(0.,b.frio-dt)
		if b.frio<=0.:
			b.x=clampf(b.x+b.sentido*ruta.z*dt,ruta.x,ruta.y)
			if b.x<=ruta.x or b.x>=ruta.y:
				b.sentido=-b.sentido
			b.fase+=dt*ruta.z*.155
		b.y=$Pradera.cota42("baja",b.x)
		var dx:float=b.x-pie.x
		var dy:float=pie.y-b.y
		if absf(dx)>244. or absf(dy)>211.:
			continue
		var cima:float=b.y-34.
		var pisado:=absf(dx)<40. and ultimo_pie.y<=cima+4. and pie.y>=cima-2. and pie.y>ultimo_pie.y and pie.y-ultimo_pie.y<65. and not jugador.is_on_floor()
		var golpe:=absf(dx)<94. and dy>=-51. and dy<=62. and _patada_dirigida(dx)
		if pisado or golpe:
			b.vivo=false
			$Pradera.derrotar(i)
			if pisado:
				jugador.call("lanzar_en_arco",Vector2(jugador.velocity.x,-445.),.08)
			rebote44=.22
			continue
		if Input.is_action_just_pressed("hielo"):
			b.frio=6.
		if b.frio>0.:
			pista="Congelado   ·   %d s"%ceili(b.frio)
		else:
			pista="Salta encima   ·   Espacio para patear   ·   F para congelar"
			if absf(dx)<43. and dy> -27. and dy<49. and rebote44<=0. and not jugador.get("escudo_activo"):
				rebote44=.85
				jugador.call("lanzar_en_arco",Vector2(-337. if dx>=0. else 337.,-318.),.24)
	ultimo_pie=pie
	return pista

func _physics_process(dt):
	if cable44>0.:
		cable44=maxf(0.,cable44-dt)
		var t:=smoothstep(0.,1.,1.-cable44/7.6)
		var cima44:=Vector2(3990,-889)
		if t<.8:
			jugador.position=origen44.lerp(cima44,t/.8)
		else:
			jugador.position=cima44.lerp(Vector2(2280,186),(t-.8)/.2)
		if cable44==0.:
			jugador.set_physics_process(true)
			_aviso_m41("←   Regresa al obrador de Miel",2.)
		return
	var e:=Input.is_action_just_pressed("interactuar") and jugador.is_on_floor()
	var p:=jugador.position
	if sala44>=0:
		reloj_m41=maxf(0.,reloj_m41-dt)
		var cx:int=SALAS44[sala44]
		var salir:=p.distance_to(Vector2(cx-510,562))<126.
		if salir and e:
			_paso44(sala44)
			return
		if not rescates44[sala44] and p.distance_to(Vector2(cx+367,90) if sala44==0 else Vector2(cx-284,110))<82.:
			rescates44[sala44]=true
			$Pradera.piku.celebrar()
			_aviso_m41("¡Abeja rescatada!   ·   %d de 4"%total44(),2.)
		estado.text="E   ·   Volver al valle" if salir else ("←   Vuelve al arco de salida" if rescates44[sala44] else "W   ·   Sube por las repisas hasta la abeja")
		if reloj_m41>0.:
			estado.text=mensaje_m41
		estado.reset_size()
		return
	var antes:=estrella43
	var piezas_antes:=piezas43()
	var viajando:=vuelo43>0. or traslado>0. or viaje42>0.
	super(dt)
	if piezas43()>piezas_antes:
		var sitio:="del molino" if p.x<2210. else ("del taller" if p.y>655. else "de la noria")
		var siguiente:=objetivo_valle()
		if piezas43()==3:
			siguiente="Cable al molino disponible" + ("   ·   Habla con Miel" if not hablado_m41 else "")
		_aviso_m41("¡Engranaje %s!   ·   %d/3   ·   %s"%[sitio,piezas43(),siguiente],3.)
	if estrella43 and not antes:
		gestor.notificar_evento("recoger","estrella")
	if viajando or vuelo43>0. or traslado>0. or viaje42>0.:
		return
	var pie_previo:=ultimo_pie
	var pista:=_escarabajos(dt)
	_guardiana(dt,pie_previo)
	if vuelo_abeja==Vuelo.AVISO and frio_abeja<=0.:
		pista="¡Picado!   ·   Salta o usa el escudo"
	elif p.x>10920. and p.x<11350. and vuelo_abeja!=Vuelo.DERROTADA:
		pista="Abeja guardiana   ·   W + Espacio para patear en el aire"
	for i in 2:
		if p.distance_to(ENTRADAS44[i]+Vector2.UP*38.)>65.:
			continue
		if not accesos44[i]:
			if Input.is_action_just_pressed("hielo" if i==0 else "grito"):
				accesos44[i]=true
				_aviso_m41("¡Paso abierto!   ·   E para entrar",1.5)
		else:
			pista="E   ·   Visitar la campana" if i==0 else "E   ·   Entrar en la gruta del eco"
			if e:
				_paso44(i)
				return
	if p.distance_to(Vector2(11450,-867))<100.:
		if piezas43()==3:
			pista="E   ·   Cable de vuelta al molino"
			if e:
				cable44=7.6
				origen44=p
				jugador.velocity=Vector2.ZERO
				jugador.set_physics_process(false)
				estado.text="Cable del Colmenar   ·   Regreso al molino"
				return
		else:
			pista="Cable al molino   ·   Requiere tres engranajes     ←   Cañón"
	elif p.distance_to($Pradera.MIEL_M41+Vector2.UP*38.)<128.:
		if entrega44:
			pista="¡Encargo cumplido!   ·   Abejas %d/4   ·   M mapa   ·   E hablar"%total44()
		elif estrella43:
			pista="E   ·   Entrega la estrella a Miel"
		elif hablado_m41 and recogido_m41 and not entregado_m41 and piezas43()<2:
			pista="E   ·   Entregar el engranaje a Miel   ·   Falta otra pieza"
		else:
			pista="E   ·   Hablar con Miel   ·   M mapa"
	elif p.x<=2000.:
		if entrega44:
			pista="Valle del Colmenar   ·   Abejas %d/4   ·   M mapa"%total44()
		elif estrella43 or not hablado_m41:
			pista="←   "+objetivo_valle() if p.x>235. else objetivo_valle()+"   →"
		elif piezas43()>=2:
			pista=objetivo_valle()+" al este del lago   →"
		elif recogido_m41:
			pista="Noria por las cumbres o taller por la gruta   →"
	elif estrella43 and p.x>11560.:
		pista="←   Cañón al lago" if piezas43()<3 else "←   Cable al molino o cañón al lago"
		if not entrega44:
			pista+="   ·   Vuelve con Miel"
	if reloj_m41>0.:
		estado.text=mensaje_m41
	elif not pista.is_empty():
		estado.text=pista
	estado.reset_size()

# Guardiana de la última pendiente. El objetivo queda fijado al avisar.
enum Vuelo { RONDA, AVISO, PICADO, RETORNO, DERROTADA }
var vuelo_abeja:=Vuelo.RONDA
var centro_abeja:=Vector2(11214,-904)
var salida_abeja:=Vector2.ZERO
var blanco_abeja:=Vector2.ZERO
var tiempo_abeja:=0.
var frio_abeja:=0.
var tregua_abeja:=.8
var rumbo_abeja:=-1.

func _regresar_abeja():
	vuelo_abeja=Vuelo.RETORNO
	salida_abeja=centro_abeja
	tiempo_abeja=0.
	tregua_abeja=2.2

func _guardiana(dt:float,pie_anterior:Vector2):
	if vuelo_abeja==Vuelo.DERROTADA:
		return
	var p:=jugador.position
	var distancia:=p.distance_to(centro_abeja)
	if distancia<245. and Input.is_action_just_pressed("hielo"):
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
				if t>=1.:
					_regresar_abeja()
			Vuelo.RETORNO:
				var destino:=Vector2(11214.,$Pradera._altura43(11214.)-131.)
				var t:=clampf(tiempo_abeja/1.16,0.,1.)
				centro_abeja=salida_abeja.lerp(destino,smoothstep(0.,1.,t))+Vector2.UP*71.*sin(PI*t)
				if t>=1.:
					tiempo_abeja=0.
					vuelo_abeja=Vuelo.RONDA
	if p.x<10600. or p.x>11700.:
		return
	var delta_abeja:=centro_abeja-p
	var pie:=p.y+38.
	var pisada:=absf(delta_abeja.x)<39. and pie_anterior.y<=anterior.y-15. and pie>=centro_abeja.y-21. and pie>pie_anterior.y and pie-pie_anterior.y<65. and not jugador.is_on_floor()
	var golpe:=absf(delta_abeja.x)<94. and absf(delta_abeja.y)<53. and _patada_dirigida(delta_abeja.x)
	if pisada or golpe:
		vuelo_abeja=Vuelo.DERROTADA
		$Pradera.disipar($Pradera.guardiana)
		if pisada:
			jugador.call("lanzar_en_arco",Vector2(jugador.velocity.x,-445.),.08)
		_aviso_m41("¡Guardiana vencida!",1.6)
		return
	if frio_abeja>0.:
		return
	if delta_abeja.length()<45. and rebote44<=0. and vuelo_abeja!=Vuelo.RETORNO:
		if not jugador.get("escudo_activo"):
			jugador.call("lanzar_en_arco",Vector2(-285.*rumbo_abeja,-280.),.21)
		rebote44=.75
		_regresar_abeja()

