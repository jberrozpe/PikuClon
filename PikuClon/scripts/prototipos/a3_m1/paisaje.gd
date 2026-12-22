extends "res://scripts/prototipos/a2/pradera.gd"

const RUEDAS = [Vector2(3960,-1390),Vector2(6220,500),Vector2(5210,2600)]
const CHORROS = [Vector2(8930,2670),Vector2(8930,2145),Vector2(8930,1620),Vector2(8930,1095),Vector2(9650,570),Vector2(9650,45),Vector2(9650,-480),Vector2(9650,-1005)]
const PREMIOS = [Vector2(3270,-1555),Vector2(4790,210),Vector2(7140,1410),Vector2(10410,500)]
var ruedas := []
var premios := []
var vapores := []
var tramos := []
var noria: Node3D
var cajon: Node3D
var agua: Node3D
var losa: Node3D
var puerta: Node3D
var cabina: Node3D
var pala: Node3D
var reina: Node3D
var cable: Node3D
var porton: StaticBody2D
var cierre: Node3D
func _ready():
	efectos.free()
	efectos = preload("res://scripts/prototipos/a3_m1/destellos.gd").new()
	super()

func _cargar(escena: PackedScene) -> void:
	var lote := escena.instantiate()
	for pieza in lote.find_children("*","MeshInstance3D",true,false):
		var copia: ArrayMesh = pieza.mesh.duplicate()
		for i in copia.get_surface_count():
			var base: StandardMaterial3D = copia.surface_get_material(i)
			copia.surface_set_material(i,_esmalte(base.albedo_color,0.08))
		mallas[pieza.name] = copia
	lote.free()



func lugar(x: float,y: float,z := -100.0) -> Vector3:
	return _plano(Vector2(x,y))+Vector3(0,z*tan(ANGULO),z)

func forma(x,y,w,h,c,z=-160.0,rect=true,prof=60.0) -> Node3D:
	return _pieza(mundo,lugar(x,y,z),Vector3(w,h,prof),c,rect)

func rotulo(x,y,t):
	var l := Label3D.new()
	l.text = t
	l.font_size = 34
	l.pixel_size = 0.72
	l.outline_size = 12
	l.outline_modulate = Color("29334a")
	l.modulate = Color("fff3bf")
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.position = lugar(x,y,65)
	mundo.add_child(l)
	return l

func fisica(x,y,w,h,unica=true,angulo=0.0):
	var b := StaticBody2D.new()
	var f := CollisionShape2D.new()
	f.shape = RectangleShape2D.new()
	f.shape.size = Vector2(w,h)
	f.one_way_collision = unica
	b.add_child(f)
	b.position = Vector2(x,y)
	b.rotation = angulo
	nivel.add_child.call_deferred(b)
	return b

func piso(a,b,y,fin=null,tono="83c657",base="985438"):
	var yy: float = y if fin==null else fin
	var d := Vector2(b-a,yy-y)
	var centro := Vector2(a,y)+d/2
	var ang := d.angle()
	var ancho := d.length()+2
	var offset := Vector2.DOWN.rotated(ang)
	var p := centro+offset*12
	fisica(p.x,p.y,ancho,24,true,ang)
	tramos.append([a,b,y,yy])
	for capa in [[32,50,base],[10,21,tono]]:
		p = centro+offset*float(capa[0])
		forma(p.x,p.y,ancho,capa[1],capa[2],-69,true,126).rotation.z = -ang
	for i in range(0,int(ancho),95):
		p = centro+d.normalized()*(i-ancho/2+45)+offset*34
		forma(p.x,p.y,38,12,"ffc16a" if base=="985438" else "ae8596",-4,false,9).rotation.z = -ang

func roca(a,b,y,fin=null):
	piso(a,b,y,fin,"b37a82","573f60")

func arbol(x,y,i):
	var t := _modelo(mundo,"Manzano" if i%2 else "Peral",lugar(x,y,-265))
	t.rotation.y = sin(i)*0.7
	t.scale *= 0.73+0.28*cos(i*3.1)
	_sombra(mundo,x,-250,220,95).position = lugar(x,y,-250)
	for j in 3:
		_modelo(mundo,"Flor",lugar(x+j*35-58,y,-40)).scale *= 0.52+j*0.15

func _paisaje() -> void:
	_cargar(preload("res://recursos/prototipos/a3/Colmenar.glb"))
	_cargar(preload("res://recursos/prototipos/a1/VallaPradera.glb"))
	_cargar(preload("res://recursos/prototipos/a3_m1/Valle.glb"))
	nubes = _grupo(mundo,Vector3.ZERO)
	lejanas = _grupo(mundo,Vector3.ZERO)
	medias = _grupo(mundo,Vector3.ZERO)
	valle = _grupo(mundo,Vector3.ZERO)
	for i in 23:
		var x := i*455
		_relieve(lejanas,lugar(x,180,-1750),Vector3(1100,2450+1050*sin(i*1.7),580),"a1dcd3")
		_relieve(medias,lugar(x,550,-1270),Vector3(860,1650+720*cos(i*2.7),490),"74bfaa")
		for j in 3:
			_relieve(nubes,lugar(x+j*64,-1570+(i*617)%1840-24*(j%2),-1960),Vector3(150,80+40*(j%2),110),"fffdf4")
	# Sección de la montaña y estratos del subsuelo.
	for i in 26:
		var x := i*491
		_relieve(valle,lugar(x,544,-560),Vector3(640,350+210*sin(i*3),220),"60a96e",false)
		_modelo(valle,"Seto",lugar(x+12,555,-405)).scale *= 1.25
	forma(6000,1900,12500,2640,"362e4c",-930)
	for i in 44:
		var x := i*290
		forma(x,1010,530,860+140*sin(i),"73516a",-760,false,300)
		forma(x,2850,665,860+520*cos(i),"514267",-810,false,320)
		forma(x+94,2750,460,415+120*cos(i),"865574",-400,false,210)
		if i%2==0:
			for j in 3:
				forma(x+40*j,2570,45,95+j*44,"5ec6ca" if i<28 else "fb8751",-190,false,44).rotation.z = (j-1)*0.33
	for i in 18:
		var x := 950+i*405
		var h := 1550-absf(3900-x)*0.46
		forma(x,580-h/2,850,h+90,"70af74" if i%2 else "84c07a",-840,false,300)
	for i in 12:
		var x := 8350+i*345
		var h := 2240-absf(11000-x)*0.81
		forma(x,580-h/2,810,h+160,"75475a" if i%2 else "925362",-760,false,360)
	for i in 8:
		forma(4920+i*28,0,45,1150,"9deef1" if i%3 else "52c9e6",-345,false,48)
	for i in 12:
		forma(5050+205*i,1130,262,1170,"287faa" if i%2 else "288fbc",-470)
		forma(5050+205*i,580,237,50,"60dfe6",-322,false,85)
	for i in 32:
		forma(5010+i*70,690+(i*151)%830,16,19,"79d8ec",-265,false,14)

func _recorrido() -> void:
	for x in [-35,12035]:
		fisica(x,300,70,6500,false)
	# Detalles de la roca y fachada del cráter
	for i in 11:
		forma(1080,1520+i*103,280,178,"804d59",-303,false,185)
		forma(1860,1000+i*125,320,246,"91596a",-300,false,180)
	for i in 17:
		var x := 9870+i*134
		forma(x,-1315,245,400+140*sin(i),"58364c",-282,false,204)
		forma(x,-1458,166,135+119*cos(i),"ff7539" if i%2 else "fbad3c",-145,false,116)
	for x in [11160,11790]:
		_modelo(mundo,"Caldera",lugar(x,-1530,-285)).scale *= 0.8
	for i in 6:
		forma(10150+i*115,665,155,183,"fc6331",-78,false,128)
	forma(10490,230,940,116,"594054",-109)
	for i in 8:
		forma(10185+i*105,304,60,134+60*sin(i),"7c5265",-120,false,56)
	forma(10490,635,920,110,"482c42",-180)
	cable = forma(7650,-1790,7510,8,"604454",-185)
	cable.rotation.z=0.028
	cable.hide()
	# Ribera y pozo
	piso(0,1320,570)
	piso(1650,2750,570,745)
	piso(2750,3750,745,570)
	piso(3750,5060,570)
	piso(1390,1580,470)
	for x in [5160,5540,6850,7170]:
		piso(x,x+240,570)
	piso(5870,6750,570)
	piso(7550,9850,570)
	for x in [520,2170,3800,8130]:
		_modelo(mundo,"VallaPradera",lugar(x,570 if x!=2170 else 652,-160))
	for i in [790,1120,2680,3070,4340,7610,7910,8460]:
		arbol(i,570 if i<1650 or i>3750 else 710,i/10)
	_modelo(mundo,"Obrador",lugar(365,570,-282)).rotation.y=-0.26
	rotulo(215,390,"MIEL  ·  E")
	rotulo(1460,595,"↓ POZO")
	rotulo(780,334,"↗ CUMBRES")
	# Cornisas, pastos y molino de altura
	for i in 7:
		var x := 564+i*220
		piso(x,x+(246 if i==6 else 218),467-i*99)
	piso(2130,2770,-127,-413)
	piso(2770,3020,-413,-523)
	piso(3020,3230,-529)
	piso(3230,3710,-529,-740)
	piso(3710,4020,-740)
	for i in 5:
		piso(4030+i%2*190,4210+i%2*190,-839-i*99)
	piso(3710,4180,-1320)
	piso(3130,3400,-1490)
	piso(4180,5860,-1320,-579)
	piso(5860,6400,-579)
	piso(6400,8590,-579,390)
	piso(8590,8830,390)
	for p in [Vector2(2050,-127),Vector2(2800,-425),Vector2(3090,-529),Vector2(4670,-1104),Vector2(5390,-786),Vector2(6070,-579),Vector2(7140,-252),Vector2(8250,240)]:
		arbol(p.x,p.y,int(p.x/10))
	_modelo(mundo,"Molino",lugar(3860,-740,-340)).scale *= 1.65
	pala = _modelo(mundo,"Aspas",lugar(3860,-1040,-143))
	pala.scale *= 1.65
	rotulo(3830,-1460,"← NIDO   ·   CUMBRE")
	piso(4660,4930,270)
	rotulo(5200,-1030,"E   ↓   CASCADA")
	for i in 10:
		var col := "82ded7" if i%2 else "51cbe3"
		forma(4940+i*16,-690,31,420,col,-352,false,32)
	# Noria y taller
	noria = _grupo(mundo,lugar(6220,360,-210))
	for i in 12:
		var brazo := _grupo(noria,Vector3.ZERO)
		brazo.rotation.z = i*TAU/12
		_pieza(brazo,Vector3(0,94,0),Vector3(15,192,28),"914c33",true)
		_pieza(brazo,Vector3(0,186,0),Vector3(104,30,69),"de7c38",true)
	_pieza(noria,Vector3.ZERO,Vector3(86,86,75),"ffbd44")
	cajon = _modelo(mundo,"Caja",lugar(6020,570,-40))
	forma(6140,564,90,12,"ffdb39",-15)
	rotulo(6170,196,"NORIA   ·   Patea la caja hacia la placa")
	agua = forma(7130,1290,640,420,"40cadd",-120)
	roca(6760,7460,1470)
	_modelo(mundo,"Respiradero",lugar(7300,570,-145))
	rotulo(7150,370,"F   ·   ALIVIADERO")
	rotulo(7120,1260,"CAMPANA")
	for i in 6:
		roca(1290+i%2*240,1470+i%2*240,875+i*290)
	roca(0,2450,2670)
	roca(2450,3220,2670,2380)
	roca(3220,4040,2380)
	roca(4040,4800,2380,2670)
	roca(4800,7260,2670)
	roca(7400,7660,2610)
	roca(7780,8040,2540)
	roca(8160,9170,2670)
	for x in [4880,5500,6720]:
		_modelo(mundo,"Caldera",lugar(x,2670,-270)).rotation.y=sin(x)*0.35
	for x in [4630,5660]:
		_modelo(mundo,"Caja",lugar(x,2670))
		fisica(x,2640,100,60,false)
	rotulo(5200,2430,"TALLER OLVIDADO")
	rotulo(3650,2170,"E   ↑   MONTACARGAS")
	rotulo(3680,395,"MONTACARGAS")
	cabina = _modelo(mundo,"Panal",lugar(3650,2390))
	for x in [3510,3790]:
		forma(x,1450,16,1880,"e4a957",-245)
	# Volcán
	for i in 25:
		forma(7250+i*40,2740,105,145+29*sin(i),"ff7933" if i%2 else "ffb747",-64,false,105)
	for p in CHORROS:
		roca(p.x-173,p.x+173,p.y)
		_modelo(mundo,"Respiradero",lugar(p.x,p.y+84,-88))
		var vapor := _grupo(mundo,lugar(p.x,p.y,-119))
		for j in 5:
			_pieza(vapor,Vector3(sin(j*6.5)*43,j*66,0),Vector3(65+j*9,88,45),"ccffff")
		vapores.append(vapor)
	rotulo(8940,2460,"E   ↑   VAPOR")
	rotulo(9300,369,"E   CAÑÓN    /    VAPOR   ↑")
	_modelo(mundo,"Caldera",lugar(9270,570,-250)).rotation.z=-0.36
	roca(9477,10850,-1530)
	roca(10850,12000,-1530)
	_modelo(mundo,"Obrador",lugar(11470,-1530,-260)).rotation.y=0.4
	porton=fisica(11020,-1730,64,406,false)
	cierre=_grupo(mundo,lugar(11020,-1530,-50))
	for i in 8:
		_pieza(cierre,Vector3(0,25+i*50,0),Vector3(62,48,100),"a9553c" if i%2 else "cd713d",true)
	_modelo(cierre,"Engranaje",Vector3(0,123,68))
	_modelo(cierre,"Engranaje",Vector3(0,208,68))
	puerta = _modelo(mundo,"Salida",lugar(11020,-1530,-65))
	rotulo(11270,-1780,"OBSERVATORIO   ·   2 ENGRANAJES")
	roca(9850,10850,570)
	losa = forma(10010,427,105,285,"63445e",-25)
	fisica(10010,427,105,285,false).name="Sello"
	rotulo(9990,236,"Q   ·   ECO")
	for p in RUEDAS:
		ruedas.append(_modelo(mundo,"Engranaje",lugar(p.x,p.y,28)))
	for i in 4:
		var p = PREMIOS[i]
		var premio := _modelo(mundo,"Reina",lugar(p.x,p.y+28,-8))
		premios.append(premio)
	reina = premios[0]

func _process(dt: float) -> void:
	super(dt)
	for hijo in nivel.get_children():
		if hijo is Label:
			hijo.hide()
	if nivel.viaje>0 and nivel.aspa:
		pala.rotation.z=-nivel.viaje*PI/nivel.duracion
	if not nivel.freno:
		noria.rotation.z += dt*0.65
	if not nivel.aspa:
		pala.rotation.z = tiempo
	for i in ruedas.size():
		ruedas[i].rotation.z = tiempo
		ruedas[i].visible = not nivel.piezas.has(i)
	for i in premios.size():
		premios[i].rotation.y = sin(tiempo*3)*0.6
		premios[i].visible = not nivel.hallados.has(i)
	for vapor in vapores:
		for gota in vapor.get_children():
			gota.position.y = fmod(gota.position.y+dt*230,340)
			gota.scale.x = 64+30*sin(tiempo*4+gota.get_index())
	sombra_bicho.position = lugar(bicho.position.x,2669,-15)
	sombra_estrella.position = lugar(11460,-1531,-15)
	var pie: Vector2 = jugador.position+Vector2.DOWN*38
	sombra.visible = jugador.is_on_floor()
	sombra.position = lugar(pie.x,pie.y-2,-30)
	cable.visible=nivel.piezas.size()==3
	if nivel.viaje>0 and nivel.plataforma:
		cabina.position = lugar(pie.x,pie.y+32,-38)
