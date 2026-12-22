extends "res://scripts/prototipos/a3_m4_2/paisaje.gd"

const PERFIL43 = [[6770,306],[7480,306],[7940,522],[8170,522],[8740,230],[8980,230],[9650,-128],[9870,-128],[10540,-489],[10720,-489],[11360,-829],[12300,-829]]
const FUENTES43 = [Vector2(8060,522),Vector2(8860,230),Vector2(9760,-128),Vector2(10630,-489)]
var puerta43: MeshInstance3D
var espuma43: Array[Node3D]=[]
var ruedas43: Array[Node3D]=[]
var apertura43:=0.

func fisica(x,y,w,h,unica=true,angulo=0.0):
	if x==6790 and h==4400:
		return super(x,1290,w,1200,false)
	return super(x,y,w,h,unica,angulo)

func _recorrido():
	super()
	var cuerpo:=StaticBody2D.new()
	var borde:=CollisionPolygon2D.new()
	var puntos:=PackedVector2Array()
	for par in PERFIL43:
		puntos.append(Vector2(par[0],par[1]))
	for i in range(PERFIL43.size()-1,-1,-1):
		puntos.append(puntos[i]+Vector2.DOWN*32.)
	borde.polygon=puntos
	cuerpo.add_child(borde)
	nivel.add_child.call_deferred(cuerpo)
	fisica(12120,0,40,6200,false)
	for par in [[6910,306,"Volcán  →"],[7420,306,"E  ·  Cañón"],[11095,-688,"←  E  ·  Lago"]]:
		forma(par[0],par[1]-58,14,121,"884b32",-76,true,17)
		forma(par[0],par[1]-124,202,56,"254252",-65,true,19)
		rotulo(par[0],par[1]-124,par[2]).position=lugar(par[0],par[1]-124,-44)
	for fuente in FUENTES43:
		for i in 18:
			espuma43.append(gema(fuente.x,fuente.y,-87,6+i%8,12+i%9,"b6fff8" if i%2 else "67dce9"))
		luz(fuente.x,fuente.y-51,-35,"6be6ff",193,1.5)
		rotulo(fuente.x,fuente.y-203,"E  ↗")

func _paisaje():
	super()
	var caldera:=preload("res://recursos/prototipos/a3_m4_3/CalderaSol.glb").instantiate()
	mundo.add_child(caldera)
	for nodo in caldera.find_children("*","MeshInstance3D",true,false):
		var clave:=str(nodo.name).get_slice("43",0)
		if clave.begins_with("Boveda"):
			nodo.material_override=_material_m35(preload("res://recursos/prototipos/a3_m4_3/basalto.gdshader"),0)
			continue
		if clave=="Puerta":
			puerta43=nodo
		var m:=_material_m35(preload("res://recursos/prototipos/a3_m4_3/caldera.gdshader"),0)
		var base:=nodo.mesh.surface_get_material(0) as StandardMaterial3D
		m.set_shader_parameter("tono",base.albedo_color)
		m.set_shader_parameter("metal",clave in ["Bronce","Oro","Turquesa","Azul","Puerta"])
		m.set_shader_parameter("lava",clave=="Lava")
		m.set_shader_parameter("monte",clave in ["Crater","Fondo","Lejos"])
		m.set_shader_parameter("encendido",clave in ["Fuego","Aguja","Vidrio","Espuma"])
		m.set_shader_parameter("bruma",clave=="Lejos")
		m.set_shader_parameter("horneado",clave in ["Torre","Oro","Bronce","Jamba","Azul","Caliza","Turquesa","Puerta"])
		nodo.material_override=m
		nodo.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in range(1,PERFIL43.size()):
		var a:=Vector2(PERFIL43[i-1][0],PERFIL43[i-1][1])
		var b:=Vector2(PERFIL43[i][0],PERFIL43[i][1])
		for j in range(1,int((b.x-a.x)/46.)):
			var p:=a.lerp(b,46.*j/(b.x-a.x))
			if absf(p.x-11710.)<245. or absf(p.x-7240.)<110. or (i>1 and i%2==1):
				continue
			_sembrar_m33("amapolas" if j%3==0 else "pasto",p.x,p.y-17,-163,.68+.23*sin(j))
			if p.x<7800. and j%4==0:
				_sembrar_m33("helecho",p.x,p.y-21,-213,1.1)
	_sembrar_m33("mandarino",7018,282,-298,.76)
	for x in [11535,11885]:
		luz(x,-950,-24,"ffad48",332,2.1)
		lamina(x,-950,-32,211,211,3,"ff9c34")

	for fuente in FUENTES43:
		_vapor43(fuente.x,fuente.y-138.,-130.,225.,295.,false)
		lamina(fuente.x,fuente.y-24.,-95,194,88,3,"72fbef")
	_vapor43(9460.,-1080.,-999.,889.,730.,true)
	lamina(9460,-790,-921,657,387,3,"ff6521")
	for i in 32:
		var b:Node3D=gema(9460,-790,-918,4.+i%5,7.+i%6,"ffcf67" if i%2 else "ff8033")
		ascuas43.append(b)
	for cx in [7560,7830,8360,8600,9130,9480,10030,10240,11140,11315,11438,11984]:
		for i in 5:
			var u:float=cx+19.*i+7.*sin(cx+i)
			var y:=_altura43(u)
			_sembrar_m33(["helecho","amapolas","pasto","margaritas","musgo"][i],u,y-12.,-145.-17.*cos(u),.66+.22*cos(u*3.))
			if i==1:
				_sembrar_m33("musgo",u,y+3.,-43.,.56)

var ascuas43:Array[Node3D]=[]

func _altura43(x:float)->float:
	for i in range(1,PERFIL43.size()):
		var a:Array=PERFIL43[i-1]
		var b:Array=PERFIL43[i]
		if x<=b[0]:
			return lerpf(a[1],b[1],(x-a[0])/(b[0]-a[0]))
	return -829.

func _vapor43(x:float,y:float,z:float,w:float,h:float,ceniza:bool):
	var nube:=MeshInstance3D.new()
	var plano:=QuadMesh.new()
	plano.size=Vector2(w,h)
	nube.mesh=plano
	nube.position=lugar(x,y,z)
	nube.rotation.x=-ANGULO
	nube.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var material:=_material_m35(preload("res://recursos/prototipos/a3_m4_3/vapor.gdshader"),1)
	material.set_shader_parameter("ceniza",ceniza)
	nube.material_override=material
	mundo.add_child(nube)

func _personajes():
	super()
	get_window().title="Piku Chispazo · A3-M4.3 · El volcán y el observatorio · R1"
	for x in [11668,11752]:
		var pieza:=_modelo(mundo,"Rueda41",lugar(x,-934,2))
		pieza.scale*=.8
		ruedas43.append(pieza)
	estrella=_grupo(mundo,lugar(11710,-909,-7))
	_pieza(estrella,Vector3.ZERO,Vector3.ONE*38,"ffb420")
	for i in 5:
		var punta:=_grupo(estrella,Vector3.ZERO)
		punta.rotation.z=TAU*i/5
		_pieza(punta,Vector3(0,17,0),Vector3(19,38,16),"ffda48")
	_ojos(estrella,6,1,16)

func _process(dt):
	super(dt)
	for i in ascuas43.size():
		var fase:=fposmod(tiempo*(.24+.05*(i%4))+i*.618,1.)
		ascuas43[i].position=lugar(9460+sin(i*13.)*(90.+137.*fase),-788.-fase*(230.+(i%8)*32.),-914.)
		ascuas43[i].scale=Vector3.ONE*(1.-fase*fase)
	for i in espuma43.size():
		var p:Vector2=FUENTES43[floori(i/18.)]
		var t:=fposmod(tiempo*(.72+.05*(i%4))+i*.618,1.)
		var altura:=96.+50.*sin(i*7.)+(220. if nivel.surtidor43==floori(i/18.) else 0.)
		espuma43[i].position=lugar(p.x+sin(i*24.)*(13.+47.*t),p.y-12.-4.*t*(1.-t)*altura,-82.+24.*cos(i))
		espuma43[i].scale.y=.65+absf(t-.5)*2.
	apertura43=move_toward(apertura43,1. if nivel.abierto43 else 0.,dt*1.35)
	var alto:=smoothstep(0.,1.,apertura43)*183.
	if puerta43:
		puerta43.position.y=alto
		puerta43.visible=apertura43<1.
	for i in 2:
		ruedas43[i].position=lugar(11668+i*84,-934-alto,2)
		ruedas43[i].rotation.z=apertura43*TAU*(1. if i==0 else -1.)
		ruedas43[i].visible=apertura43<1.
	estrella.visible=apertura43>.72 and not nivel.estrella43
	estrella.position.y=lugar(11710,-909,-7).y+7.*sin(tiempo*3.)
	estrella.rotation.y=.51*sin(tiempo*2.)
