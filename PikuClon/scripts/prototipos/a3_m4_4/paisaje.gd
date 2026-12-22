extends "res://scripts/prototipos/a3_m4_3/paisaje.gd"

var bicho44:Node3D
var hielo44:Node3D
var barreras44:=[null,null]
var abejas44:Array[Node3D]=[]
var carro44:Node3D
var placa44:Label3D
var esmaltes44:Array[ShaderMaterial]=[]

func _recorrido():
	super()
	# El arco del aliviadero ocupa el lugar de la antigua señal.
	for objeto in mundo.get_children():
		if objeto is Node3D and is_equal_approx(objeto.position.x,6910.) and (objeto is Label3D or objeto.position.z in [-76.,-65.]):
			objeto.hide()
	rotulo(6880,48,"F  ·  Aliviadero")
	rotulo(9210,-151,"Q  ·  Eco")
	placa44=rotulo(11450,-1112,"Cable al molino")
	for cx in [15000,19000]:
		fisica(cx,649,1600,98,false)
		for lado in [-1,1]:
			fisica(cx+lado*700,0,50,2700,false)
		for par in [[-238,456],[54,302],[365,152]]:
			fisica(cx+par[0],par[1]+13,237,26,true)
		rotulo(cx-510,351,"E  ·  Salir")
		lamina(cx,151,-130,510,495,3,"ffab48")
		for dx in [-370,368]:
			lamina(cx+dx,81,-170,255,255,3,"ffb550")

func _personajes():
	super()
	get_window().title="Piku Chispazo · A3-M4.4 · Los secretos del Colmenar"
	var lote:=preload("res://recursos/prototipos/a3_m4_4/Secretos.glb").instantiate()
	mundo.add_child(lote)
	bicho44=_grupo(mundo,Vector3.ZERO)
	for nodo in lote.find_children("*","MeshInstance3D",true,false):
		var clave:=str(nodo.name).get_slice("44",0)
		var base:=nodo.mesh.surface_get_material(0) as StandardMaterial3D
		var m:=_material_m35(preload("res://recursos/prototipos/a3_m4_4/secretos.gdshader"),0)
		m.set_shader_parameter("tono",base.albedo_color)
		m.set_shader_parameter("metal",clave in ["Bronce","Oro","Cuerno","Ala","Turquesa","Amatista"])
		m.set_shader_parameter("brillo",clave in ["Luz","Agua"])
		m.set_shader_parameter("interior",clave!="Agua")
		nodo.material_override=m
		nodo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if clave in ["Caparazon","Ala","Cuerno","Pata","Pupila","Ojo"]:
			nodo.reparent(bicho44,false)
			esmaltes44.append(m)
		elif clave=="Agua":
			barreras44[0]=nodo
		elif clave=="Sello":
			barreras44[1]=nodo
	for cx in [15000,19000]:
		abejas44.append(_modelo(mundo,"Reina",lugar(cx+365,87,-8)))
	hielo44=_grupo(mundo,Vector3.ZERO)
	for i in 7:
		var cristal:=_pieza(hielo44,Vector3(-57+19*i,25,28),Vector3(24,56+25*sin(i*2.),22),"8ae8ff")
		cristal.rotation.z=.38*sin(i*3.7)
	carro44=_grupo(mundo,Vector3.ZERO)
	for lado in [-1,1]:
		_pieza(carro44,Vector3(53*lado,82,-23),Vector3(6,174,7),"845129",true)
		_pieza(carro44,Vector3(53*lado,177,-13),Vector3(36,36,22),"ffc750")
	_pieza(carro44,Vector3(0,177,-34),Vector3(147,13,35),"894529",true)
	_pieza(carro44,Vector3(0,-7,4),Vector3(151,17,58),"c57637",true)
	_pieza(carro44,Vector3(0,0,26),Vector3(155,6,12),"ffda65",true)

func _process(dt):
	super(dt)
	var pos:Vector2=nivel.bicho_pos44
	bicho44.position=lugar(pos.x,pos.y+35.-absf(sin(nivel.paso44*9.))*4.,-15)
	bicho44.rotation.y=lerp_angle(bicho44.rotation.y,0. if cos(nivel.paso44)>0. else PI,1.-exp(-dt*9.))
	hielo44.position=bicho44.position
	hielo44.visible=nivel.frio44>0.
	for m in esmaltes44:
		m.set_shader_parameter("congelado",hielo44.visible)
	for i in 2:
		if barreras44[i]:
			barreras44[i].visible=not nivel.accesos44[i]
		abejas44[i].visible=not nivel.rescates44[i]
		abejas44[i].position.y=lugar(0,85,-8).y+sin(tiempo*3.)*8.
		abejas44[i].rotation.y=sin(tiempo*2.)*.55
	var pie44:Vector2=jugador.position+Vector2.DOWN*38.
	carro44.position=lugar(pie44.x,pie44.y,-44) if nivel.cable44>0. else lugar(11450,-829,-44)
	placa44.text="E  ·  Molino" if nivel.piezas43()==3 else "Cable  ·  %d/3"%nivel.piezas43()
	if nivel.entrega44:
		estrella.show()
		estrella.position=lugar(243,409+sin(tiempo*3.)*6.,30)
		insignia_m41.hide()
