extends "res://scripts/prototipos/a3_m4_1/encargo.gd"

var hallazgos42 := [false,false,false]
var freno42 := false
var viaje42 := 0.0
var cota_cabina_r2 := 306.0
var llamada_r2 := 0.0
var estacion_r2 := 306.0
var origen42 := Vector2.ZERO
var destino42 := Vector2.ZERO
var mapa42: Control

func _ready():
	super()
	$Jugador/Camera2D.limit_top=-1390
	$Jugador/Camera2D.limit_bottom=2010
	$Jugador/Camera2D.limit_right=6770
	mapa42=preload("res://scripts/prototipos/a3_m4_2/mapa.gd").new()
	$Interfaz.add_child(mapa42)
	mapa42.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mapa42.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mapa42.hide()
	

func _unhandled_key_input(ev):
	if ev is InputEventKey and ev.pressed and not ev.echo and ev.keycode==KEY_M:
		mapa42.visible=not mapa42.visible
		get_viewport().set_input_as_handled()
		return
	super(ev)

func _conversar_m41():
	super()
	if entregado_m41 and (hallazgos42[0] or hallazgos42[1]):
		_aviso_m41("Miel   «¡Ya hay piezas suficientes para el observatorio! Guárdalas bien».",4.)

func _physics_process(dt):
	if llamada_r2>0.:
		llamada_r2=maxf(0.,llamada_r2-dt)
		cota_cabina_r2=lerpf(1416.-estacion_r2,estacion_r2,smoothstep(0.,1.,1.-llamada_r2/2.5))
	if viaje42>0.:
		viaje42=maxf(0.,viaje42-dt)
		var t:=smoothstep(0.,1.,1.-viaje42/2.5)
		jugador.position=origen42.lerp(destino42,t)
		cota_cabina_r2=lerpf(1416.-estacion_r2,estacion_r2,t)
		if viaje42==0.:
			jugador.set_physics_process(true)
		return
	var p:=jugador.position
	if p.x<2210. or traslado>0.:
		super(dt)
		if p.x<420. and reloj_m41<=0. and entregado_m41:
			estado.text="M   ·   Mapa del valle     →   Cumbres y lago por el molino, taller por la gruta"
		elif p.distance_to(Vector2(235,532))<128. and reloj_m41<=0. and not hablado_m41:
			estado.text="E   ·   Hablar con Miel junto al obrador      M   ·   Mapa"
		elif p.x>2000. and jugador.is_on_floor() and traslado<=0.:
			estado.text="E   ·   Ascensor      →   Cumbres" if p.y<400. else "E   ·   Ascensor      →   Taller subterráneo"
		estado.reset_size()
		return
	reloj_m41=maxf(0.,reloj_m41-dt)
	var v=$Pradera
	var pista:=""
	if absf(p.x-v.eje_lago42)<101. and jugador.is_on_floor():
		var arriba:=p.y<650.
		pista="Montacargas   ·   E para bajar al taller" if arriba else "Montacargas   ·   E para subir al lago"
		var parada:=306. if arriba else 1110.
		if llamada_r2>0.:
			pista="Montacargas en camino…"
		elif absf(cota_cabina_r2-parada)>1.:
			pista="E   ·   Llamar al montacargas"
			if Input.is_action_just_pressed("interactuar"):
				estacion_r2=parada
				llamada_r2=2.5
		elif Input.is_action_just_pressed("interactuar"):
			estacion_r2=1416.-parada
			origen42=p
			destino42=Vector2(v.eje_lago42,1068 if arriba else 264)
			jugador.velocity=Vector2.ZERO
			jugador.set_physics_process(false)
			viaje42=2.5
			estado.text="Montacargas   ·   Al taller" if arriba else "Montacargas   ·   Al lago"
			return
	elif p.x>5680. and p.x<6240. and p.y<475. and not freno42:
		pista="Espacio   ·   Patea la caja desde la izquierda para frenar la noria"
		if _golpe_caja42(p):
			freno42=true
			_desplazar_caja42()
			_aviso_m41("¡Noria detenida! Acércate al engranaje.",1.8)
	for i in 3:
		if hallazgos42[i] or (i==0 and not freno42):
			continue
		var meta: Vector2=[v.NORIA42,v.TALLER42,v.NIDO42][i]
		if p.distance_to(meta)<72.:
			hallazgos42[i]=true
			v.piku.celebrar()
			_aviso_m41(["¡Engranaje de la noria!","¡Engranaje del taller!","¡Has encontrado la abeja de las cumbres!"][i],2.7)
	if pista.is_empty():
		if p.y>655.:
			pista="←   Gruta     ·     Taller bajo la montaña     ·     Montacargas   →"
		elif p.x<4640.:
			pista="W   ·   Salta hasta tres veces para explorar las cumbres      →   Lago"
		else:
			pista="←   Cumbres     ·     Lago de la noria     ·     Montacargas   →"
	estado.text=mensaje_m41 if reloj_m41>0. else pista
	estado.reset_size()

func _golpe_caja42(p:Vector2)->bool:
	return p.x>=5795. and p.x<5925. and absf(p.y-268.)<91. and Input.is_action_just_pressed("patada")

func _desplazar_caja42():
	create_tween().tween_property($Pradera.caja42,"position:x",5985.,.28)
