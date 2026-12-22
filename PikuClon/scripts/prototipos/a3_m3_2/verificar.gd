extends "res://scripts/prototipos/a3_m2/prueba.gd"

func foto(id):
	if DisplayServer.get_name()=="headless" or id in ["mirador","molino"]:
		return
	await RenderingServer.frame_post_draw
	var ruta="res://docs/prototipos/flujo/evidencias/A3-M3-2-"+id+".png"
	var resultado=get_viewport().get_texture().get_image().save_png(ruta)
	print("CAPTURA ",id," ",resultado," noche=",n.get_node("Pradera").efectos.noche)

func _physics_process(dt):
	if "casa" in OS.get_cmdline_user_args():
		f+=1
		match f:
			20: foto("casa")
			25: n.get_node("Pradera").efectos.nocturno=true
			100: foto("casa-luna")
			105: get_tree().quit()
		return
	super(dt)
	if f==222:
		foto("transicion")

