extends "res://scripts/prototipos/a3_m4_3/region.gd"

const ENTRADAS44:=[Vector2(6880,306),Vector2(9210,107)]
const SALAS44:=[15000,19000]
var accesos44:=[false,false]
var rescates44:=[false,false]
var sala44:=-1
var entrega44:=false
var paso44:=0.
var frio44:=0.
var rebote44:=0.
var bicho_pos44:=Vector2(4370,1505)
var cable44:=0.
var origen44:=Vector2.ZERO

func _ready():
	super()
	mapa42.set_script(preload("res://scripts/prototipos/a3_m4_4/mapa.gd"))

func total44()->int:
	return int(hallada)+int(hallazgos42[2])+int(rescates44[0])+int(rescates44[1])

func _conversar_m41():
	if not estrella43:
		super()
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

func _escarabajo44(dt:float):
	frio44=maxf(0.,frio44-dt)
	rebote44=maxf(0.,rebote44-dt)
	if frio44<=0.:
		paso44+=dt*1.12
	var x:=4370.+135.*sin(paso44)
	bicho_pos44=Vector2(x,$Pradera.cota42("baja",x)-35.)
	var d:=jugador.position-bicho_pos44
	if d.length()>258. or frio44>0.:
		return
	if Input.is_action_just_pressed("hielo"):
		frio44=6.
		_aviso_m41("¡Escarabajo congelado!   ·   Paso libre al taller",2.)
	elif absf(d.x)<70. and absf(d.y)<53. and rebote44<=0. and not jugador.get("escudo_activo"):
		rebote44=1.1
		jugador.call("lanzar_en_arco",Vector2(-395. if d.x<=0. else 395.,-340.),.32)
		_aviso_m41("F   ·   Congela al escarabajo o salta por encima",1.6)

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
		if not rescates44[sala44] and p.distance_to(Vector2(cx+365,87))<82.:
			rescates44[sala44]=true
			$Pradera.piku.celebrar()
			_aviso_m41("¡Abeja rescatada!   ·   %d de 4"%total44(),2.)
		estado.text="E   ·   Volver al valle" if salir else ("←   Vuelve al arco de salida" if rescates44[sala44] else "W   ·   Sube por las repisas hasta la abeja")
		if reloj_m41>0.:
			estado.text=mensaje_m41
		estado.reset_size()
		return
	var antes:=estrella43
	var viajando:=vuelo43>0. or traslado>0. or viaje42>0.
	super(dt)
	if estrella43 and not antes:
		gestor.notificar_evento("recoger","estrella")
	if viajando or vuelo43>0. or traslado>0. or viaje42>0.:
		return
	_escarabajo44(dt)
	var pista:=""
	if p.distance_to(bicho_pos44)<258.:
		pista="F   ·   Congelar al escarabajo" if frio44<=0. else "Escarabajo congelado   ·   %d s"%ceili(frio44)
	for i in 2:
		if p.distance_to(ENTRADAS44[i]+Vector2.UP*38.)>106.:
			continue
		if not accesos44[i]:
			pista="F   ·   Congela el aliviadero de la campana" if i==0 else "Q   ·   Rompe la losa del eco"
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
	elif estrella43 and p.x<430.:
		pista="E   ·   Entrega la estrella a Miel" if not entrega44 else "¡Encargo cumplido!   ·   Abejas %d/4   ·   M mapa   ·   R repetir"%total44()
	elif estrella43 and p.x>11560.:
		pista="←   Cable al molino o cañón al lago   ·   Vuelve con Miel"
	if reloj_m41>0.:
		estado.text=mensaje_m41
	elif not pista.is_empty():
		estado.text=pista
	estado.reset_size()
