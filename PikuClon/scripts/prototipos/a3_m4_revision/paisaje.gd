extends "res://scripts/prototipos/a3_m4_3/paisaje.gd"

var barreras44:=[null,null]
var abejas44:Array[Node3D]=[]
var carro44:Node3D
var placa44:Label3D


func _recorrido():
	super()
	# El arco del aliviadero ocupa el lugar de la antigua señal.
	for objeto in mundo.get_children():
		if objeto is Node3D and is_equal_approx(objeto.position.x,6910.) and (objeto is Label3D or objeto.position.z in [-76.,-65.]):
			objeto.hide()
	placa44=rotulo(11450,-1112,"Cable al molino")
	for cx in [15000,19000]:
		fisica(cx,649,1600,98,false)
		for lado in [-1,1]:
			fisica(cx+lado*700,0,50,2700,false)
		var repisas:Array=[[-250,455,242],[60,302,219],[367,154,258]] if cx==15000 else [[312,458,263],[32,311,192],[-284,174,219]]
		for par in repisas:
			fisica(cx+par[0],par[1]+13,par[2],26,true)
		rotulo(cx-510,351,"E  ·  Salir")
		lamina(cx if cx==15000 else cx+166,155 if cx==15000 else 257,-195,505,493,3,"ffab48" if cx==15000 else "b378ff")
		luz(cx,300,-30,"81faff" if cx==15000 else "c587ff",640,1.9)

func _personajes():
	super()
	_crear_guardiana()
	get_window().title="Piku Chispazo · A3-M4.5 · Valle del Colmenar"
	var lote:=preload("res://recursos/prototipos/a3_m4_revision/Interior.glb").instantiate()
	mundo.add_child(lote)
	for nodo in lote.find_children("*","MeshInstance3D",true,false):
		var clave:=str(nodo.name).get_slice("44",0)
		if clave.begins_with("Sala") or clave in ["Caparazon","Ala","Cuerno","Pata","Pupila","Ojo"]:
			nodo.hide()
			continue
		var base:=nodo.mesh.surface_get_material(0) as StandardMaterial3D
		var m:=_material_m35(preload("res://recursos/prototipos/a3_m4_4/secretos.gdshader"),0)
		m.set_shader_parameter("tono",base.albedo_color)
		m.set_shader_parameter("metal",clave in ["Bronce","Oro","Cuerno","Ala","Turquesa","Amatista"])
		m.set_shader_parameter("brillo",clave in ["Luz","Agua"])
		m.set_shader_parameter("interior",clave!="Agua")
		nodo.material_override=m
		nodo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if clave=="Agua":
			barreras44[0]=nodo
		elif clave=="Sello":
			barreras44[1]=nodo
	for cx in [15000,19000]:
		abejas44.append(_modelo(mundo,"Reina",lugar(cx+367 if cx==15000 else cx-284,90 if cx==15000 else 110,-8)))
	carro44=_grupo(mundo,Vector3.ZERO)
	for lado in [-1,1]:
		_pieza(carro44,Vector3(53*lado,82,-23),Vector3(6,174,7),"845129",true)
		_pieza(carro44,Vector3(53*lado,177,-13),Vector3(36,36,22),"ffc750")
	_pieza(carro44,Vector3(0,177,-34),Vector3(147,13,35),"894529",true)
	_pieza(carro44,Vector3(0,-7,4),Vector3(151,17,58),"c57637",true)
	_pieza(carro44,Vector3(0,0,26),Vector3(155,6,12),"ffda65",true)

func _process(dt):
	super(dt)
	_mover_fauna(dt)
	_animar_guardiana(dt)
	for i in 2:
		if barreras44[i]:
			barreras44[i].visible=not nivel.accesos44[i]
		abejas44[i].visible=not nivel.rescates44[i]
		abejas44[i].position.y=lugar(0,90 if i==0 else 110,-8).y+sin(tiempo*3.)*8.
		abejas44[i].rotation.y=sin(tiempo*2.)*.55
	var pie44:Vector2=jugador.position+Vector2.DOWN*38.
	carro44.position=lugar(pie44.x,pie44.y,-44) if nivel.cable44>0. else lugar(11450,-829,-44)
	placa44.text="E  ·  Molino" if nivel.piezas43()==3 else "Cable  ·  %d/3"%nivel.piezas43()
	insignia_m41.visible=not nivel.hablado_m41 or (nivel.estrella43 and not nivel.entrega44)
	insignia_m41.text="✓" if nivel.estrella43 else "!"
	if nivel.entrega44:
		estrella.show()
		estrella.position=lugar(243,409+sin(tiempo*3.)*6.,30)
		insignia_m41.hide()


const LUZ_REV={
	"Cristales":[preload("res://recursos/prototipos/a3_m4_revision/CristalesSol.png"),preload("res://recursos/prototipos/a3_m4_revision/CristalesLuna.png")],
	"Cimientos":[preload("res://recursos/prototipos/a3_m4_revision/CimientosSol.png"),preload("res://recursos/prototipos/a3_m4_revision/CimientosLuna.png")],
	"Guardiana":[preload("res://recursos/prototipos/a3_m4_revision/GuardianaSol.png"),preload("res://recursos/prototipos/a3_m4_revision/GuardianaLuna.png")],
	"Miel":[preload("res://recursos/prototipos/a3_m4_revision/MielSol.png"),preload("res://recursos/prototipos/a3_m4_revision/MielLuna.png")],
	"Fauna":[preload("res://recursos/prototipos/a3_m4_revision/FaunaSol.png"),preload("res://recursos/prototipos/a3_m4_revision/FaunaLuna.png")],
	"Oficios":[preload("res://recursos/prototipos/a3_m4_revision/OficiosSol.png"),preload("res://recursos/prototipos/a3_m4_revision/OficiosLuna.png")],
	"Ribera":[preload("res://recursos/prototipos/a3_m4_revision/RiberaSol.png"),preload("res://recursos/prototipos/a3_m4_revision/RiberaLuna.png")],
	"Ladera":[preload("res://recursos/prototipos/a3_m4_revision/LaderaSol.png"),preload("res://recursos/prototipos/a3_m4_revision/LaderaLuna.png")],
	"Taller":[preload("res://recursos/prototipos/a3_m4_revision/TallerSol.png"),preload("res://recursos/prototipos/a3_m4_revision/TallerLuna.png")],
	"Torre":[preload("res://recursos/prototipos/a3_m4_revision/TorreSol.png"),preload("res://recursos/prototipos/a3_m4_revision/TorreLuna.png")],
	"Salas":[preload("res://recursos/prototipos/a3_m4_revision/SalasSol.png"),preload("res://recursos/prototipos/a3_m4_revision/SalasLuna.png")]
}

func _ready():
	eje_lago42=6710.
	super()
	# Sustituir solo las piezas estáticas del prototipo integrado.
	for parte in mundo.find_children("*","MeshInstance3D",true,false):
		var nombre:=str(parte.name)
		if nombre.begins_with("MusgoR142"):
			var ribera:=parte.material_override as ShaderMaterial
			var color=ribera.get_shader_parameter("tono")
			ribera.shader=preload("res://recursos/prototipos/a3_m4_revision/orilla.gdshader")
			ribera.set_shader_parameter("tono",color)
			ribera.set_shader_parameter("ribera",true)
			ribera.set_shader_parameter("conifera",true)
		if nombre.begins_with("BovedaR2"):
			var mat:=parte.material_override as ShaderMaterial
			if not mat or not mat.shader:
				continue
			var tramo:="Ladera" if mat.shader.resource_path.ends_with("basalto.gdshader") else "Ribera"
			if tramo=="Ribera" and not mat.shader.resource_path.ends_with("boveda.gdshader"):
				continue
			mat.shader=preload("res://recursos/prototipos/a3_m4_revision/Ladera.gdshader") if tramo=="Ladera" else preload("res://recursos/prototipos/a3_m4_revision/Ribera.gdshader")
			mat.set_shader_parameter("horneado_sol",LUZ_REV[tramo][0])
			mat.set_shader_parameter("horneado_luna",LUZ_REV[tramo][1])
	_capa_rev("Taller",preload("res://recursos/prototipos/a3_m4_revision/Taller.glb"))
	_capa_rev("Torre",preload("res://recursos/prototipos/a3_m4_revision/Torre.glb"))
	_capa_rev("Salas",preload("res://recursos/prototipos/a3_m4_revision/Salas.glb"))
	_actores_rev("Miel",preload("res://recursos/prototipos/a3_m4_revision/Miel.glb"))
	_capa_rev("Oficios",preload("res://recursos/prototipos/a3_m4_revision/Oficios.glb"))
	_capa_rev("Cristales",preload("res://recursos/prototipos/a3_m4_revision/Cristales.glb"))
	_capa_rev("Cimientos",preload("res://recursos/prototipos/a3_m4_revision/Cimientos.glb"))
	_montar_fauna()
	_ambiente_rev()

func _capa_rev(id_rev:String,escena:PackedScene):
	var lote:=escena.instantiate()
	var anteriores:=mundo.find_children("*","MeshInstance3D",true,false)
	mundo.add_child(lote)
	for nuevo in lote.find_children("*","MeshInstance3D",true,false):
		var nombre:=str(nuevo.name).get_slice(".",0).get_slice("_",0)
		if id_rev in ["Taller","Torre","Cristales"]:
			for viejo in anteriores:
				if str(viejo.name).get_slice(".",0).get_slice("_",0)==nombre:
					viejo.hide()
		var base:=nuevo.mesh.surface_get_material(0) as StandardMaterial3D
		var mat:=_material_m35(preload("res://recursos/prototipos/a3_m4_revision/atlas.gdshader"),0)
		mat.set_shader_parameter("sol",LUZ_REV[id_rev][0])
		mat.set_shader_parameter("luna",LUZ_REV[id_rev][1])
		mat.set_shader_parameter("tono",base.albedo_color if base else Color("ad8058"))
		mat.set_shader_parameter("metal",nombre.contains("Oro") or nombre.contains("Bronce") or nombre.contains("Campana") or nombre.contains("Turquesa") or nombre.contains("Amatista"))
		nuevo.material_override=mat
		nuevo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _ambiente_rev():
	var superficie:=MeshInstance3D.new()
	var agua_rev:=PlaneMesh.new()
	agua_rev.size=Vector2(3100,1980)
	agua_rev.subdivide_width=185
	agua_rev.subdivide_depth=78
	superficie.mesh=agua_rev
	superficie.position=lugar(15000,634,12)+Vector3(0,0,990)
	superficie.material_override=_material_m35(preload("res://recursos/prototipos/a3_m4_revision/poza.gdshader"),2)
	superficie.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mundo.add_child(superficie)
	for i in 16:
		var x:=14400.+83.*i+31.*sin(i*7.)
		var z:=124.+81.*cos(i*13.4)
		var y:=634.+(z-12.)*sin(ANGULO)
		forma(x,y,58.+12.*sin(i),6,"42904b",z,false,47)
		if i%3==0:
			for j in 7:
				var a:=TAU*j/7.
				forma(x+11.*cos(a),y-6.+2.*sin(a),15,9,"ffcecb",z+10.*sin(a),false,12)
			gema(x,y-11.,z,10,9,"ffc445")
	for x in [6820,6840,6937,6970,14413,14635,14851,15112,15556,18410,18740,19595]:
		var y:=306. if x<7100 else 600.
		_sembrar_m33("helecho",x,y-12.,-96.,.82)
		_sembrar_m33("musgo",x+19,y-5.,-56.,.68)
	for x in [9090,9143,9282,9331]:
		_sembrar_m33("pasto",x,_altura43(x)-12.,-79.,.88)
	for i in 9:
		var dx:=sin(i*.76)*4.+i*2.
		gema(9202+dx,28+i*7.,-51,3.8,6.9,"d19e89")
	for x in [2280,3990,11450]:
		var h:=227 if x==2280 else (-851 if x==3990 else -829)
		for lado in [-1,1]:
			forma(x+lado*76,h-16,56,39,"6c5043",-132,true,71)
			forma(x+lado*76,h-37,48,9,"d5a548",-129,true,67)



func _actores_rev(id_rev:String,escena:PackedScene):
	var lote:=escena.instantiate()
	var piezas:=mundo.find_children("*","MeshInstance3D",true,false)
	for original in lote.find_children("*","MeshInstance3D",true,false):
		var clave:=str(original.name).get_slice(".",0).get_slice("_",0)
		var modelo:=original.mesh.duplicate() as ArrayMesh
		for i in modelo.get_surface_count():
			var base:=modelo.surface_get_material(i) as StandardMaterial3D
			var mat:=_material_m35(preload("res://recursos/prototipos/a3_m4_revision/atlas.gdshader"),0)
			mat.set_shader_parameter("sol",LUZ_REV[id_rev][0])
			mat.set_shader_parameter("luna",LUZ_REV[id_rev][1])
			mat.set_shader_parameter("tono",base.albedo_color if base else Color("ffc153"))
			mat.set_shader_parameter("metal",clave in ["Rueda41","Ala44","Cuerno44"])
			modelo.surface_set_material(i,mat)
		for pieza in piezas:
			if not mallas.has(clave) or pieza.mesh!=mallas[clave]:
				continue
			pieza.material_override=null
			pieza.mesh=modelo
	lote.free()

var fauna:Array[Dictionary]=[]
var contenedor_caja:Node3D

func _montar_fauna():
	caja42.hide()
	contenedor_caja=_grupo(mundo,Vector3.ZERO)
	for i in 3:
		var apoyo:=_grupo(mundo,Vector3.ZERO)
		var giro:=_grupo(apoyo,Vector3.ZERO)
		giro.scale=Vector3.ONE*.56
		giro.rotation.y=PI if i==1 else 0.
		var hielo:=_grupo(giro,Vector3.ZERO)
		for j in 6:
			var cristal:=_pieza(hielo,Vector3(-44+18*j,28,30),Vector3(26,53+14*sin(j*2.),22),"8ae8ff")
			cristal.rotation.z=.24*sin(j*3.7)
		hielo.hide()
		var modelo:=preload("res://recursos/prototipos/a3_m4_revision/Fauna.glb").instantiate()
		giro.add_child(modelo)
		var patas:Array[Node3D]=[]
		var tintes:Array[ShaderMaterial]=[]
		for pieza in modelo.find_children("*","MeshInstance3D",true,false):
			var clave:=str(pieza.name).get_slice("45",0)
			var es_caja:=clave in ["Marco","Liston","Nudo","Clavo"]
			if es_caja:
				if i>0:
					pieza.hide()
					continue
				pieza.reparent(contenedor_caja,false)
			var mat:=_material_m35(preload("res://recursos/prototipos/a3_m4_revision/atlas.gdshader"),0)
			var base:=pieza.mesh.surface_get_material(0) as StandardMaterial3D
			mat.set_shader_parameter("sol",LUZ_REV["Fauna"][0])
			mat.set_shader_parameter("luna",LUZ_REV["Fauna"][1])
			mat.set_shader_parameter("tono",base.albedo_color)
			mat.set_shader_parameter("metal",clave in ["Jade","Cuerno","Clavo"])
			pieza.material_override=mat
			if not es_caja:
				tintes.append(mat)
			if clave.begins_with("Pie"):
				patas.append(pieza)
		var contacto:=_sombra(apoyo,0,0,59,25)
		contacto.position=Vector3(0,1,1)
		fauna.append({"apoyo":apoyo,"giro":giro,"patas":patas,"hielo":hielo,"tintes":tintes})

func _mover_fauna(dt:float):
	if nivel.caja_fisica:
		contenedor_caja.position.x=nivel.caja_fisica.position.x-5920.
	for i in nivel.bichos.size():
		var b:Dictionary=nivel.bichos[i]
		if not b.vivo:
			continue
		var m:=fauna[i]
		var x:float=b.x
		var pend:=atan2(cota42("baja",x-20.)-cota42("baja",x+20.),40.*cos(ANGULO))
		m.apoyo.position=lugar(x,b.y,-9.)
		m.apoyo.rotation.z=pend
		m.giro.rotation.y=lerp_angle(m.giro.rotation.y,0. if b.sentido>0. else PI,1.-exp(-dt*12.))
		m.giro.position.y=absf(sin(b.fase))*1.15
		for j in m.patas.size():
			var ang:float=b.fase+PI*j
			m.patas[j].position=Vector3(4.5*sin(ang),4.*maxf(0.,cos(ang)),0.)
		m.hielo.visible=b.frio>0.
		for mat in m.tintes:
			mat.set_shader_parameter("congelado",b.frio>0.)

func derrotar(i:int):
	disipar(fauna[i].apoyo)

func disipar(grupo:Node3D):
	var anim:=create_tween()
	anim.tween_property(grupo,"scale",Vector3(1.24,.19,1.),.09)
	anim.tween_property(grupo,"scale",Vector3.ZERO,.14)
	anim.tween_callback(grupo.hide)
	for j in 8:
		var ang:=TAU*j/8.
		var destello:Node3D=gema(0,0,0,8,8,"ffe78d" if j%2 else "91f2d9")
		destello.position=grupo.position+Vector3(0,17,32)
		var particula:=create_tween().set_parallel(true)
		particula.tween_property(destello,"position",destello.position+Vector3(50*cos(ang),32+38*sin(ang),0),.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		particula.tween_property(destello,"scale",Vector3.ZERO,.36)
		particula.chain().tween_callback(destello.queue_free)

var guardiana:Node3D
var cuerpo_guardiana:Node3D
var alas_guardiana:Array[Node3D]=[]
var colores_guardiana:Array[ShaderMaterial]=[]
var aviso_guardiana:Label3D

func _crear_guardiana():
	guardiana=_grupo(mundo,lugar(11214,-904,10))
	cuerpo_guardiana=_grupo(guardiana,Vector3.ZERO)
	var modelo:=preload("res://recursos/prototipos/a3_m4_revision/Guardiana.glb").instantiate()
	cuerpo_guardiana.add_child(modelo)
	for pieza in modelo.find_children("*","MeshInstance3D",true,false):
		var clave:=str(pieza.name).get_slice("46",0)
		var mat:=_material_m35(preload("res://recursos/prototipos/a3_m4_revision/atlas.gdshader"),0)
		var base:=pieza.mesh.surface_get_material(0) as StandardMaterial3D
		mat.set_shader_parameter("sol",LUZ_REV["Guardiana"][0])
		mat.set_shader_parameter("luna",LUZ_REV["Guardiana"][1])
		mat.set_shader_parameter("tono",base.albedo_color)
		mat.set_shader_parameter("metal",clave.begins_with("Ala"))
		pieza.material_override=mat
		colores_guardiana.append(mat)
		if clave.begins_with("Ala"):
			var pivote:=_grupo(cuerpo_guardiana,Vector3(-8,14,0))
			pieza.reparent(pivote,false)
			pieza.position=-pivote.position
			alas_guardiana.append(pivote)
	aviso_guardiana=rotulo(0,0,"!")
	aviso_guardiana.modulate=Color("ff4934")
	aviso_guardiana.font_size=68
	aviso_guardiana.hide()

func _animar_guardiana(dt:float):
	var alerta:bool=nivel.vuelo_abeja==nivel.Vuelo.AVISO and nivel.frio_abeja<=0.
	aviso_guardiana.visible=alerta
	if nivel.vuelo_abeja==nivel.Vuelo.DERROTADA:
		return
	var p:Vector2=nivel.centro_abeja
	guardiana.position=lugar(p.x,p.y,12)
	aviso_guardiana.position=lugar(p.x,p.y-77.,35)
	cuerpo_guardiana.rotation.y=lerp_angle(cuerpo_guardiana.rotation.y,0. if nivel.rumbo_abeja>0. else PI,1.-exp(-dt*17.))
	guardiana.rotation.z=lerp_angle(guardiana.rotation.z,-.37*nivel.rumbo_abeja if nivel.vuelo_abeja==nivel.Vuelo.PICADO else .07*sin(tiempo*5.),1.-exp(-dt*14.))
	for i in alas_guardiana.size():
		var sentido:=1. if i==0 else -1.
		alas_guardiana[i].rotation.x=sentido*(.47+.66*sin(tiempo*(84. if alerta else 57.))) if nivel.frio_abeja<=0. else .34*sentido
		alas_guardiana[i].rotation.z=.34+.14*sentido
	for mat in colores_guardiana:
		mat.set_shader_parameter("congelado",nivel.frio_abeja>0.)
