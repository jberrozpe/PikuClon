extends Node

@onready var n=get_parent()
@onready var j=n.jugador
var f:=0
var modo:=""

func poner(x,y):
	j.position=Vector2(x,y)
	j.velocity=Vector2.ZERO
	j.get_node("Camera2D").reset_smoothing()

func tecla(a):
	Input.action_press(a)
	await get_tree().physics_frame
	await get_tree().physics_frame
	Input.action_release(a)

func foto(id):
	if DisplayServer.get_name()=="headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://docs/prototipos/flujo/evidencias/A3-M1-"+id+".png")

func _physics_process(_dt):
	f+=1
	if f==1:
		modo=OS.get_cmdline_user_args()[-1]
	if modo in ["ruta","cueva","extras"]:
		if f==2:
			if modo=="ruta":
				ruta()
			elif modo=="cueva":
				cueva()
			else:
				extras()
		if f%300==0 or f==390:
			print(f," ",j.position," ",n.piezas," ",n.estado.text)
		return
	if modo=="camino":
		if f==8:
			tecla("interactuar")
		if f==15:
			Input.action_press("mover_derecha")
		if f%50==0:
			print(f," ",j.position," ",j.is_on_floor())
		if j.is_on_floor() and j.position.x>512 and j.position.x<1950:
			Input.action_press("saltar")
		elif j.velocity.y>0:
			Input.action_release("saltar")
		return
	if f in [10,41,95,142,201,250,302,368,530,600,666,736,820]:
		print(f," ",j.position," ",n.piezas," ",n.hallados," ",n.estado.text," ",n.viaje)
	match f:
		8: tecla("interactuar")
		18: foto("obrador")
		25: poner(5970,520)
		34: tecla("patada")
		46: poner(6220,520)
		60: foto("noria")
		68: poner(5210,2620)
		85: foto("taller")
		99: poner(7280,520)
		109: tecla("hielo")
		145: poner(1000,510)
		160: poner(9920,520)
		175: tecla("grito")
		205: poner(10410,520)
		224: poner(9650,520)
		237: tecla("interactuar")
		255: foto("vapor")
		357: poner(9270,520)
		370: tecla("interactuar")
		532: poner(11460,-1575)
		548: foto("crater")
		555: poner(180,515)
		572: tecla("interactuar")
		610: poner(3960,-1370)
		627: foto("molino")
		637: n.mapa.show()
		646: foto("mapa")
		654: n.mapa.hide()
		665: poner(3650,2337)
		680: tecla("interactuar")
		822: poner(11400,-1570)
		837: tecla("interactuar")
		1164:
			print("CABLE ",j.position," ",GameState.es_prueba_h0())
			get_tree().quit()

func pausa(k):
	for i in k:
		await get_tree().physics_frame

func caminar(x):
	var lado=1 if x>j.position.x else -1
	var dir="mover_derecha" if lado==1 else "mover_izquierda"
	Input.action_press(dir)
	while (x-j.position.x)*lado>0:
		await pausa(1)
	Input.action_release(dir)
	await pausa(20)

func cruzar(xs,lado):
	var dir="mover_derecha" if lado==1 else "mover_izquierda"
	Input.action_press(dir)
	for punto in xs:
		while (punto-j.position.x)*lado>0 or not j.is_on_floor():
			await pausa(1)
		Input.action_press("saltar")
		await pausa(32)
		Input.action_release("saltar")
	await pausa(27)
	Input.action_release(dir)
	await pausa(25)

func extras():
	await pausa(10)
	poner(7290,514)
	await pausa(14)
	await tecla("hielo")
	await pausa(15)
	await tecla("interactuar")
	await pausa(88)
	print("campana ",j.position,n.hallados)
	await tecla("interactuar")
	await pausa(90)
	print("orilla ",j.position)
	poner(4800,520)
	await pausa(17)
	await tecla("interactuar")
	await pausa(58)
	print("cascada ",j.position,n.hallados)
	poner(3740,-1361)
	await pausa(18)
	Input.action_press("mover_izquierda")
	for k in 3:
		Input.action_press("saltar")
		await pausa(24)
		Input.action_release("saltar")
		await pausa(3)
	await pausa(17)
	Input.action_release("mover_izquierda")
	await pausa(90)
	print("nido ",j.position,n.hallados)
	get_tree().quit()

func cueva():
	await pausa(10)
	await tecla("interactuar")
	await caminar(1477)
	await pausa(120)
	print("pozo ",j.position)
	await caminar(4400)
	await tecla("hielo")
	await pausa(12)
	await cruzar([4490,4710],1)
	await caminar(5190)
	await cruzar([5520],1)
	await caminar(6980)
	await cruzar([7170,7500,7900],1)
	await caminar(8920)
	for i in 4:
		await tecla("interactuar")
		await pausa(108)
		print("vapor ",j.position)
	get_tree().quit()

func ruta():
	await pausa(8)
	await tecla("interactuar")
	Input.action_press("mover_derecha")
	while j.position.x<3800:
		if j.is_on_floor() and j.position.x>512 and j.position.x<1950:
			Input.action_press("saltar")
		elif j.velocity.y>0:
			Input.action_release("saltar")
		await pausa(1)
	Input.action_release("mover_derecha")
	await pausa(24)
	await tecla("interactuar")
	await pausa(116)
	if j.position.y>0:
		get_tree().quit(1)
		return
	await caminar(8860)
	await caminar(7800)
	await cruzar([7640,7240,6880],-1)
	await caminar(5950)
	await tecla("patada")
	await pausa(28)
	await caminar(6540)
	await cruzar([6690,7040,7340],1)
	await caminar(9240)
	await tecla("interactuar")
	await pausa(170)
	await caminar(11440)
	await tecla("interactuar")
	await pausa(165)
	await cruzar([7640,7240,6880],-1)
	await cruzar([5910,5590,5210],-1)
	await cruzar([1690,1420],-1)
	await caminar(212)
	await tecla("interactuar")
	await pausa(8)
	print("CIERRE ",j.position," ",n.estado.text)
	get_tree().quit()
