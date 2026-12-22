extends Node
## Sólo se instancia con -- --a2 lote. Las entradas se aplican al final del paso.
const LOTES = {
	"luces": [[7,"alternar_luz"],[25,KEY_N],[86,KEY_O],[119,"alternar_luz"],[133,KEY_N],[169,"alternar_luz"]],
	"magia": [[8,"mover_derecha",65],[78,"grito"],[132,"hielo"]],
	"tal": [[8,"mover_derecha",110],[78,"talisman"]],
	"aire": [[8,"saltar",15],[25,"saltar",15],[44,"saltar",14],[69,"patada"]],
	"choque": [[10,"mover_derecha",96],[109,"patada"]],
	"mano": [[10,KEY_O],[32,"alternar_luz"],[42,"alternar_luz"],[63,KEY_O]],
	"apoyo": [[10,"saltar",36],[83,"mover_derecha",350],[167,"saltar",27],[196,"saltar",23],[266,"agacharse",157]],
	"vistas": [[5,KEY_1],[9,KEY_2],[13,KEY_3],[17,KEY_0]],
	"pasos": [[15,"mover_derecha",40],[55,"mover_izquierda",47],[122,"saltar",4],[172,"saltar",38],[235,"patada"],[258,"mover_derecha",43],[264,"agacharse",26]],
	"bloqueo": [[10,KEY_B],[15,"grito"],[15,"hielo"],[15,"alternar_luz"],[15,"talisman"],[20,"saltar",14],[37,"saltar"],[39,"patada"]],
	"vuelo": [[10,"saltar",16],[29,"saltar",16],[48,"saltar",15],[72,"patada"]],
	"mision": [[10,"mover_derecha",50],[63,"mover_izquierda",82],[162,"interactuar"]],
	"defensa": [[8,"alternar_luz"],[27,"alternar_luz"],[30,"mover_derecha",66],[100,"grito"],[120,"hielo"],[130,"talisman"]],
	"golpe": [[10,"mover_derecha",96],[109,"patada"],[155,"mover_derecha",66]],
	"escudo": [[10,"mover_derecha",108],[91,"talisman"]],
	"contacto": [[10,"mover_derecha",108]]
}
const FOTOS = {
	"luces":[22,78,100,116,130,189],
	"magia":[89,98,143,153,181],
	"tal":[101,114,118,129],
	"aire":[35,57,79,86,109],
	"choque":[113,119],
	"mano":[8,25,38,55,80],
	"apoyo":[65,68,70,78,194,228,246,260,300,415,445],
	"vistas":[7,11,15,21],
	"pasos":[12,18,23,41,57,60,62,65,68,72,88,105,116,125,137,148,155,175,199,218,227,239,274,286,300,318],
	"bloqueo":[18,38,43,78],
	"vuelo":[15,34,53,76,84,150],
	"mision":[52,60,150,170],
	"defensa":[18,29,106,125,129,138,155,395],
	"golpe":[107,112,162,210],
	"escudo":[100,116,145,410,457],
	"contacto":[109,114,117,124,141,206]
}
var f := 0
var lote := OS.get_cmdline_user_args()[-1]
var error := 0.0
@onready var nivel = get_parent()
@onready var j = nivel.jugador
@onready var v = nivel.get_node("Pradera")
@onready var a = v.piku
@onready var e = nivel.get_node("Enemigo")

func _ready() -> void:
	process_priority = 100
	j._sistema_patada.patada_impactada.connect(func(_o,_p,t,_i): print("IMPACTO ",t," ",f))
	print("A2 ",lote," guarda=",GameState.es_prueba_h0()," huesos=",a.rig.get_bone_count()," superficies=",a.piel.mesh.get_surface_count()," vidas=",GameState.vidas)

func _process(_dt: float) -> void:
	f += 1
	for evento in LOTES[lote]:
		if f == evento[0]:
			if evento[1] is String:
				Input.action_press(evento[1])
			else:
				for pulsado in [true,false]:
					var k := InputEventKey.new()
					k.keycode = evento[1]
					k.pressed = pulsado
					Input.parse_input_event(k)
		elif evento[1] is String and f == evento[0]+(evento[2] if evento.size()>2 else 1):
			Input.action_release(evento[1])
	if not v.vista and j.pierna_izq.visible:
		for lado in ["I","D"]:
			var linea: Line2D = j.pierna_izq if lado == "I" else j.pierna_der
			for i in 3:
				var pos: Vector3 = a.rig.get_bone_global_pose(a.indices[["Cadera","Rodilla","Pie"][i]+lado]).origin
				var real: Vector2 = v.camara.unproject_position(a.rig.to_global(pos))
				var ref := linea.get_global_transform_with_canvas()*linea.points[i]
				error = maxf(error,real.distance_to(ref))
	if f in FOTOS[lote]:
		var px: Vector2 = v.camara.unproject_position(a.to_global(Vector3.UP*38))
		print(f," px=",px.round()," xy=",j.position.round()," v=",j.velocity.round()," yaw=",snappedf(rad_to_deg(a.giro),0.1)," escala=",j.torso.scale.snapped(Vector2.ONE*0.001)," salto=",j._saltos_usados," roll=",j.en_bolita," kick=",j._patada_activa_tipo," anim=",snappedf(j.temporizador_anim_patada,0.01)," QFTL=",[j._cd_grito>0,j._cd_hielo>0,a.burbuja.visible,a.lampara.visible]," antorcha=",a.antorcha.visible," rival=",[e._aturdido>0,e._congelado>0]," vidas=",GameState.vidas," inv=",snappedf(j._invulnerable,0.01)," emocion=",snappedf(a.emocion,0.01)," vista=",v.vista)
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png(OS.get_environment("TEMP")+"/A2-"+lote+str(f)+".png")
	if f > FOTOS[lote][-1]+1:
		print("Error máximo proyectado (px) ",error)
		get_tree().quit()


