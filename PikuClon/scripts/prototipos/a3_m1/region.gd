extends "res://scripts/prototipos/a2/demo.gd"

var hablado := false
var piezas := []
var hallados := []
var freno := false
var abierto := false
var drenado := false
var ascensor := false
var plataforma := false
var aspa := false
var viaje := 0.0
var duracion := 0.0
var origen: Vector2
var destino: Vector2
var arco := 0.0
var mensaje := ""
var restante := 0.0
var mapa: Control
var fondo := ColorRect.new()
@onready var v = $Pradera

func _ready() -> void:
	if not GameState.es_prueba_h0():
		get_tree().quit()
		return
	for id in ["Suelo","Elevada","Salto","LimiteEnemigo1","LimiteEnemigo2","ParedDerecha","ParedIzquierda"]:
		get_node(id).collision_layer = 0
	super()
	$Objeto/CollisionShape2D.disabled = true
	$Objeto.visual.hide()
	jugador.floor_snap_length = 12
	$Jugador/Camera2D.position_smoothing_speed = 10
	$Interfaz/Controles.text = "M mapa    E usar    A/D andar    W salto ×3    S rodar    Espacio patada    Q grito    F hielo    L luz    N noche"
	$Interfaz/Modo.position.x = 830
	fondo.size=Vector2(1152,84)
	fondo.mouse_filter=Control.MOUSE_FILTER_IGNORE
	$Interfaz.add_child(fondo)
	$Interfaz.move_child(fondo,0)
	estado.add_theme_font_size_override("font_size",22)
	for l in [$Interfaz/Controles,estado,$Interfaz/Modo]:
		l.add_theme_color_override("font_outline_color",Color("fff6df"))
		l.add_theme_constant_override("outline_size",1)
	mapa = preload("res://scripts/prototipos/a3_m1/mapa.gd").new()
	$Interfaz.add_child(mapa)
	mapa.hide()
	if "--valle" in OS.get_cmdline_user_args():
		add_child(preload("res://scripts/prototipos/a3_m1/prueba.gd").new())

func _unhandled_key_input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo:
		if ev.keycode==KEY_M:
			mapa.visible = not mapa.visible
		if ev.keycode in [KEY_B,KEY_1,KEY_2,KEY_3]:
			return
	super(ev)

func aviso(txt):
	mensaje=txt
	restante=3.0
	v.piku.celebrar()

func _actualizar_estado():
	restante=0

func transportar(p: Vector2,t: float,alto:=0.0):
	plataforma=p.x==3650 or p.x==3920 or p.x==7140 or p.x==7360
	aspa=p.x==3950
	origen=jugador.position
	destino=p
	duracion=t
	viaje=t
	arco=alto
	jugador.set_physics_process(false)
	jugador.velocity=Vector2.ZERO

func cerca(x,y,r=125):
	return jugador.position.distance_to(Vector2(x,y))<r

func _physics_process(dt: float):
	restante-=dt
	fondo.color=Color("fdf5dbf5").lerp(Color("242943f5"),v.efectos.noche)
	for l in [$Interfaz/Controles,estado,$Interfaz/Modo]:
		l.add_theme_color_override("font_outline_color",Color("293052") if v.efectos.nocturno else Color("fff7df"))
	$Interfaz/Modo.text="Piezas %d/3    Abejas %d/4" % [piezas.size(),hallados.size()]
	if viaje>0:
		viaje=maxf(0,viaje-dt)
		var u:=1.0-viaje/duracion
		jugador.position=origen.lerp(destino,u)+Vector2.UP*sin(PI*u)*arco
		if aspa:
			jugador.position.x-=sin(u*PI)*220
		if viaje==0:
			aspa=false
			jugador.set_physics_process(true)
			v.cabina.position=v.lugar(3650,2412)
		return
	var e:=Input.is_action_just_pressed("interactuar")
	var x:=jugador.position.x
	var y:=jugador.position.y
	var pista:=""
	if cerca(180,532,125):
		pista="E   ·   Hablar con Miel"
		if e:
			if not hablado:
				hablado=true
				aviso("Miel   «¡Mi estrella! Busca dos engranajes y abre el observatorio».")
			elif gestor.entregar_mision(ID):
				aviso("Miel   «¡Vuelve a brillar el valle! Gracias, Piku».")
			else:
				aviso("Miel   «Mira en el molino, la noria o el taller bajo el lago».")
	if cerca(6020,532,158) and not freno:
		pista="Espacio   ·   Patea la caja desde la izquierda"
		if x<6035 and Input.is_action_just_pressed("patada"):
			freno=true
			create_tween().tween_property(v.cajon,"position:x",6140,0.34)
			aviso("¡Noria detenida! Ya puedes sacar el engranaje.")
	for i in 3:
		if not piezas.has(i) and jugador.position.distance_to(v.RUEDAS[i])<76:
			if i==1 and not freno:
				pista="Patea la caja de la izquierda para frenar la noria."
			else:
				piezas.append(i)
				aviso(["Engranaje del molino","Engranaje de la noria","Engranaje del taller"][i])
	if piezas.size()>=2 and hablado and not abierto:
		abierto=true
		v.puerta.hide()
		v.porton.collision_layer=0
		v.cierre.hide()
		$Objeto.visual.show()
		$Objeto/CollisionShape2D.disabled=false
	if cerca(11020,-1568,350) and not abierto:
		pista="Observatorio cerrado. Habla con Miel y encuentra dos engranajes."
	if cerca(7200,535,210):
		pista="E   ·   Bajar a la campana" if drenado else "F   ·   Congelar la entrada de agua"
		if Input.is_action_just_pressed("hielo"):
			drenado=true
			v.agua.hide()
			aviso("Agua drenada. Pulsa E junto al aliviadero.")
		elif drenado and e:
			transportar(Vector2(7140,1428),1.2)
	elif cerca(7140,1430,380):
		pista="E   ·   Volver a la ribera"
		if e:
			transportar(Vector2(7360,524),1.1)
	elif x>5060 and x<7550 and y>700 and y<1200:
		transportar(Vector2(4950 if x<5800 else (7690 if x>6680 else 6420),518),0.84,150)
	if cerca(9950,532,220) and v.losa.visible:
		pista="Q   ·   Romper la losa del eco"
		if Input.is_action_just_pressed("grito"):
			v.losa.hide()
			$Sello.collision_layer=0
	if cerca(3650,2342,175):
		pista="E   ·   Activar el montacargas"
		if e:
			ascensor=true
			transportar(Vector2(3650,532),2.1)
	elif cerca(3650,550,135):
		pista="E   ·   Bajar al taller" if ascensor else "El montacargas se activa desde el subsuelo."
		if e and ascensor:
			transportar(Vector2(3650,2337),2.1)
	if cerca(3850,-778,145):
		pista="E   ·   Subir con las aspas"
		if e:
			transportar(Vector2(3950,-1363),1.65,95)
	if cerca(5150,-930,175):
		pista="E   ·   Bajar por la cascada"
		if e:
			transportar(Vector2(4800,226),1.45)
	if cerca(4800,532,116):
		pista="E   ·   Atravesar la cascada"
		if e:
			transportar(Vector2(4800,226),0.6)
	if cerca(9270,532,144):
		pista="E   ·   Disparar el cañón al cráter"
		if e:
			transportar(Vector2(10600,-1574),2.6,960)
	for p in v.CHORROS:
		if cerca(p.x,p.y-38,135) and jugador.is_on_floor():
			pista="E   ·   Subir con el géiser"
			if e:
				jugador.lanzar_en_arco(Vector2(0,-1200),0.5)
	if cerca(11380,-1568,490) and (x>11050 or not abierto):
		if piezas.size()==3 and abierto:
			pista="E   ·   Cable de vuelta al molino"
			if e:
				transportar(Vector2(3920,-1366),5.2,35)
		elif e:
			transportar(Vector2(9170,519),2.5,160)
		else:
			pista="E   ·   Descender a la ribera" if abierto else "Cerrado   ·   E para descender a la ribera"
	if cerca(10650,-1568,246):
		pista="E   ·   Bajar al lago" if abierto else "Requiere dos piezas y hablar con Miel   ·   E bajar"
		if e:
			transportar(Vector2(9170,519),2.5,160)
	if x>7200 and x<8210 and y>2645:
		transportar(Vector2(7080 if x<7750 else 8350,2620),0.8,180)
	if y>2810:
		transportar(Vector2(1870,2620),1.2)
	for i in 4:
		if not hallados.has(i) and jugador.position.distance_to(v.PREMIOS[i])<69 and (i!=2 or drenado) and (i!=3 or not v.losa.visible):
			hallados.append(i)
			aviso(["¡La reina del nido!","¡Abeja de la cascada!","¡Abeja de la campana!","¡Abeja del eco!"][i])
	var tarea:="Busca dos engranajes   ·   Molino, noria o taller"
	if not hablado:
		tarea="Habla con Miel junto al obrador   ·   E"
	elif abierto:
		tarea="Sube al observatorio del volcán   →"
	if gestor.obtener_estado(ID)==GestorMisiones.EstadoMision.LISTA_ENTREGAR:
		tarea="←   Devuelve la estrella a Miel con E"
	if gestor.obtener_estado(ID)==GestorMisiones.EstadoMision.COMPLETADA:
		tarea="¡Misión cumplida!   Explora el valle o pulsa R para repetir."
		pista=""
	estado.text=mensaje if restante>0 else (pista if pista!="" else tarea)
