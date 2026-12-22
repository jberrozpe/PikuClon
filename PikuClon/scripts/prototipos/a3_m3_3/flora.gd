extends "res://scripts/prototipos/a3_m3_3/rocas.gd"

const ESPECIES_M33 = {
	"naranjo": [preload("res://recursos/prototipos/a3_m3_3/Naranjo.glb"),380.,3.3],
	"mandarino": [preload("res://recursos/prototipos/a3_m3_3/Mandarino.glb"),380.,3.7],
	"zarza": [preload("res://recursos/prototipos/a3_m3_3/Zarza.glb"),84.,1.4],
	"helecho": [preload("res://recursos/prototipos/a3_m3_3/Helecho.glb"),55.,2.3],
	"margaritas": [preload("res://recursos/prototipos/a3_m3_3/Margaritas.glb"),65.,2.6],
	"amapolas": [preload("res://recursos/prototipos/a3_m3_3/Amapolas.glb"),65.,2.9],
	"pasto": [preload("res://recursos/prototipos/a3_m3_3/Pasto.glb"),32.,2.4],
	"musgo": [preload("res://recursos/prototipos/a3_m3_3/Musgo.glb"),18.,.38]
}
var flora_m33 := {}
var semilla_m33 := RandomNumberGenerator.new()

# Sustituir solo las briznas primitivas de la ribera, manteniendo el patrón
# aleatorio de los demás elementos y el orden de creación del escenario.
func forma(x,y,w,h,c,z=-160.0,rect=true,prof=60.0) -> Node3D:
	var pieza := super(x,y,w,h,c,z,rect,prof)
	if c in ["67962d","539634","9dc736","529934","99cb35","b1da44","4c9f39","87c644","619629"]:
		pieza.queue_free()
	return pieza

func _paisaje():
	super()
	get_window().title = "Piku Chispazo · A3-M3.3 · Rocas y vegetación"
	semilla_m33.seed=333
	for especie in ESPECIES_M33:
		var datos: Array=ESPECIES_M33[especie]
		var material := ShaderMaterial.new()
		material.shader=preload("res://recursos/prototipos/a3_m3_3/flora.gdshader")
		material.set_shader_parameter("sol",preload("res://recursos/prototipos/a3_m3_3/FloraSol.png"))
		material.set_shader_parameter("luna",preload("res://recursos/prototipos/a3_m3_3/FloraLuna.png"))
		material.set_shader_parameter("altura",datos[1])
		material.set_shader_parameter("amplitud",datos[2])
		flora_m33[especie]=[_extraer(datos[0]),material]
	for zona in [mundo,valle]:
		for nodo in zona.get_children():
			if not nodo is MeshInstance3D:
				continue
			var planta := nodo as MeshInstance3D
			var x: float=planta.position.x
			var z: float=planta.position.z
			if planta.mesh==mallas["Frutal"]:
				_vestir_m33(planta,"mandarino" if sin(x*.017)>0 else "naranjo")
				planta.rotation.y=semilla_m33.randf_range(-.42,.42)
				if zona==mundo:
					planta.position.y+=19.
					_sembrar_m33("zarza",x-40.,(alta(x) if x>445 else baja(x))-17.,-240.,.68)
			elif planta.mesh==mallas["Seto"]:
				_vestir_m33(planta,"zarza")
				planta.scale*=1.6
				planta.position.y+=17.
			elif planta.mesh==mallas["Helecho"]:
				_vestir_m33(planta,"helecho")
				if z==-165.: planta.position.y+=12.
			elif planta.mesh==mallas["Mata"]:
				_vestir_m33(planta,"amapolas" if cos(x*.021)>.27 else "margaritas")
				planta.rotation.z*=.48
				if z==-105. and x<440.: planta.position.y+=13.
			elif planta.material_override==material_rocas_m33 and z<0. and z> -390. and planta.mesh.get_aabb().end.y>60.:
				var musgo := MeshInstance3D.new()
				_vestir_m33(musgo,"musgo")
				planta.add_child(musgo)
				musgo.position=Vector3(-8.,planta.mesh.get_aabb().end.y-3.,4.)
				musgo.scale=Vector3(.85,.54,.88)
	_bordes_m33()

func _vestir_m33(pieza: MeshInstance3D, especie: String):
	pieza.mesh=flora_m33[especie][0]
	pieza.material_override=flora_m33[especie][1]

func _sembrar_m33(especie: String,x: float,y: float,z: float,talla: float):
	var planta := MeshInstance3D.new()
	_vestir_m33(planta,especie)
	planta.position=lugar(x,y,z)
	planta.rotation.y=semilla_m33.randf_range(-.58,.58)
	planta.scale=Vector3(talla,talla*semilla_m33.randf_range(.85,1.14),talla)
	mundo.add_child(planta)

func _bordes_m33():
	# Agrupaciones discontinuas en el borde de césped, fuera de la zona de paso.
	for tramo in [[10,2210,false],[462,745,true],[1278,2210,true]]:
		var x: float=tramo[0]
		var alto: bool=tramo[2]
		while x<tramo[1]-45:
			for i in semilla_m33.randi_range(2,5):
				var u: float=x+i*semilla_m33.randf_range(9.,15.)
				if u>tramo[1] or (not alto and absf(u-440.-110.*clampf(roundf((u-440.)/110.),0.,4.))<14.):
					continue
				var y:=alta(u) if alto else baja(u)
				var borde:float=(-25. if alto else 80.)+12.*(sin(u*.018)+.42*cos(u*.055))
				_sembrar_m33("pasto",u,y+4.,borde-18.,semilla_m33.randf_range(.25,.55))
				if i==0:
					_sembrar_m33("musgo",u,y+6.,borde-11.,.58)
			x+=semilla_m33.randf_range(55.,142.)
	for p in [[82,570],[278,570],[494,609],[615,648],[699,687],[831,726],[919,765],[1210,765],[1430,765],[1859,721]]:
		_sembrar_m33("pasto",p[0],p[1]-13.,-104.,1.14)
		_sembrar_m33("helecho",p[0]-12.,p[1]-11.,-114.,.59)
	for x in [511.,625.,1374.,1440.,1698.,1794.,1978.,2180.]:
		_sembrar_m33("pasto",x,alta(x)-17.,-194.,1.07)
		_sembrar_m33("amapolas" if x<1500. else "margaritas",x+13.,alta(x+13.)-12.,-181.,.72)

func _process(dt):
	super(dt)
	for datos in flora_m33.values():
		datos[1].set_shader_parameter("mezcla",efectos.noche)

