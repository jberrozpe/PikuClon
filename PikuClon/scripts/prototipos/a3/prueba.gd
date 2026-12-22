extends Node

@onready var n = get_parent()
@onready var j = n.jugador
@onready var v = n.get_node("Pradera")
var paso := 0
var cuenta := 0
var hielo := false
var iluminado := false
var suelo := false
var ruta := [620,1190,1620,1900,2030,2420,3200,2410,2090,1470,920,190]

func foto(id: String) -> void:
	if DisplayServer.get_name()=="headless":
		return
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	if id=="general":
		img = img.get_region(Rect2(0,img.get_height()/2-180,img.get_width(),360))
	img.save_png("res://docs/prototipos/flujo/evidencias/A3-"+id+".png")

func _physics_process(_dt: float) -> void:
	cuenta += 1
	for accion in ["interactuar","alternar_luz","hielo"]:
		Input.action_release(accion)
	if "--panorama" in OS.get_cmdline_user_args():
		if cuenta==8:
			panorama()
		if cuenta==20:
			get_tree().quit()
		return
	if cuenta==1 and "--baja" in OS.get_cmdline_user_args():
		ruta = [630,1200,1370,1810,2100,2520,3200,2410,2090,1470,920,190]
	if cuenta==10:
		Input.action_press("interactuar")
	if cuenta==25:
		foto("obrador")
	if cuenta<35:
		return
	if cuenta>2300:
		print("BLOQUEO ",paso,j.position,n.estado.text)
		get_tree().quit(1)
		return
	if j.is_on_floor() and not suelo:
		print("APOYO ",j.position," giro ",v.piku.giro)
	suelo = j.is_on_floor()
	var x: float = j.position.x
	if paso==3 and ruta[0]==620 and cuenta_salto==23:
		Input.action_release("saltar")
	if paso==3 and ruta[0]==620 and cuenta_salto==24:
		Input.action_press("saltar")
	if cuenta_salto==42:
		Input.action_release("saltar")
	cuenta_salto+=1
	if (paso==8 or (paso in [2,3] and ruta[0]==630)) and not hielo and absf(x-n.get_node("Enemigo").position.x)<175:
		Input.action_press("hielo")
		hielo=true
	if n.get_node("Enemigo")._congelado>0 and not iluminado:
		iluminado=true
		print("HIELO ",x)
		foto("hielo")
	if paso==3 and ruta[0]==630 and suelo and x<1630:
		Input.action_press("saltar")
	if paso==6 and x>2990 and not v.efectos.nocturno:
		v.efectos.nocturno=true
		Input.action_press("alternar_luz")
	if paso==7 and x<3090 and v.efectos.nocturno:
		print("LUZ ",GameState.objeto_mano_sacado," noche ",v.efectos.noche)
		foto("noche")
		v.efectos.nocturno=false
	if paso==ruta.size():
		if cuenta_salto==2:
			Input.action_press("interactuar")
		if cuenta_salto==60 and DisplayServer.get_name()!="headless":
			panorama()
		if cuenta_salto==77 and DisplayServer.get_name()!="headless":
			v.camara.size = 9
			v.camara.position = Vector3(18,30,0)+v.camara.basis.z*14
			for i in 3:
				for k in 3:
					var modelo = v._modelo(v.mundo,["Obrador","Panal","Reina"][k],Vector3(1300+i*500,3030-k*200,0))
					modelo.rotation.y = deg_to_rad([0,38,90][i])
					if k==2:
						modelo.scale *= 2.4
			foto("familias")
		if cuenta_salto>100:
			print("FINAL ",n.estado.text," secreto ",n.secreto," guarda ",GameState.es_prueba_h0())
			get_tree().quit()
		return
	var dir := 1 if paso<=6 else -1
	var accion := "mover_derecha" if dir==1 else "mover_izquierda"
	if (ruta[paso]-x)*dir>0:
		Input.action_press(accion)
		return
	Input.action_release(accion)
	if not suelo:
		return
	print("TRAMO ",paso," ",j.position)
	if paso==3:
		foto("reina")
	if paso in [0,4,7,8,9,10] or (ruta[0]==620 and paso in [1,2,3,5]):
		if paso==2 and ruta[0]==620:
			foto("panales")
		Input.action_press("saltar")
	cuenta_salto=0
	paso+=1

var cuenta_salto := 100

func panorama() -> void:
	n.get_node("Interfaz").hide()
	v.set_process(false)
	v.camara.size = 21
	v.camara.position = Vector3(18,2,0)+v.camara.basis.z*14
	foto("general")
