extends "res://scripts/prototipos/a3_m1/paisaje.gd"

func _ready():
	super()
	$Sol.shadow_enabled=true
	$Sol.directional_shadow_max_distance=36
	$Sol.shadow_bias=0.035
	$Sol.shadow_normal_bias=0.8
	for m in esmaltes.values()+materiales.values():
		var c=m.get_shader_parameter("color_base")
		var b=m.get_shader_parameter("brillo")
		m.shader=preload("res://recursos/prototipos/a3_m2/superficie.gdshader")
		m.set_shader_parameter("color_base",c)
		m.set_shader_parameter("brillo",b)

const DISTANCIA:=26.0
var capas := []
var luces := []
var chispas := []
var alpes: Node3D
var espuma := []
var rng:=RandomNumberGenerator.new()
var brillo: Node3D
var cesta: Node3D

func baja(x:float)->float:
	return 570+39*clampi(floori((x-440)/110)+1,0,5)-44*clampf((x-1460)/290,0,1)

func alta(x:float)->float:
	if x<770:
		return 497-72*(0.5-0.5*cos(PI*(x-445)/325))
	if x<=1250:
		return 425-35*sin(PI*(x-770)/480)
	return 425-198*(0.5-0.5*cos(PI*minf(1,(x-1250)/650)))

func lamina(x,y,z,w,h,modo,tono="ffb734"):
	var l:=MeshInstance3D.new()
	l.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	l.mesh=QuadMesh.new()
	l.mesh.size=Vector2(w,h)
	if modo in [1,2]:
		l.mesh.subdivide_width=182
		l.mesh.subdivide_depth=67
	mundo.add_child(l)
	l.rotation.x=-ANGULO
	l.position=lugar(x,y,z)
	var m:=ShaderMaterial.new()
	m.shader=preload("res://recursos/prototipos/a3_m2/ambiente.gdshader")
	m.set_shader_parameter("modo",modo)
	m.set_shader_parameter("tono",Color(tono))
	m.set_shader_parameter("fondo",preload("res://recursos/prototipos/a3_m2/Alpes.png"))
	m.render_priority=[-12,-6,0,5][modo]
	capas.append(m)
	l.material_override=m
	return l

func luz(x,y,z,color,radio,energia):
	var l:=OmniLight3D.new()
	add_child(l)
	l.position=lugar(x,y,z)*0.01
	l.omni_range=radio*0.01
	l.light_color=Color(color)
	l.omni_attenuation=0.76
	luces.append([l,energia])

func gema(x,y,z,w,h,color):
	var b:=forma(x,y,w,h,color,z,false,w)
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color(color)
	b.material_override=mat
	return b

func flor(x,y,z):
	for i in 1+int(absf(sin(x))*2.7):
		var b:=_modelo(mundo,"Mata",lugar(x+i*21,y,z))
		b.scale*=rng.randf_range(0.49,1.06)
		b.rotation.z=rng.randf_range(-0.4,0.4)
	for i in 5:
		forma(x+rng.randf_range(-16,50),y-6,9,24,"529934",z-2,false,12).rotation.z=rng.randf_range(-1,1)

func _paisaje():
	rng.seed=83
	_cargar(preload("res://recursos/prototipos/a3/Colmenar.glb"))
	_cargar(preload("res://recursos/prototipos/a1/VallaPradera.glb"))
	_cargar(preload("res://recursos/prototipos/a3_m2/Vista.glb"))
	for id in mallas.keys():
		if str(id).begins_with("Vista_"):
			mallas[str(id).trim_prefix("Vista_")]=mallas[id]
	alpes=lamina(900,275,-1960,3890,2188,0)
	valle=_grupo(mundo,Vector3.ZERO)
	for i in 12:
		var x:=190+i*107
		var y:=485+49*sin(i*0.56)
		_modelo(valle,"Frutal",lugar(x,y,-960)).scale*=rng.randf_range(0.13,0.31)
		_pieza(valle,lugar(x,551,-1060),Vector3(250,1260-y*2,220),"6c9e8a")
		_pieza(valle,lugar(x,y,-899),Vector3(213,110,160),"79b94b")
	# Barranco detrás del puente
	for i in 8:
		var x:=735+i*75
		forma(x,548,237,638,"668690" if i%2 else "577888",-737,false,175)
		forma(x,263,186,68,"6eb146",-718,false,138)
	for x in [782,822,1162,1210]:
		_modelo(mundo,"Piedra",lugar(x,331,-635)).scale*=1.42
		_modelo(mundo,"Helecho",lugar(x,259,-604)).scale*=0.86
	lamina(990,495,-580,294,499,1)
	for x in [777,829,1161,1213]:
		_modelo(mundo,"Piedra",lugar(x,781,-388)).scale*=1.48
	for i in 48:
		var x:=rng.randf_range(833,1147)
		var b=forma(x,721,21+i%4*7,16+i%6*4,"b3f6ff",-416,false,34)
		espuma.append(b)
	lamina(1100,913,500,3040,163,2)
	for i in 9:
		var x:=475+i*31
		forma(x,610,108,155+cos(i*0.49)*30,"ac6444" if i%2 else "935544",-174,false,105)
	for id in ["Ribera","Puente","Gruta"]:
		_modelo(mundo,id)
	var casa:=_modelo(mundo,"Obrador",lugar(192,569,-215))
	casa.rotation.y=0.32
	casa.scale*=1.02
	var molino:=_modelo(mundo,"Molino",lugar(1905,229,-257))
	molino.rotation.y=-0.26
	aspas.append(_modelo(molino,"Aspas",Vector3(0,182,98)))
	for p in [[-24,570,1.26],[423,570,0.56],[681,442,0.44],[1355,411,0.54],[1567,326,0.76],[2210,228,1.08]]:
		_modelo(mundo,"Frutal",lugar(p[0],p[1],-280)).scale*=p[2]
	for i in 28:
		var x:=rng.randf_range(37,2185)
		if x>770 and x<1250:
			continue
		var y:=alta(x) if x>445 else baja(x)
		for j in 5:
			var u:=x+rng.randf_range(-32,32)
			var h:=rng.randf_range(16,54)
			forma(u,y-h*0.29,14,h,["67962d","539634","9dc736"][j%3],-120,false,18).rotation.z=sin(j*3.4+i)*0.78
	for i in 36:
		var x:=rng.randf_range(70,2190)
		if x>730 and x<1260:
			continue
		var y:=alta(x) if x>445 else baja(x)
		var mata:=_modelo(mundo,"Helecho",lugar(x,y,-165))
		mata.rotation.y = rng.randf_range(-1,1)
		mata.scale*=rng.randf_range(0.44,1.08)
	for x in [57,335,572,669,1290,1410,1540,1670,2050,2190]:
		var y:=570.0 if x<440 else alta(x)
		flor(x,y,-105)
		_modelo(mundo,"Seto",lugar(x-5,y,-211)).scale*=rng.randf_range(0.33,0.54)
	for x in [395,568,735,1160,1290,1505,1800,1890,2110]:
		flor(x,baja(x),-20)
	for i in 11:
		var x:=rng.randf_range(0,790)
		var y:=baja(x)
		var r:=rng.randf_range(27,85)
		if i%3==0:
			continue
		var piedra:=_modelo(mundo,"Piedra",lugar(x,y+rng.randf_range(103,206),50))
		piedra.scale*=r/120.0
		piedra.rotation.z=0.36*sin(i)
	for x in [166,421,667,1154,1390,1785,2000]:
		var y:=baja(x)
		for j in 6:
			forma(x+j*14,y+42+sin(j*1.3)*13,16,19+j*4,"619629",68,false,10).rotation.z=sin(j)
	for p in [[263,1.42,293],[343,0.54,352],[685,0.55,177],[811,1.05,248],[1348,0.57,182],[1705,1.33,229],[1597,0.54,197],[2075,1.26,340]]:
		var z:float=p[2]
		var y:float=825+(z-39)*0.178
		var bloque:=_modelo(mundo,"Piedra",lugar(p[0],y+19,z))
		bloque.scale*=p[1]
		bloque.rotation.y=sin(p[0])*0.69
		for radio in [63,79]:
			var anillo:=MeshInstance3D.new()
			anillo.mesh=TorusMesh.new()
			anillo.mesh.inner_radius=radio-2
			anillo.mesh.outer_radius=radio+2
			anillo.mesh.rings=32
			anillo.mesh.ring_segments=6
			anillo.material_override=_esmalte(Color("abebec"))
			anillo.position=lugar(p[0],y-3,z)
			anillo.scale=Vector3(p[1],0.65,p[1]*0.79)
			mundo.add_child(anillo)
	for x in [36,197,1224,2150]:
		_modelo(mundo,"Helecho",lugar(x,922,407)).scale*=1.35
		forma(x,969,302,159,"416149",385,false,109)
		for j in 17:
			var u:float=x+rng.randf_range(-100,100)
			forma(u,919+absf(u-x)*0.36,26,103,"4c9f39" if j%2 else "87c644",458,false,27).rotation.z=rng.randf_range(-1,1)
		flor(x,900,464)
	# Espolón de la bifurcación y entradas a la cueva.
	for k in 9:
		forma(450+31*k,553+k*12,113,157,"a96b45",-126,false,94)
	for px in [422,538,650,764,871]:
		var grupo:=_modelo(mundo,"Piedra",lugar(px+29,baja(px)+55,-63))
		grupo.scale*=0.82
		_modelo(mundo,"Mata",lugar(px-22,baja(px),-73)).scale*=0.58
	for k in 13:
		var x:=1270+k*72
		var y:=baja(x)
		var alto:=rng.randf_range(72,184)
		_modelo(mundo,"Piedra",lugar(x,y,-212)).scale*=alto/108.0
		if k%3==0:
			forma(x,y-99,34,112,"83617c",-192,false,34).rotation.z=0.25
	for k in 21:
		var x:=rng.randf_range(1280,1990)
		var y:=470+95*pow((x-1610)/410.0,2)+rng.randf_range(8,30)
		var largo:=rng.randi_range(5,11)
		for j in largo:
			var u:=x+9*sin(j*0.47+k)
			var r:=1.0-float(j)/largo*0.42
			forma(u,y-54+j*10,5,16,"526d29",-30,false,7).rotation.z=-cos(j*0.47+k)*0.45
			forma(u+(-7 if j%2 else 7),y-52+j*10,16*r,28*r,["56832d","8eb831","468535"][(k+j)%3],-22,false,15).rotation.z=-0.71 if j%2 else 0.71
	for k in 25:
		var x:=rng.randf_range(60,685)
		var y:=baja(x)+rng.randf_range(41,95)
		forma(x,y,15,8,"dfa557",63,false,8).rotation.z=sin(k)
	for zona in [[0,2230,false],[445,770,true],[1250,2230,true]]:
		sendero(zona[0],zona[1],zona[2])
	# Repisa de la abeja y hongos de la gruta
	for i in 5:
		forma(1640+i*39,700,105,143,"985636" if i%2 else "ad7141",-69,false,102)
		forma(1640+i*39,640,86,25,"8eb937",-43,false,77)
	fisica(1718,642,226,21)
	for x in [1340,1385,1530,1840,1880,1950]:
		var h:=rng.randf_range(25,65)
		forma(x,baja(x)-h/2,11,h,"ffddbf",-86,false,12)
		gema(x,baja(x)-h,-84,h*0.87,h*0.42,"6af5ff")
		lamina(x,baja(x)-h,-43,139,139,3,"23eaff")
	for x in [830,1190,1480,1930]:
		var y:=512 if x<1300 else 599
		var techo:=alta(x)+32
		forma(x,(techo+y)/2,4,y-techo,"613528",-81)
		gema(x,y,-64,23,37,"ffde60")
		forma(x,y-18,27,10,"b46e25",-64,false,24)
		lamina(x,y,0,224,224,3)
		luz(x,y,4,"ff9e38",236,1.75)
	for p in [[192,487],[1720,591],[1850,148]]:
		luz(p[0],p[1],-20,"ffc04d",301,1.55)
		lamina(p[0],p[1],15,242,242,3)
	luz(1450,705,30,"40edff",275,1.5)
	for i in 60:
		var q=gema(rng.randf_range(80,2190),rng.randf_range(201,745),21,5,5,"fff392")
		chispas.append([q,q.position])

func sendero(a:int,b:int,superior:bool):
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(a,b,10):
		for uv in [Vector2(0,0),Vector2(1,1),Vector2(1,0),Vector2(0,0),Vector2(0,1),Vector2(1,1)]:
			var px:float=x+uv.x*10
			var y:=alta(px) if superior else baja(x+5)
			var ancho:=17.0+2.1*sin(px*0.026)
			st.add_vertex(lugar(px,y-4-uv.y*ancho,-51-uv.y*93 if superior else 31-uv.y*108))
	st.generate_normals()
	var cinta:=MeshInstance3D.new()
	cinta.mesh=st.commit()
	cinta.material_override=_esmalte(Color("ffd779"),0.02)
	mundo.add_child(cinta)

func _recorrido():
	for x in [-22,2252]:
		fisica(x,395,44,2200,false)
	# Un único suelo macizo bajo todos los peldaños. La cápsula rueda
	# sobre una transición corta en cada borde de 39 px.
	var base:=StaticBody2D.new()
	var contorno:=CollisionPolygon2D.new()
	var perfil:=PackedVector2Array([Vector2(-80,570)])
	for i in 5:
		var borde:=440+i*110
		perfil.append(Vector2(borde-10,570+i*39))
		perfil.append(Vector2(borde+34,609+i*39))
	perfil.append_array(PackedVector2Array([Vector2(1460,765),Vector2(1750,721),Vector2(2310,721),Vector2(2310,1260),Vector2(-80,1260)]))
	contorno.polygon=perfil
	base.add_child(contorno)
	nivel.add_child.call_deferred(base)
	for x in range(445,2230,22):
		var u:=Vector2(x,alta(x))
		var w:=Vector2(x+22,alta(x+22))
		var d:=w-u
		var c:=(w+u)/2+Vector2.DOWN.rotated(d.angle())*8
		fisica(c.x,c.y,d.length()+1,16,true,d.angle())
	cesta=_modelo(mundo,"Panal",lugar(2100,750,-95))
	cesta.scale.x=0.63
	for x in [2027,2172]:
		forma(x,456,8,563,"aa6432",-160)
	rotulo(2110,393,"E   ↕")

func _personajes():
	piku=PIKU.instantiate()
	mundo.add_child(piku)
	piku.enlazar(jugador)
	luz(381,485,42,"ffb637",325,1.35)
	luz(1450,236,64,"7be8ff",310,0.95)
	sombra=_sombra(mundo,0,0,83,56)
	hielo=_grupo(mundo,Vector3.ZERO)
	reina=_modelo(mundo,"Reina",lugar(1715,610,-11))

func _process(dt):
	tiempo+=dt
	for hijo in nivel.get_children():
		if hijo is Label:
			hijo.hide()
	var centro:Vector2=jugador.get_node("Camera2D").get_screen_center_position()
	var altura:float=get_viewport().get_visible_rect().size.y/100.0/jugador.get_node("Camera2D").zoom.y
	camara.set_perspective(rad_to_deg(2*atan(altura/(2*DISTANCIA))),0.1,85.0)
	camara.position=_plano(centro)*0.01+camara.basis.z*DISTANCIA
	alpes.position.x=1115+(centro.x-1115)*0.73
	valle.position.x=(centro.x-1000)*0.34
	for rotor in aspas:
		rotor.rotation.z=tiempo*0.45
	reina.rotation.y=sin(tiempo*3)*0.6
	reina.position.y=lugar(1715,610,-11).y+sin(tiempo*3)*6
	var pie:Vector2=jugador.position+Vector2.DOWN*38
	sombra.visible=jugador.is_on_floor()
	sombra.position=lugar(pie.x,pie.y-2,0)
	for m in capas:
		m.set_shader_parameter("noche",efectos.noche)
	for par in luces:
		par[0].light_energy=par[1]*(0.045+efectos.noche*0.95)
	for i in chispas.size():
		var q=chispas[i][0]
		q.position=chispas[i][1]+Vector3(sin(tiempo+i)*22,cos(tiempo*0.83+i*54)*18,0)
		q.visible=efectos.noche>0.42 and sin(tiempo*2+i)>-0.3
	for i in espuma.size():
		espuma[i].position.y=-238+absf(sin(tiempo*2.8+i*8))*(14+i%5*4)
	cesta.position=lugar(pie.x if nivel.traslado>0 else 2100,pie.y+32 if nivel.traslado>0 else (259 if pie.y<410 else 753),-95)