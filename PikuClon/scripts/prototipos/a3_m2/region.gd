extends "res://scripts/prototipos/a2/demo.gd"

var hallada := false
var cima := false
var inicio := true
var tiempo_aviso := 0.0
var traslado := 0.0
var salida: Vector2
var llegada: Vector2

func _ready():
	if not GameState.es_prueba_h0():
		get_tree().quit()
		return
	for id in ["Suelo","Elevada","Salto","LimiteEnemigo1","LimiteEnemigo2","ParedDerecha","ParedIzquierda","Salida","Enemigo","Objeto"]:
		var o=get_node(id)
		o.collision_layer=0
		o.collision_mask=0
		o.process_mode=Node.PROCESS_MODE_DISABLED
	super()
	jugador.floor_snap_length=13
	$Jugador/Camera2D.limit_top=-88
	$Jugador/Camera2D.limit_bottom=989
	get_viewport().msaa_3d=Viewport.MSAA_4X
	$Interfaz/Modo.hide()
	$Interfaz/Controles.hide()
	estado.add_theme_font_size_override("font_size",19)
	estado.add_theme_constant_override("outline_size",5)
	estado.add_theme_color_override("font_outline_color",Color("fff3d4"))
	if "--garganta" in OS.get_cmdline_user_args():
		add_child(preload("res://scripts/prototipos/a3_m2/prueba.gd").new())

func _unhandled_key_input(ev):
	if ev is InputEventKey and ev.keycode in [KEY_B,KEY_1,KEY_2,KEY_3]:
		return
	super(ev)

func _physics_process(dt):
	var p:=jugador.position
	if traslado>0:
		traslado=maxf(0,traslado-dt)
		var u:=1.0-traslado/1.35
		jugador.position=salida.lerp(llegada,smoothstep(0,1,u))+Vector2.LEFT*sin(u*PI)*45
		if traslado==0:
			jugador.set_physics_process(true)
		return
	tiempo_aviso-=dt
	if p.x>430:
		inicio=false
	if not hallada and p.distance_to(Vector2(1715,582))<67:
		hallada=true
		$Pradera.reina.hide()
		$Pradera.piku.celebrar()
		estado.text="¡Has encontrado la abeja de la gruta!"
		tiempo_aviso=2.6
	if not cima and p.x>1870 and p.y<260:
		cima=true
		$Pradera.piku.celebrar()
		estado.text="¡Has llegado al molino!"
		tiempo_aviso=2
	if tiempo_aviso>0 and p.x<=2000:
		return
	estado.text=""
	if inicio and p.x<410:
		estado.text="W para subir al puente   ·   Sigue recto hasta el río   ·   N cambia la luz"
	if p.x>2000 and jugador.is_on_floor():
		var arriba:=p.y<400
		estado.text="E   ·   Bajar a la gruta" if arriba else "E   ·   Subir al molino"
		if Input.is_action_just_pressed("interactuar"):
			salida=p
			llegada=Vector2(2100,677 if arriba else 184)
			jugador.velocity=Vector2.ZERO
			jugador.set_physics_process(false)
			traslado=1.35
	if hallada and cima and p.x<410:
		estado.text="¡Las dos sendas recorridas!   R para repetir"
	estado.add_theme_color_override("font_outline_color",Color("fff3d4").lerp(Color("162337"),$Pradera.efectos.noche))
