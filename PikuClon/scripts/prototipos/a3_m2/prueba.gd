extends Node
var f:=0
@onready var n=get_parent()
@onready var j=n.jugador
func foto(id):
	if DisplayServer.get_name()=="headless":
		return
	await RenderingServer.frame_post_draw
	get_viewport().get_texture().get_image().save_png("res://docs/prototipos/flujo/evidencias/A3-M2-R2-"+id+".png")
var aire:=0
var extremo:=0.0
var max_gap:=0.0
func escalera():
	var rodada:bool="rodar" in OS.get_cmdline_user_args()
	var giro:=122 if rodada else 177
	if f==8:
		Input.action_press("mover_derecha")
		if rodada: Input.action_press("agacharse")
	if f==giro:
		Input.action_release("mover_derecha")
		Input.action_press("mover_izquierda")
	extremo=maxf(extremo,j.position.x)
	if j.position.x>400 and j.position.x<960:
		var gap:float=j.position.y+38-n.get_node("Pradera").baja(j.position.x)
		max_gap=maxf(max_gap,gap)
		if not j.is_on_floor(): aire+=1
	if f==giro+304:
		print("ESCALERA ",j.position," alcance ",extremo," sin apoyo ",aire," penetracion ",max_gap)
		get_tree().quit()

func _physics_process(_dt):
	f+=1
	if "escalera" in OS.get_cmdline_user_args():
		escalera()
		return
	var alta:bool="alta" in OS.get_cmdline_user_args()
	if f%60==0:
		print(f," ",j.position," ",j.is_on_floor()," ",n.hallada," ",n.cima)
	if alta and f>805 and f<942:
		if j.is_on_floor():
			Input.action_press("saltar")
		elif j.velocity.y>0:
			Input.action_release("saltar")
	match f:
		20: foto("salida")
		25: Input.action_press("mover_derecha")
		30:
			if alta: Input.action_press("saltar")
		65: Input.action_release("saltar")
		89: foto("escalones" if not alta else "mirador")
		158: foto("puente" if alta else "rio")
		194:
			n.get_node("Pradera").efectos.nocturno=not n.get_node("Pradera").efectos.nocturno
		242: foto("luna" if alta else "noche")
		280:
			if not alta: Input.action_press("saltar")
		314: Input.action_release("saltar")
		343: foto("molino" if alta else "cueva")
		430: Input.action_release("mover_derecha")
		470: Input.action_press("interactuar")
		475: Input.action_release("interactuar")
		565: Input.action_press("mover_izquierda")
		633:
			if alta: Input.action_press("saltar")
		667: Input.action_release("saltar")
		705: n.get_node("Pradera").efectos.nocturno=not n.get_node("Pradera").efectos.nocturno
		1020:
			print("FINAL ",j.position," ",n.hallada," ",n.cima)
			get_tree().quit()
