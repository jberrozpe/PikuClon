extends "res://scripts/prototipos/a3_m2/paisaje.gd"

var terreno:=ShaderMaterial.new()
var obrador:=ShaderMaterial.new()

# Sustituye la sección anterior y su cinta plana, conservando el resto del valle.
func sendero(_a:int,_b:int,_superior:bool):
	pass

func _paisaje():
	super()
	for hijo in mundo.get_children():
		if hijo is MeshInstance3D and hijo.mesh==mallas["Ribera"]:
			hijo.free()
		elif hijo is MeshInstance3D and hijo.mesh==mallas["Obrador"]:
			# Misma geometría y transformación, con UV propias para la luz de Cycles.
			var escena:=preload("res://recursos/prototipos/a3_m3_2/Obrador.glb").instantiate()
			hijo.mesh=escena.find_children("*","MeshInstance3D",true,false)[0].mesh
			escena.free()
			obrador.shader=preload("res://recursos/prototipos/a3_m3_2/suelo.gdshader")
			obrador.set_shader_parameter("sol",preload("res://recursos/prototipos/a3_m3_2/CasaSol.png"))
			obrador.set_shader_parameter("luna",preload("res://recursos/prototipos/a3_m3_2/CasaLuna.png"))
			obrador.set_shader_parameter("rugosidad_visual",0.0)
			hijo.material_override=obrador
	terreno.shader=preload("res://recursos/prototipos/a3_m3_2/suelo.gdshader")
	terreno.set_shader_parameter("sol",preload("res://recursos/prototipos/a3_m3_2/Sol.png"))
	terreno.set_shader_parameter("luna",preload("res://recursos/prototipos/a3_m3_2/Luna.png"))
	var lote:=preload("res://recursos/prototipos/a3_m3_2/Terrazas.glb").instantiate()
	mundo.add_child(lote)
	for seccion in lote.find_children("*","MeshInstance3D",true,false):
		seccion.material_override=terreno

	# Dos estribos que reciben el arco. Las cotas siguen en píxeles del plano.
	for p in [[750,561,0.94,0.22],[1272,558,0.97,-0.5]]:
		var piedra:=_modelo(mundo,"Piedra",lugar(p[0],p[1],-54))
		piedra.scale=Vector3(p[2],1.61,1.0)
		piedra.rotation.y=p[3]
	var espolon:=_modelo(mundo,"Piedra",lugar(730,705,-141))
	espolon.scale=Vector3(1.38,3.24,1.65)
	espolon.rotation.z=-0.14
	var mata:=_modelo(mundo,"Helecho",lugar(775,685,-75))
	mata.scale*=0.76
	for p in [[365,569,0.44],[492,609,0.30],[627,646,0.34],[889,763,0.39],[1450,763,0.35],[1805,724,0.4]]:
		var hierba:=_modelo(mundo,"Helecho",lugar(p[0],p[1],-95))
		hierba.scale*=p[2]
	for x in [142,214,349,596,753,956,1072,1308,1365,1553,1630,1830,1960,2120]:
		var y:=baja(x)
		for j in 7:
			var u:float=x+j*3
			var h:=7.0+4.0*sin(u*.81)
			forma(u,y+4-h*.45,3,h,"99cb35" if j%2 else "b1da44",58,false,4).rotation.z=cos(j)*0.43

func _process(dt):
	super(dt)
	terreno.set_shader_parameter("mezcla",efectos.noche)
	obrador.set_shader_parameter("mezcla",efectos.noche)
