extends "res://scripts/prototipos/a3_m4_1/valle.gd"

const RUTAS42 = {"alta":[[2230,227],[2410,227],[2820,4],[2960,4],[3450,-283],[3600,-283],[3890,-446],[4050,-446],[4560,-159],[4700,-159],[5180,119],[5330,119],[5690,306],[6770,306]],"baja":[[2308,721],[2450,721],[3040,1045],[3190,1045],[3750,1340],[3970,1340],[4510,1610],[4990,1610],[5480,1350],[5700,1350],[6140,1110],[6770,1110]],"repisas":[[3190,-316,176],[3355,-469,194],[3540,-607,174],[3745,-742,215],[3980,-851,274],[4200,-696,167],[4370,-511,155],[4550,-344,174],[3680,1120,195],[3900,985,216],[4130,1100,190],[5240,1207,163],[5430,1074,177]]}
const NORIA42 := Vector2(6060,242)
const TALLER42 := Vector2(4750,1548)
const NIDO42 := Vector2(3980,-903)
var palas42: Array[Node3D] = []
var premios42: Array[Node3D] = []
var caja42: Node3D
var eje_lago42:=6580.
var elevador42: Node3D
var poleas_r2: Array[Node3D]=[]
var cuerdas_r2: Array[Node3D]=[]
var cesta_r2: Node3D
var suelo_r1 := ShaderMaterial.new()

func cota42(tramo: String, x: float) -> float:
	var puntos: Array = RUTAS42[tramo]
	for i in range(1,puntos.size()):
		var a: Array = puntos[i-1]
		var b: Array = puntos[i]
		if x<=b[0]:
			return lerpf(a[1],b[1],clampf((x-a[0])/(b[0]-a[0]),0.,1.))
	return puntos.back()[1]

func fisica(x,y,w,h,unica=true,angulo=0.0):
	# Solo se retira el cierre provisional oriental de la muestra de M3.
	if x==2252 and w==44 and h==2200:
		return null
	return super(x,y,w,h,unica,angulo)

func _suelo42(tramo: String):
	var perfil := PackedVector2Array()
	for par in RUTAS42[tramo]:
		perfil.append(Vector2(par[0],par[1]))
	var poligono := perfil.duplicate()
	for i in range(perfil.size()-1,-1,-1):
		poligono.append(perfil[i]+Vector2.DOWN*32.)
	var cuerpo42 := StaticBody2D.new()
	var forma42 := CollisionPolygon2D.new()
	forma42.polygon = poligono
	cuerpo42.add_child(forma42)
	nivel.add_child.call_deferred(cuerpo42)

func _recorrido():
	super()
	_suelo42("alta")
	_suelo42("baja")
	fisica(6790,402,40,4400,false)
	for par in RUTAS42.repisas:
		fisica(par[0],par[1]+7,par[2],14,true)
	rotulo(2610,-1,"Cumbres  →")
	rotulo(2610,720,"Taller  →")
	_torre_r2(eje_lago42,306.,1110.,true)
	_torre_r2(2100.,227.,721.,false)

func _paisaje():
	super()
	suelo_r1.shader=preload("res://recursos/prototipos/a3_m4_2/suelo_r2.gdshader")
	suelo_r1.set_shader_parameter("sol",preload("res://recursos/prototipos/a3_m4_2/SolR1.png"))
	suelo_r1.set_shader_parameter("luna",preload("res://recursos/prototipos/a3_m4_2/LunaR1.png"))
	# El mismo material y las ocho posiciones de roca se conservan en el cauce continuo.
	var corriente: ShaderMaterial
	for parte in mundo.find_children("*","MeshInstance3D",true,false):
		if str(parte.name).begins_with("Terraza2") or str(parte.name).begins_with("Fondo36"):
			parte.hide()
		var agua := parte.material_override as ShaderMaterial
		if agua and agua.shader==RIO_M35 and not agua.get_shader_parameter("poza"):
			var piedras = agua.get_shader_parameter("piedras")
			corriente=agua
			corriente.shader=preload("res://recursos/prototipos/a3_m4_2/rio.gdshader")
			corriente.set_shader_parameter("piedras",piedras)
			corriente.set_shader_parameter("poza",false)
			parte.hide()
	var fondo_lago:=MeshInstance3D.new()
	var corte:=QuadMesh.new()
	corte.size=Vector2(986,198)
	fondo_lago.mesh=corte
	fondo_lago.position=lugar(6060,459,-123)
	fondo_lago.material_override=_material_m35(preload("res://recursos/prototipos/a3_m4_2/profundidad.gdshader"),0)
	fondo_lago.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mundo.add_child(fondo_lago)
	var ampliacion := preload("res://recursos/prototipos/a3_m4_2/CumbresR2.glb").instantiate()
	mundo.add_child(ampliacion)
	for nodo in ampliacion.find_children("*","MeshInstance3D",true,false):
		var clave := str(nodo.name).get_slice(".",0)
		if clave.contains("_0") and not clave.begins_with("CornisaR1"):
			clave=clave.get_slice("_",0)
		if clave.begins_with("BovedaR2"):
			nodo.material_override=_material_m35(preload("res://recursos/prototipos/a3_m4_2/boveda.gdshader"),0)
			continue
		if clave.ends_with("36"):
			var pigmento := nodo.mesh.surface_get_material(0) as StandardMaterial3D
			var mineral := _material_m35(RELIEVE_M36,0)
			mineral.set_shader_parameter("pigmento",pigmento.albedo_color)
			mineral.set_shader_parameter("mineral",clave in ["Jade36","Lila36","Cristal36"])
			mineral.set_shader_parameter("sombrero",clave in ["Seta36","Malva36"])
			mineral.set_shader_parameter("luminiscencia",.83 if clave in ["Polen36","Puntas36"] else (.26 if clave=="Laminas36" else .0))
			paredes_m36.append(mineral)
			nodo.material_override=mineral
			continue
		if clave.begins_with("CornisaR1"):
			nodo.material_override=suelo_r1
			continue
		if clave.begins_with("RioR1"):
			nodo.material_override=corriente
			nodo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			continue
		var rotor: bool = clave in ["Noria42","Palas42","Aro42"]
		if rotor:
			palas42.append(nodo)
		if clave=="Cabina42":
			elevador42=nodo
		if clave=="Lago42":
			nodo.material_override=_material_m35(preload("res://recursos/prototipos/a3_m4_2/lago.gdshader"),0)
		else:
			var base := nodo.mesh.surface_get_material(0) as StandardMaterial3D
			var mat := _material_m35(preload("res://recursos/prototipos/a3_m4_2/ladera.gdshader"),0)
			mat.set_shader_parameter("tono",base.albedo_color if base else Color("85716a"))
			mat.set_shader_parameter("rotor",rotor)
			mat.set_shader_parameter("nevado",clave=="Nieve42")
			mat.set_shader_parameter("ribera",clave in ["Pizarra42","MusgoR142"])
			mat.set_shader_parameter("conifera",clave in ["Pinos42","Brote42","MusgoR142"])
			mat.set_shader_parameter("roca",clave in ["Pizarra42","Arcilla42","Caliza42","Roca42","Gruta42"])
			mat.set_shader_parameter("emision",.72 if clave in ["Veta42","Luz42"] else .0)
			nodo.material_override=mat
		nodo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for x in [2500,2630,2822,2900,3025,3170,3230,4660,4790,4940,5120,5200,5380,5560,5650,6670]:
		var y := cota42("alta",x)
		_sembrar_m33("helecho",x,y-8,-147,.76)
		_sembrar_m33("pasto",x+12,cota42("alta",x+12),-46,.68)
		_sembrar_m33("amapolas" if x%3 else "margaritas",x-27,cota42("alta",x-27)-6,-88,.75)
	for x in [2505,2890,3250,3570,3940,4290,4570,5030,5580,5920,6300]:
		var y := cota42("baja",x)
		var farol: Node3D = gema(x,y-153,-102,25,38,"ffcf58")
		farol.rotation.z=.12
		forma(x,y-172,34,10,"9f502c",-101,false,25)
		forma(x,y-338,5,340,"704129",-152)
		forma(x,y-174,16,14,"ffb140",-84,false,12)
		forma(x,y-134,22,7,"813d27",-93,false,17)
		for lado in [-1,1]:
			forma(x+lado*12,y-153,3,33,"854322",-87,false,4)
		lamina(x,y-153,-37,260,260,3,"ff9c34")
		luz(x,y-147,-32,"ffaa49",293,1.65)
	# Cornisas erosionadas y pequeños grupos de vegetación en la boca de la galería.
	var roca42 := _extraer(ESTRATO)
	for i in [0,3,7,10,14,17,21,24,31]:
		var x: float = 2440.+i*126.+19.*sin(i*4.8)
		if x>5690. and x<6480.:
			continue
		var bloque := MeshInstance3D.new()
		bloque.mesh=roca42
		bloque.material_override=material_rocas_m33
		bloque.position=lugar(x,cota42("baja",x)-15,-185)
		bloque.scale=Vector3(.68+.28*cos(i),1.08+.55*sin(i*1.9),.77)
		bloque.rotation.y=sin(i*3.7)*.8
		mundo.add_child(bloque)
		_sembrar_m33("musgo",x+5.,cota42("baja",x)-17.,-111.,.86)
		if i%3==1:
			_sembrar_m33("helecho",x-31.,cota42("baja",x-31.)-10.,-83.,.59)
	# Encuentro entre camino de tierra y tablero.
	for x in [5665,5692,6431,6458]:
		forma(x,315,30,20,"d38a46",-83,true,155)
		forma(x,348,24,94,"834529",-20,true,28)
	for x in [5590,5630,5660,6440,6490]:
		var apoyo:=MeshInstance3D.new()
		apoyo.mesh=roca42
		apoyo.material_override=material_rocas_m33
		apoyo.position=lugar(x,402,-103)
		apoyo.scale=Vector3(.82,1.31,1.65)
		mundo.add_child(apoyo)
	for x in [2670,3100,3460,3710,4030,4510,4890,5320,5770,6190,6680]:
		var y:=cota42("baja",x)
		for j in 3:
			var saliente:=MeshInstance3D.new()
			saliente.mesh=roca42
			saliente.material_override=material_rocas_m33
			saliente.position=lugar(x+j*57,y-21-j*8,-277-j*21)
			saliente.rotation.y=sin(x+j)*.58
			saliente.scale=Vector3(1.02,1.48+.65*cos(j+x),1.19)
			mundo.add_child(saliente)
	for x in [4710,4830,6000,eje_lago42]:
		var y := 1490 if x<5000 else 207
		luz(x,y,-67,"ffc45e",328,1.44)
		lamina(x,y,-52,207,206,3,"ffbe42")

	_orillas_r1()

func _orillas_r1():
	var azar := RandomNumberGenerator.new()
	azar.seed=421
	var canto := _extraer(CAUCE)
	var roca_musgo := _extraer(CORNISA)
	# Agrupaciones rotas, con zonas de descanso en los cambios de pendiente.
	for ini in [2397,2580,2750,2940,3190,4650,4890,5010,5330,5530,6490,6690]:
		var x: float=ini
		for i in azar.randi_range(3,6):
			var u:=x+azar.randf_range(-32.,35.)
			var roca := MeshInstance3D.new()
			roca.mesh=roca_musgo if i==0 else canto
			roca.material_override=material_rocas_m33
			roca.position=lugar(u,cota42("alta",u)-18.,-207.-i*11.)
			roca.scale*=azar.randf_range(.32,.91)
			roca.rotation.y=azar.randf_range(-.54,.56)
			mundo.add_child(roca)
			_sembrar_m33("pasto",u,cota42("alta",u)+2.,-51.,azar.randf_range(.23,.48))
		_sembrar_m33("zarza",x+19.,cota42("alta",x+19.)-22.,-234.,.7)
		_sembrar_m33("musgo",x-18.,cota42("alta",x-18.)+3.,-41.,.68)
	for x in [2490,2980,4810,5290,5480,6670]:
		_sembrar_m33("mandarino" if x%3 else "naranjo",x,cota42("alta",x)-21.,-315.,.49)
	for x in range(2390,4650,84):
		var y:=cota42("baja",x)
		var piedra := MeshInstance3D.new()
		piedra.mesh=canto
		piedra.material_override=material_rocas_m33
		piedra.position=lugar(x,y+128.,148.)
		piedra.rotation.y=azar.randf_range(-.6,.6)
		piedra.scale*=azar.randf_range(.42,1.14)
		mundo.add_child(piedra)
		_sembrar_m33("pasto",x,y+3.,58.,azar.randf_range(.22,.42))
	for z in range(-540,201,78):
		for sentido in [-1,1]:
			var x: float=6018.+sentido*((854.+122.*cos(z*.006)+67.*sin(z*.013))*.5+41.)
			var y:=570.-225.*cos(ANGULO)+z*sin(ANGULO)
			_sembrar_m33("pasto",x,y,z,azar.randf_range(.6,1.36))
			if z%3==0:
				_sembrar_m33("margaritas",x+8.,y,z,.66)

func _personajes():
	super()
	get_window().title="Piku Chispazo · A3-M4.2 · Las cumbres y el lago · R2"
	for posicion in [NORIA42,TALLER42,NIDO42]:
		var modelo := _modelo(mundo,"Reina" if posicion==NIDO42 else "Rueda41",lugar(posicion.x,posicion.y,18))
		premios42.append(modelo)
	caja42=_modelo(mundo,"Caja",lugar(5920,306,-15))
	caja42.scale*=.79

func _process(dt):
	super(dt)
	suelo_r1.set_shader_parameter("mezcla",efectos.noche)
	var centro: Vector2=jugador.get_node("Camera2D").get_screen_center_position()
	alpes.position.x+=maxf(0.,centro.x-1850.)*.26
	alpes.position.y=lugar(1115,275,-1960).y+clampf((420.-centro.y)*.77,-1010.,1080.)
	alpes.scale.x=maxf(alpes.scale.x,1.23)
	alpes.scale.y=1.28
	for pala42 in palas42:
		if not nivel.freno42:
			pala42.rotation.z-=dt*.58
	for i in premios42.size():
		var p: Vector2=[NORIA42,TALLER42,NIDO42][i]
		premios42[i].visible=not nivel.hallazgos42[i]
		premios42[i].position=lugar(p.x,p.y+5*sin(tiempo*3.+i),18)
		premios42[i].rotation.y=.34*sin(tiempo*2.7)
		if i<2:
			premios42[i].rotation.z=tiempo*.66
	if elevador42:
		var y: float=nivel.cota_cabina_r2
		elevador42.position=lugar(eje_lago42,y,0)
		for s in 2:
			var cable:=cuerdas_r2[s]
			cable.position=lugar(eje_lago42+(-79 if s==0 else 79),(138+y)*.5,35)
			cable.scale.y=(y-138.)/cos(ANGULO)
			poleas_r2[s].rotation.z=y/22.
	cesta.hide()
	var altura_cesta: float=jugador.position.y+38. if nivel.traslado>0. else (227. if jugador.position.y<400. else 721.)
	cesta_r2.position=lugar(2100.,altura_cesta,0.)

func _torre_r2(x:float,arriba:float,abajo:float,grande:bool):
	var inicio:=arriba-168.
	var mitad:float=(inicio+abajo)*.5
	var cabina:=_grupo(mundo,lugar(x,arriba,0.))
	if grande:
		elevador42=cabina
	else:
		cesta_r2=cabina
	for lado in [-1,1]:
		var u:float=x+lado*100.
		forma(u,mitad,17,abajo-inicio+50.,"673626",13,true,17)
		forma(u-3,mitad,6,abajo-inicio+48.,"c3783b",24,true,5)
		for h in [arriba,abajo]:
			forma(u,h+9,43,33,"633322",23,true,33)
			forma(u,h-7,37,8,"ffb43e",37,true,18)
			forma(u,h-108,26,29,"9d5026",23,true,15)
			gema(u,h-109,34,11,13,"fff087")
		for h in range(int(inicio)+80,int(abajo)-50,135):
			forma(u,h,23,11,"e69838",22,true,24)
		var guia:=forma(x+lado*79,mitad,5,abajo-inicio,"ffca69",35,true,5)
		var rueda:=_grupo(mundo,lugar(x+lado*79,inicio,45))
		for pieza in [[43,0,"562d27"],[35,5,"ffad32"],[24,9,"a35430"],[11,14,"ffe09c"]]:
			_pieza(rueda,Vector3(0,0,pieza[1]),Vector3(pieza[0],pieza[0],12),pieza[2])
		_pieza(rueda,Vector3(0,0,13),Vector3(31,5,4),"ffcf63",true)
		if grande:
			poleas_r2.append(rueda)
			cuerdas_r2.append(guia)
		_pieza(cabina,Vector3(lado*79,22,32),Vector3(9,53,11),"bc692e",true)
		_pieza(cabina,Vector3(lado*79,47,32),Vector3(17,14,16),"ffe17b")
	forma(x,inicio,244,24,"99482b",20,true,28)
	forma(x,inicio-13,249,8,"ef9d33",23,true,32)
	_pieza(cabina,Vector3(0,-11,32),Vector3(178,19,52),"89432b",true)
	_pieza(cabina,Vector3(0,-1,35),Vector3(187,9,55),"ffc752",true)
	_pieza(cabina,Vector3(0,-19,39),Vector3(154,8,42),"dd792e",true)
	for i in range(-3,4):
		_pieza(cabina,Vector3(22*i,-10,60),Vector3(7,7,5),"ffe192")
	for h in [arriba,abajo]:
		var sx:=x-238. if grande else x+227.
		forma(sx,h-54,12,115,"91522c",19,true,12)
		forma(sx,h-108,225,78 if grande else 61,"783f28",33,true,12)
		forma(sx,h-108,217,70 if grande else 53,"224553",43,true,11)
		var cartel: Label3D=rotulo(sx,h-108,"E  ↓  Taller" if h==arriba else "E  ↑  Lago")
		if not grande:
			cartel.text="E  ↓  Gruta" if h==arriba else "E  ↑  Molino"
		cartel.position=lugar(sx,h-108,61)
		cartel.font_size=32 if grande else 42
		if grande:
			cartel.text="MONTACARGAS\n"+cartel.text
		cartel.outline_size=5
